#!/usr/bin/env bash
# Render one ps2 episode end to end on this Mac: frames -> ASS captions -> loudnorm + burn -> QA strip -> frames removed.
# usage: batch/render_one.sh epNN          (log: batch/logs/epNN.log)
set -u
EP="$1"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
LOG="$ROOT/batch/logs/$EP.log"
mkdir -p "$ROOT/batch/logs"
cd "$ROOT/$EP" || exit 1
START=$(date +%s)
{
  echo "== $EP start $(date +%H:%M:%S)"
  blender -b --factory-startup -P story.py -- out final 2>&1 | grep -E 'CHECK|FRAMING|Traceback|RENDER DONE|Error:' | grep -v 'Shadow buffer'
  if [ ! -f out/f_0001.png ]; then echo "$EP RENDER_FAILED"; exit 1; fi
  ~/.roblox-shorts-venv/bin/python ../_shared/captions_ass.py . 2>&1 | tail -1
  ~/.roblox-shorts-venv/bin/python ../_shared/finish_ps2.py . "${EP}_final.mp4" \
     --music /Users/abhipro/.claude/skills/ps2-story-shorts/library/audio/music_deadpan_courtroom.mp3 --size 1080x1920 2>&1 | tail -4
  END=$(date +%s)
  echo "== $EP done in $(( (END-START)/60 )) min"
} > "$LOG" 2>&1
