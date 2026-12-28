---
name: audio-captions-mix
description: Check vo_timing.json, vo_norm.wav and captions.ass for a 1080x1920 9:16 episode, then mix VO and SFX onto a capture with audio/mix.sh at -16 LUFS and true peak at or below -2 dBTP, and burn captions with ffmpeg-full. Use after a voiceover change, before a mix, or before burning captions.
---

# audio-captions-mix

## Contract

Inputs (per episode):
- `preview/vo_timing.json`: word timestamps. Source of truth for captions and cues.
- `preview/vo_norm.wav`: produced by `render_preview.py`. `mix.sh` reads it, so rerun the preview after a new voiceover.
- `preview/captions.ass`: `PlayResX: 1080`, `PlayResY: 1920`.
- `audio/mix.sh` plus `audio/cues.csv` (sdet) or `audio/mix_plan.json` (callmeddy). The two formats differ. `mix.sh` reads `cue_file,start_seconds,gain_db`. AGY's `timestamp_sec,sfx_id,beat,note` file is kept as `cues_agy_original.csv`.
- A capture `.mov` or `.mp4` from Studio (Studio window only).

Outputs:
- Mixed MP4 at -16 LUFS integrated, true peak at or below -2 dBTP.
- Captioned final MP4 (ffmpeg-full subtitles filter).

## Steps

1. Schema check:
   ```bash
   ~/.roblox-shorts-venv/bin/python -m json.tool <ep>/preview/vo_timing.json >/dev/null && echo "vo_timing OK"
   rg -n 'PlayResX|PlayResY' <ep>/preview/captions.ass    # expect 1080 and 1920
   ```
2. Mix: `<ep>/audio/mix.sh <capture.mp4> [out.mp4]`. The capture's own audio is discarded.
3. Measure:
   ```bash
   /opt/homebrew/opt/ffmpeg-full/bin/ffmpeg -i <out.mp4> -af loudnorm=print_format=summary -f null - 2>&1 | rg 'Input Integrated|Input True Peak'
   ```
   Target: integrated -16 LUFS, true peak at or below -2 dBTP.
4. Burn captions (set `ShowCaptions=false` in Studio for the take, or they double):
   `/opt/homebrew/opt/ffmpeg-full/bin/ffmpeg -i <mixed.mp4> -vf subtitles=captions.ass -c:a copy <final.mp4>`

## Lower-third safe zone

The repo does not set a `MarginV` value for the caption style. Before a new style, check `MarginV` in `captions.ass` against the platform UI area at the bottom of a 1920-pixel frame. Record the chosen value in the episode `manifest.json`. Do not guess it.

## Guardrails

- Never re-encode `ep01_final.mp4`, or change `vo_norm.wav`, `vo_timing.json`, `captions.ass` or `audio/cues.csv` for ep01. Those are locked.
- Use `/opt/homebrew/opt/ffmpeg-full/bin/ffmpeg` for subtitles. The default `ffmpeg` lacks the filter.
- Trim the capture to the first stable cinematic frame before `mix.sh`.

## Verify

```bash
bash -n episodes/sdet_reels/ep01-friday-deploy/audio/mix.sh && echo "ep01 mix.sh syntax OK"
/opt/homebrew/opt/ffmpeg-full/bin/ffmpeg -version | head -1
```
