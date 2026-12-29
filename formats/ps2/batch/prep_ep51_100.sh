#!/usr/bin/env bash
# Local prep only (no posting): Kokoro VO, two-pass loudnorm, lower-third captions, mix plan. One low-priority lane.
P=/Users/abhipro/Developer/Github/blox-office/staging/scripts-bank/ps2_ep51_ep100
FF=/opt/homebrew/opt/ffmpeg-full/bin/ffmpeg
PY=~/.roblox-shorts-venv/bin/python
SKILL=~/.claude/skills/ps2-story-shorts/scripts
cd "$P" || exit 1
LO=${1:-51}; HI=${2:-100}
for d in ep*/; do
  e=${d%/}
  n=$(echo "$e" | sed -E "s/^ep([0-9]+).*/\1/"); [ "$n" -lt "$LO" ] || [ "$n" -gt "$HI" ] && continue
  [ -f "$e/captions_stub.ass" ] && [ -f "$e/vo_norm.wav" ] && continue
  ( cd "$e" && nice -n 15 $PY $SKILL/dialogue.py dialogue.json --engine kokoro >/dev/null 2>&1 )
  if [ ! -f "$e/vo.wav" ]; then echo "$e VO_FAILED"; continue; fi
  ( cd "$e" && J=$($FF -hide_banner -i vo.wav -af loudnorm=I=-16:TP=-2:LRA=11:print_format=json -f null - 2>&1 | sed -n '/^{/,/^}/p') && \
    F=$(echo "$J" | $PY -c "import json,sys;m=json.load(sys.stdin);print('loudnorm=I=-16:TP=-2:LRA=11:measured_I=%s:measured_TP=%s:measured_LRA=%s:measured_thresh=%s:offset=%s:linear=true'%(m['input_i'],m['input_tp'],m['input_lra'],m['input_thresh'],m['target_offset']))") && \
    nice -n 15 $FF -hide_banner -loglevel error -y -i vo.wav -af "$F" -ar 24000 vo_norm.wav )
  ( cd "$e" && nice -n 15 $PY ../../../../pipelines/blender/ps2_pilot/_shared/captions_ass.py . --vo vo.wav --timeline timeline.json --out captions_stub.ass >/dev/null 2>&1 )
  echo '[["vo.wav", 0, 1.0]]' > "$e/mix_plan.json"
  echo "$e OK"
done
echo PREP_DONE
