# formats/roblox_studio

Roblox Studio track: ep01–ep22. The cm01 Roblox place is legacy (archived, since 2026-12-28); cm01+ is Blender/PS2.

| File | What it is |
|---|---|
| `RUNBOOK.md` | Studio and cinematic rules, callmeddy framing and cast rigs, Studio tooling notes. Read before touching a place. |

Tools used by this track (live in `shared/`):
- `shared/tools/setup_ep.sh`: scaffold an sdet episode from a pack.
- `shared/tools/inject_cinematic.luau`: install a LocalScript (cinematic, ChairFollow).
- `shared/tools/validate_rbxl.luau`: pre-flight gate, `--cast` for callmeddy.
- `shared/tools/sync_timings.py`: cues, shots and Timings from `vo_timing.json` and `beats.json`.
- `shared/studio-scripts/`: BugCounterClient and ChairFollow LocalScripts.

Locked: `episodes/sdet_reels/ep01-friday-deploy/`. Bases: `base-map/` (see `base-map/MANIFEST.json`).
