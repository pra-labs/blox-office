# `blender_roblox` Preview Wiring Prep Report (S3–S5)

Reference complete packs: `staging/scripts-bank/ps2_s2_s5_prep/s2/ep102-*/preview/` (`vo_timing.json`, `vo_norm.wav`, `captions.ass`).

## Summary Counts per Season

| Season | `blender_roblox` Packs | Complete (`3/3` files) | Missing `vo_timing.json` | Missing `vo_norm.wav` | Missing `captions.ass` |
|---|---:|---:|---:|---:|---:|
| s2 *(reference)* | 18 | 18 | 0 | 0 | 0 |
| s3 | 20 | 0 | 20 | 20 | 20 |
| s4 | 12 | 0 | 12 | 12 | 12 |
| s5 | 17 | 0 | 17 | 17 | 17 |
| **s3–s5 Total** | **49** | **0** | **49** | **49** | **49** |

## Status / Blockers

- `s2` already has all 18/18 `blender_roblox` packs wired with `preview/{vo_timing.json,vo_norm.wav,captions.ass}`.
- For `s3`, `s4`, and `s5`, **none** of the 49 `blender_roblox` packs have a `preview/` directory yet.
- Generating `vo_norm.wav` + word-aligned `vo_timing.json` + `captions.ass` requires running the VO/TTS synthesis and normalization pipeline (not executed in this no-render prep pass).
- Additionally, `s4` and `s5` contain `needs-new-premise` stub packs whose `script.md` files do not yet contain finalized dialogue lines.
- **Next step:** After owner approves `zone_gap_proposal.md` and finalizes `needs-new-premise` scripts, run the S2 VO preview generator script across the 49 S3–S5 `blender_roblox` packs to populate `preview/{vo_timing.json,vo_norm.wav,captions.ass}`.
