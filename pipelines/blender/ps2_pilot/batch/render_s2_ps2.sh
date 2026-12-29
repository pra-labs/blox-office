#!/usr/bin/env bash
# Render all S2 ps2_reels episodes with the new zone/cast/lens wiring. Two lanes. Renders and encodes only; never posts.
cd "$(dirname "$0")/.." || exit 1
( for e in ep101 ep105 ep109 ep113 ep117 ep121 ep128 ep134 ep139 ep145 ; do batch/render_one.sh $e; done ) &
( for e in ep103 ep107 ep111 ep115 ep119 ep124 ep132 ep136 ep142 ep148 ; do batch/render_one.sh $e; done ) &
wait
echo S2_PS2_DONE > batch/logs/s2_ps2.done
