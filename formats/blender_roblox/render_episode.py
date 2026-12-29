#!/usr/bin/env python3
"""
Reusable multi-episode Blender (bpy) 9:16 template for blox-office shorts.
Reads locked timing/audio/captions dynamically from --pack <dir>:
  - <pack>/preview/vo_timing.json
  - <pack>/preview/captions.ass
  - <pack>/audio/mix.sh (optional; falls back to vo_norm.wav)

Writes ALL outputs strictly inside pipelines/blender/<pack_name>/.

Usage:
  blender --background --python formats/blender_roblox/render_episode.py -- --pack episodes/sdet_reels/ep01-friday-deploy --sheet
  blender --background --python formats/blender_roblox/render_episode.py -- --pack episodes/sdet_reels/ep01-friday-deploy --render
"""
import argparse
import json
import math
import os
import subprocess
import sys

import bpy

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
PILOT_ROOT = os.path.dirname(os.path.abspath(__file__))
FFMPEG = "/opt/homebrew/opt/ffmpeg-full/bin/ffmpeg"
FFPROBE = "/opt/homebrew/opt/ffmpeg-full/bin/ffprobe"

FPS = 30
RES_X, RES_Y = 1080, 1920


def parse_args():
    argv = sys.argv
    if "--" in argv:
        argv = argv[argv.index("--") + 1 :]
    else:
        argv = []
    p = argparse.ArgumentParser(description="Render a 9:16 Blender pilot from a pack directory.")
    p.add_argument("--pack", required=True, help="Path to episode/staging-pack directory")
    p.add_argument("--sheet", action="store_true", help="Render 9-tile contact sheet only")
    p.add_argument("--render", action="store_true", help="Render full PNG sequence + encode + mix + burn captions")
    args = p.parse_args(argv)
    if not args.sheet and not args.render:
        args.sheet = True
    return args


def f_of(sec: float) -> int:
    return max(1, int(round(sec * FPS)) + 1)


def pick_eevee_engine() -> str:
    items = bpy.types.RenderSettings.bl_rna.properties["engine"].enum_items
    ids = [it.identifier for it in items]
    if "BLENDER_EEVEE_NEXT" in ids:
        return "BLENDER_EEVEE_NEXT"
    if "BLENDER_EEVEE" in ids:
        return "BLENDER_EEVEE"
    return ids[0]


def make_mat(name, color, roughness=0.55, metallic=0.0, emission=None, emit_strength=0.0):
    mat = bpy.data.materials.new(name=name)
    bsdf = mat.node_tree.nodes.get("Principled BSDF")
    bsdf.inputs["Base Color"].default_value = (*color, 1.0)
    bsdf.inputs["Roughness"].default_value = roughness
    bsdf.inputs["Metallic"].default_value = metallic
    if emission is not None and emit_strength > 0:
        if "Emission Color" in bsdf.inputs:
            bsdf.inputs["Emission Color"].default_value = (*emission, 1.0)
            bsdf.inputs["Emission Strength"].default_value = emit_strength
        elif "Emission" in bsdf.inputs:
            bsdf.inputs["Emission"].default_value = (*emission, 1.0)
    return mat


def make_pbr_mat(name, folder, uv_scale=1.0, fallback=(0.4, 0.4, 0.4), metallic=0.0):
    mat = bpy.data.materials.new(name=name)
    nt = mat.node_tree
    bsdf = nt.nodes.get("Principled BSDF")
    bsdf.inputs["Metallic"].default_value = metallic
    tex_dir = os.path.join(PILOT_ROOT, "assets", folder)
    diff = os.path.join(tex_dir, "Diffuse.jpg")
    rough = os.path.join(tex_dir, "Rough.jpg")
    norm = os.path.join(tex_dir, "nor_gl.jpg")

    if not os.path.isfile(diff):
        bsdf.inputs["Base Color"].default_value = (*fallback, 1.0)
        return mat

    tc = nt.nodes.new("ShaderNodeTexCoord")
    mp = nt.nodes.new("ShaderNodeMapping")
    mp.inputs["Scale"].default_value = (uv_scale, uv_scale, uv_scale)
    nt.links.new(tc.outputs["Generated"], mp.inputs["Vector"])

    td = nt.nodes.new("ShaderNodeTexImage")
    td.image = bpy.data.images.load(diff, check_existing=True)
    td.projection = "BOX"
    td.projection_blend = 0.15
    nt.links.new(mp.outputs["Vector"], td.inputs["Vector"])
    nt.links.new(td.outputs["Color"], bsdf.inputs["Base Color"])

    if os.path.isfile(rough):
        tr = nt.nodes.new("ShaderNodeTexImage")
        tr.image = bpy.data.images.load(rough, check_existing=True)
        tr.image.colorspace_settings.name = "Non-Color"
        tr.projection = "BOX"
        tr.projection_blend = 0.15
        nt.links.new(mp.outputs["Vector"], tr.inputs["Vector"])
        nt.links.new(tr.outputs["Color"], bsdf.inputs["Roughness"])

    if os.path.isfile(norm):
        tn = nt.nodes.new("ShaderNodeTexImage")
        tn.image = bpy.data.images.load(norm, check_existing=True)
        tn.image.colorspace_settings.name = "Non-Color"
        tn.projection = "BOX"
        tn.projection_blend = 0.15
        nm = nt.nodes.new("ShaderNodeNormalMap")
        nm.inputs["Strength"].default_value = 0.55
        nt.links.new(mp.outputs["Vector"], tn.inputs["Vector"])
        nt.links.new(tn.outputs["Color"], nm.inputs["Color"])
        nt.links.new(nm.outputs["Normal"], bsdf.inputs["Normal"])

    return mat


def add_box(name, loc, scale, mat, rot=(0, 0, 0), parent=None, bevel=False):
    bpy.ops.mesh.primitive_cube_add(size=1.0, location=loc, rotation=rot)
    obj = bpy.context.active_object
    obj.name = name
    obj.scale = scale
    obj.data.materials.append(mat)
    if bevel:
        mod = obj.modifiers.new("Bevel", "BEVEL")
        mod.width = 0.025
        mod.segments = 2
    if parent:
        obj.parent = parent
    return obj


def add_text(name, body, loc, size, mat, cam_obj=None, align_x="CENTER"):
    bpy.ops.object.text_add(location=loc, rotation=(math.pi / 2, 0, 0))
    obj = bpy.context.active_object
    obj.name = name
    obj.data.body = body
    obj.data.size = size
    obj.data.extrude = 0.04
    obj.data.align_x = align_x
    obj.data.align_y = "CENTER"
    obj.data.materials.append(mat)
    if cam_obj:
        c = obj.constraints.new(type="TRACK_TO")
        c.target = cam_obj
        c.track_axis = "TRACK_Z"
        c.up_axis = "UP_Y"
    return obj


def force_constant_interp(obj, data_paths=("hide_render", "hide_viewport")):
    """Force CONSTANT interpolation on visibility f-curves so objects never ghost."""
    if not obj.animation_data or not obj.animation_data.action:
        return
    action = obj.animation_data.action
    # Blender 4.x uses action.fcurves; Blender 5.x layered actions expose layers/strips/channelbags
    fcurves = []
    if hasattr(action, "fcurves"):
        fcurves.extend(action.fcurves)
    if hasattr(action, "layers"):
        for layer in action.layers:
            for strip in getattr(layer, "strips", []):
                for cb in getattr(strip, "channelbags", []):
                    fcurves.extend(getattr(cb, "fcurves", []))
    for fc in fcurves:
        if fc.data_path in data_paths:
            for kp in fc.keyframe_points:
                kp.interpolation = "CONSTANT"


def key_hide(obj, visible_ranges, total_frames):
    """visible_ranges: list of (start_frame, end_frame) inclusive."""
    def set_vis(frame, visible):
        obj.hide_render = not visible
        obj.hide_viewport = not visible
        obj.keyframe_insert(data_path="hide_render", frame=frame)
        obj.keyframe_insert(data_path="hide_viewport", frame=frame)

    set_vis(1, any(a <= 1 <= b for a, b in visible_ranges))
    for a, b in visible_ranges:
        if a > 1:
            set_vis(a - 1, False)
        set_vis(a, True)
        if b < total_frames:
            set_vis(b + 1, False)
    force_constant_interp(obj)


def build_face(root, name, m_feature, m_mouth_bg, expression="neutral"):
    """Build stylized facial features (eyes, eyebrows, mouth) with expression states."""
    # Front of head is at y = -0.315 (head is 0.62 deep centered at y=0, z=2.08)
    fy = -0.318
    # Eyes
    eye_h = 0.09 if expression != "shocked" else 0.12
    eye_w = 0.075 if expression != "shocked" else 0.09
    add_box(f"{name}_eyeL", (-0.12, fy, 2.13), (eye_w, 0.025, eye_h), m_feature, parent=root)
    add_box(f"{name}_eyeR", (0.12, fy, 2.13), (eye_w, 0.025, eye_h), m_feature, parent=root)

    # Eyebrows (tilt & height convey mood cleanly at 9:16 close-up)
    if expression == "smug":
        l_rot, r_rot, bz = (0, 0.18, 0), (0, -0.32, 0), 2.25
    elif expression == "shocked":
        l_rot, r_rot, bz = (0, 0.25, 0), (0, -0.25, 0), 2.30
    elif expression == "worried":
        l_rot, r_rot, bz = (0, -0.28, 0), (0, 0.28, 0), 2.24
    else:
        l_rot, r_rot, bz = (0, 0.0, 0), (0, 0.0, 0), 2.24

    add_box(f"{name}_browL", (-0.12, fy, bz), (0.13, 0.025, 0.032), m_feature, rot=l_rot, parent=root)
    add_box(f"{name}_browR", (0.12, fy, bz), (0.13, 0.025, 0.032), m_feature, rot=r_rot, parent=root)

    # Mouth
    if expression == "shocked":
        add_box(f"{name}_mouth", (0.0, fy, 1.94), (0.16, 0.028, 0.13), m_mouth_bg, parent=root)
    elif expression == "smug":
        add_box(f"{name}_mouth", (0.04, fy, 1.96), (0.20, 0.025, 0.036), m_feature, rot=(0, -0.18, 0), parent=root)
    elif expression == "worried":
        add_box(f"{name}_mouth", (0.0, fy, 1.94), (0.19, 0.025, 0.038), m_feature, rot=(0, 0.12, 0), parent=root)
    else:
        add_box(f"{name}_mouth", (0.0, fy, 1.95), (0.18, 0.025, 0.032), m_feature, parent=root)


def build_character(name, loc, shirt_rgb, pants_rgb, skin_rgb, hair_rgb, accessory=None, expression="neutral"):
    root = bpy.data.objects.new(name, None)
    root.location = loc
    bpy.context.collection.objects.link(root)

    m_shirt = make_mat(f"{name}_shirt", shirt_rgb, roughness=0.7)
    m_pants = make_mat(f"{name}_pants", pants_rgb, roughness=0.8)
    m_skin = make_mat(f"{name}_skin", skin_rgb, roughness=0.6)
    m_hair = make_mat(f"{name}_hair", hair_rgb, roughness=0.75)
    m_feat = make_mat(f"{name}_feat", (0.06, 0.06, 0.08), roughness=0.35)
    m_mouth = make_mat(f"{name}_mouth_dark", (0.28, 0.06, 0.08), roughness=0.5)

    # Legs, torso, arms, head, hair
    add_box(f"{name}_legL", (-0.18, 0, 0.45), (0.28, 0.30, 0.9), m_pants, parent=root)
    add_box(f"{name}_legR", (0.18, 0, 0.45), (0.28, 0.30, 0.9), m_pants, parent=root)
    add_box(f"{name}_torso", (0, 0, 1.32), (0.76, 0.42, 0.88), m_shirt, parent=root)
    add_box(f"{name}_armL", (-0.54, 0, 1.30), (0.24, 0.28, 0.78), m_shirt, parent=root)
    add_box(f"{name}_armR", (0.54, 0, 1.30), (0.24, 0.28, 0.78), m_shirt, parent=root)
    add_box(f"{name}_head", (0, 0, 2.08), (0.62, 0.62, 0.62), m_skin, parent=root)
    add_box(f"{name}_hair", (0, 0.03, 2.38), (0.66, 0.66, 0.18), m_hair, parent=root)

    # Expressive face
    build_face(root, name, m_feat, m_mouth, expression=expression)

    # Accessories
    if accessory == "glasses":
        m_gl = make_mat(f"{name}_glasses", (0.08, 0.08, 0.1), roughness=0.2)
        add_box(f"{name}_glL", (-0.13, -0.335, 2.13), (0.18, 0.025, 0.13), m_gl, parent=root)
        add_box(f"{name}_glR", (0.13, -0.335, 2.13), (0.18, 0.025, 0.13), m_gl, parent=root)
        add_box(f"{name}_glBridge", (0.0, -0.335, 2.14), (0.08, 0.02, 0.025), m_gl, parent=root)
    elif accessory == "headset":
        m_hs = make_mat(f"{name}_headset", (0.12, 0.12, 0.14), roughness=0.3)
        add_box(f"{name}_hsBand", (0, 0, 2.46), (0.72, 0.14, 0.08), m_hs, parent=root)
        add_box(f"{name}_hsL", (-0.36, 0, 2.10), (0.10, 0.22, 0.24), m_hs, parent=root)
    elif accessory == "beard":
        add_box(f"{name}_beard", (0, -0.295, 1.85), (0.48, 0.08, 0.12), m_hair, parent=root)
    elif accessory == "spiky":
        add_box(f"{name}_spike1", (-0.18, 0, 2.52), (0.16, 0.20, 0.22), m_hair, rot=(0, -0.2, 0), parent=root)
        add_box(f"{name}_spike2", (0.18, 0, 2.52), (0.16, 0.20, 0.22), m_hair, rot=(0, 0.2, 0), parent=root)

    return root


def load_timings(pack_dir):
    timing_path = os.path.join(preview_dir(pack_dir), "vo_timing.json")
    with open(timing_path, "r", encoding="utf-8") as f:
        raw = json.load(f)
    if isinstance(raw, list):
        total_sec = max(raw[-1]["end"] + 0.9, 10.0)
        return raw, total_sec
    if isinstance(raw, dict):
        dur = float(raw.get("duration_sec") or 0.0)
        # Word-level files (ep23+) store timings under "words"; lines/segments kept for older packs.
        segs = raw.get("lines") or raw.get("segments") or raw.get("words") or []
        if not dur and segs:
            dur = float(segs[-1].get("end", 45.0))
        # duration_sec already covers the full narration, so no padding (ep23: 53.007 s, locked).
        return segs, max(dur, 10.0)
    raise ValueError(f"Unsupported vo_timing.json format in {timing_path}")


def load_pack_meta(pack_dir):
    pack_name = os.path.basename(pack_dir.rstrip("/"))
    manifest_path = os.path.join(pack_dir, "manifest.json")
    title = pack_name.replace("-", " ").upper()
    subtitle = "BLOX OFFICE"
    if os.path.isfile(manifest_path):
        try:
            with open(manifest_path, "r", encoding="utf-8") as f:
                m = json.load(f)
            if m.get("title"):
                title = str(m["title"]).upper()[:26]
            if m.get("series") or m.get("id"):
                subtitle = str(m.get("id") or m.get("series")).upper()[:26]
        except Exception:
            pass
    is_ep01 = "ep01" in pack_name.lower()
    if is_ep01:
        title = "PROD  •  4:59 PM"
        subtitle = "STATUS: FRIDAY DEPLOY"
    return is_ep01, title, subtitle


# ---------------------------------------------------------------------------
# Preview routing: a patched_preview/ folder under the pilot output wins over the
# episode's preview/ (used when a VO line is re-recorded without touching staging).
def preview_dir(pack_dir):
    pack_name = os.path.basename(pack_dir.rstrip("/"))
    patched = os.path.join(PILOT_ROOT, pack_name, "patched_preview")
    return patched if os.path.isdir(patched) else os.path.join(pack_dir, "preview")


def prepare_patched_audio(pack_dir, out_dir, pdir):
    """Symlink the episode's mix.sh/cues/sfx beside the patched VO so mix.sh mixes the patched track."""
    root = os.path.join(out_dir, "mix_root")
    aud, prev = os.path.join(root, "audio"), os.path.join(root, "preview")
    os.makedirs(aud, exist_ok=True)
    os.makedirs(prev, exist_ok=True)
    src_audio = os.path.join(pack_dir, "audio")
    for name in ("mix.sh", "cues.csv", "sfx"):
        dst = os.path.join(aud, name)
        if os.path.islink(dst):
            os.unlink(dst)
        if os.path.exists(os.path.join(src_audio, name)):
            os.symlink(os.path.join(src_audio, name), dst)
    vo_dst = os.path.join(prev, "vo_norm.wav")
    if os.path.islink(vo_dst) or os.path.exists(vo_dst):
        os.unlink(vo_dst)
    os.symlink(os.path.join(pdir, "vo_norm.wav"), vo_dst)
    return os.path.join(aud, "mix.sh")


# ---------------------------------------------------------------------------
# ep23 beat handler. Every visual and camera cut is keyed to the locked narration starts.
EP23_BEATS = [0.00, 3.68, 7.22, 10.68, 13.52, 17.04, 20.42, 23.48,
              27.10, 30.98, 34.46, 38.28, 41.62, 45.20, 48.64, 51.42]
EP23_SHEET_TIMES = [1.0, 4.5, 14.0, 21.0, 27.5, 35.0, 42.0, 49.0, 52.0]
LEO_XY, MIA_XY, SAM_XY, RAVI_XY = (-2.6, 0.75), (2.6, 0.75), (-2.6, -3.05), (5.5, 3.2)

# (camera location, look-at) per beat, same order as EP23_BEATS
EP23_SHOTS = [
    ((0.0, -10.2, 4.8), (0.0, 1.5, 2.2)),      # 1  hook: wide, a crate over each cast member
    ((0.0, -9.0, 4.0), (0.0, 0.3, 2.8)),       # 2  envelopes drift across the room
    ((-0.8, -6.8, 2.4), (-2.6, -3.05, 2.2)),   # 3  Sam selects columns
    ((4.2, -1.6, 2.6), (5.5, 3.2, 2.2)),       # 4  Ravi carries cardboard
    ((2.2, -3.0, 2.4), (2.6, 0.75, 2.4)),      # 5  Mia trims payloads
    ((-1.8, -2.2, 2.6), (-2.6, 0.75, 2.4)),    # 6  Leo checks the flag
    ((-1.8, -2.2, 2.9), (-2.6, 0.75, 3.0)),    # 7  Leo writes SELECT *
    ((0.0, -8.8, 4.2), (0.0, 1.2, 2.2)),       # 8  audit blobs land
    ((0.0, -4.2, 3.4), (-2.6, 0.75, 3.0)),     # 9  container inflates, alarm wash
    ((-0.5, -10.0, 4.8), (-1.0, 3.0, 2.4)),    # 10 wires groan and snap
    ((0.0, -6.0, 3.0), (0.0, 6.0, 4.2)),       # 11 monitor wall goes red
    ((2.0, -5.0, 2.6), (0.0, -1.0, 1.8)),      # 12 Sam ducks, snacks drop
    ((-1.8, -2.2, 2.4), (-2.6, 0.75, 1.6)),    # 13 Leo crushed beneath steel
    ((2.2, -3.0, 2.4), (2.6, 0.75, 2.4)),      # 14 Mia rewrites the query
    ((-1.8, -2.2, 2.6), (-2.6, 0.75, 2.4)),    # 15 container shrinks to paper
    ((0.0, -10.5, 5.0), (0.0, 1.4, 2.5)),      # 16 end card: pull back
]


def _wire(name, p0, p1, width, mat):
    from mathutils import Vector
    a, b = Vector(p0), Vector(p1)
    d = b - a
    o = add_box(name, tuple((a + b) / 2), (width, width, d.length), mat)
    o.rotation_mode = "QUATERNION"
    o.rotation_quaternion = Vector((0, 0, 1)).rotation_difference(d.normalized())
    return o


def build_ep23_beats(scene, cam_obj, cam_target, total_frames):
    f = lambda sec: f_of(sec)
    B = [f(s) for s in EP23_BEATS]

    m_card = make_mat("Cardboard", (0.62, 0.46, 0.28), roughness=0.9)
    m_env = make_mat("Envelope", (0.45, 0.70, 1.0), roughness=0.5, emission=(0.3, 0.6, 1.0), emit_strength=1.2)
    m_blob = make_mat("AuditBlob", (0.55, 0.20, 0.85), roughness=0.4, emission=(0.5, 0.15, 0.9), emit_strength=2.0)
    m_concrete = make_mat("Concrete", (0.50, 0.50, 0.52), roughness=0.9)
    m_wire = make_mat("WireIdle", (0.06, 0.06, 0.07), roughness=0.6)
    m_wire_hot = make_mat("WireHot", (1.0, 0.50, 0.10), emission=(1.0, 0.45, 0.08), emit_strength=6.0)
    m_snack = make_mat("Snack", (0.95, 0.25, 0.20), roughness=0.5)
    m_mem_red = make_mat("MemRed", (1.0, 0.01, 0.01), emission=(1.0, 0.01, 0.01), emit_strength=2.0)
    m_mem_dim = make_mat("MemDim", (0.10, 0.16, 0.26), roughness=0.4)

    # --- Camera: hard cuts on each beat (hold previous shot to frame-1, snap at beat frame)
    prev = None
    for i, (loc, tgt) in enumerate(EP23_SHOTS):
        fr = B[i]
        if prev is not None and fr > 1:
            cam_obj.location, cam_target.location = prev
            cam_obj.keyframe_insert(data_path="location", frame=fr - 1)
            cam_target.keyframe_insert(data_path="location", frame=fr - 1)
        cam_obj.location, cam_target.location = loc, tgt
        cam_obj.keyframe_insert(data_path="location", frame=fr)
        cam_target.keyframe_insert(data_path="location", frame=fr)
        prev = (loc, tgt)

    # Wider lens (64 deg vertical) on the hook and envelope shots only, so Leo and Mia fit
    # 9:16 at the furthest camera distance the floor allows (y = -10.2 / -9.0).
    cam_data = cam_obj.data
    lens_wide = 12.0 / math.tan(math.radians(35.0))
    lens_std = 12.0 / math.tan(math.radians(27.0))
    cam_data.lens = lens_wide
    cam_data.keyframe_insert(data_path="lens", frame=1)
    cam_data.keyframe_insert(data_path="lens", frame=B[2] - 1)
    cam_data.lens = lens_std
    cam_data.keyframe_insert(data_path="lens", frame=B[2])

    # --- Beat 1 (0.00): overhead crates over all four cast, gone before the envelopes
    for nm, (x, y) in [("Leo", LEO_XY), ("Mia", MIA_XY), ("Sam", SAM_XY), ("Ravi", RAVI_XY)]:
        c = add_box(f"Crate_hook_{nm}", (x, y, 2.9), (0.55, 0.5, 0.5), m_card, bevel=True)
        key_hide(c, [(1, f(EP23_BEATS[1]) - 1)], total_frames)

    # --- Beat 2 (3.68): envelopes float between the desks
    for i in range(6):
        x, y, z = -3.6 + i * 1.45, -0.5 + (i % 2) * 1.2, 3.0 + (i % 3) * 0.3
        e = add_box(f"Envelope_{i}", (x, y, z), (0.28, 0.02, 0.18), m_env, rot=(0, 0, math.radians(15 * (i % 3) - 15)))
        e.keyframe_insert(data_path="location", frame=f(3.68))
        e.location = (x + 1.2, y, z + 0.5)
        e.keyframe_insert(data_path="location", frame=f(7.0))
        key_hide(e, [(f(3.68), f(7.2))], total_frames)

    # --- Beat 3 (7.22): Sam's crate, light enough to bob
    crate_sam = add_box("Crate_Sam", (SAM_XY[0], SAM_XY[1], 2.9), (0.55, 0.5, 0.5), m_card, bevel=True)
    for sec, z in [(7.22, 2.9), (8.9, 3.25), (10.6, 2.9)]:
        crate_sam.location.z = z
        crate_sam.keyframe_insert(data_path="location", frame=f(sec))
    key_hide(crate_sam, [(f(7.22), f(10.68) - 1)], total_frames)

    # --- Beat 4 (10.68): Ravi carries cardboard
    crate_ravi = add_box("Crate_Ravi", (RAVI_XY[0], 2.5, 1.5), (0.6, 0.5, 0.5), m_card, bevel=True)
    key_hide(crate_ravi, [(f(10.68), f(13.52) - 1)], total_frames)

    # --- Beat 8 (23.48): audit blobs fall from the ceiling onto the desks
    for i in range(8):
        x, y = -4.0 + i * 1.1, -1.0 + (i % 3) * 1.3
        bpy.ops.mesh.primitive_ico_sphere_add(radius=0.2, subdivisions=2, location=(x, y, 6.0))
        b = bpy.context.active_object
        b.name = f"AuditBlob_{i}"
        b.data.materials.append(m_blob)
        b.keyframe_insert(data_path="location", frame=f(23.48))
        b.location = (x, y, 1.6)
        b.keyframe_insert(data_path="location", frame=f(26.5))
        key_hide(b, [(f(23.48), f(30.98))], total_frames)

    # --- Beat 7-9 (20.42 - 27.10): Leo's query container grows as SELECT * escalates
    cont = add_box("QueryContainer", (LEO_XY[0], LEO_XY[1], 2.9), (0.3, 0.3, 0.3), m_concrete, bevel=True)
    for sec, sc, z in [(20.42, 0.30, 2.9), (23.48, 0.45, 2.95), (27.10, 0.70, 3.0)]:
        cont.location = (LEO_XY[0], LEO_XY[1], z)
        cont.scale = (sc, sc, sc)
        cont.keyframe_insert(data_path="location", frame=f(sec))
        cont.keyframe_insert(data_path="scale", frame=f(sec))
    # --- Beat 13 (41.62): crushed onto Leo, flattened
    cont.location = (LEO_XY[0], LEO_XY[1], 2.45)
    cont.scale = (0.9, 0.9, 0.28)
    cont.keyframe_insert(data_path="location", frame=f(41.62))
    cont.keyframe_insert(data_path="scale", frame=f(41.62))
    # --- Beat 15 (48.64): shrinks back into a sheet of paper
    cont.location = (LEO_XY[0], LEO_XY[1], 2.9)
    cont.scale = (0.3, 0.3, 0.02)
    cont.keyframe_insert(data_path="location", frame=f(48.64))
    cont.keyframe_insert(data_path="scale", frame=f(48.64))
    key_hide(cont, [(f(20.42), f(50.0))], total_frames)

    # --- Beat 9 (27.10): red alarm wash, flashing until the wires snap
    bpy.ops.object.light_add(type="POINT", location=(0, 1.5, 4.6))
    alarm = bpy.context.active_object
    alarm.data.color = (1.0, 0.12, 0.10)
    alarm.data.shadow_soft_size = 2.0
    alarm.data.energy = 0.0
    alarm.data.keyframe_insert(data_path="energy", frame=1)
    a0, a1 = f(27.10), f(31.0)
    alarm.data.keyframe_insert(data_path="energy", frame=a0 - 1)
    for k in range(a0, a1, 8):
        alarm.data.energy = 2600.0 if ((k // 8) % 2 == 0) else 350.0
        alarm.data.keyframe_insert(data_path="energy", frame=k)
    alarm.data.energy = 0.0
    alarm.data.keyframe_insert(data_path="energy", frame=min(total_frames, a1 + 1))

    # --- Beat 10 (30.98): wires groan, hot overlay for 2.6 s then snap
    wires = [((-7.6, 4.7, 3.3), (-7.6, 4.7, 6.6)), ((-7.6, 4.7, 6.6), (5.0, 4.7, 6.6)),
             ((-6.2, 4.7, 3.3), (-6.2, 4.7, 6.5)), ((-6.2, 4.7, 6.5), (5.0, 4.7, 6.5))]
    for i, (p0, p1) in enumerate(wires):
        _wire(f"WireIdle_{i}", p0, p1, 0.05, m_wire)
        h = _wire(f"WireHot_{i}", p0, p1, 0.10, m_wire_hot)
        key_hide(h, [(f(30.98), f(33.6))], total_frames)

    # --- Beat 11 (34.46): monitor wall fills red, one cell at a time
    k = 0
    for z in (3.25, 3.65):
        for x in (-3.0, -1.8, -0.6, 0.6, 1.8, 3.0):
            add_box(f"MemDim_{k}", (x, 6.06, z), (0.9, 0.04, 0.28), m_mem_dim)
            cell = add_box(f"MemRed_{k}", (x, 6.02, z), (0.9, 0.04, 0.28), m_mem_red)
            key_hide(cell, [(f(34.46 + 0.14 * k), total_frames)], total_frames)
            k += 1

    # --- Beat 12 (38.28): Sam ducks, snack drops from Ravi's side
    sam = bpy.data.objects["Sam"]
    for sec, sc in [(38.28, (1, 1, 1)), (38.9, (1, 1, 0.72)), (41.0, (1, 1, 1))]:
        sam.scale = sc
        sam.keyframe_insert(data_path="scale", frame=f(sec))
    snack = add_box("Snack", (-2.2, -2.0, 3.6), (0.22, 0.16, 0.18), m_snack)
    snack.keyframe_insert(data_path="location", frame=f(38.28))
    snack.location = (-2.2, -2.0, 1.25)
    snack.keyframe_insert(data_path="location", frame=f(40.0))
    key_hide(snack, [(f(38.28), f(40.6))], total_frames)

    # AgX-safe contrast: dim the cyan monitor and banner so the red cells read as red.
    scr = bpy.data.objects["MonitorWallScreen"]
    scr.data.materials.clear()
    scr.data.materials.append(make_mat("ScreenDim", (0.05, 0.09, 0.16), roughness=0.2, emission=(0.20, 0.45, 0.80), emit_strength=0.6))
    ban = bpy.data.objects["ProdBannerBar"]
    ban.data.materials.clear()
    ban.data.materials.append(make_mat("BannerDim", (0.70, 0.08, 0.08), emission=(1.0, 0.01, 0.01), emit_strength=1.6))

    # Ceiling so no empty void shows above the walls in tilted wide shots.
    add_box("Ceiling", (0, 0, 7.3), (22, 18, 0.2), make_pbr_mat("Ceil", "wall_plaster", uv_scale=2.0, fallback=(0.20, 0.24, 0.30)))

    # Monitor wall / labels stay from build_scene; end card is burned in by captions.
    bpy.context.view_layer.update()


BEAT_HANDLERS = {"ep23": build_ep23_beats}


def build_scene(pack_dir):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    segs, total_sec = load_timings(pack_dir)
    is_ep01, wall_title, wall_subtitle = load_pack_meta(pack_dir)
    total_frames = f_of(total_sec)

    engine = pick_eevee_engine()
    scene.render.engine = engine
    scene.render.resolution_x = RES_X
    scene.render.resolution_y = RES_Y
    scene.render.resolution_percentage = 100
    scene.render.fps = FPS
    scene.frame_start = 1
    scene.frame_end = total_frames

    if hasattr(scene, "eevee"):
        if hasattr(scene.eevee, "taa_render_samples"):
            scene.eevee.taa_render_samples = 16
        if hasattr(scene.eevee, "use_raytracing"):
            scene.eevee.use_raytracing = False

    vt_items = [i.identifier for i in bpy.types.ColorManagedViewSettings.bl_rna.properties["view_transform"].enum_items]
    scene.view_settings.view_transform = "AgX" if "AgX" in vt_items else "Standard"
    try:
        scene.view_settings.look = "AgX - Medium High Contrast"
    except Exception:
        pass

    # World ambient
    world = bpy.data.worlds.new("OfficeWorld")
    scene.world = world
    bg = world.node_tree.nodes.get("Background")
    bg.inputs["Color"].default_value = (0.08, 0.10, 0.14, 1.0)
    bg.inputs["Strength"].default_value = 0.8

    # Materials (cached 1K CC0 PBR from pipelines/blender/assets/)
    m_floor = make_pbr_mat("Floor", "floor_wood", uv_scale=3.0, fallback=(0.34, 0.30, 0.25))
    m_wall = make_pbr_mat("Wall", "wall_plaster", uv_scale=2.0, fallback=(0.20, 0.24, 0.30))
    m_desk = make_pbr_mat("Desk", "desk_wood", uv_scale=2.0, fallback=(0.58, 0.44, 0.30))
    m_part = make_mat("Partition", (0.28, 0.35, 0.44), roughness=0.7)
    m_dark = make_pbr_mat("DarkMetal", "brushed_metal", uv_scale=2.0, fallback=(0.10, 0.11, 0.14), metallic=0.85)
    m_fridge = make_mat("Fridge", (0.76, 0.80, 0.85), roughness=0.25, metallic=0.4)
    m_screen = make_mat("ScreenWall", (0.06, 0.10, 0.16), roughness=0.2, emission=(0.15, 0.45, 0.85), emit_strength=1.5)
    m_prod = make_mat("ProdBanner", (0.85, 0.12, 0.12), emission=(1.0, 0.18, 0.15), emit_strength=4.5)
    m_green = make_mat("GlowGreen", (0.15, 0.95, 0.55), emission=(0.2, 1.0, 0.55), emit_strength=6.0)
    m_red = make_mat("GlowRed", (1.0, 0.16, 0.16), emission=(1.0, 0.16, 0.16), emit_strength=7.0)
    m_orange = make_mat("GlowOrange", (1.0, 0.52, 0.12), emission=(1.0, 0.45, 0.08), emit_strength=7.0)
    m_gold = make_mat("GlowGold", (1.0, 0.82, 0.22), emission=(1.0, 0.82, 0.22), emit_strength=6.5)

    # Room shell
    add_box("Floor", (0, 0, -0.1), (22, 18, 0.2), m_floor)
    add_box("BackWall", (0, 6.5, 3.6), (22, 0.3, 7.2), m_wall)
    add_box("LeftWall", (-11, 0, 3.6), (0.3, 18, 7.2), m_wall)
    add_box("RightWall", (11, 0, 3.6), (0.3, 18, 7.2), m_wall)

    # Big monitor wall on back wall
    add_box("MonitorWallFrame", (0, 6.25, 4.1), (8.6, 0.25, 3.4), m_dark, bevel=True)
    add_box("MonitorWallScreen", (0, 6.10, 4.1), (8.1, 0.1, 2.95), m_screen)
    add_box("ProdBannerBar", (0, 6.02, 5.15), (7.9, 0.08, 0.55), m_prod)

    # Camera (~54° vertical FOV)
    cam_data = bpy.data.cameras.new("Cam")
    cam_data.sensor_fit = "VERTICAL"
    cam_data.sensor_height = 24.0
    cam_data.lens = 12.0 / math.tan(math.radians(54.0 / 2.0))
    cam_obj = bpy.data.objects.new("Cam", cam_data)
    scene.collection.objects.link(cam_obj)
    scene.camera = cam_obj

    cam_target = bpy.data.objects.new("CamTarget", None)
    scene.collection.objects.link(cam_target)
    tcon = cam_obj.constraints.new(type="TRACK_TO")
    tcon.target = cam_target
    tcon.track_axis = "TRACK_NEGATIVE_Z"
    tcon.up_axis = "UP_Y"

    # 4 cubicles
    for cname, (cx, cy, _) in [
        ("LeoDesk", (-2.6, 1.8, 0)),
        ("MiaDesk", (2.6, 1.8, 0)),
        ("SamDesk", (-2.6, -2.0, 0)),
        ("GuestDesk", (2.6, -2.0, 0)),
    ]:
        add_box(f"{cname}_top", (cx, cy, 0.95), (2.4, 1.1, 0.12), m_desk, bevel=True)
        add_box(f"{cname}_legL", (cx - 1.05, cy, 0.45), (0.14, 0.9, 0.9), m_dark)
        add_box(f"{cname}_legR", (cx + 1.05, cy, 0.45), (0.14, 0.9, 0.9), m_dark)
        add_box(f"{cname}_part", (cx, cy + 0.62, 1.15), (2.5, 0.12, 1.5), m_part)
        add_box(f"{cname}_mon", (cx, cy + 0.25, 1.48), (1.15, 0.08, 0.72), m_dark)

    # Pantry corner (right)
    add_box("PantryFridge", (6.8, 4.4, 1.45), (1.3, 1.1, 2.9), m_fridge)
    add_box("PantryCounter", (6.8, 2.6, 0.55), (2.0, 1.1, 1.1), m_desk)
    add_box("CoffeeMachine", (6.8, 2.6, 1.38), (0.55, 0.5, 0.55), m_dark)

    # Server room zone (back-left)
    for idx, rx in enumerate((-7.6, -6.2)):
        add_box(f"ServerRack_{idx}", (rx, 4.7, 1.65), (1.05, 0.9, 3.3), m_dark)
        add_box(f"ServerLED_{idx}", (rx, 4.22, 2.45), (0.75, 0.04, 0.10), m_green if idx == 0 else m_orange)
        add_box(f"ServerLEDB_{idx}", (rx, 4.22, 2.15), (0.75, 0.04, 0.10), m_screen)

    # Conference room zone (front-left)
    add_box("ConfTable", (-7.0, -1.6, 0.95), (2.8, 1.6, 0.14), m_desk)
    add_box("ConfLegL", (-8.1, -1.6, 0.45), (0.16, 1.2, 0.9), m_dark)
    add_box("ConfLegR", (-5.9, -1.6, 0.45), (0.16, 1.2, 0.9), m_dark)
    add_box("ConfScreen", (-10.65, -1.6, 2.55), (0.12, 2.4, 1.4), m_screen)

    # 4 Characters with expressive faces
    build_character("Leo", (-2.6, 0.75, 0), (0.12, 0.22, 0.48), (0.32, 0.34, 0.38), (0.92, 0.74, 0.58), (0.28, 0.16, 0.09), "headset", "shocked")
    build_character("Mia", (2.6, 0.75, 0), (0.08, 0.58, 0.62), (0.12, 0.14, 0.18), (0.90, 0.72, 0.56), (0.10, 0.08, 0.08), "glasses", "neutral")
    build_character("Sam", (-2.6, -3.05, 0), (0.18, 0.42, 0.80), (0.18, 0.20, 0.26), (0.86, 0.66, 0.50), (0.22, 0.15, 0.10), "beard", "smug")
    build_character("Ravi", (5.5, 3.2, 0), (0.82, 0.18, 0.16), (0.68, 0.58, 0.40), (0.72, 0.48, 0.32), (0.08, 0.06, 0.06), "spiky", "worried")

    # Monitor wall labels (episode-specific from manifest.json)
    add_text("WallLabelPROD", wall_title, (0, 5.95, 5.15), 0.30, m_gold)
    add_text("WallLabelSub", wall_subtitle, (0, 5.98, 4.05), 0.30, m_green)

    # Derive transition beats proportionally if pack has different length
    t_one = segs[8]["start"] if len(segs) > 8 else total_sec * 0.52
    t_ten = segs[9]["start"] if len(segs) > 9 else total_sec * 0.58
    t_400 = t_ten + 0.85
    t_p0 = segs[14]["start"] if len(segs) > 14 else total_sec * 0.88
    t_alarm = segs[11]["start"] if len(segs) > 11 else total_sec * 0.72

    # Ep01-specific overhead bug counters & P0 ticket (camera-facing, CONSTANT interp)
    if is_ep01:
        add_text("Counter_Sam_0", "0", (-2.6, -3.05, 3.25), 0.88, m_green, cam_obj)
        add_text("Counter_Mia_0", "0", (2.6, 0.75, 3.25), 0.88, m_green, cam_obj)
        add_text("Counter_Ravi_22", "22", (5.5, 3.2, 3.25), 0.88, m_red, cam_obj)

        leo_0 = add_text("Counter_Leo_0", "0", (-2.6, 0.75, 3.25), 0.88, m_green, cam_obj)
        leo_1 = add_text("Counter_Leo_1", "1", (-2.6, 0.75, 3.25), 0.90, m_orange, cam_obj)
        leo_10 = add_text("Counter_Leo_10", "10", (-2.6, 0.75, 3.25), 0.92, m_orange, cam_obj)
        leo_400 = add_text("Counter_Leo_400", "400", (-2.6, 0.75, 3.25), 0.90, m_red, cam_obj)

        key_hide(leo_0, [(1, f_of(t_one) - 1)], total_frames)
        key_hide(leo_1, [(f_of(t_one), f_of(t_ten) - 1)], total_frames)
        key_hide(leo_10, [(f_of(t_ten), f_of(t_400) - 1)], total_frames)
        key_hide(leo_400, [(f_of(t_400), total_frames)], total_frames)

        p0_badge = add_text("Ticket_P0", "P0", (2.6, 0.75, 4.10), 0.92, m_red, cam_obj)
        key_hide(p0_badge, [(f_of(t_p0), total_frames)], total_frames)

    # Lighting
    bpy.ops.object.light_add(type="AREA", location=(0, 0, 6.2))
    key = bpy.context.active_object
    key.data.energy = 1200
    key.data.color = (1.0, 0.92, 0.80)
    key.data.size = 10.0

    bpy.ops.object.light_add(type="AREA", location=(-6, -5, 4.5), rotation=(math.radians(55), 0, math.radians(-35)))
    fill = bpy.context.active_object
    fill.data.energy = 420
    fill.data.color = (0.70, 0.84, 1.0)
    fill.data.size = 6.0

    beat_key = next((k for k in BEAT_HANDLERS if k in os.path.basename(pack_dir.rstrip("/")).lower()), None)
    if beat_key:
        BEAT_HANDLERS[beat_key](scene, cam_obj, cam_target, total_frames)
        return scene, engine, total_frames, total_sec

    bpy.ops.object.light_add(type="POINT", location=(0, 1.5, 4.6))
    alarm = bpy.context.active_object
    alarm.data.color = (1.0, 0.12, 0.10)
    alarm.data.shadow_soft_size = 2.0
    alarm.data.energy = 0.0
    alarm.data.keyframe_insert(data_path="energy", frame=1)
    alarm.data.keyframe_insert(data_path="energy", frame=max(1, f_of(t_alarm) - 4))
    for k in range(f_of(t_alarm), min(total_frames, f_of(t_alarm + 7.2)), 10):
        alarm.data.energy = 2600.0 if ((k // 10) % 2 == 0) else 350.0
        alarm.data.keyframe_insert(data_path="energy", frame=k)
    alarm.data.energy = 0.0
    alarm.data.keyframe_insert(data_path="energy", frame=min(total_frames, f_of(t_alarm + 7.8)))

    # Camera blocking keyed to timeline proportions / vo_timing.json
    def cam_key(sec, loc, tgt):
        fr = min(total_frames, f_of(sec))
        cam_obj.location = loc
        cam_target.location = tgt
        cam_obj.keyframe_insert(data_path="location", frame=fr)
        cam_target.keyframe_insert(data_path="location", frame=fr)

    cam_key(0.0, (0.0, -9.2, 4.6), (0.0, 1.5, 2.2))
    cam_key(total_sec * 0.08, (-1.2, -7.2, 3.6), (-1.4, 0.0, 2.3))
    cam_key(total_sec * 0.15, (-2.6, -6.9, 2.5), (-2.6, -3.05, 2.25))
    cam_key(total_sec * 0.21, (-1.8, -6.5, 2.6), (-2.6, -3.05, 2.35))
    cam_key(total_sec * 0.22, (4.2, -1.6, 2.6), (5.5, 3.2, 2.2))
    cam_key(total_sec * 0.27, (4.6, -0.4, 2.5), (5.5, 3.2, 2.3))
    cam_key(total_sec * 0.28, (2.6, -3.6, 2.4), (2.6, 0.75, 2.3))
    cam_key(total_sec * 0.33, (2.2, -3.0, 2.4), (2.6, 0.75, 2.4))
    cam_key(total_sec * 0.34, (0.0, -4.2, 4.0), (0.0, 6.0, 4.5))
    cam_key(total_sec * 0.40, (0.0, -3.2, 4.1), (0.0, 6.0, 4.5))
    cam_key(total_sec * 0.41, (-1.8, -2.2, 2.4), (-2.6, 0.75, 2.2))
    cam_key(t_one, (-1.8, -2.2, 2.7), (-2.6, 0.75, 2.95))
    cam_key(t_400 + 0.5, (-1.8, -2.2, 2.9), (-2.6, 0.75, 3.1))
    cam_key(t_alarm, (0.0, -8.8, 4.2), (0.0, 1.2, 2.2))
    cam_key(t_p0, (2.6, -3.6, 2.6), (2.6, 0.75, 2.8))
    cam_key(total_sec, (0.0, -10.5, 5.0), (0.0, 1.4, 2.5))

    return scene, engine, total_frames, total_sec


def render_contact_sheet(scene, out_dir, total_sec, timestamps=None):
    sheet_dir = os.path.join(out_dir, "sheet_frames")
    os.makedirs(sheet_dir, exist_ok=True)
    timestamps = timestamps or [
        1.0,
        round(total_sec * 0.17, 1),
        round(total_sec * 0.24, 1),
        round(total_sec * 0.30, 1),
        round(total_sec * 0.37, 1),
        26.0 if total_sec > 27 else round(total_sec * 0.55, 1),
        29.0 if total_sec > 30 else round(total_sec * 0.62, 1),
        35.0 if total_sec > 36 else round(total_sec * 0.75, 1),
        42.5 if total_sec > 43 else round(total_sec * 0.90, 1),
    ]
    scene.render.image_settings.file_format = "PNG"
    scene.render.resolution_percentage = 50
    tiles = []
    for i, ts in enumerate(timestamps, 1):
        scene.frame_set(f_of(min(ts, total_sec)))
        p = os.path.join(sheet_dir, f"tile_{i:02d}.png")
        scene.render.filepath = p
        bpy.ops.render.render(write_still=True)
        tiles.append(p)
    scene.render.resolution_percentage = 100

    sheet_out = os.path.join(out_dir, "contact_sheet.png")
    cmd = [FFMPEG, "-hide_banner", "-loglevel", "error", "-y"]
    for t in tiles:
        cmd.extend(["-i", t])
    cmd.extend([
        "-filter_complex",
        "xstack=inputs=9:layout=0_0|w0_0|w0+w1_0|0_h0|w0_h0|w0+w1_h0|0_h0+h1|w0_h0+h1|w0+w1_h0+h1",
        sheet_out,
    ])
    subprocess.run(cmd, check=True)
    print("CONTACT_SHEET:", sheet_out)


def render_full_video(scene, pack_dir, out_dir):
    frames_dir = os.path.join(out_dir, "frames")
    os.makedirs(frames_dir, exist_ok=True)
    scene.render.image_settings.file_format = "PNG"
    scene.render.resolution_percentage = 100
    scene.render.filepath = os.path.join(frames_dir, "frame_")
    bpy.ops.render.render(animation=True)

    nocaps = os.path.join(out_dir, "scene_nocaps.mp4")
    subprocess.run([
        FFMPEG, "-hide_banner", "-loglevel", "error", "-y",
        "-framerate", str(FPS), "-start_number", "1",
        "-i", os.path.join(frames_dir, "frame_%04d.png"),
        "-c:v", "libx264", "-pix_fmt", "yuv420p", "-crf", "18",
        "-preset", "medium", "-movflags", "+faststart", nocaps,
    ], check=True)

    mixed = os.path.join(out_dir, "mixed.mp4")
    pdir = preview_dir(pack_dir)
    if pdir != os.path.join(pack_dir, "preview"):
        mix_sh = prepare_patched_audio(pack_dir, out_dir, pdir)
    else:
        mix_sh = os.path.join(pack_dir, "audio", "mix.sh")
    if os.path.isfile(mix_sh):
        subprocess.run(["bash", mix_sh, nocaps, mixed], check=True)
    else:
        vo = os.path.join(pdir, "vo_norm.wav")
        subprocess.run([
            FFMPEG, "-hide_banner", "-loglevel", "error", "-y",
            "-i", nocaps, "-i", vo, "-c:v", "copy", "-c:a", "aac", "-b:a", "192k", "-shortest", mixed,
        ], check=True)

    final_mp4 = os.path.join(out_dir, f"{os.path.basename(pack_dir)}_blender.mp4")
    captions = os.path.join(pdir, "captions.ass")
    if os.path.isfile(captions):
        subprocess.run([
            FFMPEG, "-hide_banner", "-loglevel", "error", "-y",
            "-i", mixed, "-vf", f"ass={captions}",
            "-c:v", "libx264", "-pix_fmt", "yuv420p", "-crf", "18",
            "-preset", "medium", "-c:a", "copy", "-movflags", "+faststart", final_mp4,
        ], check=True)
    else:
        os.replace(mixed, final_mp4)
    # Clean up intermediate PNG frames to keep disk lean during batches
    import shutil
    shutil.rmtree(frames_dir, ignore_errors=True)
    print("FINAL_MP4:", final_mp4)


def main():
    args = parse_args()
    pack_dir = os.path.abspath(args.pack)
    pack_name = os.path.basename(pack_dir.rstrip("/"))
    out_dir = os.path.join(PILOT_ROOT, pack_name)
    os.makedirs(out_dir, exist_ok=True)

    scene, engine, total_frames, total_sec = build_scene(pack_dir)
    print(f"BLENDER_VERSION={bpy.app.version_string} ENGINE={engine} PACK={pack_name} FRAMES={total_frames}")
    if args.sheet:
        shared_dir = os.path.join(PILOT_ROOT, "ps2_pilot", "_shared")
        if shared_dir not in sys.path:
            sys.path.insert(0, shared_dir)
        try:
            import scene_audit
            audit = scene_audit.audit_scene()
            print("SCENE_AUDIT:", json.dumps(audit))
        except Exception as exc:
            print(f"SCENE_AUDIT_WARN: {exc}")
        sheet_times = EP23_SHEET_TIMES if "ep23" in pack_name.lower() else None
        render_contact_sheet(scene, out_dir, total_sec, sheet_times)
    if args.render:
        render_full_video(scene, pack_dir, out_dir)


if __name__ == "__main__":
    main()
