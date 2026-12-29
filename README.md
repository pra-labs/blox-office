# blox-office

Narrated Roblox office / SDET-humor Shorts. Base map is a reusable modern tech office (cubicles, pantry, monitor wall). Built with the `roblox-story-shorts` skill, free assets only.

## Layout

```
base-map/                      immutable bases (v1 office ep01–21, v2 office ep22+, clinic base), MANIFEST.json holds hashes
genres/sdet_reels/             genre contract: genre.yaml (format, audio, device), cast.json
genres/callmeddy_ai/           second genre (clinic Shorts): config, branding, cast, builder (browser dumps are not tracked)
shared/studio-scripts/         episode-agnostic Studio LocalScripts (BugCounterClient, ChairFollow)
shared/tools/                  validators, injectors, setup_ep.sh, sync_timings.py, new_episode.py, Instagram publishers
shared/materials/              PBR material specs
episodes/sdet_reels/           ep01–ep50 folders; INDEX.md is the status table
episodes/callmeddy_ai/         cm01 pilot (cm02–cm15 on hold); INDEX.md
staging/packs/                 AGY staging packs (read-only for us). staging-packs/ is a compatibility symlink.
staging/scripts-bank/          generated script candidates (untracked)
formats/roblox_studio/         Roblox Studio runbook (ep01–ep22, cm01 pilot)
formats/blender_roblox/        Blender renderer and pilots (ep23 onward)
formats/ps2/                   PS2 renderer, batch builder and episodes
pipelines/                     compatibility symlinks to formats/ (local, not committed)
pipelines/_archive/            packaged skill zips (untracked)
publish/                       Instagram queue and receipts (only README is versioned)
docs/                          architecture, pipeline design, research notes
.agents/skills/                repo-local skills (see its README)
```

Current state, setup and commands are in `CLAUDE.md`. Each folder has a README or INDEX.md. This README keeps the ep01 folder notes and the ep02–ep13 history.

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

## Batch status (ep02–ep13, historical)

Written when the v1 base was the only base. Later episodes (ep14 onward, v2 base, callmeddy) are tracked in `CLAUDE.md` and `STATUS.md`.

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

Wave 3 (ep14 onward) is tracked in `STATUS.md`. The canonical v1 SHA-256 is now recorded as `b5cdd2ab…` (see `CLAUDE.md` and `STATUS.md`); the `66fac618…` value from this period is superseded. The base map's 4 `BugCounter` GUIs and `BugCounterClient` are part of the base; each episode copy removes them.

## Tools

See `CLAUDE.md` → Setup.

## Media location

Rendered reel MP4s were moved off the Mac to save space. Copies live on `raspi` under `/data/Work/blox-office/` (paths preserved). See `CLAUDE.md` → Media storage.
