---
name: episode-scaffold-and-validate
description: Scaffold a Roblox episode from a staging pack and run the pre-flight contract (setup_ep.sh, validate_rbxl.luau with --cast for callmeddy_ai, sync_timings.py). Use when building or re-checking an sdet_reels or callmeddy_ai episode place.
---

# episode-scaffold-and-validate

## Contract

Inputs:
- A staging pack folder `staging/packs/<epNN-slug>/` with `cinematic/Ep*Cinematic.lua`, `preview/vo_timing.json`, `script.md`, `manifest.json`.
- A base map. `setup_ep.sh` picks `office_base_v2_detailed.rbxl`, then `office_base_v2.rbxl`, then `office_base.rbxl`.

Outputs:
- `episodes/sdet_reels/<epNN-slug>/<epNN_slug>.rbxl` (a clone with the cinematic injected).
- `cinematic/`, `preview/`, `audio/` copied from the pack, plus `script.md`, `manifest.json`, `social_publish.txt`.
- A validator result. Expect 0 errors and 0 warnings.

## Steps

1. Sdet episode:
   `bash shared/tools/setup_ep.sh epNN-slug`
   It refuses without a pack, checks the v1 base hash before and after, clones the base, injects the cinematic (and `ChairFollow` on v2), then runs the validator.
2. CallMeddy episode: the clone is manual (`cp clinic_base_v1.rbxl`), then inject, then validate with the cast:
   `lune run shared/tools/inject_cinematic.luau <place.rbxl> <Cm01Cinematic.lua>`
   `lune run shared/tools/validate_rbxl.luau <place.rbxl> --cast Priya,DoctorSahab,Ramesh,Sunita`
3. Timing check before any render:
   `~/.roblox-shorts-venv/bin/python shared/tools/sync_timings.py episodes/sdet_reels/<epNN-slug> --check`
   It should exit 0 after the write step. Ep01 always exits 1 by design (hand-written `shots.md`, no generated `Timings.lua`).
4. Re-run `setup_ep.sh` only after the pack is final. It overwrites episode-level edits. Fix cinematic problems in the pack.

## Guardrails

- Never edit `base-map/*`. Never edit `staging/packs/*` from an episode task (AGY is read-only for us).
- Do not run `setup_ep.sh` on `ep01-friday-deploy`, `ep21-*` or `ep22-*`. Those are locked or already built.
- Do not save a built-in Roblox template over a place.

## Verify

```bash
bash -n shared/tools/setup_ep.sh && echo "setup_ep syntax OK"
lune run shared/tools/validate_rbxl.luau base-map/office_base_v2_detailed.rbxl
lune run shared/tools/validate_rbxl.luau base-map/clinic_base_v1.rbxl --cast Priya,DoctorSahab,Ramesh,Sunita
```
