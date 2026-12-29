# Formats

Each render engine lives in `formats/<name>/`, with a `format.yaml` that states its status, size, fps, loudness and entrypoints. Old `pipelines/<name>` paths are compat symlinks.

| format | status | path | legacy compat path | genres it serves | purpose |
|---|---|---|---|---|---|
| roblox_studio | active | `formats/roblox_studio` | `pipelines/roblox` | sdet_reels, callmeddy_ai | Roblox Studio cinematic track, ep01-ep22 |
| blender_roblox | active | `formats/blender_roblox` | `pipelines/blender` | sdet_reels | Blender EEVEE renderer for sdet packs, ep23 onward |
| ps2 | active | `formats/ps2` | `pipelines/blender/ps2_pilot` | callmeddy_ai (cm01+, per CLAUDE.md) | PS2-style season renders (S2-S5 builder) |
| code_kinetic | experimental | `formats/code_kinetic` | `pipelines/code_kinetic` | none verified | Procedural Pillow cards, meters, terminal diffs |
| local_3d | experimental | `formats/local_3d` | `pipelines/local_3d_reel` | none verified | Blender asset-driven 3D reel, no audio stage |
| realistic | experimental | `formats/realistic` | `pipelines/realistic_reel` | none verified | Compositor for externally generated AI stills |
| pbr_explainer | experimental | `formats/pbr_explainer` | none | none (samples) | PBR explainer samples (counterweight, sdet_sample) |
| paper_cutout | blocked | `formats/paper_cutout` | none | none | 2D paper-cutout spec; renderer scripts absent |
| dark_tech | blocked | `formats/dark_tech` | none | none | Dark-tech spec only; no renderer |

## Status

- **active**: production episodes render from this format.
- **experimental**: renders work, samples only, no production episodes.
- **blocked**: a required piece is missing. Agents must not queue episodes against it.

`formats/PLAYBOOK.md` is the cross-format production guide.
