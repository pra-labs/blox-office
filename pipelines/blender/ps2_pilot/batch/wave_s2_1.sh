#!/usr/bin/env bash
# S2 Wave 1 (6 episodes, two lanes). Renders and encodes only; never posts. Writes batch/logs/s2_wave1.done when finished.
cd "$(dirname "$0")/.." || exit 1
( for e in ep101 ep103 ep105; do batch/render_one.sh $e; done ) &
( for e in ep102 ep104 ep106; do batch/render_one.sh $e; done ) &
wait
echo S2_WAVE1_DONE > batch/logs/s2_wave1.done
