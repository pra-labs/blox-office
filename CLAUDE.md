# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

Narrated Roblox office / SDET-humor Shorts (9:16, ~50 s; Ep01 is 47 s), built with the `roblox-story-shorts` skill (`~/.claude/skills/roblox-story-shorts/`; read its `references/gotchas.md` before touching Studio). Free assets only (Creator Store / catalog, no ForgeGUI).

Layout: `base-map/` (reusable world), `genres/<genre>/` (format, audio, device, cast), `shared/` (Studio scripts and tools), `episodes/<genre>/epNN-<slug>/` (one folder per episode). `README.md` holds episode status and known issues; `docs/generic-pipeline-and-script-factory.md` holds the pipeline design. Update both when they change.

Second genre: `callmeddy_ai` (clinic/OPD comedy Shorts). Its base is `base-map/clinic_base_v1.rbxl`, and its pilot is `episodes/callmeddy_ai/cm01-evening-rush-token-14/`. cm02–cm15 stay on hold until cm01's framing sign-off. See the callmeddy section below. Do not touch `genres/sdet_reels/`, `episodes/sdet_reels/` or `base-map/office_base*.rbxl` from callmeddy work.

Episode 1 is **approved and locked**. Do not re-render `ep01_final.mp4` or change `script.md`, `vo_norm.wav`, `vo_timing.json`, `captions.ass` or `audio/cues.csv`.

Git: `main` tracks `origin` (pra-labs/blox-office). Commit as `pralabs24 <pralabs24@gmail.com>` (`git -c user.name=... -c user.email=...`). `.gitignore` excludes media (`*.mp4`, `*.wav`, `*.png`, `*.mov`), `publish/`, `shared/tools/ig.env` and `scripts-bank/`. Only commit when asked.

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

## Studio and cinematic

- Places: `base-map/office_base.rbxl` (v1) and `base-map/office_base_v2.rbxl` (v2) hold no episode content. `episodes/sdet_reels/ep01-friday-deploy/ep01_friday_deploy.rbxl` is v1 base + cast + counters + cinematic. All place files are local only, not published.
- Never save a Roblox built-in template (`list_place` source `templates`). Studio shows a save prompt for unsaved templates; close without saving.
- v2 cast: the R15 rigs have no `Motor6D` joints. They use `AnimationConstraint` joints with `Attachment0`/`Attachment1`, which is the current R15 format. `HumanoidRootPart` is anchored. Rebuild a rig with `Players:CreateHumanoidModelFromDescription(HumanoidDescription.new(), R15)`, copy body colors, add a Head `face` Decal, and keep the names `Sam`, `Leo`, `Mia`, `Ravi`.
- Lighting: `Lighting.Technology = Future` fails from scripts with "lacking capability RobloxScript". Guard it with `pcall`. Studio has also migrated some places from Compatibility to Voxel lighting and added a `ColorGrading` child. Scripts cannot read `Technology` at all, so the `Future` line does nothing on a migrated place.
- Camera anchors: check each shot's start and end position with `workspace:Raycast` toward its target. A prop in the line makes the shot wrong (ep22 shots 04 and 07 were fixed this way).
- Free Creator Store models are community uploads and may contain scripts. Inspect them before inserting.
- `episodes/sdet_reels/ep01-friday-deploy/cinematic/Ep01Cinematic.lua` is the repo copy of the LocalScript `Ep01Cinematic`. Editing the file does not change the place: apply the same edit through the `Roblox_Studio` MCP and keep both in sync.
- `shared/studio-scripts/BugCounterClient.lua` is the repo copy of the counter LocalScript. Install it as `StarterPlayer.StarterPlayerScripts.BugCounterClient`.
- `shared/studio-scripts/ChairFollow.client.lua` keeps a chair under each seated cast member and slides it aside when they stand. It claims a chair on first sit, because the cinematic places the cast after the script starts. Install it as `StarterPlayer.StarterPlayerScripts.ChairFollow` on v2 maps (`setup_ep.sh` does this).
- Sam and Leo sit at yaw 0 on the dev floor and face -Z, so a shot from +Z shows their backs. Frame them from the monitor side (e.g. Leo from `(12.5, 5.4, -8.8)`) or change the `put(...)` yaw to 180.
- Moving a place file: `save_place`, `close_place`, move the file, then `open_place` from the new path. Otherwise Studio keeps the old path.
- The cinematic is deterministic: state is a pure function of `t` (voiceover seconds), so any shot can be entered cold. Per-frame state goes in `events(t)`; shot-specific animation and camera go in that `shot`'s `enter` / `update`.
- It expects `Workspace.Cast.{Sam,Leo,Mia,Ravi}` and the office root (`Workspace.OfficeBase` on v1, `Workspace.OfficeV2` on v2), and writes only each cast member's `Bugs` attribute; the overhead `BugCounter` BillboardGui reacts to that. Missing monitor/checkout/login props are created as fallback parts under `Workspace.CineFX`.
- Studio's `screen_capture` / `video_capture` do not draw BillboardGuis. To verify counters, record the Studio window with `shared/tools/capture_studio_window.sh` during Play (it captures BillboardGuis; `screen_capture` does not).

## callmeddy_ai (clinic Shorts)

- Places: `base-map/clinic_base_v1.rbxl` is Studio-authored and hand-edited. `genres/callmeddy_ai/build_clinic_base.luau` no longer reproduces it, so do not regenerate the base from that script without reconciling the two. Episode places are clones of the base (`cp`, then `inject_cinematic.luau`, then validate). Cast names are `Priya`, `DoctorSahab`, `Ramesh` and `Sunita`.
- Cast rigs: rebuild with `Players:CreateHumanoidModelFromDescription(HumanoidDescription.new(), R15)`, parent the rig, then set colours. `MeshPart.Color` does not survive a save/reload, so set `BodyColors` (`TorsoColor3`, `LeftArmColor3`, `LeftLegColor3`, and so on) and check the value after reopening. Remove the `Animate` LocalScript from non-player rigs.
- SurfaceGuis: set `SizingMode = PixelsPerStud` with `PixelsPerStud = 50` on every branded or text GUI. Without it the text stretches on wide parts.
- Token board: the base ships TextLabels in `TokenBoardGui`, `TokenBadgeGui` and `StatusBannerGui`. Update their text in place, not by adding new labels.
- Spawn: the base `SpawnLocation` sits outside the room at `(0, 0.5, 40)`, with a hidden `SpawnPad` under it. Otherwise the default avatar spawns at the camera start and blocks the shot.
- Framing: Studio's Client capture is landscape. The 9:16 check is a centre crop, which is correct because FieldOfView is vertical. The room has no front wall, so shots toward +z show sky. Shots from +z also show a cast member's back. Verify each shot with a capture before signing off.
- Testing a shot: set `CineStartAt` to the shot's midpoint on Workspace in Edit, press Play, capture the Client view, then stop. Clear the attribute before saving.
- Staging: `genres/callmeddy_ai/` holds saved web HTML and JS from the source sites. Do not commit it.
- Studio tooling: `close_place` can time out on a save prompt. Dismiss it without saving, then retry. `open_place` returns a new `studio_id`, so call `list_roblox_studios` when a call fails with "not connected".
- Open: cm01 framing sign-off (shot 4 needs a front-facing camera; shot 1 has a cast member in the lower foreground).

## Instagram publishing (Reels)

- Target account `@cheifbugofficer`. Setup and token handling: `docs/instagram-reels-api.md`. `shared/tools/ig.env` holds the token. Never print it.
- `shared/tools/ig_publish.py <episode>` is dry-run by default. Posting needs `--live --confirm`. Captions come from the `[INSTAGRAM REELS]` block of `social_publish.txt`. Receipts go to `publish/publish-receipts.jsonl`, and a slot with a PUBLISHED or UNKNOWN receipt is refused.
- `shared/tools/ig_schedule.py` (`build`, `run`, `status`) keeps `publish/queue.json`: 3 slots a day in IST (08:00, 13:00, 20:00). It runs from cron on the OCI host `oci-pralabs-arm`, which serves the videos over HTTPS (URL in the host's config, not this file). Do not post live from this Mac without the user's go-ahead.
