"""Headless Blender scene audit helper (adapted from EL4CTEO/blender-skills, MIT)."""
from __future__ import annotations

import json
import sys
from pathlib import Path

try:
    import bpy  # type: ignore
except ImportError:  # pragma: no cover
    bpy = None


def audit_scene() -> dict:
    if bpy is None:
        raise RuntimeError("Run inside Blender: blender -b <file.blend> -P scene_audit.py")

    scene = bpy.context.scene
    cam = scene.camera
    lights = [obj.name for obj in scene.objects if obj.type == "LIGHT"]
    meshes = [obj for obj in scene.objects if obj.type == "MESH"]
    unapplied_scale = [
        obj.name
        for obj in meshes
        if any(abs(s - 1.0) > 1e-3 for s in obj.scale)
    ]
    missing_images = [
        img.filepath
        for img in bpy.data.images
        if img.source == "FILE"
        and not img.packed_file
        and img.filepath
        and not Path(bpy.path.abspath(img.filepath)).exists()
    ]

    report = {
        "scene": scene.name,
        "engine": scene.render.engine,
        "resolution": [scene.render.resolution_x, scene.render.resolution_y],
        "fps": scene.render.fps,
        "frame_range": [scene.frame_start, scene.frame_end],
        "view_transform": scene.view_settings.view_transform,
        "camera": cam.name if cam else None,
        "lights_count": len(lights),
        "meshes_count": len(meshes),
        "unapplied_scale_count": len(unapplied_scale),
        "unapplied_scale_sample": unapplied_scale[:10],
        "missing_images": missing_images,
        "warnings": [],
    }
    if not cam:
        report["warnings"].append("No active scene camera")
    if not lights:
        report["warnings"].append("No lights in scene")
    if missing_images:
        report["warnings"].append(f"{len(missing_images)} missing external image(s)")
    if scene.render.resolution_y <= scene.render.resolution_x:
        report["warnings"].append("Resolution is not vertical 9:16")
    return report


if __name__ == "__main__":
    data = audit_scene()
    print(json.dumps(data, indent=2))
    if data["warnings"]:
        sys.exit(0)
