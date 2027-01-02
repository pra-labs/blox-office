# formats/blender_roblox

Blender (bpy) renderer for the Blender/PS2 track (ep23 onward). Skill: `.agents/skills/blender-shorts-pipeline/`.

| Path | What it is | Versioned |
|---|---|---|
| `render_episode.py` | Reusable 9:16 template. Reads `--pack <episode folder>`. Outputs go under `formats/blender_roblox/<pack_name>/`. | yes |
| `ep01-friday-deploy/build_scene.py` | Blender test build of ep01 (test output only, not the locked cut) | yes |
| `ep23-select-star-overload/`, `ep24-midnight-cert-bomb/` | Render outputs and QA sheets | no (media) |
| `ps2_pilot/` | Moved to `formats/ps2/` (per-pilot scripts and timelines, `_shared/`, `batch/`, `callmeddy_cm01` and `callmeddy_cm01_v2`, `skeletons/`). This name is a compatibility link to it. | partly (scripts and JSON) |
| `_colab_bench/` | Remote Colab bench for ep24 (`colab_bench_ep24.py`, bundle tarball) | script yes, tarball no |
| `assets/` | Cached 1K CC0 PBR textures | no (gitignored) |

Commands (from the repo root):

```bash
blender --background --python formats/blender_roblox/render_episode.py -- --pack episodes/sdet_reels/<epNN-slug> --sheet
blender --background --python formats/blender_roblox/render_episode.py -- --pack episodes/sdet_reels/<epNN-slug> --render
```

Rules:
- Never render over a locked episode (ep01, ep21, ep22).
- `_colab_bench/colab_bench_ep24.py` still uses `blender-pilot/` paths for the remote Colab layout. Update them only when the bundle is rebuilt from `formats/blender_roblox/`.
- Render outputs are media. Keep them out of git.

## Audio & Voice Casting Spec

Canonical rules: `CLAUDE.md`, "Audio & Voice Casting Spec". For this renderer:
- Bodies are fixed per name, so cast by name: Leo `am_puck`, Mia `af_bella`, Sam `bm_daniel`, Ravi `am_fenrir`. Do not use the PS2 archetype voices in a pack's `dialogue.json` as they are; override at build time.
- SFX are mixed only by the pack's `audio/mix.sh`. Without one, the render has voice only.
