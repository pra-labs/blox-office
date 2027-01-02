#!/bin/sh
# full render -> loop blend -> captions -> audio/mix.sh (two-pass loudnorm). frames/ is kept until verified.
set -e
cd "$(dirname "$0")"
FF=/opt/homebrew/opt/ffmpeg-full/bin/ffmpeg
blender -b --factory-startup --python-exit-code 1 --python scene.py > render.log 2>&1
test "$(ls frames/f_*.png | wc -l)" -eq 900
~/.roblox-shorts-venv/bin/python - <<'PY'
from PIL import Image
first = Image.open("frames/f_0000.png").convert("RGB")
for i in range(885, 900):  # dissolve counterweight and crates back into the opening shot
    p = f"frames/f_{i:04d}.png"
    Image.blend(Image.open(p).convert("RGB"), first, (i - 884) / 15).save(p)
PY
~/.roblox-shorts-venv/bin/python sfx.py
$FF -y -v error -framerate 30 -i frames/f_%04d.png -vf ass=captions.ass -c:v libx264 -preset slow -crf 18 -pix_fmt yuv420p -t 30 silent.mp4
bash audio/mix.sh silent.mp4 "$PWD/sample_f5_counterweight_v2.mp4"
rm silent.mp4
echo BUILD OK
