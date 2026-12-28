#!/usr/bin/env bash
# Wave 1 (ep26-ep31): two lanes, one Blender worker each.
cd "$(dirname "$0")/.." || exit 1
( for e in ep26 ep28 ep30; do batch/render_one.sh $e; done ) &
( for e in ep27 ep29 ep31; do batch/render_one.sh $e; done ) &
wait
echo WAVE1_DONE > batch/logs/wave1.done
