#!/usr/bin/env python3
"""Realistic Reel v2 code compositor (1080x1920, 30 fps).

Upgrades over v1:
- ZERO Blender/Roblox fallback cuts (strictly requires photorealistic keyframe paths).
- Word-timestamp-synced yellow active-word highlights (from preview/vo_timing.json or Whisper/TTS timing).
- Dynamic micro-cut shot rhythm on stills: alternates medium (1.00x) -> punch-in (1.09x) -> tight prop/face crop (1.22x).
- Uses Voice Studio / staged vo_norm.wav audio (NO robotic macOS `say` fallback).
- Normalized to -16 LUFS / -1.5 dBTP via ffmpeg-full loudnorm.
"""
import argparse
import json
import math
import os
import subprocess
import textwrap
from PIL import Image, ImageDraw, ImageFont

W, H = 1080, 1920
FPS = 30
FFMPEG = "/opt/homebrew/opt/ffmpeg-full/bin/ffmpeg"

FRAMING_CYCLE = [
    (1.00, 0, 0),       # medium establishing
    (1.10, 0, -40),     # punch-in toward face/upper body
    (1.22, -28, -90),   # tight prop/reaction crop
    (1.06, 20, -20),    # reverse/slight drift
]


def load_font(size):
    for p in ["/System/Library/Fonts/Supplemental/Arial Bold.ttf", "/System/Library/Fonts/Helvetica.ttc"]:
        if os.path.exists(p):
            try:
                return ImageFont.truetype(p, size)
            except Exception:
                pass
    return ImageFont.load_default()


def make_vignette(w, h):
    vig = Image.new("L", (w, h), 0)
    d = ImageDraw.Draw(vig)
    for y in range(int(h * 0.62), h):
        a = int(175 * (max(0.0, y - h * 0.62) / (h * 0.38)) ** 1.3)
        d.line([(0, y), (w, y)], fill=min(185, a))
    return vig


def cover_crop(img, tw, th, zoom=1.0, dx=0, dy=0):
    iw, ih = img.size
    scale = max(tw / iw, th / ih) * zoom
    nw, nh = int(iw * scale), int(ih * scale)
    r = img.resize((nw, nh), Image.Resampling.LANCZOS)
    cx = max(0, min(nw - tw, (nw - tw) // 2 + dx))
    cy = max(0, min(nh - th, (nh - th) // 2 + dy))
    return r.crop((cx, cy, cx + tw, cy + th))


def group_words_into_chunks(words, max_words=5):
    chunks = []
    cur = []
    for w in words:
        cur.append(w)
        if len(cur) >= max_words or w["word"].endswith((".", "!", "?", ",")):
            chunks.append(cur)
            cur = []
    if cur:
        chunks.append(cur)
    return chunks


def compose_v2(pack_dir, shot_paths, vo_wav, timing_json, out_mp4, duration_s=9.0, speaker_default="RAVI"):
    if not shot_paths:
        raise ValueError("No photorealistic shot paths provided (Blender/Roblox fallback disabled).")
    for p in shot_paths:
        if not os.path.exists(p):
            raise FileNotFoundError(f"Missing photorealistic keyframe: {p}")
    if not os.path.exists(vo_wav):
        raise FileNotFoundError(f"Missing real VO wav (macOS say disabled): {vo_wav}")

    words = []
    if timing_json and os.path.exists(timing_json):
        tj = json.load(open(timing_json, encoding="utf-8"))
        words = tj.get("words", [])

    # Determine actual spoken speaker per shot if available in dialogue.json
    dj_path = os.path.join(pack_dir, "dialogue.json")
    speakers = [speaker_default]
    if os.path.exists(dj_path):
        dj = json.load(open(dj_path, encoding="utf-8"))
        found = [ln.get("who") for sh in dj.get("shots", []) for ln in sh.get("lines", []) if ln.get("who")]
        if found:
            speakers = found

    imgs = [Image.open(p).convert("RGB") for p in shot_paths]
    vig = make_vignette(W, H)
    black_scrim = Image.new("RGB", (W, H), (0, 0, 0))
    f_cap = load_font(58)
    f_spk = load_font(30)

    os.makedirs(os.path.dirname(out_mp4), exist_ok=True)
    norm_wav = out_mp4 + ".norm.wav"
    subprocess.run(
        [
            FFMPEG, "-y", "-i", vo_wav, "-t", f"{duration_s:.2f}",
            "-af", f"apad=whole_dur={duration_s:.2f},loudnorm=I=-16:TP=-1.5:LRA=11",
            "-ar", "48000", "-ac", "1", norm_wav,
        ],
        check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL,
    )

    chunks = group_words_into_chunks(words, max_words=5)
    total_frames = int(round(duration_s * FPS))
    micro_cut_dur = 2.0  # tight micro-cut rhythm so stills feel edited, not slideshow

    cmd = [
        FFMPEG, "-y",
        "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{W}x{H}", "-r", str(FPS), "-i", "-",
        "-i", norm_wav,
        "-c:v", "libx264", "-preset", "veryfast", "-crf", "19", "-pix_fmt", "yuv420p",
        "-c:a", "aac", "-b:a", "192k", "-ar", "48000",
        "-shortest",
        out_mp4,
    ]
    proc = subprocess.Popen(cmd, stdin=subprocess.PIPE, stderr=subprocess.PIPE)

    for fi in range(total_frames):
        now = fi / FPS
        cut_i = int(now / micro_cut_dur)
        si = cut_i % len(imgs)
        base_zoom, base_dx, base_dy = FRAMING_CYCLE[cut_i % len(FRAMING_CYCLE)]
        local_p = (now % micro_cut_dur) / micro_cut_dur

        zoom = base_zoom + 0.04 * local_p
        dx = base_dx + int(7 * math.sin(fi * 0.16 + cut_i))
        dy = base_dy + int(5 * math.cos(fi * 0.13 + cut_i))
        frame = cover_crop(imgs[si], W, H, zoom=zoom, dx=dx, dy=dy)
        frame = Image.composite(black_scrim, frame, vig)
        d = ImageDraw.Draw(frame)

        who = speakers[si % len(speakers)]

        # Word-timestamp-synced active caption chunk (hold previous chunk on pauses, never flash back to chunks[0])
        active_chunk = None
        if chunks:
            for ch in chunks:
                if ch[0]["start"] <= now <= ch[-1]["end"]:
                    active_chunk = ch
                    break
            if active_chunk is None:
                # Find the most recent chunk that started at or before `now`
                past = [ch for ch in chunks if ch[0]["start"] <= now]
                active_chunk = past[-1] if past else chunks[0]
            chunk_who = active_chunk[0].get("who")
            if chunk_who:
                who = chunk_who

        d.rounded_rectangle([72, 1340, 224, 1392], radius=26, fill=(251, 191, 36))
        d.text((104, 1350), who, font=f_spk, fill=(15, 15, 20))

        if active_chunk:
            text = " ".join(w["word"] for w in active_chunk)
            yc = 1424
            wc = 0
            for line_str in textwrap.wrap(text, width=20)[:3]:
                xc = 76
                for tok in line_str.split():
                    w_obj = active_chunk[wc] if wc < len(active_chunk) else None
                    is_active = w_obj is not None and (w_obj["start"] - 0.06 <= now <= w_obj["end"] + 0.08)
                    col = (255, 226, 77) if is_active else (255, 255, 255)
                    d.text((xc + 2, yc + 2), tok, font=f_cap, fill=(0, 0, 0))
                    d.text((xc, yc), tok, font=f_cap, fill=col)
                    xc += d.textlength(tok + " ", font=f_cap)
                    wc += 1
                yc += 74

        proc.stdin.write(frame.tobytes())

    proc.stdin.close()
    err = proc.stderr.read().decode("utf-8", errors="ignore")
    rc = proc.wait()
    if os.path.exists(norm_wav):
        os.remove(norm_wav)
    if rc != 0:
        raise RuntimeError(f"ffmpeg failed ({rc}): {err[-400:]}")
    return {"out": out_mp4, "duration_s": duration_s, "frames": total_frames, "shots": len(imgs), "words_synced": len(words)}


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("pack_dir")
    ap.add_argument("--shots", nargs="+", required=True)
    ap.add_argument("--vo-wav", required=True)
    ap.add_argument("--timing-json", default="")
    ap.add_argument("--out", required=True)
    ap.add_argument("--duration", type=float, default=9.0)
    args = ap.parse_args()
    print(json.dumps(compose_v2(args.pack_dir, args.shots, args.vo_wav, args.timing_json, args.out, args.duration)))


if __name__ == "__main__":
    main()
