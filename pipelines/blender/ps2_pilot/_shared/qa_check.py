"""Headless multi-angle / shot QA helper (adapted from EL4CTEO/blender-skills, MIT)."""
from __future__ import annotations

import json
from pathlib import Path

try:
    import bpy  # type: ignore
except ImportError:  # pragma: no cover
    bpy = None


def check_frame_samples(output_dir: str, fractions: tuple[float, ...] = (0.05, 0.35, 0.65, 0.95)) -> dict:
    """Render quick low-sample QA frames across the episode timeline."""
    if bpy is None:
        raise RuntimeError("Run inside Blender")
    scene = bpy.context.scene
    out = Path(output_dir)
    out.mkdir(parents=True, exist_ok=True)
    span = max(1, scene.frame_end - scene.frame_start)
    rendered = []

    prev_path = scene.render.filepath
    prev_pct = scene.render.resolution_percentage
    scene.render.resolution_percentage = 50
    try:
        for i, frac in enumerate(fractions, 1):
            frame = int(round(scene.frame_start + span * frac))
            scene.frame_set(frame)
            dest = out / f"qa_{i:02d}_f{frame:04d}.png"
            scene.render.filepath = str(dest)
            bpy.ops.render.render(write_still=True)
            rendered.append({"frame": frame, "path": str(dest)})
    finally:
        scene.render.filepath = prev_path
        scene.render.resolution_percentage = prev_pct

    return {"scene": scene.name, "samples": rendered}


if __name__ == "__main__":
    print(json.dumps(check_frame_samples("qa_frames"), indent=2))
