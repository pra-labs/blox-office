# Blender 4.x → 5.3.1 `bpy` Quick Checklist

Distilled from `EL4CTEO/blender-skills` (MIT) and `arjun988/blender-skills` (MIT) for `blox-office` headless renders (`blender -b --factory-startup --disable-autoexec --python-exit-code 1 -P <script>.py`).

## Render Engine & Color Management
- Prefer `BLENDER_EEVEE_NEXT` with fallback to `BLENDER_EEVEE` depending on Blender build.
- Use `AgX` view transform (`scene.view_settings.view_transform = 'AgX'`), explicit `look` (e.g., `'AgX - Medium High Contrast'` or `'None'`), and locked `exposure`.
- On macOS Metal, avoid unsupported Cycles-only nodes in Eevee shaders.

## Layered Actions & Visibility Keys
- Keep object visibility keyframes (`hide_render`, `hide_viewport`) strictly **`CONSTANT`** interpolation so props/rigs never pop or drift mid-shot.
- When reading/modifying fcurves on Blender 5.x layered actions, iterate via action strips/channelbags rather than assuming flat `action.fcurves` exists.

## Headless Safety
- Always pass `--factory-startup --disable-autoexec --python-exit-code 1` in batch/CI scripts so Python exceptions fail fast with non-zero exit codes.
- Verify `bpy.context.scene.camera is not None` and `bpy.data.images` has no missing external paths before launching full renders.
