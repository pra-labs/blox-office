---
name: blender-shorts-pipeline
description: Render a blox-office episode in Blender from a pack with formats/blender_roblox/render_episode.py (contact sheet first, then render), using CONSTANT visibility keys, AgX colour management, the 1K CC0 PBR cache and contact-sheet QA. Use for ep23+ and Blender variants of callmeddy.
---

# blender-shorts-pipeline

## Contract

Input: an episode pack folder with `preview/vo_timing.json`, `preview/captions.ass` and optionally `audio/mix.sh`.

Output: everything under `formats/blender_roblox/<pack_name>/`. The renderer never writes outside it.

Settings in `render_episode.py` (checked against the file):
- 1080x1920, 30 fps (`FPS = 30`, `RES_X`, `RES_Y`).
- Visibility uses `key_hide()`, which writes `hide_render` and `hide_viewport` keys and forces `CONSTANT` interpolation so objects never ghost.
- View transform `AgX` with look `AgX - Medium High Contrast` when available, else `Standard`.
- Emissive "Glow" materials for the alarm, monitor and status cells.
- Materials come from the cached 1K CC0 PBR set in `formats/blender_roblox/assets/` (brushed metal, desk wood, floor wood, wall plaster).

Not in the file (do not assume they exist): a fog or glow volume setting, and an automatic `frames/` cleanup step. If you add frame output, clean up only the intermediate frames you wrote.

## Steps

1. Contact sheet, for QA before any render:
   `blender --background --python formats/blender_roblox/render_episode.py -- --pack episodes/sdet_reels/<epNN-slug> --sheet`
2. Look at the sheet. Check every beat's visibility and camera.
3. Full render:
   `blender --background --python formats/blender_roblox/render_episode.py -- --pack episodes/sdet_reels/<epNN-slug> --render`
4. Mix and caption with `audio-captions-mix`.

## Asset cache rules

- Keep 1K or 2K CC0 PBR sets only. Source them from CC0 libraries, and record the source and licence in the asset folder.
- `formats/blender_roblox/assets/` is gitignored. Do not commit it.

## Guardrails

- Do not run `--render` on ep01 or any locked episode.
- Do not change `formats/blender_roblox/render_episode.py` paths to absolute local paths.
- `formats/blender_roblox/_colab_bench/colab_bench_ep24.py` still uses `blender-pilot/` paths for its remote Colab layout. Do not change them until the remote bundle is rebuilt.

## Verify

```bash
~/.roblox-shorts-venv/bin/python -m py_compile formats/blender_roblox/render_episode.py && echo "render_episode compiles"
rg -n 'blender-pilot' formats/blender_roblox --glob '*.py'   # expect only the colab_bench remote paths
```
