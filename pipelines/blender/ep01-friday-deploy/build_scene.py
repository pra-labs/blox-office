#!/usr/bin/env python3
"""
Minimal stylized Blender (bpy) 9:16 pilot for ep01-friday-deploy.
Reads locked timing from episodes/sdet_reels/ep01-friday-deploy/preview/vo_timing.json.
Writes outputs strictly inside pipelines/blender/ep01-friday-deploy/.

Usage:
  blender --background --python build_scene.py -- --sheet
  blender --background --python build_scene.py -- --render
"""
import json
import math
import os
import sys

import bpy
from mathutils import Vector

# Parse script args after "--"
argv = sys.argv
if "--" in argv:
    argv = argv[argv.index("--") + 1 :]
else:
    argv = []

DO_SHEET = "--sheet" in argv or not argv
DO_RENDER = "--render" in argv

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
OUT_DIR = os.path.dirname(os.path.abspath(__file__))
TIMING_PATH = os.path.join(
    ROOT, "episodes", "sdet_reels", "ep01-friday-deploy", "preview", "vo_timing.json"
)
SHEET_DIR = os.path.join(OUT_DIR, "sheet_frames")
SHEET_OUT = os.path.join(OUT_DIR, "contact_sheet.png")
VIDEO_OUT = os.path.join(OUT_DIR, "scene_nocaps.mp4")

FPS = 30
RES_X, RES_Y = 1080, 1920


def load_timings():
    with open(TIMING_PATH, "r", encoding="utf-8") as f:
        segs = json.load(f)
    return segs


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
    mat.use_nodes = True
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


def add_box(name, loc, scale, mat, rot=(0, 0, 0), parent=None):
    bpy.ops.mesh.primitive_cube_add(size=1.0, location=loc, rotation=rot)
    obj = bpy.context.active_object
    obj.name = name
    obj.scale = scale
    obj.data.materials.append(mat)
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


def build_character(name, loc, shirt_rgb, pants_rgb, skin_rgb, hair_rgb, accessory=None):
    root = bpy.data.objects.new(name, None)
    root.location = loc
    bpy.context.collection.objects.link(root)

    m_shirt = make_mat(f"{name}_shirt", shirt_rgb, roughness=0.7)
    m_pants = make_mat(f"{name}_pants", pants_rgb, roughness=0.8)
    m_skin = make_mat(f"{name}_skin", skin_rgb, roughness=0.6)
    m_hair = make_mat(f"{name}_hair", hair_rgb, roughness=0.75)

    # Legs
    add_box(f"{name}_legL", (-0.18, 0, 0.45), (0.28, 0.30, 0.9), m_pants, parent=root)
    add_box(f"{name}_legR", (0.18, 0, 0.45), (0.28, 0.30, 0.9), m_pants, parent=root)
    # Torso
    add_box(f"{name}_torso", (0, 0, 1.32), (0.76, 0.42, 0.88), m_shirt, parent=root)
    # Arms
    add_box(f"{name}_armL", (-0.54, 0, 1.30), (0.24, 0.28, 0.78), m_shirt, parent=root)
    add_box(f"{name}_armR", (0.54, 0, 1.30), (0.24, 0.28, 0.78), m_shirt, parent=root)
    # Head
    add_box(f"{name}_head", (0, 0, 2.08), (0.62, 0.62, 0.62), m_skin, parent=root)
    # Hair cap
    add_box(f"{name}_hair", (0, 0.03, 2.38), (0.66, 0.66, 0.18), m_hair, parent=root)

    if accessory == "glasses":
        m_gl = make_mat(f"{name}_glasses", (0.08, 0.08, 0.1), roughness=0.2)
        add_box(f"{name}_glL", (-0.15, -0.32, 2.08), (0.20, 0.04, 0.12), m_gl, parent=root)
        add_box(f"{name}_glR", (0.15, -0.32, 2.08), (0.20, 0.04, 0.12), m_gl, parent=root)
    elif accessory == "headset":
        m_hs = make_mat(f"{name}_headset", (0.12, 0.12, 0.14), roughness=0.3)
        add_box(f"{name}_hsBand", (0, 0, 2.46), (0.72, 0.14, 0.08), m_hs, parent=root)
        add_box(f"{name}_hsL", (-0.36, 0, 2.10), (0.10, 0.22, 0.24), m_hs, parent=root)
    elif accessory == "beard":
        add_box(f"{name}_beard", (0, -0.28, 1.88), (0.48, 0.12, 0.20), m_hair, parent=root)
    elif accessory == "spiky":
        add_box(f"{name}_spike1", (-0.18, 0, 2.52), (0.16, 0.20, 0.22), m_hair, rot=(0, -0.2, 0), parent=root)
        add_box(f"{name}_spike2", (0.18, 0, 2.52), (0.16, 0.20, 0.22), m_hair, rot=(0, 0.2, 0), parent=root)

    return root


def build_scene():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    segs = load_timings()
    total_sec = max(segs[-1]["end"] + 0.9, 47.0)
    total_frames = f_of(total_sec)

    engine = pick_eevee_engine()
    scene.render.engine = engine
    scene.render.resolution_x = RES_X
    scene.render.resolution_y = RES_Y
    scene.render.resolution_percentage = 100
    scene.render.fps = FPS
    scene.frame_start = 1
    scene.frame_end = total_frames

    # Fast Eevee settings
    if hasattr(scene, "eevee"):
        if hasattr(scene.eevee, "taa_render_samples"):
            scene.eevee.taa_render_samples = 16
        if hasattr(scene.eevee, "use_bloom"):
            scene.eevee.use_bloom = True

    scene.view_settings.view_transform = "AgX" if "AgX" in [i.identifier for i in bpy.types.ColorManagedViewSettings.bl_rna.properties["view_transform"].enum_items] else "Standard"

    # World ambient
    world = bpy.data.worlds.new("OfficeWorld")
    scene.world = world
    world.use_nodes = True
    bg = world.node_tree.nodes.get("Background")
    bg.inputs["Color"].default_value = (0.08, 0.10, 0.14, 1.0)
    bg.inputs["Strength"].default_value = 0.8

    # Materials
    m_floor = make_mat("Floor", (0.34, 0.30, 0.25), roughness=0.55)
    m_wall = make_mat("Wall", (0.20, 0.24, 0.30), roughness=0.8)
    m_desk = make_mat("Desk", (0.58, 0.44, 0.30), roughness=0.45)
    m_part = make_mat("Partition", (0.28, 0.35, 0.44), roughness=0.7)
    m_dark = make_mat("DarkMetal", (0.10, 0.11, 0.14), roughness=0.35, metallic=0.5)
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
    add_box("MonitorWallFrame", (0, 6.25, 4.1), (8.6, 0.25, 3.4), m_dark)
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
    cubicle_coords = [
        ("LeoDesk", (-2.6, 1.8, 0)),
        ("MiaDesk", (2.6, 1.8, 0)),
        ("SamDesk", (-2.6, -2.0, 0)),
        ("GuestDesk", (2.6, -2.0, 0)),
    ]
    for cname, (cx, cy, _) in cubicle_coords:
        add_box(f"{cname}_top", (cx, cy, 0.95), (2.4, 1.1, 0.12), m_desk)
        add_box(f"{cname}_legL", (cx - 1.05, cy, 0.45), (0.14, 0.9, 0.9), m_dark)
        add_box(f"{cname}_legR", (cx + 1.05, cy, 0.45), (0.14, 0.9, 0.9), m_dark)
        add_box(f"{cname}_part", (cx, cy + 0.62, 1.15), (2.5, 0.12, 1.5), m_part)
        add_box(f"{cname}_mon", (cx, cy + 0.25, 1.48), (1.15, 0.08, 0.72), m_dark)

    # Leo's checkout button & login flip card (in front of his cubicle)
    checkout_btn = add_box("CheckoutBtn", (-2.6, 2.02, 1.42), (0.72, 0.09, 0.22), m_green)
    login_card = add_box("LoginCard", (-2.6, 2.00, 1.62), (0.98, 0.05, 0.56), m_screen)
    # Vanish checkout btn at line 11 (29.94s)
    key_hide(checkout_btn, [(1, f_of(29.94) - 1)], total_frames)
    # Flip login card upside down at line 11
    login_card.rotation_euler = (0, 0, 0)
    login_card.keyframe_insert(data_path="rotation_euler", frame=f_of(29.8))
    login_card.rotation_euler = (0, math.pi, 0)
    login_card.keyframe_insert(data_path="rotation_euler", frame=f_of(30.4))

    # Pantry corner on right
    add_box("PantryFridge", (6.8, 4.4, 1.45), (1.3, 1.1, 2.9), m_fridge)
    add_box("PantryCounter", (6.8, 2.6, 0.55), (2.0, 1.1, 1.1), m_desk)
    add_box("CoffeeMachine", (6.8, 2.6, 1.38), (0.55, 0.5, 0.55), m_dark)

    # 4 Characters
    build_character("Leo", (-2.6, 0.75, 0), (0.12, 0.22, 0.48), (0.32, 0.34, 0.38), (0.92, 0.74, 0.58), (0.28, 0.16, 0.09), "headset")
    build_character("Mia", (2.6, 0.75, 0), (0.08, 0.58, 0.62), (0.12, 0.14, 0.18), (0.90, 0.72, 0.56), (0.10, 0.08, 0.08), "glasses")
    build_character("Sam", (-2.6, -3.05, 0), (0.18, 0.42, 0.80), (0.18, 0.20, 0.26), (0.86, 0.66, 0.50), (0.22, 0.15, 0.10), "beard")
    build_character("Ravi", (5.5, 3.2, 0), (0.82, 0.18, 0.16), (0.68, 0.58, 0.40), (0.72, 0.48, 0.32), (0.08, 0.06, 0.06), "spiky")

    # Monitor wall labels
    add_text("WallLabelPROD", "PROD  •  4:59 PM", (0, 5.95, 5.15), 0.34, m_gold)
    add_text("WallLabelSub", "STATUS: FRIDAY DEPLOY", (0, 5.98, 4.05), 0.34, m_green)

    # Overhead bug counters (camera-facing)
    add_text("Counter_Sam_0", "0", (-2.6, -3.05, 3.25), 0.95, m_green, cam_obj)
    add_text("Counter_Mia_0", "0", (2.6, 0.75, 3.25), 0.95, m_green, cam_obj)
    add_text("Counter_Ravi_22", "22", (5.5, 3.2, 3.25), 0.95, m_red, cam_obj)

    leo_0 = add_text("Counter_Leo_0", "0", (-2.6, 0.75, 3.25), 0.95, m_green, cam_obj)
    leo_1 = add_text("Counter_Leo_1", "1", (-2.6, 0.75, 3.25), 1.05, m_orange, cam_obj)
    leo_10 = add_text("Counter_Leo_10", "10", (-2.6, 0.75, 3.25), 1.15, m_orange, cam_obj)
    leo_400 = add_text("Counter_Leo_400", "400", (-2.6, 0.75, 3.25), 0.92, m_red, cam_obj)

    key_hide(leo_0, [(1, f_of(24.91) - 1)], total_frames)
    key_hide(leo_1, [(f_of(24.91), f_of(27.69) - 1)], total_frames)
    key_hide(leo_10, [(f_of(27.69), f_of(28.55) - 1)], total_frames)
    key_hide(leo_400, [(f_of(28.55), total_frames)], total_frames)

    # P0 ticket badge above Mia at line 15 (41.71s)
    p0_badge = add_text("Ticket_P0", "P0", (2.6, 0.75, 4.15), 1.05, m_red, cam_obj)
    key_hide(p0_badge, [(f_of(41.71), total_frames)], total_frames)

    # Lighting
    bpy.ops.object.light_add(type="AREA", location=(0, 0, 6.2))
    key = bpy.context.active_object
    key.name = "KeyArea"
    key.data.energy = 1200
    key.data.color = (1.0, 0.92, 0.80)
    key.data.size = 10.0

    bpy.ops.object.light_add(type="AREA", location=(-6, -5, 4.5), rotation=(math.radians(55), 0, math.radians(-35)))
    fill = bpy.context.active_object
    fill.name = "CoolFill"
    fill.data.energy = 420
    fill.data.color = (0.70, 0.84, 1.0)
    fill.data.size = 6.0

    bpy.ops.object.light_add(type="POINT", location=(0, 1.5, 4.6))
    alarm = bpy.context.active_object
    alarm.name = "AlarmWash"
    alarm.data.color = (1.0, 0.12, 0.10)
    alarm.data.shadow_soft_size = 2.0
    alarm.data.energy = 0.0
    alarm.data.keyframe_insert(data_path="energy", frame=1)
    alarm.data.keyframe_insert(data_path="energy", frame=f_of(33.9))
    for k in range(f_of(34.05), f_of(41.5), 10):
        alarm.data.energy = 2600.0 if ((k // 10) % 2 == 0) else 350.0
        alarm.data.keyframe_insert(data_path="energy", frame=k)
    alarm.data.energy = 0.0
    alarm.data.keyframe_insert(data_path="energy", frame=f_of(42.0))

    # Camera animation keyed to vo_timing.json
    def cam_key(sec, loc, tgt):
        fr = f_of(sec)
        cam_obj.location = loc
        cam_target.location = tgt
        cam_obj.keyframe_insert(data_path="location", frame=fr)
        cam_target.keyframe_insert(data_path="location", frame=fr)

    # Line 1-2: establishing push
    cam_key(0.0, (0.0, -9.2, 4.6), (0.0, 1.5, 2.2))
    cam_key(3.8, (-1.2, -7.2, 3.6), (-1.4, 0.0, 2.3))
    # Line 3: Sam flex
    cam_key(6.8, (-2.6, -6.9, 2.5), (-2.6, -3.05, 2.3))
    cam_key(9.6, (-1.8, -6.5, 2.6), (-2.6, -3.05, 2.4))
    # Line 4: Ravi pantry
    cam_key(10.1, (4.2, -1.6, 2.6), (5.5, 3.2, 2.2))
    cam_key(12.5, (4.6, -0.4, 2.5), (5.5, 3.2, 2.3))
    # Line 5: Mia zero
    cam_key(12.9, (2.6, -3.6, 2.4), (2.6, 0.75, 2.3))
    cam_key(15.4, (2.2, -3.0, 2.4), (2.6, 0.75, 2.4))
    # Line 6: 4:59 PM monitor wall
    cam_key(15.8, (0.0, -4.2, 4.0), (0.0, 6.0, 4.5))
    cam_key(18.4, (0.0, -3.2, 4.1), (0.0, 6.0, 4.5))
    # Line 7-8: Leo desk
    cam_key(18.8, (-2.6, -3.8, 2.4), (-2.6, 0.75, 2.1))
    cam_key(24.6, (-2.6, -3.2, 2.5), (-2.6, 0.75, 2.4))
    # Line 9-10: 1 -> 10 -> 400
    cam_key(24.9, (-2.6, -3.8, 2.7), (-2.6, 0.75, 3.0))
    cam_key(29.5, (-2.6, -3.6, 2.9), (-2.6, 0.75, 3.15))
    # Line 11: checkout vanish / login flip
    cam_key(29.9, (-2.6, -1.6, 2.1), (-2.6, 1.9, 1.55))
    cam_key(33.6, (-2.6, -1.4, 2.2), (-2.6, 1.9, 1.55))
    # Line 12-13: alarm wide
    cam_key(34.1, (0.0, -8.8, 4.2), (0.0, 1.2, 2.2))
    cam_key(38.9, (-1.8, -7.8, 3.8), (-1.2, 0.8, 2.2))
    # Line 14: Leo whisper
    cam_key(39.3, (-2.6, -2.6, 2.3), (-2.6, 0.75, 2.2))
    # Line 15: Mia P0
    cam_key(41.7, (2.6, -3.6, 2.6), (2.6, 0.75, 2.8))
    # Line 16: pull back end card
    cam_key(44.5, (0.0, -9.8, 4.8), (0.0, 1.4, 2.5))
    cam_key(total_sec, (0.0, -10.8, 5.2), (0.0, 1.4, 2.5))

    return scene, engine, total_frames


def render_contact_sheet(scene):
    os.makedirs(SHEET_DIR, exist_ok=True)
    # 9 key beats spanning 0s -> 46s
    timestamps = [1.0, 7.8, 11.2, 14.0, 17.0, 26.0, 29.0, 35.0, 42.5]
    orig_fmt = scene.render.image_settings.file_format
    scene.render.image_settings.file_format = "PNG"
    scene.render.resolution_percentage = 50  # 540x960 per tile for fast sheet

    paths = []
    for i, ts in enumerate(timestamps, 1):
        scene.frame_set(f_of(ts))
        out = os.path.join(SHEET_DIR, f"tile_{i:02d}_{int(ts)}s.png")
        scene.render.filepath = out
        bpy.ops.render.render(write_still=True)
        paths.append(out)

    scene.render.image_settings.file_format = orig_fmt
    scene.render.resolution_percentage = 100
    print("SHEET_TILES:", ",".join(paths))


def render_video(scene):
    frames_dir = os.path.join(OUT_DIR, "frames")
    os.makedirs(frames_dir, exist_ok=True)
    scene.render.image_settings.file_format = "PNG"
    scene.render.resolution_percentage = 100
    scene.render.filepath = os.path.join(frames_dir, "frame_")
    bpy.ops.render.render(animation=True)
    print("FRAMES_DIR:", frames_dir)


def main():
    scene, engine, total_frames = build_scene()
    print(f"BLENDER_VERSION={bpy.app.version_string} ENGINE={engine} FRAMES={total_frames}")
    if DO_SHEET:
        render_contact_sheet(scene)
    if DO_RENDER:
        render_video(scene)


if __name__ == "__main__":
    main()
