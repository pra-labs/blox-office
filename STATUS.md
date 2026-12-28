# Blox Office — Autonomous Production STATUS

- `track_ownership` (decided 2026-12-28): Blender/PS2 owns ep23+ and cm01+. Roblox Studio track is ep01–ep22. Roblox `.lua` in `staging/packs/ep23-*`…`ep50-*` and the cm01 Roblox `.rbxl` are legacy, archived, not active render targets.
- `paths` (updated 2026-12-28): packs are at `staging/packs/` (`staging-packs/` is a symlink); scripts bank at `staging/scripts-bank/`; Blender track at `pipelines/blender/`; Roblox runbook at `pipelines/roblox/RUNBOOK.md`; per-episode table at `episodes/sdet_reels/INDEX.md`.

- `target_total`: 50
- `studio_mcp_lock`: released (claude) 2026-12-27; no place open. Run scope cut to ep01–ep20 by user; ep21 Studio session closed without a final render.
- `claude_heartbeat_utc`: 2026-12-27 (ep20 complete; run stopped at 20 per user)
- `agy_heartbeat_utc`: 2026-12-27T05:29:56Z
- `packs_ready_through`: 50
- `scripts_total`: 230 (171 passing, 59 dropped)
- `base_map_sha256`: `b5cdd2ab8a4547a559a070c1b25f3a22271817760631432814e4d43b7b1843e0`
- `reviewer_quota`: `nemotron-pool` (3 keys, 0 cooldowns) | `copilot-cli` (10/10 daily, 79/100 monthly remaining)

| Ep | Pack | Lua | Claude_Status | LUFS_TP | Notes |
|---|---|---|---|---|---|
| `ep01` | RENDERED | EXISTS | DONE | — | Canonical Ep01 (`ep01-friday-deploy`) |
| `ep02` | READY | PENDING | DONE | -17.2 / -2.0 | — |
| `ep03` | READY | PENDING | DONE | -17.2 / -2.0 | — |
| `ep04` | READY | PENDING | DONE | -17.0 / -2.0 | 3 prop/cast warn |
| `ep05` | READY | PENDING | DONE | -17.2 / -1.9 | 1 prop/cast warn |
| `ep06` | READY | PENDING | DONE | -17.2 / -1.9 | 3 prop/cast warn |
| `ep07` | READY | PENDING | DONE | -17.1 / -1.9 | 1 prop/cast warn |
| `ep08` | READY | YES | DONE | -17.1 / -2.0 | 1 prop/cast warn |
| `ep09` | READY | YES | DONE | -17.1 / -1.9 | — |
| `ep10` | READY | YES | DONE | -17.4 / -2.0 | — |
| `ep11` | READY | YES | DONE | -17.2 / -2.0 | — |
| `ep12` | READY | YES | DONE | -17.2 / -2.0 | 1 prop/cast warn |
| `ep13` | READY | YES | DONE | -17.3 / -2.0 | 1 prop/cast warn |
| `ep14` | READY | YES | DONE_SELF_REVIEWED | -15.9 / -2.1 | 51.90 s; `ep14_final.mp4` |
| `ep15` | READY | YES | DONE_SELF_REVIEWED | -15.9 / -2.3 | 52.30 s; `ep15_final.mp4` |
| `ep16` | READY | YES | DONE_SELF_REVIEWED | -16.0 / -2.8 | 51.38 s; `ep16_final.mp4` |
| `ep17` | READY | YES | DONE_SELF_REVIEWED | -15.9 / -2.2 | 51.23 s; `ep17_final.mp4` |
| `ep18` | READY | YES | DONE_SELF_REVIEWED | -15.9 / -2.3 | 52.75 s; `ep18_final.mp4` |
| `ep19` | READY | YES | DONE_SELF_REVIEWED | -16.0 / -2.3 | 49.45 s; `ep19_final.mp4` |
| `ep20` | DONE_SELF_REVIEWED | YES | DONE | -16.0 / -2.3 (55.95 s) | ep20_final.mp4 |
| `ep21` | IN_PROGRESS_PAUSED | YES | cinematic installed, not rendered | — | scope cut at ep20 |
| `ep22` | READY | YES | READY_FOR_STUDIO | -17.2 / -2.0 | 1 prop/cast warn |
| `ep23` | READY | YES | READY_FOR_STUDIO | -17.2 / -1.9 | 2 prop/cast warn |
| `ep24` | READY | YES | READY_FOR_STUDIO | -17.5 / -2.0 | 2 prop/cast warn |
| `ep25` | READY | YES | READY_FOR_STUDIO | -17.2 / -2.0 | 3 prop/cast warn |
| `ep26` | READY | YES | READY_FOR_STUDIO | -17.2 / -2.0 | 1 prop/cast warn |
| `ep27` | READY | YES | READY_FOR_STUDIO | -17.1 / -2.0 | 1 prop/cast warn |
| `ep28` | READY | YES | READY_FOR_STUDIO | -17.1 / -2.0 | 1 prop/cast warn |
| `ep29` | READY | YES | READY_FOR_STUDIO | -17.2 / -2.0 | 1 prop/cast warn |
| `ep30` | READY | YES | READY_FOR_STUDIO | -17.3 / -2.0 | 1 prop/cast warn |
| `ep31` | READY | YES | READY_FOR_STUDIO | -17.3 / -2.0 | 1 prop/cast warn |
| `ep32` | READY | PENDING | PACK_READY_NEEDS_LUA | -17.2 / -2.0 | 1 prop/cast warn |
| `ep33` | READY | PENDING | PACK_READY_NEEDS_LUA | -17.2 / -2.0 | — |
| `ep34` | READY | PENDING | PACK_READY_NEEDS_LUA | -17.2 / -2.0 | — |
| `ep35` | READY | PENDING | PACK_READY_NEEDS_LUA | -17.1 / -2.0 | 1 prop/cast warn |
| `ep36` | READY | PENDING | PACK_READY_NEEDS_LUA | -17.3 / -2.0 | 3 prop/cast warn |
| `ep37` | READY | PENDING | PACK_READY_NEEDS_LUA | -17.1 / -2.0 | 2 prop/cast warn |
| `ep38` | READY | PENDING | PACK_READY_NEEDS_LUA | -17.1 / -2.0 | 1 prop/cast warn |
| `ep39` | READY | PENDING | PACK_READY_NEEDS_LUA | -17.2 / -2.0 | 1 prop/cast warn |
| `ep40` | READY | PENDING | PACK_READY_NEEDS_LUA | -17.2 / -2.0 | 1 prop/cast warn |
| `ep41` | READY | PENDING | PACK_READY_NEEDS_LUA | -17.2 / -2.0 | 2 prop/cast warn |
| `ep42` | READY | PENDING | PACK_READY_NEEDS_LUA | -17.1 / -2.0 | 1 prop/cast warn |
| `ep43` | READY | PENDING | PACK_READY_NEEDS_LUA | -17.2 / -2.0 | 1 prop/cast warn |
| `ep44` | READY | PENDING | PACK_READY_NEEDS_LUA | -17.1 / -2.0 | 1 prop/cast warn |
| `ep45` | READY | PENDING | PACK_READY_NEEDS_LUA | -17.2 / -2.0 | 2 prop/cast warn |
| `ep46` | READY | PENDING | PACK_READY_NEEDS_LUA | -17.3 / -2.0 | 1 prop/cast warn |
| `ep47` | READY | PENDING | PACK_READY_NEEDS_LUA | -17.1 / -2.0 | 2 prop/cast warn |
| `ep48` | READY | PENDING | PACK_READY_NEEDS_LUA | -17.2 / -2.0 | 2 prop/cast warn |
| `ep49` | READY | PENDING | PACK_READY_NEEDS_LUA | -17.1 / -2.0 | 1 prop/cast warn |
| `ep50` | READY | PENDING | PACK_READY_NEEDS_LUA | -17.1 / -2.0 | 2 prop/cast warn |
