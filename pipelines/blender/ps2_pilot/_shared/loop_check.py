"""Action/visibility keyframe QA helper for Blender 5.x (adapted from EL4CTEO/blender-skills, MIT)."""
from __future__ import annotations

import json

try:
    import bpy  # type: ignore
except ImportError:  # pragma: no cover
    bpy = None


def _iter_fcurves(action):
    """Yield fcurves from legacy flat actions or Blender 5.x layered actions."""
    if hasattr(action, "fcurves") and action.fcurves:
        yield from action.fcurves
        return
    for layer in getattr(action, "layers", ()):
        for strip in getattr(layer, "strips", ()):
            for bag in getattr(strip, "channelbags", ()):
                yield from getattr(bag, "fcurves", ())


def check_constant_visibility() -> dict:
    """Flag any hide_render / hide_viewport keyframes that are not CONSTANT interpolation."""
    if bpy is None:
        raise RuntimeError("Run inside Blender")
    violations = []
    for action in bpy.data.actions:
        for fc in _iter_fcurves(action):
            if fc.data_path in ("hide_render", "hide_viewport"):
                for kp in fc.keyframe_points:
                    if kp.interpolation != "CONSTANT":
                        violations.append(
                            {
                                "action": action.name,
                                "data_path": fc.data_path,
                                "frame": float(kp.co.x),
                                "interpolation": kp.interpolation,
                            }
                        )
    return {"ok": len(violations) == 0, "violations": violations}


if __name__ == "__main__":
    print(json.dumps(check_constant_visibility(), indent=2))
