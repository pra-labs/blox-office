#!/usr/bin/env bash
# Synthesizes tick_warn.wav and glitch_snap.wav (48 kHz mono s16, peak -10 dBFS). *.wav is gitignored, so this is the source.
set -euo pipefail
cd "$(dirname "$0")"
FF=/opt/homebrew/opt/ffmpeg-full/bin/ffmpeg
synth() { # name lavfi_source filter
  [ -f "$1" ] && return
  local tmp peak; tmp=$(mktemp -t sfx).wav
  "$FF" -hide_banner -loglevel error -y -f lavfi -i "$2" -af "$3" -ar 48000 -ac 1 -c:a pcm_f32le "$tmp"
  peak=$("$FF" -hide_banner -i "$tmp" -af volumedetect -f null - 2>&1 | awk '/max_volume/{print $(NF-1)}')
  "$FF" -hide_banner -loglevel error -y -i "$tmp" -af "volume=$(python3 -c "print(-10-($peak))")dB" -c:a pcm_s16le "$1"
  rm -f "$tmp"
}
# two short warning blips
synth tick_warn.wav "aevalsrc=sin(2*PI*1500*t)*(lt(t\,0.05)+gt(t\,0.09)*lt(t\,0.14)):s=48000:d=0.16" "afade=t=in:d=0.003,afade=t=out:st=0.125:d=0.015"
# stuttering bit-crushed noise burst
synth glitch_snap.wav "anoisesrc=color=white:d=0.25:s=48000:seed=7" "volume=0.3,acrusher=bits=4:samples=12:mix=1,tremolo=f=28:d=1,highpass=f=300,afade=t=out:st=0.12:d=0.13"
