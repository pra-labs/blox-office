#!/usr/bin/env bash
# Finish-only pass for ep51-ep100: frames already rendered -> captions -> loudnorm + burn -> frames removed. Never posts.
cd "$(dirname "$0")/.." || exit 1
for e in "$@"; do
  [ -f "$e/${e}_final.mp4" ] && continue
  [ -f "$e/out/f_0001.png" ] || { echo "$e NO_FRAMES"; continue; }
  ( cd "$e" && ~/.roblox-shorts-venv/bin/python ../_shared/captions_ass.py . >/dev/null 2>&1 && \
    ~/.roblox-shorts-venv/bin/python ../_shared/finish_ps2.py . "${e}_final.mp4" \
      --music /Users/abhipro/.claude/skills/ps2-story-shorts/library/audio/music_deadpan_courtroom.mp3 --size 1080x1920 > "../batch/logs/${e}_finish.log" 2>&1 )
  [ -f "$e/${e}_final.mp4" ] && echo "$e FINISHED" || echo "$e FINISH_FAILED"
done
echo FINISH_DONE
