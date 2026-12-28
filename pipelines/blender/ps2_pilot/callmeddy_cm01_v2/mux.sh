#!/usr/bin/env bash
# cm01 v2 finish: frames -> scene video -> overlays + burned captions.ass -> VO + cm01 SFX -> two-pass loudnorm.
# Reads the cm01 SFX from the episode's audio/sfx (read-only). Writes only inside this folder.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
FF=/opt/homebrew/opt/ffmpeg-full/bin/ffmpeg; FP=/opt/homebrew/opt/ffmpeg-full/bin/ffprobe
SFX="/Users/abhipro/Developer/Github/blox-office/episodes/callmeddy_ai/cm01-evening-rush-token-14/audio/sfx"
OUT="$HERE/cm01_v2_final.mp4"
FRAMES="${1:-$HERE/render_final}"
TMP="$(mktemp -d "${TMPDIR:-/tmp}/cm01v2.XXXXXX")"; trap 'rm -rf "$TMP"' EXIT
cues() { python3 -c "import json;c=json.load(open('$HERE/cues.json'));print(c['$1'])"; }
T_CHIME=$(cues token_chime); T_PING=$(cues whatsapp_ping)
DUR=$(python3 -c "import json;print(json.load(open('$HERE/timeline.json'))['end'])")
CTA_T=$(python3 -c "import json;s=[x for x in json.load(open('$HERE/timeline.json'))['shots'] if x['name']=='s09_beat'][0];print(s['t0']+0.1)")

# 1. frames -> video (no audio)
"$FF" -hide_banner -loglevel error -y -framerate 30 -i "$FRAMES/f_%04d.png" -c:v libx264 -preset medium -crf 16 -pix_fmt yuv420p -r 30 "$TMP/scene.mp4"

# 2. overlays + burned lower-third captions (video only)
"$FF" -hide_banner -loglevel error -y -i "$TMP/scene.mp4" \
  -i "$HERE/out/overlay_token_chip.png" -i "$HERE/out/overlay_whatsapp_card.png" -i "$HERE/out/overlay_cta_chip.png" \
  -filter_complex "[0:v][1:v]overlay=x=(W-w)/2:y=192:enable='between(t,$T_CHIME,$(python3 -c "print($T_CHIME+2.6)"))'[a];\
[a][2:v]overlay=x=300:y=960:enable='between(t,$T_PING,$(python3 -c "print($T_PING+2.6)"))'[b];\
[b][3:v]overlay=x=(W-w)/2:y=192:enable='between(t,$CTA_T,$DUR)'[c];\
[c]subtitles=$HERE/captions.ass[v]" -map "[v]" -c:v libx264 -preset medium -crf 16 -pix_fmt yuv420p -an "$TMP/visual.mp4"

# 3. audio: VO + SFX at cue times, cm01 mix levels (ring -12, chime -9, ping -10 dB)
"$FF" -hide_banner -loglevel error -y -i "$HERE/vo.wav" -i "$SFX/phone_ring_triple.wav" -i "$SFX/token_chime.wav" -i "$SFX/whatsapp_ping.wav" \
  -filter_complex "[0:a]aformat=channel_layouts=stereo,aresample=48000[v0];\
[1:a]aformat=channel_layouts=stereo,aresample=48000,volume=-12dB[s1];\
[2:a]aformat=channel_layouts=stereo,aresample=48000,volume=-9dB,adelay=$(python3 -c "print(int($T_CHIME*1000))")|$(python3 -c "print(int($T_CHIME*1000))")[s2];\
[3:a]aformat=channel_layouts=stereo,aresample=48000,volume=-10dB,adelay=$(python3 -c "print(int($T_PING*1000))")|$(python3 -c "print(int($T_PING*1000))")[s3];\
[v0][s1][s2][s3]amix=inputs=4:duration=longest:normalize=0,apad,atrim=0:$DUR,aformat=sample_fmts=fltp:channel_layouts=stereo[pre]" \
  -map "[pre]" -ar 48000 -c:a pcm_f32le "$TMP/premix.wav"

# 4. two-pass loudnorm -16 LUFS / TP -2
LN="I=-16:TP=-2:LRA=11"
"$FF" -hide_banner -nostats -i "$TMP/premix.wav" -af "loudnorm=$LN:print_format=json" -f null - 2>"$TMP/m.log"
read -r MI MTP MLRA MTH OFF <<<"$(python3 - "$TMP/m.log" <<'PY'
import json,sys
t=open(sys.argv[1]).read(); d=json.loads(t[t.rindex('{'):t.rindex('}')+1])
print(d['input_i'],d['input_tp'],d['input_lra'],d['input_thresh'],d['target_offset'])
PY
)"
"$FF" -hide_banner -loglevel error -y -i "$TMP/visual.mp4" -i "$TMP/premix.wav" -map 0:v:0 -map 1:a:0 -c:v copy \
  -af "loudnorm=$LN:measured_I=$MI:measured_TP=$MTP:measured_LRA=$MLRA:measured_thresh=$MTH:offset=$OFF:linear=true" \
  -ar 48000 -c:a aac -b:a 192k -ac 2 -t "$DUR" -movflags +faststart "$TMP/final.mp4"
mv -f "$TMP/final.mp4" "$OUT"
echo "== $OUT"
"$FP" -v error -show_entries format=duration -of csv=p=0 "$OUT"
"$FF" -hide_banner -nostats -i "$OUT" -map 0:a:0 -af ebur128=peak=true -f null - 2>&1 | sed -n '/Summary:/,$p' | grep "I:\|Peak:\|LRA:"
