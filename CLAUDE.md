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

Repo-local skills live in `.agents/skills/` (see the list in `pipelines/README.md`). The `roblox-*` packs in that folder are external and not versioned.

## Setup

- Voice venv: `~/.roblox-shorts-venv` (Python 3.12 via uv; kokoro-onnx, soundfile, faster-whisper, pillow, PyYAML). Run every Python tool with `~/.roblox-shorts-venv/bin/python`.
- `lune` at `/opt/homebrew/bin/lune` runs the `.luau` tools.
- `/opt/homebrew/opt/ffmpeg-full/bin/ffmpeg` is required for caption burn-in. The default `ffmpeg` lacks the subtitles filter.
- Voiceover script: `~/.claude/skills/roblox-story-shorts/scripts/voiceover.py`.
- Studio: the `Roblox_Studio` MCP.

Second genre: `callmeddy_ai` (clinic/OPD comedy Shorts). Its base is `base-map/clinic_base_v1.rbxl`, and its pilot is `episodes/callmeddy_ai/cm01-evening-rush-token-14/`. cm02–cm15 stay on hold until cm01's framing sign-off. See `episodes/callmeddy_ai/INDEX.md` and `formats/roblox_studio/RUNBOOK.md`. Do not touch `genres/sdet_reels/`, `episodes/sdet_reels/` or `base-map/office_base*.rbxl` from callmeddy work.

Episode 1 is **approved and locked**. Do not re-render `ep01_final.mp4` or change `script.md`, `vo_norm.wav`, `vo_timing.json`, `captions.ass` or `audio/cues.csv`.

Git: `main` tracks `origin` (pra-labs/blox-office). Commit with the pra-labs org identity (`pralabs24`; set `user.name` and `user.email` from the local git config, not from this file). `.gitignore` excludes media (`*.mp4`, `*.wav`, `*.png`, `*.mov`), `publish/*` (except its README), `shared/tools/ig.env`, `staging/scripts-bank/`, saved browser dumps under `genres/callmeddy_ai/`, `formats/blender_roblox/assets/`, `pipelines/_archive/` and external `.agents/skills/roblox-*/`. Only commit when asked.

Two generations of the office exist:
- **v1** (`base-map/office_base.rbxl`, canonical SHA-256 `b5cdd2ab…`): used by ep01–ep21. Never modify it.
- **v2** (`base-map/office_base_v2.rbxl`, built from `base-map/upgrade_office_v2.lua` + `office_v2_zones.json`): main map from ep22 on. The v1 `Workspace.OfficeBase` is removed, the world is `Workspace.OfficeV2` (zones `Zone_DevFloor`, `Zone_ConferenceRoom`, `Zone_ServerRoom`, `Zone_Pantry`, a `Shell`, and a `Props` folder). The saved `.rbxl` is the source of truth: it has hand-added props and a skyline window that the script does not build, so the script refuses to run when `Props` exists. `base-map/office_base_v2_detailed.rbxl` is a copy with cast-facing monitors, fill lights, classic-mesh heads and cast accessories; `setup_ep.sh` clones the detailed copy (it falls back to `office_base_v2.rbxl`, then v1). The detailed copy's desks are aligned to the cast slots, so the v2 base is not interchangeable with it for camera framing.

## Episode build

Build, preview, mix and capture commands, the per-episode scaffold and the timing pipeline live in the `roblox-episode-build` skill. Load it before running episode tooling. Non-negotiable here: never change Episode 1's locked files, and never re-render from the archived `staging/packs/ep23-*` … `ep50-*` Roblox `.lua` files.

## Roblox Studio

Studio rules (camera anchors, lighting `pcall`, rig format, place moves, callmeddy framing and cast rigs) are in `formats/roblox_studio/RUNBOOK.md`. Read it before touching a place.

## Media storage (moved to the Pi)

To save local disk, the rendered reel MP4s (55 files, ~1.3 GB, paths preserved) were copied to the Pi at `/data/Work/blox-office/` on 2026-12-28. The copy was checked file by file for path and byte size. The repo clone on the Pi is at `/data/Work/blox-office` (git clone of `pra-labs/blox-office`). Media is gitignored, so it never reaches git. Pull it from the Pi when you need a local file.

## Instagram publishing (Reels)

Workflow and tools live in the `instagram-reels-publish` skill. Never print `shared/tools/ig.env`. Do not post live from this Mac without the user's go-ahead.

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
- Counts change over time, so check `~/yt_queue/queue.json` on OCI for the current totals rather than trusting this file. As of 2026-12-30: 9 public, 88 pending.
- Google's upload limit observed on this channel is about 9 uploads a day. Uploads are private until you publish them; the public job flips one uploaded reel to public every 30 minutes.
- Re-sign-in weekly while the app is in Testing: `~/.roblox-shorts-venv/bin/python shared/tools/youtube_signin.py`, then copy `shared/tools/youtube_token.json` to OCI.
- `shared/tools/youtube_publish.py` is a single-video dry-run-first uploader (used for ep01).
- Never run the live upload or public steps without the user's go-ahead.
