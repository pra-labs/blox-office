# blox-office

Narrated Roblox office / SDET-humor Shorts. Base map is a reusable modern tech office (cubicles, pantry, monitor wall). Built with the `roblox-story-shorts` skill, free assets only.

## Layout

```
base-map/                      reusable office world + 4-character cast (Sam, Leo, Mia, Ravi); no episode overlays or cinematics
genres/sdet_reels/             genre contract: genre.yaml (format, audio, device), cast.json
shared/studio-scripts/         versioned Studio client scripts (BugCounterClient.lua)
shared/tools/                  sync_timings.py (beats -> cues/shots/Timings), new_episode.py (scaffold)
episodes/sdet_reels/
  ep01-friday-deploy/          Episode 1 "The Friday Deploy" (approved, locked)
docs/                          generic pipeline and script factory design
scripts-bank/                  generated script candidates and review results
```

Episode 1 folder:
- `script.md` — locked narration, cast, beat sheet
- `beats.json` — timed events; `sync_timings.py` derives `audio/cues.csv` from these
- `ep01_friday_deploy.rbxl` — Studio place (base map + cast + counters + cinematic)
- `cinematic/` — shot list and `Ep01Cinematic.lua` (installed as a LocalScript)
- `audio/` — SFX cues, `mix.sh` (post-OBS mix + loudness), test mix
- `preview/` — placeholder preview (`ep01_preview.mp4`, `preview_sheet.png`, `scene_nocaps.mp4`), voiceover (`vo.mp3`, `vo.wav`, `vo_norm.wav`), word timings, `captions.ass`
- `audio/sfx/`, `audio/test_mix.mp4` — synthesized SFX and test mix
- `ep01_final.mp4` — final approved cut (1080x1920, 60 fps, 47 s, -16 LUFS / -2 dBTP)
- `tools/render_preview.py` — placeholder renderer
- `ep01_friday_deploy.rbxl.lock` — Studio lock file (ignored by Git; present only while Studio has the place open)

`beats.json` drives `audio/cues.csv`. `sync_timings.py --check` exits 1 for Ep01 by design: its `shots.md` is hand-written and `Timings.lua` was never generated.

## Episode 1 status

**Approved & Locked.** `episodes/sdet_reels/ep01-friday-deploy/ep01_final.mp4` is the final cut. Do not re-render it or change `script.md`, `vo_norm.wav`, `vo_timing.json`, `captions.ass` or `audio/cues.csv`.

- [x] Script locked (Sam's shirt updated to blue to match the rig)
- [x] Kokoro-82M voiceover, word timings (`preview/vo_timing.json`)
- [x] Office base map built in Studio, saved as `base-map/office_base.rbxl`
- [x] Cast (Sam, Leo, Mia, Ravi) in `Workspace.Cast`, with shirt/pants colours held through Play. Verified in Studio: all four have a Humanoid. `CastLook` (ServerScriptService) and `BugCounterClient` (StarterPlayerScripts) are also in the base map, and the cast carries 4 `BugCounter` GUIs. The counter device is shared across episodes, but it is still episode-style content, so it is flagged as an open question; no cinematic LocalScript is present.
- [x] Base map props present: Fridge, CoffeeMachine. Absent: Breaker, Espresso. Episodes that need these substitute and log it.
- [x] Overhead counters verified in Play (0 → 1 → 10 → 400, Ravi at 22)
- [x] `Ep01Cinematic.lua` runs the full 47 s timeline in Play with zero console errors
- [x] SFX synthesized; test mix measured at -16.0 LUFS / -2.0 dBTP
- [x] Final cut screen-recorded from Studio Play, reviewed, and approved

## Known issues

- The final video is upscaled from a ~458x814 crop of the Studio viewport, so it is soft.
- Portrait crop: the aerial shot fits all four characters, but close-ups show the back of a head in places.
- Aerial shot: overhead counters can overlap at distance. Fine for close shots.
- Studio's own `screen_capture` and `video_capture` tools don't draw BillboardGuis. Use macOS `screencapture -x` during Play instead.
- The place is local only (not published to Roblox). Publishing is a separate step.
- `mix.sh` still lives in the episode folder; it should move to `shared/tools/`.

## Batch status (ep02–ep13)

Each episode folder has its own place file (`epNN_<slug>.rbxl`, cloned from `base-map/office_base.rbxl`), its own `cinematic/EpNNCinematic.lua`, and `epNN_final.mp4`. Base map is unchanged.

| Episode | Duration | LUFS / TP | Substitutions | Status | Output |
|---|---|---|---|---|---|
| ep02 works-on-my-machine | 50.70 s | -15.9 / -2.3 | none recorded | Done, locked | `episodes/sdet_reels/ep02-works-on-my-machine/ep02_final.mp4` |
| ep03 quick-five-minute-sync | 47.8 s | -15.9 / -2.2 | Ravi entrance omitted (pilot deviation) | Done | `episodes/sdet_reels/ep03-quick-five-minute-sync/ep03_final.mp4` |
| ep04 per-my-last-email | 51.05 s | -16.0 / -2.4 | Breaker prop absent: runtime fallback panel + light under `Workspace.CineFX` | Done | `episodes/sdet_reels/ep04-per-my-last-email/ep04_final.mp4` |
| ep05 two-thousand-line-lgtm | 52.6 s | -16.0 / -2.3 | none recorded | Done | `episodes/sdet_reels/ep05-two-thousand-line-lgtm/ep05_final.mp4` |
| ep06 the-espresso-jam | 51.83 s | -16.0 / -2.3 | Espresso machine absent: base-map `CoffeeMachine` stands in | Done | `episodes/sdet_reels/ep06-the-espresso-jam/ep06_final.mp4` |
| ep07 scope-creep-tower | 47.48 s | -16.0 / -2.3 | none recorded | Done | `episodes/sdet_reels/ep07-scope-creep-tower/ep07_final.mp4` |
| ep08 hot-mic-status-orb | 49.23 s | -15.9 / -2.3 | none recorded | Done | `episodes/sdet_reels/ep08-hot-mic-status-orb/ep08_final.mp4` |
| ep09 hundred-percent-coverage-lie | 53.05 s | -15.9 / -2.3 | none recorded | Done | `episodes/sdet_reels/ep09-hundred-percent-coverage-lie/ep09_final.mp4` |
| ep10 flaky-test-roulette | 49.75 s | -15.9 / -2.6 | none recorded | Done | `episodes/sdet_reels/ep10-flaky-test-roulette/ep10_final.mp4` |
| ep11 skipped-test-timebomb | 50.63 s | -15.9 / -2.5 | none recorded | Done | `episodes/sdet_reels/ep11-skipped-test-timebomb/ep11_final.mp4` |
| ep12 mocking-everything | 51.68 s | -16.0 / -2.2 | none recorded; end-card hold clipped about 0.3 s by capture length | Done | `episodes/sdet_reels/ep12-mocking-everything/ep12_final.mp4` |
| ep13 silent-catch-block | 54.22 s | -16.0 / -2.7 | none recorded | Done | `episodes/sdet_reels/ep13-silent-catch-block/ep13_final.mp4` |

Wave 3 (ep14–ep19) is not started. The packs are present, but the ep14 clone failed the base-map hash check (`b5cdd2ab`, not the recorded `66fac618`), so the build stopped. See the open question below.

Open questions:
- Base-map hash: `base-map/office_base.rbxl` now hashes to `b5cdd2ab…` (sha256). The Wave 2 clones were recorded as `66fac618…`. The file's mtime predates this batch, so either the recorded value was wrong or the file changed. Confirm which one is the reference before Wave 3.
- The base map contains 4 `BugCounter` GUIs and `BugCounterClient` (plus `CastLook`). Each episode copy removes them, but the base map itself is unchanged.

## Tools

- Studio: Roblox Studio with the `Roblox_Studio` MCP (project scope, `blox-office`)
- Voice venv: `~/.roblox-shorts-venv` (Python 3.12 via uv; kokoro-onnx, soundfile, faster-whisper, pillow, PyYAML)
- ffmpeg with captions/loudness: `/opt/homebrew/opt/ffmpeg-full/bin/ffmpeg`
- Git: repo initialised; media (`*.mp4`, `*.wav`, `*.mp3`, `*.mov`, `*.png`) is ignored by `.gitignore`
