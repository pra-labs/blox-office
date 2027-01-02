#!/bin/sh
# frames -> lower-third captions -> two-pass loudnorm (finish_ps2.py removes the frames)
set -e
cd "$(dirname "$0")"
PY=$HOME/.roblox-shorts-venv/bin/python
SHARED=../../../pipelines/blender/ps2_pilot/_shared
blender -b --factory-startup -P story.py -- out final > out/render.log 2>&1
N=$(jq '.end * 30 | floor' timeline.json)
test "$(ls out/f_*.png | wc -l)" -ge "$N"
cp captions_v2.ass captions.ass
$PY vo_timing.py
$PY -B $SHARED/finish_ps2.py . sdet_reels_sample.mp4 --size 1080x1920 --music "$HOME/.claude/skills/ps2-story-shorts/library/audio/music_deadpan_courtroom.mp3"
mv sdet_reels_sample_qa_strip.png final_qa_strip.png
echo BUILD OK
