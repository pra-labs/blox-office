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
- `formats/PLAYBOOK.md` is the brand-neutral short-form production playbook, mapped to this repo.
- Stages, in order: script and beats → timings (`shared/tools/sync_timings.py` writes `audio/cues.csv`) → voiceover (`roblox-story-shorts` skill) → render (Blender via `formats/blender_roblox/render_episode.py`, PS2 via `formats/ps2/batch/`, or Roblox Studio) → captions (`captions.ass`) → loudness-normalised mix → final MP4 (`*_final.mp4`) → OCI upload queue or Instagram publishing.
- Instagram: OCI cron → `shared/tools/ig_batch_post.py` (OCI only, not in this clone; next slot from `publish/ig_batch.json`, also OCI only; caption from `publish/captions/<slot>.txt`) → `shared/tools/ig_publish.py --live --confirm` (container, status poll, media_publish) → an entry in `publish/publish-receipts.jsonl`.

## Checks

There is no build, lint or test suite (no `package.json`, `pyproject.toml` or `Makefile`). Useful checks:
- Compile the renderer: `~/.roblox-shorts-venv/bin/python -m py_compile formats/blender_roblox/render_episode.py`
- Base map unchanged: `shasum -a 256 base-map/office_base.rbxl` must start `b5cdd2ab`.
- Timing check: `shared/tools/sync_timings.py episodes/sdet_reels/ep01-friday-deploy --check` exits 1 for ep01 by design.
- Queue file is valid JSON (on OCI): `python3 -m json.tool ~/yt_queue/queue.json > /dev/null`.

Build and render commands (there is no separate build step; these are the entry points, all present in the repo):
- PS2 episode: `python3 formats/ps2/batch/build_season.py <s2|s3|s4|s5> <epNNN>`, then `formats/ps2/batch/render_one.sh <epNNN>` (log: `formats/ps2/batch/logs/<epNNN>.log`).
- Blender/Roblox pack: `formats/blender_roblox/render_episode.py --pack <pack>` with `--sheet` (9-tile contact sheet only) or `--render` (full PNG sequence, encode, mix, captions).
- Episode timings: `shared/tools/sync_timings.py <episode_dir>` writes `audio/cues.csv`, `cinematic/shots.md`, `cinematic/Timings.lua`; add `--check` to compare without writing.
- Instagram: `shared/tools/ig_publish.py <video> --slot-id <id>` is a dry run unless both `--live --confirm` are given, and live runs happen on OCI only.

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

- Live posting runs on OCI only, from the OCI crontab entry that runs `shared/tools/ig_batch_post.py` (not in this clone; flock-wrapped, lock `publish/ig_batch.lock`, log `publish/run.log`). Do not run `ig_publish.py --live` or `ig_schedule.py run` from this Mac.
- Posting cadence is set by that cron entry, not by this file. For current schedule and batch state, read the OCI crontab, `publish/ig_batch.json` and `publish/publish-receipts.jsonl`. Trust the receipts over the batch file's status.
- Receipts are append-only. `ig_publish.py` refuses a slot with a PUBLISHED or UNKNOWN receipt. Backfills use `slot_id` `backfill-<media_id>` and a `note`.
- To stop posting, remove the cron line that contains `ig_batch_post`. Do not start a fast loop.
- Published Reels cannot be caption-edited through the Graph API (`POST /{media_id}?caption=` returns `(#3) Unknown method`). Fix captions before a slot posts.
- Captions must not name `@BloxOffice24`; the account username is `cheifbugofficer`. Tag only tools that were used to make the video. Pre-approval caption backups live in `publish/captions/pre-approved-backup-*` (not present in this clone; `publish/` is gitignored apart from its README).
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

## Audio & Voice Casting Spec

Canonical rules (decided 2027-01-02). Format docs link here. Kokoro is the TTS engine.

### Which voice
- **PS2 (`ps2_reels`): the voice follows the on-screen body archetype**, whatever the speaker's name. `young_woman` `af_heart`, `skater_guy` `am_michael`, `jersey_guy` `am_onyx`, `boss` `am_adam`, `mom` `af_sarah`, `office_guy` `am_puck`, `cop` `am_fenrir`, `businesswoman` `af_bella`, `old_man` `bm_george`, `grandma` `bf_emma`. A guest never reuses an anchor voice in the same episode. Source: `~/.claude/skills/ps2-story-shorts/library/library.json`.
- **Blender and Roblox (`blender_roblox`, `roblox_studio`): the voice follows the named character.** Leo `am_puck`, Mia `af_bella`, Sam `bm_daniel`, Ravi `am_fenrir`. Planned style-test trio: Alex `am_michael`, Maya `af_heart`, Owen `bm_george`.
- **CallMeddy (`callmeddy_ai`, Hinglish, `lang: hi`):** Priya `hf_alpha`, DoctorSahab (dialogue alias `SAHAB`) `hm_omega`, Ramesh `hm_psi`, Sunita `hf_beta`. Not yet auditioned for pronunciation.
- Rendered episodes stay as they are. Season-bank inputs stay read-only: apply overrides at build time.

### Not applied yet
- `genre.yaml`, `cast.json` and pack `dialogue.json` still carry the old voices, and no build script applies the named-character table. Do it before voicing a Blender pack: 19 already-rendered packs used PS2 archetype voices on the fixed bodies.
- `dialogue.py` (ps2-story-shorts skill) hardcodes `en-us` and speed 1.0, so `lang: hi` and per-speaker speed have no effect.
- Roblox ep01-22 are narrated by `am_michael` (Leo's quoted line in ep01: `am_onyx`). That is the existing cut, not the table above.

### VoiceStudio and clones
- Two voice clones without recorded consent were deleted on 2027-01-02. Use no cloned voice unless consent is recorded.
- Other profiles (Hindi Narrator, boc-deadpan-hr and so on) are fallback or reference only. Hindi Narrator is a female design, so not for DoctorSahab.

### SFX and mixing
- Canonical SFX: `shared/sfx/`. WAVs are gitignored. `shared/sfx/synth_ps2_sfx.sh` recreates only `tick_warn` and `glitch_snap`. `pop_ui`, `alarm_rise`, `impact_punch`, `alert_ping`, `whoosh_in` and `end_card_sting` have no generator there: copy them from an episode's `audio/sfx/` on a fresh machine.
- PS2 finishes (`formats/ps2/_shared/finish_ps2.py`) add the `mix_plan.json` cues at the named shot's start in `timeline.json`, and stop if a cue's WAV is missing. Blender mixes only through an episode's own `audio/mix.sh`.
- VO target: -16.0 LUFS, -2.0 dBTP, 48 kHz mono `pcm_s16le`, each speaker normalised on its own. Current builders normalise the whole VO track, and `s3_blender_run.sh` still writes 24 kHz.

Casting detail and the audition list are in `audio_audit/voice_casting/` (local, gitignored).

## YouTube uploads (Blox Office channel)

- The uploader and the 30-minute public job run on OCI only, from `~/yt_queue/` (`yt_queue_upload.py`, `yt_queue_publish.py`, `queue.json`, logs under `~/yt_queue/logs/`). Credentials live in `~/.config/blox-office/youtube/` on OCI (`client_secret.json`, `token.json`); locally, `shared/tools/youtube_*.json` (gitignored).
- Counts change over time, so check `~/yt_queue/queue.json` on OCI for the current totals rather than trusting this file. As of 2026-12-30: 9 public, 87 pending.
- Google's upload limit observed on this channel is about 9 uploads a day. Uploads are private until you publish them; the public job flips one uploaded reel to public every 30 minutes.
- Re-sign-in weekly while the app is in Testing: `~/.roblox-shorts-venv/bin/python shared/tools/youtube_signin.py`, then copy `shared/tools/youtube_token.json` to OCI.
- `shared/tools/youtube_publish.py` is a single-video dry-run-first uploader (used for ep01).
- Never run the live upload or public steps without the user's go-ahead.
