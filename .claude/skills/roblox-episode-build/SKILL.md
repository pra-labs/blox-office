---
name: roblox-episode-build
description: Build, preview, mix and check a Roblox office/callmeddy episode. Covers the timing sync, validator, voiceover, preview render, Studio capture, audio mix, caption burn-in, per-episode scaffold and the timing pipeline. Use when running any episode tooling or preparing a take.
---

# Episode build commands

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

Per-episode scaffold: `bash shared/tools/setup_ep.sh <full-slug>` (e.g. `ep22-pentest-friday-surprise`). It refuses without a staged pack, verifies the v1 base SHA, clones `office_base_v2_detailed.rbxl` (see the base-map note in CLAUDE.md) to `epNN_<slug>.rbxl`, runs the validator, then injects the episode's `Ep*Cinematic.lua` and, on v2 maps, `ChairFollow`.

Cinematic and cues come from the AGY staging pack, which is read-only for us. Fix camera or script problems in the staging pack, not in the episode copy: re-running `setup_ep.sh` overwrites episode-level edits (this is how the ep23 fixes were lost once). Re-sync `cinematic/*.lua` and `audio/cues.csv` after AGY edits.

AGY's `cues.csv` format (`timestamp_sec,sfx_id,beat,note`) is not what `mix.sh` reads. `mix.sh` needs `cue_file,start_seconds,gain_db` with `sfx/<name>.wav` paths. Keep AGY's original as `cues_agy_original.csv`.

To test part of the cinematic, set `CineStartAt` (VO second) and `Countdown` on Workspace and press Play. `CineSpeed` scales the timeline.

## Timing pipeline

`preview/vo_timing.json` (word timestamps) is the source. For new episodes, write `beats.json` (timed events with SFX) and run `sync_timings.py`; it writes `audio/cues.csv`, `cinematic/shots.md` and `cinematic/Timings.lua`. Episode 1 predates the tool. Its `cues.csv` matches the tool output exactly, but its cinematic still uses hand-copied constants and inlined `CAPS`. If the narration or voiceover changes, re-check:

- `cinematic/Ep01Cinematic.lua`: event constants, inlined `CAPS`, each `shot(t0, ...)`, `END_T`
- `shots.md`: a hand-written design doc; do not let the generator overwrite it
- `END_T = 47.0` in the Lua and `DUR = 47.0` in `render_preview.py`

`mix.sh` reads `preview/vo_norm.wav`, which `render_preview.py` produces, so rerun the preview after a new voiceover. `script.md` narration lives under `## Narration`, with `*word*` marking caption highlights.
