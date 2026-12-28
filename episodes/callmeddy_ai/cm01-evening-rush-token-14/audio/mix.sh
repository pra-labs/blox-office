#!/usr/bin/env bash
# Usage: mix.sh <scene_video> [output.mp4]
# Synthesizes the cm01 SFX (phone_ring_triple, token_chime, whatsapp_ping), places them at the
# times/gains in audio/mix_plan.json over preview/vo_norm.wav, then two-pass loudnorm
# (-16 LUFS, TP -2 dBTP) and muxes onto the scene video (scene audio is discarded).
set -euo pipefail

FF=/opt/homebrew/opt/ffmpeg-full/bin/ffmpeg
FFPROBE=/opt/homebrew/opt/ffmpeg-full/bin/ffprobe
[ -x "$FF" ] || FF=ffmpeg
[ -x "$FFPROBE" ] || FFPROBE=ffprobe

AUDIO_DIR="$(cd "$(dirname "$0")" && pwd)"
EP_DIR="$(cd "$AUDIO_DIR/.." && pwd)"
SFX_DIR="$AUDIO_DIR/sfx"
PLAN="$AUDIO_DIR/mix_plan.json"
VO="$EP_DIR/preview/vo_norm.wav"

SCENE_IN="${1:?usage: mix.sh <scene_video> [output.mp4]}"
SCENE="$(cd "$(dirname "$SCENE_IN")" && pwd)/$(basename "$SCENE_IN")"
OUT="${2:-$AUDIO_DIR/cm01_final_audio.mp4}"

TMP="$(mktemp -d "${TMPDIR:-/tmp}/cm01mix.XXXXXX")"
trap 'rm -rf "$TMP"' EXIT
mkdir -p "$SFX_DIR"

# Scale a wav so its peak lands at target dBFS (mono 48 kHz pcm_s16le out).
peak_norm() {
  local in=$1 out=$2 target=$3 maxv gain
  maxv=$("$FF" -hide_banner -i "$in" -af volumedetect -f null - 2>&1 | awk '/max_volume/{print $(NF-1)}')
  gain=$(python3 -c "print(round($target-($maxv),2))")
  "$FF" -hide_banner -loglevel error -y -i "$in" -af "volume=${gain}dB" -ar 48000 -ac 1 -c:a pcm_s16le "$out"
}

# synth <name> <lavfi_source> <filter_chain>  (only when missing, so re-runs are cheap)
synth() {
  local name=$1 src=$2 af=$3 raw="$TMP/raw_$1"
  [ -f "$SFX_DIR/$name" ] && return 0
  "$FF" -hide_banner -loglevel error -y -f lavfi -i "$src" -af "$af" -ar 48000 -c:a pcm_f32le "$raw"
  peak_norm "$raw" "$SFX_DIR/$name" -10
}

# Desk phone: two-tone triple ring (0.35s on / 0.15s off, 2.2s total).
synth phone_ring_triple.wav \
  "aevalsrc=0.5*(sin(2*PI*440*t)+sin(2*PI*480*t))*lt(mod(t\,0.5)\,0.35)*lt(t\,2.2):s=48000:d=2.2" \
  "afade=t=out:st=2.0:d=0.2"
# Token board: two-note ding on the 13 -> 14 jump.
synth token_chime.wav \
  "aevalsrc=(sin(2*PI*1319*t)+0.5*sin(2*PI*1976*t))*exp(-5*t):s=48000:d=0.8" \
  "afade=t=in:st=0:d=0.005"
# WhatsApp ping: short bright blip.
synth whatsapp_ping.wav \
  "aevalsrc=(sin(2*PI*2100*t)+0.3*sin(2*PI*3150*t))*exp(-12*t):s=48000:d=0.6" \
  "afade=t=in:st=0:d=0.003"

DUR=$("$FFPROBE" -v error -show_entries format=duration -of csv=p=0 "$SCENE")

# Read stems from mix_plan.json: one "file<TAB>at_sec<TAB>gain_db" line per SFX stem.
STEMS=$(python3 - "$PLAN" <<'PY'
import json, sys
plan = json.load(open(sys.argv[1]))
for s in plan["stems"]:
    if "cue" in s:
        print(f'{s["cue"]}.wav\t{s["at_sec"]}\t{s["gain_db"]}')
PY
)

INPUTS=(-i "$VO")
FILTER="[0:a]aformat=channel_layouts=stereo,aresample=48000[m0]"
LABELS="[m0]"
i=0
while IFS=$'\t' read -r file start gain; do
  [ -z "${file:-}" ] && continue
  i=$((i+1))
  ms=$(awk -v s="$start" 'BEGIN{printf "%d", s*1000+0.5}')
  INPUTS+=(-i "$SFX_DIR/$file")
  FILTER+=";[$i:a]aformat=channel_layouts=stereo,aresample=48000,volume=${gain}dB,adelay=${ms}|${ms}[s$i]"
  LABELS+="[s$i]"
done <<<"$STEMS"
N=$((i+1))
FILTER+=";${LABELS}amix=inputs=${N}:duration=longest:normalize=0:dropout_transition=0,apad,atrim=0:${DUR},aformat=sample_fmts=fltp:channel_layouts=stereo[premix_out]"

PREMIX="$TMP/premix.wav"
"$FF" -hide_banner -loglevel error -y "${INPUTS[@]}" -filter_complex "$FILTER" -map "[premix_out]" -ar 48000 -c:a pcm_f32le "$PREMIX"

# Pass 1: measure. Pass 2: linear loudnorm with measured values; video copied from the scene.
LN="I=-16:TP=-2:LRA=11"
"$FF" -hide_banner -nostats -i "$PREMIX" -af "loudnorm=${LN}:print_format=json" -f null - 2>"$TMP/measure.log"
read -r MI MTP MLRA MTH OFF <<<"$(python3 - "$TMP/measure.log" <<'PY'
import json, sys
t = open(sys.argv[1]).read()
d = json.loads(t[t.rindex('{'):t.rindex('}') + 1])
print(d['input_i'], d['input_tp'], d['input_lra'], d['input_thresh'], d['target_offset'])
PY
)"

"$FF" -hide_banner -loglevel error -y -i "$PREMIX" -i "$SCENE" \
  -map 1:v:0 -map 0:a:0 -c:v copy \
  -filter:a "loudnorm=${LN}:measured_I=${MI}:measured_TP=${MTP}:measured_LRA=${MLRA}:measured_thresh=${MTH}:offset=${OFF}:linear=true" \
  -ar 48000 -c:a aac -b:a 192k -ac 2 -t "$DUR" -movflags +faststart "$TMP/out.mp4"
mv -f "$TMP/out.mp4" "$OUT"

echo "== $OUT"
"$FFPROBE" -v error -show_entries format=duration -of csv=p=0 "$OUT" | sed 's/^/duration_s: /'
"$FF" -hide_banner -nostats -i "$OUT" -map 0:a:0 -af "ebur128=peak=true" -f null - 2>&1 | sed -n '/Summary:/,$p'
