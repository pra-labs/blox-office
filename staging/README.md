# staging

Inputs we consume but do not own.

| Folder | Owner | Contract |
|---|---|---|
| `packs/` | AGY (external pipeline) | Read-only for us. One folder per episode (`epNN-<slug>/`). `packs/INDEX.md` is AGY's manifest. |
| `scripts-bank/` | script factory | Generated script candidates and review results. Gitignored. Not episode content. |

Track ownership (decided 2026-12-28): Blender/PS2 owns ep23+. Roblox `.lua` cinematic files in `packs/ep23-*` through `packs/ep50-*` are legacy pre-pivot artefacts. They are reference only and not active render targets. We do not edit AGY packs, so this note lives here and in `STATUS.md`.

Compatibility: `staging-packs/` at the repo root is a symlink to `staging/packs/`. It exists so AGY's writes and old references in locked episode files (ep21 and ep22 Lua comments) keep resolving. Do not remove it until AGY's output path has moved and the locked files are updated by the user.

Rules:
- Fix camera or script problems in the pack, not in the episode copy. Re-running `setup_ep.sh` overwrites episode-level edits.
- Keep AGY's original cue file as `cues_agy_original.csv` next to our converted `audio/cues.csv`.
- Do not hand-edit `packs/INDEX.md`.
