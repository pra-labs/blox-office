"""Headless 9:16 camera framing helper (adapted from EL4CTEO/blender-skills, MIT)."""
from __future__ import annotations

try:
    import bpy  # type: ignore
    from mathutils import Vector  # type: ignore
except ImportError:  # pragma: no cover
    bpy = None
    Vector = None


def world_bbox_center(objects: list) -> "Vector":
    pts = []
    for obj in objects:
        if obj.type == "MESH":
            for corner in obj.bound_box:
                pts.append(obj.matrix_world @ Vector(corner))
    if not pts:
        return Vector((0.0, 0.0, 1.0))
    total = Vector((0.0, 0.0, 0.0))
    for p in pts:
        total += p
    return total / len(pts)


def aim_camera_at(cam, target: "Vector", z_offset: float = 0.0) -> None:
    """Point camera cleanly at target with optional vertical offset for caption safe zone."""
    goal = Vector((target.x, target.y, target.z + z_offset))
    direction = goal - cam.location
    if direction.length < 1e-6:
        return
    cam.rotation_euler = direction.to_track_quat("-Z", "Y").to_euler()


def apply_push_in(cam, frame_start: int, frame_end: int, amount: float = 0.05) -> None:
    """Add a subtle linear push-in (e.g. 5%) along the camera's forward axis."""
    if bpy is None or frame_end <= frame_start:
        return
    scene = bpy.context.scene
    scene.frame_set(frame_start)
    start_loc = cam.location.copy()
    forward = cam.matrix_world.to_quaternion() @ Vector((0.0, 0.0, -1.0))
    cam.keyframe_insert(data_path="location", frame=frame_start)

    scene.frame_set(frame_end)
    cam.location = start_loc + forward * amount
    cam.keyframe_insert(data_path="location", frame=frame_end)
