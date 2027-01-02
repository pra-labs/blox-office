#!/bin/sh
set -e
cd "$(dirname "$0")"
FF=/opt/homebrew/opt/ffmpeg-full/bin/ffmpeg
i=0
for t in 2.9 6.9 9.4 14.0 18.4 21.9 24.9 26.4 28.4; do
  $FF -y -v error -i sheet/f_000$i.png -vf "scale=1080:1920,setpts=PTS+$t/TB,ass=captions.ass,scale=360:640" -frames:v 1 sheet/t_$i.png
  i=$((i+1))
done
$FF -y -v error -i sheet/t_%d.png -vf tile=3x3:padding=6:color=white -frames:v 1 contact_sheet.png
