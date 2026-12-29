"""Asset-driven Blender 5.3.1 EEVEE Reel renderer with preflight checks (zero primitive peg-dolls).

Usage:
    blender --background --python pipelines/local_3d_reel/render_local_3d.py -- \
        --hdri assets/3d/hdri/studio_small_09_1k.hdr \
        --prop assets/3d/props/CoffeeCart_01.gltf \
        --out output/local-3d-samples/scene_frames/frame_ \
        --frames 150 \
        --contact-sheet output/local-3d-samples/scene_frames/contact_sheet.jpg
"""
import argparse
import math
import os
import subprocess
import sys
import bpy
from mathutils import Vector

FFMPEG = "/opt/homebrew/opt/ffmpeg-full/bin/ffmpeg"


def parse_args():
    argv = sys.argv
    argv = argv[argv.index("--") + 1:] if "--" in argv else []
    ap = argparse.ArgumentParser()
    ap.add_argument("--hdri", default="assets/3d/hdri/studio_small_09_1k.hdr")
    ap.add_argument("--set", dest="set_glb", default="")
    ap.add_argument("--prop", dest="props", action="append", default=[])
    ap.add_argument("--char-dir", default="assets/3d/characters")
    ap.add_argument("--out", required=True)
    ap.add_argument("--frames", type=int, default=150)
    ap.add_argument("--width", type=int, default=1080)
    ap.add_argument("--height", type=int, default=1920)
    ap.add_argument("--contact-sheet", default="")
    return ap.parse_args(argv)


def clear_scene():
    bpy.ops.wm.read_factory_settings(use_empty=True)


def preflight(args):
    missing = []
    if args.hdri and not os.path.exists(args.hdri):
        missing.append(f"--hdri {args.hdri}")
    if args.set_glb and not os.path.exists(args.set_glb):
        missing.append(f"--set {args.set_glb}")
    for p in args.props:
        if not os.path.exists(p):
            missing.append(f"--prop {p}")
    if missing:
        print(f"[PREFLIGHT FAIL] Missing required asset(s): {', '.join(missing)}", file=sys.stderr)
        sys.exit(2)
    print(f"[PREFLIGHT OK] hdri={args.hdri}, set={args.set_glb or 'none'}, props={len(args.props)}")


def load_hdri(scene, hdri_path, strength=1.0):
    world = bpy.data.worlds.new("WorldHDRI")
    scene.world = world
    world.use_nodes = True
    nt = world.node_tree
    nt.nodes.clear()
    env = nt.nodes.new("ShaderNodeTexEnvironment")
    env.image = bpy.data.images.load(hdri_path)
    bg = nt.nodes.new("ShaderNodeBackground")
    bg.inputs["Strength"].default_value = strength
    out = nt.nodes.new("ShaderNodeOutputWorld")
    nt.links.new(env.outputs["Color"], bg.inputs["Color"])
    nt.links.new(bg.outputs["Background"], out.inputs["Surface"])
    print(f"[OK] Loaded HDRI: {hdri_path}")


def bbox_bounds(objs):
    meshes = [o for o in objs if o.type == "MESH"]
    if not meshes:
        return None, None
    pts = [o.matrix_world @ Vector(c) for o in meshes for c in o.bound_box]
    mn = Vector((min(p.x for p in pts), min(p.y for p in pts), min(p.z for p in pts)))
    mx = Vector((max(p.x for p in pts), max(p.y for p in pts), max(p.z for p in pts)))
    return mn, mx


def import_asset(path):
    before = set(bpy.data.objects)
    ext = os.path.splitext(path)[1].lower()
    if ext in (".glb", ".gltf"):
        bpy.ops.import_scene.gltf(filepath=path)
    elif ext == ".fbx":
        bpy.ops.import_scene.fbx(filepath=path)
    else:
        raise ValueError(f"Unsupported asset extension: {path}")
    added = list(set(bpy.data.objects) - before)
    bpy.context.view_layer.update()
    mn, mx = bbox_bounds(added)
    if mn and mx:
        dims = mx - mn
        print(f"[BOUNDS] {os.path.basename(path)}: size=({dims.x:.2f}, {dims.y:.2f}, {dims.z:.2f})m")
        # Normalize cm-scale Mixamo/FBX imports automatically
        if max(dims.x, dims.y, dims.z) > 25.0:
            for o in added:
                if o.parent is None:
                    o.scale = (o.scale[0] * 0.01, o.scale[1] * 0.01, o.scale[2] * 0.01)
            bpy.context.view_layer.update()
            mn2, mx2 = bbox_bounds(added)
            d2 = mx2 - mn2
            print(f"[NORMALIZED] {os.path.basename(path)}: scaled 0.01x -> ({d2.x:.2f}, {d2.y:.2f}, {d2.z:.2f})m")
    return added


def setup_camera_dolly(scene, frames):
    bpy.ops.object.camera_add(location=(0.0, -3.2, 1.35), rotation=(math.radians(82), 0, 0))
    cam = bpy.context.active_object
    scene.camera = cam
    cam.data.lens = 42
    cam.data.dof.use_dof = True
    cam.data.dof.focus_distance = 3.0
    cam.data.dof.aperture_fstop = 2.8
    for f, loc in [(1, (0.0, -3.2, 1.35)), (frames, (0.25, -2.35, 1.28))]:
        cam.location = loc
        cam.keyframe_insert(data_path="location", frame=f)
        cam.data.dof.focus_distance = max(1.4, abs(loc[1]) - 0.1)
        cam.data.dof.keyframe_insert(data_path="focus_distance", frame=f)


def main():
    args = parse_args()
    preflight(args)
    clear_scene()
    scene = bpy.context.scene
    scene.render.engine = "BLENDER_EEVEE"
    scene.eevee.taa_render_samples = 8
    scene.view_settings.view_transform = "AgX"
    scene.render.resolution_x = args.width
    scene.render.resolution_y = args.height
    scene.render.fps = 30
    scene.frame_start = 1
    scene.frame_end = args.frames
    scene.render.image_settings.file_format = "PNG"
    out_dir = os.path.dirname(args.out) or "."
    os.makedirs(out_dir, exist_ok=True)
    scene.render.filepath = args.out

    load_hdri(scene, args.hdri)
    loaded = 0
    if args.set_glb:
        loaded += len(import_asset(args.set_glb))
    for p in args.props:
        loaded += len(import_asset(p))
    if os.path.isdir(args.char_dir):
        for fn in sorted(os.listdir(args.char_dir)):
            if fn.lower().endswith((".glb", ".fbx")):
                loaded += len(import_asset(os.path.join(args.char_dir, fn)))

    if loaded == 0:
        print("[READY] No .glb/.fbx assets loaded yet.", file=sys.stderr)
        sys.exit(1)

    setup_camera_dolly(scene, args.frames)
    bpy.ops.render.render(animation=True)
    print(f"[DONE] Rendered {args.frames} frames to {args.out}")

    if args.contact_sheet:
        os.makedirs(os.path.dirname(args.contact_sheet) or ".", exist_ok=True)
        step = max(1, args.frames // 4)
        sel = f"select='eq(n,0)+eq(n,{step})+eq(n,{step*2})+eq(n,{min(args.frames-1, step*3)})',scale=270:-1,tile=4x1"
        subprocess.run([
            FFMPEG, "-y", "-framerate", "30", "-start_number", "1",
            "-i", os.path.join(out_dir, "frame_%04d.png"),
            "-vf", sel, "-frames:v", "1", "-fps_mode", "vfr", args.contact_sheet,
        ], check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        print(f"[OK] Contact sheet: {args.contact_sheet}")


if __name__ == "__main__":
    main()
