# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

Narrated Roblox office / SDET-humor Shorts (9:16, ~50 s; Ep01 is 47 s), built with the `roblox-story-shorts` skill (`~/.claude/skills/roblox-story-shorts/`; read its `references/gotchas.md` before touching Studio). Free assets only (Creator Store / catalog, no ForgeGUI).

Layout (each folder has a README or INDEX.md manifest):
- `base-map/`: immutable place templates, hashes in `base-map/MANIFEST.json`.
- `genres/<genre>/`: genre contract (format, audio, device, cast). `genres/callmeddy_ai/` holds config and the builder only.
- `shared/`: episode-agnostic Studio scripts, materials, and tools.
- `episodes/<genre>/`: one folder per episode, with `INDEX.md` at the track root.
- `staging/packs/`: AGY staging packs, read-only for us. `staging-packs/` is a compatibility symlink to it.
- `staging/scripts-bank/`: generated script candidates. Untracked.
- `pipelines/roblox/` (Studio runbook), `pipelines/blender/` (Blender/PS2 renderer, ps2_pilot, asset cache rules). `pipelines/_archive/` holds packaged skill zips. Untracked.
- `publish/`: dry-run manifests, queue, receipts. Only its README is versioned.
- `docs/`: architecture and research.

Current state lives in this file, `episodes/*/INDEX.md`, and `STATUS.md` (the autonomous-run log). `README.md` is the ep01–ep13 history.

Track ownership (decided by the user, 2026-12-28):
- **Blender/PS2 owns ep23 onward and cm01 onward.** This is the active render track. Runbook: `pipelines/blender/README.md`.
- **Roblox Studio track is ep01–ep22** (ep01 locked, ep21 paused, ep22 ready for Studio). Runbook: `pipelines/roblox/RUNBOOK.md`.
- **Legacy, archived, not active render targets:** the Roblox `.lua` cinematic files in `staging/packs/ep23-*` … `ep50-*` (pre-pivot), and the cm01 Roblox place `episodes/callmeddy_ai/cm01-evening-rush-token-14/cm01_evening_rush_token_14.rbxl`. Do not render from them. They stay in place for reference.

Repo-local skills live in `.agents/skills/` (see the list in `pipelines/README.md`). The `roblox-*` packs in that folder are external and not versioned.

## Setup

- Voice venv: `~/.roblox-shorts-venv` (Python 3.12 via uv; kokoro-onnx, soundfile, faster-whisper, pillow, PyYAML). Run every Python tool with `~/.roblox-shorts-venv/bin/python`.
- `lune` at `/opt/homebrew/bin/lune` runs the `.luau` tools.
- `/opt/homebrew/opt/ffmpeg-full/bin/ffmpeg` is required for caption burn-in. The default `ffmpeg` lacks the subtitles filter.
- Voiceover script: `~/.claude/skills/roblox-story-shorts/scripts/voiceover.py`.
- Studio: the `Roblox_Studio` MCP.

Second genre: `callmeddy_ai` (clinic/OPD comedy Shorts). Its base is `base-map/clinic_base_v1.rbxl`, and its pilot is `episodes/callmeddy_ai/cm01-evening-rush-token-14/`. cm02–cm15 stay on hold until cm01's framing sign-off. See `episodes/callmeddy_ai/INDEX.md` and `pipelines/roblox/RUNBOOK.md`. Do not touch `genres/sdet_reels/`, `episodes/sdet_reels/` or `base-map/office_base*.rbxl` from callmeddy work.

Episode 1 is **approved and locked**. Do not re-render `ep01_final.mp4` or change `script.md`, `vo_norm.wav`, `vo_timing.json`, `captions.ass` or `audio/cues.csv`.

Git: `main` tracks `origin` (pra-labs/blox-office). Commit with the pra-labs org identity (`pralabs24`; set `user.name` and `user.email` from the local git config, not from this file). `.gitignore` excludes media (`*.mp4`, `*.wav`, `*.png`, `*.mov`), `publish/*` (except its README), `shared/tools/ig.env`, `staging/scripts-bank/`, saved browser dumps under `genres/callmeddy_ai/`, `pipelines/blender/assets/`, `pipelines/_archive/` and external `.agents/skills/roblox-*/`. Only commit when asked.

Two generations of the office exist:
- **v1** (`base-map/office_base.rbxl`, canonical SHA-256 `b5cdd2ab…`): used by ep01–ep21. Never modify it.
- **v2** (`base-map/office_base_v2.rbxl`, built from `base-map/upgrade_office_v2.lua` + `office_v2_zones.json`): main map from ep22 on. The v1 `Workspace.OfficeBase` is removed, the world is `Workspace.OfficeV2` (zones `Zone_DevFloor`, `Zone_ConferenceRoom`, `Zone_ServerRoom`, `Zone_Pantry`, a `Shell`, and a `Props` folder). The saved `.rbxl` is the source of truth: it has hand-added props and a skyline window that the script does not build, so the script refuses to run when `Props` exists. `base-map/office_base_v2_detailed.rbxl` is a copy with cast-facing monitors, fill lights, classic-mesh heads and cast accessories; `setup_ep.sh` clones the detailed copy (it falls back to `office_base_v2.rbxl`, then v1). The detailed copy's desks are aligned to the cast slots, so the v2 base is not interchangeable with it for camera framing.

## Commands

No build, lint or test suite. Verification is by running the scripts, checking their output, and Play mode in Studio. Use the voice venv Python for the tools (it has PyYAML).

```bash
PY=~/.roblox-shorts-venv/bin/python
EP=episodes/sdet_reels/ep01-friday-deploy

# Derive cues.csv, shots.md and Timings.lua from vo_timing.json + beats.json
$PY shared/tools/sync_timings.py $EP            # write
$PY shared/tools/sync_timings.py $EP --check    # compare only; exit 1 on mismatch (Ep01 always exits 1: shots.md is hand-written and Timings.lua was never generated)

# Scaffold a new episode (refuses a duplicate slug or missing base map)
$PY shared/tools/new_episode.py sdet_reels <slug> [--number N]

# Pre-flight gate for any .rbxl (prints Errors/Warnings; expect 0 / 0)
# Before any render of a non-Ep01 episode, run this and the sync_timings --check above (it should exit 0 after the write step).
lune run shared/tools/validate_rbxl.luau <place.rbxl>
# callmeddy places use their own cast (the default is the sdet cast)
lune run shared/tools/validate_rbxl.luau <place.rbxl> --cast Priya,DoctorSahab,Ramesh,Sunita

# callmeddy voiceover (--gap sets the pause between narration lines; cm01 uses 1.0)
$PY ~/.claude/skills/roblox-story-shorts/scripts/voiceover.py episodes/callmeddy_ai/cm01-evening-rush-token-14/script.md --out episodes/callmeddy_ai/cm01-evening-rush-token-14/preview --voice am_michael --names Priya,Sunita,Ramesh --gap 1.0
# callmeddy mix: reads audio/mix_plan.json (not cues.csv), synthesises the three cm01 SFX, loudnorm -16 / TP -2
episodes/callmeddy_ai/cm01-evening-rush-token-14/audio/mix.sh <scene.mp4> [out.mp4]

# Install or replace one LocalScript in StarterPlayerScripts (cinematic or ChairFollow)
lune run shared/tools/inject_cinematic.luau <place.rbxl> <EpXXCinematic.lua> [ScriptName]

# Voiceover (from the skill): writes vo.mp3, vo.wav, vo_timing.json into --out
$PY ~/.claude/skills/roblox-story-shorts/scripts/voiceover.py $EP/script.md --out $EP/preview --names Leo,Mia

# Non-Roblox pre-viz: writes vo_norm.wav, captions.ass, scene_nocaps.mp4, ep01_preview.mp4, preview_sheet.png
$PY $EP/tools/render_preview.py $EP/preview

# Mix VO + SFX onto an OBS capture (-16 LUFS, TP -2); discards the capture's audio
$EP/audio/mix.sh /path/to/obs_capture.mp4 [out.mp4]

# Burn captions (from preview/; only ffmpeg-full has the subtitles filter)
/opt/homebrew/opt/ffmpeg-full/bin/ffmpeg -i <mixed.mp4> -vf subtitles=captions.ass -c:a copy <final.mp4>
```

For the real take, set the Workspace attribute `ShowCaptions=false` (it defaults to true, which doubles the burned-in captions). Trim the capture so the first frame is the first stable cinematic frame, not the countdown slate, before running `mix.sh`.

Record only the Studio window, never the full display: `shared/tools/capture_studio_window.sh <out.mov> [seconds]` (start Play first). It resolves the window ID of the Studio document window (owner name is `Roblox Studio`, with a space) and calls `screencapture -l`. Check one probe frame before trusting a take. Full-display `screencapture` recorded other apps on ep22.

Per-episode scaffold: `bash shared/tools/setup_ep.sh <full-slug>` (e.g. `ep22-pentest-friday-surprise`). It refuses without a staged pack, verifies the v1 base SHA, clones `office_base_v2_detailed.rbxl` (see the base-map note above) to `epNN_<slug>.rbxl`, runs the validator, then injects the episode's `Ep*Cinematic.lua` and, on v2 maps, `ChairFollow`.

Cinematic and cues come from the AGY staging pack, which is read-only for us. Fix camera or script problems in the staging pack, not in the episode copy: re-running `setup_ep.sh` overwrites episode-level edits (this is how the ep23 fixes were lost once). Re-sync `cinematic/*.lua` and `audio/cues.csv` after AGY edits.

AGY's `cues.csv` format (`timestamp_sec,sfx_id,beat,note`) is not what `mix.sh` reads. `mix.sh` needs `cue_file,start_seconds,gain_db` with `sfx/<name>.wav` paths. Keep AGY's original as `cues_agy_original.csv`.

To test part of the cinematic, set `CineStartAt` (VO second) and `Countdown` on Workspace and press Play. `CineSpeed` scales the timeline.

## Timing pipeline

`preview/vo_timing.json` (word timestamps) is the source. For new episodes, write `beats.json` (timed events with SFX) and run `sync_timings.py`; it writes `audio/cues.csv`, `cinematic/shots.md` and `cinematic/Timings.lua`. Episode 1 predates the tool. Its `cues.csv` matches the tool output exactly, but its cinematic still uses hand-copied constants and inlined `CAPS`. If the narration or voiceover changes, re-check:

- `cinematic/Ep01Cinematic.lua`: event constants, inlined `CAPS`, each `shot(t0, ...)`, `END_T`
- `shots.md`: a hand-written design doc; do not let the generator overwrite it
- `END_T = 47.0` in the Lua and `DUR = 47.0` in `render_preview.py`

`mix.sh` reads `preview/vo_norm.wav`, which `render_preview.py` produces, so rerun the preview after a new voiceover. `script.md` narration lives under `## Narration`, with `*word*` marking caption highlights.

## Roblox Studio

Studio rules (camera anchors, lighting `pcall`, rig format, place moves, callmeddy framing and cast rigs) are in `pipelines/roblox/RUNBOOK.md`. Read it before touching a place.

## Instagram publishing (Reels)

- Target account `@cheifbugofficer`. Setup and token handling: `docs/instagram-reels-api.md`. `shared/tools/ig.env` holds the token. Never print it.
- `shared/tools/ig_publish.py <video.mp4> --slot-id <id> --social-file <social_publish.txt>` is dry-run by default. Posting needs `--live --confirm`. Captions come from the `[INSTAGRAM REELS]` block of `social_publish.txt`. Receipts go to `publish/publish-receipts.jsonl`, and a slot with a PUBLISHED or UNKNOWN receipt is refused.
- `shared/tools/ig_schedule.py` (`build`, `run`, `status`) keeps `publish/queue.json`: 3 slots a day in IST (08:00, 13:00, 20:00). It runs from cron on the OCI host, which serves the videos over HTTPS (host name, URL and media path are in the host's local config, not in this repo). Do not post live from this Mac without the user's go-ahead.
