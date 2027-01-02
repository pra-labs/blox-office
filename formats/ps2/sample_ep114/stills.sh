#!/bin/sh
# 9 stills (65% through each shot, plus the end) with the lower-third captions burned in
set -e
cd "$(dirname "$0")"
SK=$HOME/.claude/skills/ps2-story-shorts/scripts
FF=/opt/homebrew/opt/ffmpeg-full/bin/ffmpeg
T=$(jq -r '[.shots[] | .t0 + (.t1 - .t0) * 0.65] + [.end - 0.2] | map(.*100|round/100) | join(" ")' timeline.json)
rm -rf out/stills; mkdir -p out/stills
blender -b out/ep114.blend -P $SK/stills.py -- out/stills $T > out/stills.log 2>&1
i=0
for f in $(ls out/stills/*.png); do
  t=$(echo $T | cut -d' ' -f$((i+1)))
  $FF -y -v error -i $f -vf "scale=1080:1920,setpts=PTS+$t/TB,ass=captions_v2.ass,scale=360:640" -frames:v 1 out/stills/c_$i.png
  i=$((i+1))
done
$FF -y -v error -i out/stills/c_%d.png -vf tile=3x3:padding=6:color=white -frames:v 1 out/stills/sheet.png
