#!/bin/sh
# 9-tile contact sheet with captions burned at each tile's own time
set -e
cd "$(dirname "$0")"
FF=/opt/homebrew/opt/ffmpeg-full/bin/ffmpeg
i=0
for t in 1.5 5.2 8.4 11.0 14.2 17.5 23.3 25.8 29.3; do
  f=sheet/f_000$i.png
  $FF -y -v error -i $f -vf "scale=1080:1920,setpts=PTS+$t/TB,ass=captions.ass,scale=360:640" -frames:v 1 sheet/t_$i.png
  i=$((i+1))
done
$FF -y -v error -i sheet/t_%d.png -vf tile=3x3:padding=6:color=white -frames:v 1 contact_sheet.png
