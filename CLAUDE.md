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
- Instagram: OCI cron → `shared/tools/ig_batch_post.py` (next slot from `publish/ig_batch.json`, caption from `publish/captions/<slot>.txt`) → `shared/tools/ig_publish.py --live --confirm` (container, status poll, media_publish) → an entry in `publish/publish-receipts.jsonl`.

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

- Live posting runs on OCI only, from the OCI crontab entry that runs `shared/tools/ig_batch_post.py` (flock-wrapped, lock `publish/ig_batch.lock`, log `publish/run.log`). Do not run `ig_publish.py --live` or `ig_schedule.py run` from this Mac.
- Posting cadence is set by that cron entry, not by this file. For current schedule and batch state, read the OCI crontab, `publish/ig_batch.json` and `publish/publish-receipts.jsonl`. Trust the receipts over the batch file's status.
- Receipts are append-only. `ig_publish.py` refuses a slot with a PUBLISHED or UNKNOWN receipt. Backfills use `slot_id` `backfill-<media_id>` and a `note`.
- To stop posting, remove the cron line that contains `ig_batch_post`. Do not start a fast loop.
- Published Reels cannot be caption-edited through the Graph API (`POST /{media_id}?caption=` returns `(#3) Unknown method`). Fix captions before a slot posts.
- Captions must not name `@BloxOffice24`; the account username is `cheifbugofficer`. Tag only tools that were used to make the video. Pre-approval caption backups live in `publish/captions/pre-approved-backup-*`.
- Token: `IG_ACCESS_TOKEN` is in `shared/tools/ig.env` on the Mac and separately on OCI. The two copies can drift, so update both on purpose. Never print the file.
- Batch videos are hard links in the blox-media folder, named by slot. That folder is root-owned, so creating links needs `sudo`.
- Incident history, counts and open items: `STATUS.md` (2026-12-31 entry). Read-only audits: `publish/live_captions_audit.json`, `publish/account_page_snapshot.json`.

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
