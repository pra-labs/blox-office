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

## Layout change (2026-12-30)

Render engines moved into `formats/`. `formats/README.md` is the index. `pipelines/` now holds compatibility links only, plus the untracked `_archive/`.

Moves (old -> new):
- `pipelines/blender/` -> `formats/blender_roblox/`
- `pipelines/blender/ps2_pilot/` -> `formats/ps2/`
- `pipelines/roblox/` -> `formats/roblox_studio/`
- `pipelines/code_kinetic/` -> `formats/code_kinetic/`
- `pipelines/local_3d_reel/` -> `formats/local_3d/`
- `pipelines/realistic_reel/` -> `formats/realistic/`
- `pipelines/blender/assets/` (untracked CC0 cache) -> `formats/blender_roblox/assets/`
- root `assets/` -> `shared/assets/`
- `formats/PLAYBOOK.md`, `formats/paper_cutout/`, `formats/dark_tech/` are docs now under `formats/` (untracked, so git has no rename record)

Compatibility links: the `pipelines/*` symlinks, `formats/blender_roblox/ps2_pilot` -> `../ps2`, and the root `assets` symlink are local only. They are NOT committed.

RENDERED.md's OCI paths still reflect the OCI layout (`pipelines/...`) until OCI is migrated. Do not rewrite them early.

Open items:
- `formats/README.md` (the index that CLAUDE.md points to) was not in the tree when this section was written.
- Old paths left on purpose: `formats/blender_roblox/render_episode.py` docstring and one comment, `.agents/skills/blender-shorts-pipeline/references/camera-pacing-compositing.md`, the `blender-pilot/` paths in `_colab_bench/` (remote Colab layout), and the bundle layout in `_colab_bench/ep45_50_feasibility.md`.
- The `Blender track at pipelines/blender/` line in the `paths` entry above is the 2026-12-28 state. It is not edited.

### Pi pre-pull steps (run once, before git pull on the Pi clone)

Run on 2026-12-30 and verified (see Handoff status below). Before step 3, check `rsync --version` and confirm it is GNU or BSD rsync.

```bash
# Completed 2026-12-30 on the Pi clone, ff to c358c59.
# Before step 3: rsync --version must show GNU or BSD rsync.
cd /data/Work/blox-office
git status --short -uno                 # must print nothing (tracked changes only; untracked render artifacts are expected)
mkdir -p formats
# 1. move gitignored reel MP4s to their new paths (git does not track them)
find pipelines/blender/ps2_pilot -name '*.mp4' -print0 | while IFS= read -r -d '' f; do n="formats/ps2/${f#pipelines/blender/ps2_pilot/}"; mkdir -p "$(dirname "$n")"; mv "$f" "$n"; done
find pipelines/blender -name '*.mp4' -print0 | while IFS= read -r -d '' f; do n="formats/blender_roblox/${f#pipelines/blender/}"; mkdir -p "$(dirname "$n")"; mv "$f" "$n"; done
# 2. pull the refactor (Git moves tracked files)
git pull --ff-only
# 3. move leftover untracked files; never overwrite tracked files
rsync -a --ignore-existing --remove-source-files pipelines/blender/ps2_pilot/ formats/ps2/
rsync -a --ignore-existing --remove-source-files --exclude=ps2_pilot/ pipelines/blender/ formats/blender_roblox/
find pipelines -mindepth 1 -type d -empty -delete
# 4. compatibility links
ln -s ../formats/blender_roblox pipelines/blender
ln -s ../formats/roblox_studio pipelines/roblox
ln -s ../formats/code_kinetic pipelines/code_kinetic
ln -s ../formats/local_3d pipelines/local_3d_reel
ln -s ../formats/realistic pipelines/realistic_reel
ln -s ../ps2 formats/blender_roblox/ps2_pilot
ln -s shared/assets assets
git status --short | head              # reel MP4s stay ignored; only R/ D/ entries from the pull
```

Caveat for step 3: `--ignore-existing` skips files that already exist at the destination, and it leaves them in place. If `ls -A pipelines/blender` still lists anything before step 4, stop. Otherwise `ln -s ../formats/blender_roblox pipelines/blender` creates a link inside the existing directory instead of replacing it.

### Handoff status (2026-12-30)

- Pi clone `/data/Work/blox-office` fast-forwarded `0b99ae6` → `c358c59`.
- Manifest of 723 files (11.0 GB) taken before the move. Every path maps to its `formats/` location; 699 match by size. The other 24 are tracked files the pull replaced, and their pre-pull sizes match the `0b99ae6` blobs.
- 241 gitignored MP4s are under `formats/` (3 of them are `code_kinetic` samples); none remain under `pipelines/`.
- Compatibility symlinks are created on the Pi and are not committed.
- The guard in step 0 was relaxed: 30 untracked render artifacts were present and expected, so the check is now for tracked changes only (`-uno`).

## Instagram: 2026-12-31 update (supersedes the 2026-12-30 notes below)

- **Batch complete.** 83 of 83 slots PUBLISHED. The account shows 161 media, matching 161 unique PUBLISHED receipts (99 PS2, 38 Blender, 20 SDET `ep01`–`ep20`, 4 `backfill-*`).
- **Unexplained burst posting.** Three runs posted outside the cron, one publish about a minute apart:
  - 12:25–12:47 UTC: 22 Reels, PS2 `ep86`–`ep100` and others, with `blender-ep102`. Started by a `flock` + `for i in $(seq 1 70)` loop, parent PID 1. Stopped at 12:47; the in-flight Reel finished at 12:49.
  - About 12:58–13:20 UTC: a second loop (`seq 1 60`), also parent PID 1. Stopped at 13:20; `blender-ep159` finished at 13:20:41.
  - 13:28–13:42 UTC: a third run posted the remaining 15 Blender Reels (`ep161`–`ep199`) and ended with "batch complete". No process was running after that.
  - Searches of OCI (cron, systemd user and system units, profile hooks, tmux/screen, `atq`, shell history) found no launcher. A crontab edit at 12:22:25 UTC (the YouTube/Shivie pause) came two minutes before the first burst, and is the only lead. An `sshd: ubuntu` session open since 2026-12-30 01:46 UTC has no TTY and no child processes; its client IP was not visible from the host.
  - Both the 13:20 stop and the 12:47 stop were done by hand. Nothing else was touched.
- **Cadence.** Cron throttled to 03:00 and 15:00 UTC (2 a day), backup `~/crontab.bak-20261231-pre-throttle`. The line is still active; with the batch complete it posts nothing.
- **Captions.** The 15 pending Blender captions were written to OCI as slug-based drafts before the 13:28 run, with backups in `publish/captions/pre-approved-backup-20261231/`. Gemini is out of the tags; `@remotion` is out; `@BloxOffice24` is removed. The `POST /{media_id}?caption=` edit was tested on `ps2-ep102` and returned `(#3) Unknown method`. The caption was not changed.
- **Receipts.** Four pre-logging Reels (15–17 Nov) were backfilled, with ids `17965716273248505`, `18075436256767537`, `18008092766991380`, `18129506590852886`.
- **Token.** Regenerated 2026-12-31 through the Graph API Explorer, with `instagram_manage_insights`, `pages_show_list` and `pages_read_engagement`. Copied to OCI after tests. It holds 23 scopes, including the ads and business scopes, which the owner chose to keep. The Page linked to the account is "Chief Bug Officer". Insights, publishing and comments all return 200.
- **Meta app.** `cheifbugofficer` (ID `1276375975316935`), Development mode. Privacy policy `https://pralabs.dev/privacy`. Contact `contact@pralabs.dev` (unverified). Business verification and App Review are not done and are not needed for the owner's own account. A submission is listed as in review, which blocks any new submission.
- **Open.** Find the launcher of the three runs. Decide whether to comment out the cron line now that the batch is complete. Check whether the 15 slug-based Blender captions match their videos. The 2026-12-30 notes below are kept for history.

## Instagram batch (2026-12-30)

- Queue state on OCI: `publish/queue.json` is stale (last written 2026-12-28). It showed 15 PENDING Reels that the receipts show as live. The receipts are the source of truth.
- Batch: 83 unposted slots from the RENDERED table (45 PS2, 38 Roblox office blender). They are in `publish/ig_batch.json` on OCI, with captions in `publish/captions/`.
- Poster: `shared/tools/ig_batch_post.py` on OCI, run hourly by cron. It posts through `ig_publish.py --live --confirm`. The poster is OCI-only and not committed.
- First live post: `ps2-ep61` at 2026-12-30 13:01:04 UTC (media id 18109516529646207). Batch status at 13:28 UTC: 1 posted, 82 pending.
- Expected finish: about 3 Jan 2027, 03:00 UTC, at one post per hour.
- Captions are the generic channel description for every slot. Per-episode captions are not written yet.
- Media: hard links in the blox-media folder, named by slot id. The disk is unchanged, and a copy would have taken about 2 GB of its 2.7 GB free.
- Open: check `publish/run.log` for FAILED slots. Decide whether to commit the poster or keep it OCI-only.

