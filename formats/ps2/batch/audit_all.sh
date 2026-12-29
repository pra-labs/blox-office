#!/usr/bin/env bash
# Framing audit for ep25-ep50 in two parallel lanes (matches the 2-worker cap). Results: batch/framing_audit.jsonl
cd "$(dirname "$0")/.." || exit 1
: > batch/framing_audit.jsonl
lane() { for ep in "$@"; do python3 batch/audit_framing.py "$ep" >> batch/framing_audit.jsonl 2>/dev/null; done; }
lane ep25 ep27 ep29 ep31 ep33 ep35 ep37 ep39 ep41 ep43 ep45 ep47 ep49 &
lane ep26 ep28 ep30 ep32 ep34 ep36 ep38 ep40 ep42 ep44 ep46 ep48 ep50 &
wait
echo DONE >> batch/framing_audit.jsonl
