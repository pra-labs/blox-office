---
name: repo-layout-and-guards
description: Ownership map, locked-file rules, base-map SHA-256 checks, secret and path hygiene, and git mv rules for blox-office. Use before any move, rename, delete, commit or doc edit in this repo.
---

# repo-layout-and-guards

## Ownership map

| Area | Path | Owner | Rule |
|---|---|---|---|
| Locked bases | `base-map/*.rbxl` | nobody (immutable) | Clone only. Hashes in `base-map/MANIFEST.json`. |
| Locked episodes | `episodes/sdet_reels/ep01-friday-deploy/`, `ep21-*`, `ep22-*` | Roblox track | Do not re-render, move or rewrite locked files. `ep01_final.mp4` is approved. |
| Roblox track (ep01–ep22) | `episodes/sdet_reels/ep02`–`ep20`, `ep22` (ready for Studio) | Roblox track | See `formats/roblox_studio/RUNBOOK.md`. |
| Blender/PS2 active (ep23+, cm01+) | `formats/blender_roblox/`, `formats/ps2/`, `episodes/sdet_reels/ep23`+, `episodes/callmeddy_ai/cm*` | Blender track (owner decided 2026-12-28) | See `formats/blender_roblox/README.md`. |
| Legacy Roblox (archived, do not render) | Roblox `.lua` in `staging/packs/ep23-*`…`ep50-*`; cm01 Roblox place `episodes/callmeddy_ai/cm01-*/*.rbxl` | none (reference only) | Do not render from these. |
| CallMeddy | `episodes/callmeddy_ai/cm*`, `genres/callmeddy_ai/` | cm02+ on hold until cm01 sign-off | Do not touch sdet genre, episodes or office bases. |
| AGY staging | `staging/packs/` (`staging-packs/` symlink) | AGY, read-only for us | Fix problems upstream, not in episode copies. |
| Publishing | `publish/`, `shared/tools/ig_*.py` | cron on OCI host for live | Dry-run by default. Never post live without approval. |

## Guards

1. **Base hash.** Before and after any clone, check the v1 base:
   `shasum -a 256 base-map/office_base.rbxl` must equal `b5cdd2ab8a4547a559a070c1b25f3a22271817760631432814e4d43b7b1843e0`.
2. **Finished media.** Never re-encode a `*_final.mp4`. Check size before moving: `find episodes formats -name '*_final.mp4' -size 0` must print nothing.
3. **Untracking.** Use `git rm -r --cached -- <path>` only. Never delete files on disk to untrack them.
4. **Secrets and hosts.** Do not write IP addresses, server host names, email addresses, tokens or scratch paths into `CLAUDE.md`, `README.md`, `STATUS.md`, `docs/`, `shared/tools/` or `formats/roblox_studio/`. Scan before staging:
   `rg -n -e '[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}' -e '/Users/' -e '@[a-z0-9.-]+\.(com|dev|online)' -e 'token\s*[:=]' CLAUDE.md README.md STATUS.md shared/tools docs formats/roblox_studio`
   Expect no hits. The `@cheifbugofficer` handle is the public Reels account and is allowed.
5. **Moves.** Use `git mv` for tracked paths. Use plain `mv` for untracked or ignored paths. After a move, run `git status --short | grep '^R'` to confirm git sees it. Then update references with `rg` and leave locked files untouched. A compatibility symlink is acceptable for AGY paths.
6. **Commits.** Do not commit or push unless asked.

## Inputs and outputs

- Input: a planned move, delete, untrack or doc change.
- Output: a list of affected paths, the hash and secret scan results, and the `rg` check for stale references.

## Verify

```bash
shasum -a 256 base-map/office_base.rbxl | grep -q b5cdd2ab && echo "v1 base OK"
git ls-files genres/callmeddy_ai            # expect the 6 config files only
rg -n -e '/Users/' CLAUDE.md README.md STATUS.md shared/tools docs formats/roblox_studio   # expect no hits
```
