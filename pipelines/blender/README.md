# pipelines/blender

Blender (bpy) renderer for the Blender/PS2 track (ep23 onward). Skill: `.agents/skills/blender-shorts-pipeline/`.

| Path | What it is | Versioned |
|---|---|---|
| `render_episode.py` | Reusable 9:16 template. Reads `--pack <episode folder>`. Outputs go under `pipelines/blender/<pack_name>/`. | yes |
| `ep01-friday-deploy/build_scene.py` | Blender test build of ep01 (test output only, not the locked cut) | yes |
| `ep23-select-star-overload/`, `ep24-midnight-cert-bomb/` | Render outputs and QA sheets | no (media) |
| `ps2_pilot/` | Per-pilot scripts and timelines (`ep24_v2`, `ep25`), shared helpers in `_shared/`, `callmeddy_cm01` and `callmeddy_cm01_v2` variants, `skeletons/`, `pilot_wave/` | partly (scripts and JSON) |
| `_colab_bench/` | Remote Colab bench for ep24 (`colab_bench_ep24.py`, bundle tarball) | script yes, tarball no |
| `assets/` | Cached 1K CC0 PBR textures | no (gitignored) |

Commands (from the repo root):

```bash
blender --background --python pipelines/blender/render_episode.py -- --pack episodes/sdet_reels/<epNN-slug> --sheet
blender --background --python pipelines/blender/render_episode.py -- --pack episodes/sdet_reels/<epNN-slug> --render
```

Rules:
- Never render over a locked episode (ep01, ep21, ep22).
- `_colab_bench/colab_bench_ep24.py` still uses `blender-pilot/` paths for the remote Colab layout. Update them only when the bundle is rebuilt from `pipelines/blender/`.
- Render outputs are media. Keep them out of git.
