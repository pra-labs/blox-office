#!/usr/bin/env bash
# Wave 2, sub-wave A (ep32-ep39): two lanes, one Blender worker each.
cd "$(dirname "$0")/.." || exit 1
( for e in ep32 ep34 ep36 ep38; do batch/render_one.sh $e; done ) &
( for e in ep33 ep35 ep37 ep39; do batch/render_one.sh $e; done ) &
wait
echo WAVE2A_DONE > batch/logs/wave2a.done
