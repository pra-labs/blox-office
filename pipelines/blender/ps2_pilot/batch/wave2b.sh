#!/usr/bin/env bash
# Wave 2, sub-wave B (ep40-ep50): two lanes, one Blender worker each.
cd "$(dirname "$0")/.." || exit 1
( for e in ep40 ep42 ep44 ep46 ep48 ep50; do batch/render_one.sh $e; done ) &
( for e in ep41 ep43 ep45 ep47 ep49; do batch/render_one.sh $e; done ) &
wait
echo WAVE2B_DONE > batch/logs/wave2b.done
