#!/usr/bin/env bash
# Build-check every generated skeleton (no render). Writes one line per episode to batch/skeleton_checks.txt.
cd "$(dirname "$0")/.." || exit 1
: > batch/skeleton_checks.txt
for ep in $(seq -w 26 50); do
  dir="ep$ep"
  [ -f "$dir/story.py" ] || { echo "$dir MISSING" >> batch/skeleton_checks.txt; continue; }
  res=$(cd "$dir" && timeout 900 blender -b --factory-startup -P story.py -- out build 2>&1)
  if echo "$res" | grep -q "CHECK OK"; then st="PASS"; else st="FAIL"; fi
  warn=$(echo "$res" | grep -c "FRAMING WARN")
  err=$(echo "$res" | grep -cE "Traceback|Error:" )
  echo "$dir $st framing_warn=$warn errors=$err" >> batch/skeleton_checks.txt
done
echo DONE >> batch/skeleton_checks.txt
