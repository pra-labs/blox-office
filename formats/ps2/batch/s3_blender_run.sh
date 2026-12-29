#!/usr/bin/env bash
# S3 blender_roblox: voice + preview prep, then render via render_episode.py. One Blender at a time. Never posts.
REPO=/Users/abhipro/Developer/Github/blox-office; cd "$REPO" || exit 1
PY=~/.roblox-shorts-venv/bin/python; FF=/opt/homebrew/opt/ffmpeg-full/bin/ffmpeg
LOG=pipelines/blender/ps2_pilot/batch/logs/s3_blender.log
for d in staging/scripts-bank/ps2_s2_s5_prep/s3/ep*/; do
  d=${d%/}; n=$(basename "$d" | cut -c1-6)
  b=$($PY -c "import json;print(json.load(open('$d/beats_stub.json')).get('backend'))")
  [ "$b" = blender_roblox ] || continue
  ( cd "$d" && nice -n 10 $PY ~/.claude/skills/ps2-story-shorts/scripts/dialogue.py dialogue.json --engine kokoro >/dev/null 2>&1 ) || { echo "$(date +%H:%M) $n VO_FAILED" >> $LOG; continue; }
  [ -s "$d/vo.wav" ] || { echo "$(date +%H:%M) $n NO_VO" >> $LOG; continue; }
  mkdir -p "$d/preview"
  $FF -hide_banner -loglevel error -y -i "$d/vo.wav" -af loudnorm=I=-16:TP=-2:LRA=11 -ar 24000 "$d/preview/vo_norm.wav"
  $PY - "$d" <<'PY'
import json,sys,re,difflib
d=sys.argv[1]; tl=json.load(open(d+"/timeline.json")); words=[]
for s in tl["shots"]:
    for l in s["lines"]:
        ws=l["text"].split(); t=l["t"]; tot=sum(max(1,len(w)) for w in ws)
        for w in ws:
            dur=l["d"]*max(1,len(w))/tot; words.append({"word":w,"start":round(t,3),"end":round(t+dur,3)}); t+=dur
json.dump({"duration_sec":float(tl.get("end",words[-1]["end"])),"words":words},open(d+"/preview/vo_timing.json","w"))
PY
  $PY pipelines/blender/ps2_pilot/_shared/captions_ass.py "$d" --vo "$d/vo.wav" --timeline "$d/timeline.json" --out "$d/preview/captions.ass" >/dev/null 2>&1
  ( cd pipelines && timeout 3000 blender --background --factory-startup --python blender/render_episode.py -- --pack "$REPO/$d" --render > "$REPO/pipelines/blender/ps2_pilot/batch/logs/s3b_$n.log" 2>&1 )
  echo "$(date +%H:%M) $n render rc=$?" >> $LOG
done
echo S3_BLENDER_DONE >> $LOG
