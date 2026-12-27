# Ep01 audio mix

1. Record the scene in OBS (no captions), 9:16, 47 s.
2. Run: `./mix.sh /path/to/obs_capture.mp4 [out.mp4]` (default out: `ep01_final_audio.mp4` in this dir).
3. The script keeps only the video from argv 1. Its own audio track is ignored, so the voice is not doubled.
4. Voice comes from `../preview/vo_norm.wav`. SFX times come from `cues.csv`, which uses `vo_timing.json` word starts.
5. SFX in `sfx/` are generated with ffmpeg on the first run if missing. Delete them to regenerate.
6. Output is two-pass loudnorm to -16 LUFS, TP -2 dBTP, and ends with an ebur128 summary.
7. Burn captions afterwards with `captions.ass` using `/opt/homebrew/opt/ffmpeg-full/bin/ffmpeg`.
