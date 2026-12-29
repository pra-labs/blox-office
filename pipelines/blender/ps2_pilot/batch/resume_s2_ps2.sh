#!/usr/bin/env bash
cd "$(dirname "$0")/.." || exit 1
( for e in ep109 ep113 ep117 ep121 ep128 ep134 ep139 ep145 ; do batch/render_one.sh $e; done ) &
( for e in ep111 ep115 ep119 ep124 ep132 ep136 ep142 ep148 ; do batch/render_one.sh $e; done ) &
wait
echo S2_PS2_DONE > batch/logs/s2_ps2.done
