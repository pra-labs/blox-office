# episodes/callmeddy_ai: index

Clinic/OPD comedy Shorts. Folder naming: `cmNN-<slug>`. Base: `base-map/clinic_base_v1.rbxl`. Cast: Priya, DoctorSahab, Ramesh, Sunita.

| Episode folder | Track | Status | Final MP4 | Place .rbxl | Notes |
|---|---|---|---|---|---|
| `cm01-evening-rush-token-14` | Blender/PS2 (active, cm01+) | Blender variants are the active track: `pipelines/blender/ps2_pilot/callmeddy_cm01` and `callmeddy_cm01_v2` | no | yes (legacy) | The `.rbxl` in this folder is the legacy Roblox place, archived pre-pivot. Do not render from it. Its framing notes are kept for reference. |
| `cm02`–`cm15` | — | On hold until cm01 framing sign-off | — | — | Not started. |

Rules:
- Episode places are clones of `clinic_base_v1.rbxl`. Validate with `lune run shared/tools/validate_rbxl.luau <place> --cast Priya,DoctorSahab,Ramesh,Sunita`.
- Audio: `audio/mix.sh` reads `audio/mix_plan.json`, not `cues.csv`.
- Do not touch `genres/sdet_reels/`, `episodes/sdet_reels/` or the v1/v2 office bases from callmeddy work.

## Audio & Voice Casting Spec

Priya `hf_alpha`, DoctorSahab `hm_omega`, Ramesh `hm_psi`, Sunita `hf_beta`, all `lang: hi`. Limits and rules: `CLAUDE.md`, "Audio & Voice Casting Spec".
