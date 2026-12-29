#!/usr/bin/env bash
# Render the remaining ep51-ep100 episodes in two lanes. Renders and encodes only; never posts.
cd "$(dirname "$0")/.." || exit 1
L1=$(echo "ep67
ep68
ep69
ep70
ep71
ep72
ep73
ep74
ep75
ep76
ep77
ep78
ep79
ep80
ep81
ep82
ep83
ep84
ep85
ep86
ep87
ep88
ep89
ep90
ep91
ep92
ep93
ep94
ep95
ep96
ep97
ep98
ep99
ep100" | tr ' ' '\n' | awk 'NR%2==1'); L2=$(echo "ep67
ep68
ep69
ep70
ep71
ep72
ep73
ep74
ep75
ep76
ep77
ep78
ep79
ep80
ep81
ep82
ep83
ep84
ep85
ep86
ep87
ep88
ep89
ep90
ep91
ep92
ep93
ep94
ep95
ep96
ep97
ep98
ep99
ep100" | tr ' ' '\n' | awk 'NR%2==0')
( for e in $L1; do batch/render_one.sh $e; done ) &
( for e in $L2; do batch/render_one.sh $e; done ) &
wait
echo WAVE3B_DONE > batch/logs/wave3b.done
