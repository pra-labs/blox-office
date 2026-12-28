#!/usr/bin/env bash
# Usage: mix.sh <scene_video> [output.mp4]
# Synthesizes missing SFX, mixes VO + SFX per cues.csv, two-pass loudnorm (-16 LUFS, TP -2 dBTP), prints ebur128 summary.
set -euo pipefail

FF=/opt/homebrew/opt/ffmpeg-full/bin/ffmpeg
FFPROBE=/opt/homebrew/opt/ffmpeg-full/bin/ffprobe
AUDIO_DIR="$(cd "$(dirname "$0")" && pwd)"
SFX_DIR="$AUDIO_DIR/sfx"
CUES="$AUDIO_DIR/cues.csv"
VO="$AUDIO_DIR/../preview/vo_norm.wav"

SCENE_IN="${1:?usage: mix.sh <scene_video> [output.mp4]}"
SCENE="$(cd "$(dirname "$SCENE_IN")" && pwd)/$(basename "$SCENE_IN")"
OUT="${2:-$AUDIO_DIR/ep01_final_audio.mp4}"

TMP="$(mktemp -d "${TMPDIR:-/tmp}/ep01mix.XXXXXX")"
trap 'rm -rf "$TMP"' EXIT
mkdir -p "$SFX_DIR"

# Scale a wav so its peak lands at target dBFS (mono 48 kHz pcm_s16le out).
peak_norm() {
  local in=$1 out=$2 target=$3 maxv gain
  maxv=$("$FF" -hide_banner -i "$in" -af volumedetect -f null - 2>&1 | awk '/max_volume/{print $(NF-1)}')
  gain=$(python3 -c "print(round($target-($maxv),2))")
  "$FF" -hide_banner -loglevel error -y -i "$in" -af "volume=${gain}dB" -ar 48000 -ac 1 -c:a pcm_s16le "$out"
}

# synth <name> <lavfi_source> <filter_chain>
synth() {
  local name=$1 src=$2 af=$3 raw="$TMP/raw_$1"
  "$FF" -hide_banner -loglevel error -y -f lavfi -i "$src" -af "$af" -ar 48000 -c:a pcm_f32le "$raw"
  peak_norm "$raw" "$SFX_DIR/$name" -10
}

# Procedural SFX (only generated when missing, so re-runs are cheap).
[ -f "$SFX_DIR/tick_01.wav" ]    || synth tick_01.wav    "aevalsrc=sin(2*PI*1400*t)*exp(-80*t):s=48000:d=0.07" "afade=t=out:st=0.05:d=0.02"
[ -f "$SFX_DIR/tick_02.wav" ]    || synth tick_02.wav    "aevalsrc=sin(2*PI*1600*t)*exp(-80*t):s=48000:d=0.07" "afade=t=out:st=0.05:d=0.02"
[ -f "$SFX_DIR/tick_03.wav" ]    || synth tick_03.wav    "aevalsrc=sin(2*PI*1800*t)*exp(-80*t):s=48000:d=0.07" "afade=t=out:st=0.05:d=0.02"
[ -f "$SFX_DIR/alarm.wav" ]      || synth alarm.wav      "aevalsrc=sin(2*PI*(660+240*lt(mod(t\,0.3)\,0.15))*t)*0.8:s=48000:d=1.2" "afade=t=in:st=0:d=0.02,afade=t=out:st=1.0:d=0.2"
[ -f "$SFX_DIR/ding_p0.wav" ]    || synth ding_p0.wav    "aevalsrc=(sin(2*PI*1320*t)+0.35*sin(2*PI*2640*t))*exp(-5*t):s=48000:d=0.9" "afade=t=out:st=0.6:d=0.3"
[ -f "$SFX_DIR/whoosh_flip.wav" ] || synth whoosh_flip.wav "anoisesrc=color=pink:d=0.5:s=48000" "highpass=f=400,lowpass=f=3000,afade=t=in:st=0:d=0.15,afade=t=out:st=0.15:d=0.35"

DUR=$("$FFPROBE" -v error -show_entries format=duration -of csv=p=0 "$SCENE")

# Build the premix graph: input 0 = VO, inputs 1..N = SFX from cues.csv (start times in seconds).
INPUTS=(-i "$VO")
FILTER="[0:a]aformat=channel_layouts=stereo,aresample=48000[m0]"
LABELS="[m0]"
i=0
while IFS=, read -r file start gain; do
  [ -z "${file:-}" ] && continue
  i=$((i+1))
  ms=$(awk -v s="$start" 'BEGIN{printf "%d", s*1000+0.5}')
  INPUTS+=(-i "$AUDIO_DIR/$file")
  FILTER+=";[$i:a]aformat=channel_layouts=stereo,aresample=48000,volume=${gain}dB,adelay=${ms}|${ms}[s$i]"
  LABELS+="[s$i]"
done < <(tail -n +2 "$CUES")
N=$((i+1))
FILTER+=";${LABELS}amix=inputs=${N}:duration=longest:normalize=0:dropout_transition=0,apad,atrim=0:${DUR},aformat=sample_fmts=fltp:channel_layouts=stereo[premix_out]"

PREMIX="$TMP/premix.wav"
"$FF" -hide_banner -loglevel error -y "${INPUTS[@]}" -filter_complex "$FILTER" -map "[premix_out]" -ar 48000 -c:a pcm_f32le "$PREMIX"

# Pass 1: measure. Pass 2: linear loudnorm with measured values, video copied from scene.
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
