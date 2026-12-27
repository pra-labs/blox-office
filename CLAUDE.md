# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

Narrated Roblox office / SDET-humor Shorts (9:16, ~50 s; Ep01 is 47 s), built with the `roblox-story-shorts` skill (`~/.claude/skills/roblox-story-shorts/`; read its `references/gotchas.md` before touching Studio). Free assets only (Creator Store / catalog, no ForgeGUI).

Layout: `base-map/` (reusable world), `genres/<genre>/` (format, audio, device, cast), `shared/` (Studio scripts and tools), `episodes/<genre>/epNN-<slug>/` (one folder per episode). `README.md` holds episode status and known issues; `docs/generic-pipeline-and-script-factory.md` holds the pipeline design. Update both when they change.

Episode 1 is **approved and locked**. Do not re-render `ep01_final.mp4` or change `script.md`, `vo_norm.wav`, `vo_timing.json`, `captions.ass` or `audio/cues.csv`.

Git: the repo is initialised, with no commits yet. `.gitignore` excludes media. `scripts-bank/` is untracked.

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

# Voiceover (from the skill): writes vo.mp3, vo.wav, vo_timing.json into --out
$PY ~/.claude/skills/roblox-story-shorts/scripts/voiceover.py $EP/script.md --out $EP/preview --names Leo,Mia

# Non-Roblox pre-viz: writes vo_norm.wav, captions.ass, scene_nocaps.mp4, ep01_preview.mp4, preview_sheet.png
$PY $EP/tools/render_preview.py $EP/preview

# Mix VO + SFX onto an OBS capture (-16 LUFS, TP -2); discards the capture's audio
$EP/audio/mix.sh /path/to/obs_capture.mp4 [out.mp4]

# Burn captions (from preview/; only ffmpeg-full has the subtitles filter)
/opt/homebrew/opt/ffmpeg-full/bin/ffmpeg -i <mixed.mp4> -vf subtitles=captions.ass -c:a copy <final.mp4>
```

For the real take, set the Workspace attribute `ShowCaptions=false` (it defaults to true, which doubles the burned-in captions). Trim the capture so the first frame is the first stable cinematic frame, not the countdown slate, before running `mix.sh`. Make Studio the frontmost window before recording, or the capture records whatever app is in front.

To test part of the cinematic, set `CineStartAt` (VO second) and `Countdown` on Workspace and press Play. `CineSpeed` scales the timeline.

## Timing pipeline

`preview/vo_timing.json` (word timestamps) is the source. For new episodes, write `beats.json` (timed events with SFX) and run `sync_timings.py`; it writes `audio/cues.csv`, `cinematic/shots.md` and `cinematic/Timings.lua`. Episode 1 predates the tool. Its `cues.csv` matches the tool output exactly, but its cinematic still uses hand-copied constants and inlined `CAPS`. If the narration or voiceover changes, re-check:

- `cinematic/Ep01Cinematic.lua`: event constants, inlined `CAPS`, each `shot(t0, ...)`, `END_T`
- `shots.md`: a hand-written design doc; do not let the generator overwrite it
- `END_T = 47.0` in the Lua and `DUR = 47.0` in `render_preview.py`

`mix.sh` reads `preview/vo_norm.wav`, which `render_preview.py` produces, so rerun the preview after a new voiceover. `script.md` narration lives under `## Narration`, with `*word*` marking caption highlights.

## Studio and cinematic

- Places: `base-map/office_base.rbxl` is the reusable office, with no episode content. `episodes/sdet_reels/ep01-friday-deploy/ep01_friday_deploy.rbxl` is base map + cast + counters + cinematic. Both are local only, not published.
- `episodes/sdet_reels/ep01-friday-deploy/cinematic/Ep01Cinematic.lua` is the repo copy of the LocalScript `Ep01Cinematic`. Editing the file does not change the place: apply the same edit through the `Roblox_Studio` MCP and keep both in sync.
- `shared/studio-scripts/BugCounterClient.lua` is the repo copy of the counter LocalScript. Install it as `StarterPlayer.StarterPlayerScripts.BugCounterClient`.
- Moving a place file: `save_place`, `close_place`, move the file, then `open_place` from the new path. Otherwise Studio keeps the old path.
- The cinematic is deterministic: state is a pure function of `t` (voiceover seconds), so any shot can be entered cold. Per-frame state goes in `events(t)`; shot-specific animation and camera go in that `shot`'s `enter` / `update`.
- It expects `Workspace.Cast.{Sam,Leo,Mia,Ravi}` and `Workspace.OfficeBase`, and writes only each cast member's `Bugs` attribute; the overhead `BugCounter` BillboardGui reacts to that. Missing monitor/checkout/login props are created as fallback parts under `Workspace.CineFX`.
- Studio's `screen_capture` / `video_capture` do not draw BillboardGuis. To verify counters, use macOS `screencapture -x` during Play.
