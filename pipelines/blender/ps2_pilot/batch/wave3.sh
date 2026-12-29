#!/usr/bin/env bash
# Wave 3 (ep51-ep100 render, HOLD_NO_POST): waits for sub-wave B, then two lanes. Renders and encodes only; never posts.
cd "$(dirname "$0")/.." || exit 1
while [ ! -f batch/logs/wave2b.done ]; do sleep 60; done
( for n in $(seq 51 2 99); do batch/render_one.sh ep$n; done ) &
( for n in $(seq 52 2 100); do batch/render_one.sh ep$n; done ) &
wait
echo WAVE3_DONE > batch/logs/wave3.done
