# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

Narrated Roblox office / SDET-humor Shorts (9:16, ~50 s; Ep01 is 47 s), built with the `roblox-story-shorts` skill (`~/.claude/skills/roblox-story-shorts/`; read its `references/gotchas.md` before touching Studio). Free assets only (Creator Store / catalog, no ForgeGUI).

Read-only for us: `staging/packs/` (`staging-packs/` is a symlink to it). Untracked: `staging/scripts-bank/`, `pipelines/_archive/`, `formats/blender_roblox/assets/`. Only `publish/README.md` is versioned.

Current state lives in this file, `episodes/*/INDEX.md`, and `STATUS.md` (the autonomous-run log). `README.md` is the ep01–ep13 history.

Render engines live in `formats/<engine>/` (index: `formats/README.md`). `pipelines/` holds compatibility symlinks to them, so old paths still resolve; the symlinks are local and not committed.

Track ownership (decided by the user, 2026-12-28):
- **Blender/PS2 owns ep23 onward and cm01 onward.** This is the active render track. Runbook: `formats/blender_roblox/README.md`.
- **Roblox Studio track is ep01–ep22** (ep01 locked, ep21 paused, ep22 ready for Studio). Runbook: `formats/roblox_studio/RUNBOOK.md`.
- **Legacy, archived, not active render targets:** the Roblox `.lua` cinematic files in `staging/packs/ep23-*` … `ep50-*` (pre-pivot), and the cm01 Roblox place `episodes/callmeddy_ai/cm01-evening-rush-token-14/cm01_evening_rush_token_14.rbxl`. Do not render from them. They stay in place for reference.

Repo-local skills live in `.agents/skills/` (index: `.agents/skills/README.md`). The `roblox-*` packs in that folder are external and not versioned.

## How the pieces connect

- An episode is a **genre** (`genres/<name>/`: `genre.yaml`, `cast.json`, branding, base map) rendered through a **format** (`formats/<engine>/`, each with a `format.yaml`; index `formats/README.md`). Episode folders live under `episodes/<genre>/`.
- Stages, in order: script and beats → timings (`shared/tools/sync_timings.py` writes `audio/cues.csv`) → voiceover (`roblox-story-shorts` skill) → render (Blender via `formats/blender_roblox/render_episode.py`, PS2 via `formats/ps2/batch/`, or Roblox Studio) → captions (`captions.ass`) → loudness-normalised mix → final MP4 (`*_final.mp4`) → OCI upload queue or Instagram publishing.

## Checks

There is no build, lint or test suite (no `package.json`, `pyproject.toml` or `Makefile`). Useful checks:
- Compile the renderer: `~/.roblox-shorts-venv/bin/python -m py_compile formats/blender_roblox/render_episode.py`
- Base map unchanged: `shasum -a 256 base-map/office_base.rbxl` must start `b5cdd2ab`.
- Timing check: `shared/tools/sync_timings.py --check` exits 1 for ep01 by design.
- Queue file is valid JSON (on OCI): `python3 -m json.tool ~/yt_queue/queue.json > /dev/null`.

## Setup

- Voice venv: `~/.roblox-shorts-venv` (Python 3.12 via uv; kokoro-onnx, soundfile, faster-whisper, pillow, PyYAML). Run every Python tool with `~/.roblox-shorts-venv/bin/python`.
- `lune` at `/opt/homebrew/bin/lune` runs the `.luau` tools.
- `/opt/homebrew/opt/ffmpeg-full/bin/ffmpeg` is required for caption burn-in. The default `ffmpeg` lacks the subtitles filter.
- Voiceover script: `~/.claude/skills/roblox-story-shorts/scripts/voiceover.py`.
- Studio: the `Roblox_Studio` MCP.

Second genre: `callmeddy_ai` (clinic/OPD comedy Shorts). Its base is `base-map/clinic_base_v1.rbxl`, and its pilot is `episodes/callmeddy_ai/cm01-evening-rush-token-14/`. cm02–cm15 stay on hold until cm01's framing sign-off. See `episodes/callmeddy_ai/INDEX.md` and `formats/roblox_studio/RUNBOOK.md`. Do not touch `genres/sdet_reels/`, `episodes/sdet_reels/` or `base-map/office_base*.rbxl` from callmeddy work.

Episode 1 is **approved and locked**. Do not re-render `ep01_final.mp4` or change `script.md`, `vo_norm.wav`, `vo_timing.json`, `captions.ass` or `audio/cues.csv`.

Git: `main` tracks `origin` (pra-labs/blox-office). Commit with the pra-labs org identity (`pralabs24`). This clone has no local git identity, so pass it per commit: `git -c user.name=pralabs24 -c user.email=pralabs24@gmail.com commit ...`. `.gitignore` excludes media (`*.mp4`, `*.wav`, `*.png`, `*.mov`), `publish/*` (except its README), `shared/tools/ig.env`, `staging/scripts-bank/`, saved browser dumps under `genres/callmeddy_ai/`, `formats/blender_roblox/assets/`, `pipelines/_archive/` and external `.agents/skills/roblox-*/`. Only commit when asked.

Two generations of the office exist:
- **v1** (`base-map/office_base.rbxl`, canonical SHA-256 `b5cdd2ab…`): used by ep01–ep21. Never modify it.
- **v2** (`base-map/office_base_v2.rbxl`): main map from ep22 on. Zones, the `Props` folder, the build script and the detailed copy are described in `docs/office_base_v2.md`. Do not swap the v2 bases for camera framing; the detailed copy's desks are aligned to cast slots.

## Episode build

Build, preview, mix and capture commands, the per-episode scaffold and the timing pipeline live in the `roblox-episode-build` skill. Load it before running episode tooling. Non-negotiable here: never change Episode 1's locked files, and never re-render from the archived `staging/packs/ep23-*` … `ep50-*` Roblox `.lua` files.

## Roblox Studio

Studio rules (camera anchors, lighting `pcall`, rig format, place moves, callmeddy framing and cast rigs) are in `formats/roblox_studio/RUNBOOK.md`. Read it before touching a place.

## Media storage

Reels are gitignored and kept in three places:
- Mac: finals in each episode folder.
- Pi (`/data/Work/blox-office`, clone of `pra-labs/blox-office`): 241 MP4s under `formats/`, moved on 2026-12-30 (see the handoff record in `STATUS.md`). Pull a file from the Pi when you need it locally.
- OCI (`oci-pralabs-arm`): `~/reels_backup/`, plus `~/reels_backup/queue_only/` (74 finals copied 2026-12-30).

`formats/blender_roblox/RENDERED.md` records where each reel is.

## Instagram publishing (Reels)

Workflow and tools live in the `instagram-reels-publish` skill. Never print `shared/tools/ig.env`. Do not post live from this Mac without the user's go-ahead.

- Live posting runs on OCI only. The batch is `~/blox-office/publish/ig_batch.json`: 83 of 83 slots are PUBLISHED as of 2026-12-31 13:42 UTC. An OCI cron runs `shared/tools/ig_batch_post.py` at 03:00 and 15:00 UTC (2 a day, throttled from hourly on 2026-12-31; backup `~/crontab.bak-20261231-pre-throttle`). Lock: `publish/ig_batch.lock`. Log: `publish/run.log`. The poster is OCI-only and not committed.
- Progress is in `publish/publish-receipts.jsonl`: a live `PUBLISHED` receipt means posted. The batch file's status can lag, so trust the receipts. As of 2026-12-31: 161 unique PUBLISHED slots (99 PS2, 38 Blender, 20 `ep01`–`ep20` SDET, 4 `backfill-*` for Reels posted before receipt logging on 15–17 Nov). The account shows 161 media, which matches.
- Receipts are append-only. Backfills are written with `slot_id` `backfill-<media_id>` and a `note`.
- Every live post in the 2026-12-31 burst (12:25–13:42 UTC) went out through runs nobody approved. The launcher is unidentified; see `STATUS.md` (2026-12-31). Do not start a fast loop. Stop cron-driven posting with the cron line that contains `ig_batch_post` if anything is posting unexpectedly.
- Caption state: the 83 batch captions in `publish/captions/` are the generic channel text, except the 15 pending Blender slots (`ep161`–`ep199`), which now have slug-based hooks. Those 15 posted 13:28–13:42 UTC. Published Reels cannot be caption-edited: `POST /{media_id}?caption=` returns `(#3) Unknown method`. Do not attempt it. Only Reel delete and repost could change a live caption.
- Pre-approval caption backups are in `publish/captions/pre-approved-backup-20261231/`.
- Captions must not name `@BloxOffice24`. The account username is `cheifbugofficer`. Tool tags are `@claudeai` and `@blender.official` only (both checked on instagram.com); `@googlegemini` and `@remotion` are not used in the render or caption code.
- Batch videos are hard links in the blox-media folder, named by slot (for example `ps2-ep61.mp4`). Creating them needed `sudo` because that folder is root-owned.
- Token and access: `IG_ACCESS_TOKEN` is in `shared/tools/ig.env` on the Mac and on OCI. It was regenerated 2026-12-31 and copied to OCI after tests. It holds 23 scopes, including `instagram_manage_insights`. Its ads and business scopes are kept on purpose. The Facebook Page linked to the account is "Chief Bug Officer". Insights and publishing both work. The local copy is not to be printed.
- Meta app: `cheifbugofficer` (ID `1276375975316935`), Development mode, not live. Privacy policy `https://pralabs.dev/privacy`. Contact `contact@pralabs.dev` (still unverified in the dashboard). Business verification and App Review are not done and are not needed for the owner's own account.
- Read-only snapshot of the account: `publish/account_page_snapshot.json`. The live caption audit is `publish/live_captions_audit.json` (146 posts as of 2026-12-31 13:2x UTC, before the 15 new Reels).

## PS2 / Blender render pipeline (S2–S5)

Current state (render, storage and posting counts): `formats/blender_roblox/RENDERED.md`. Keep it updated after each batch.

- Season packs: `staging/scripts-bank/ps2_s2_s5_prep/{s2,s3,s4,s5}/` (read-only inputs; `beats_stub.json` `backend` decides the track: `ps2_reels`, `blender_roblox`, or `roblox_studio` = held).
- `roblox_studio` packs are held: never render, post or copy them from the season banks. Only `ps2_reels` and `blender_roblox` are active.
- PS2 episodes: build with `python3 formats/ps2/batch/build_season.py <s2|s3|s4|s5> <epNNN>` (cast from the script's "Cast mapping" line, else a deterministic rotation; writes `cast_resolved.json`), then render with `batch/render_one.sh <epNNN>`. Renders run in `formats/ps2/epNNN/`, and finishing (captions, loudnorm, frames deleted) is in `_shared/finish_ps2.py`.
- blender_roblox packs render through `formats/blender_roblox/render_episode.py --pack <pack> --render`, which needs `preview/vo_timing.json`, `vo_norm.wav` and `captions.ass` in the pack.
- Limits: at most 2 concurrent Blender workers (17 GB RAM). Delete intermediate `out/f_*.png` frames after each encode. Keep ~6 GB disk free before pausing.
- Status and QA notes: `staging/scripts-bank/ps2_s2_s5_prep/s2/STATUS.md`.

## YouTube uploads (Blox Office channel)

- The uploader and the 30-minute public job run on OCI only, from `~/yt_queue/` (`yt_queue_upload.py`, `yt_queue_publish.py`, `queue.json`, logs under `~/yt_queue/logs/`). Credentials live in `~/.config/blox-office/youtube/` on OCI (`client_secret.json`, `token.json`); locally, `shared/tools/youtube_*.json` (gitignored).
- Counts change over time, so check `~/yt_queue/queue.json` on OCI for the current totals rather than trusting this file. As of 2026-12-30: 9 public, 87 pending.
- Google's upload limit observed on this channel is about 9 uploads a day. Uploads are private until you publish them; the public job flips one uploaded reel to public every 30 minutes.
- Re-sign-in weekly while the app is in Testing: `~/.roblox-shorts-venv/bin/python shared/tools/youtube_signin.py`, then copy `shared/tools/youtube_token.json` to OCI.
- `shared/tools/youtube_publish.py` is a single-video dry-run-first uploader (used for ep01).
- Never run the live upload or public steps without the user's go-ahead.
