#!/usr/bin/env python3
"""Code-generated 1080x1920 30fps vertical Reel renderer (no diffusion/video-gen models).

Format: Kinetic Card + Live Telemetry Bar + Word-Level Highlight Captions.
Reads canonical pack dialogue.json (+ optional source_meta.json) and pipes raw RGB frames
directly to ffmpeg-full alongside a loudness-normalized audio bed (-16 LUFS / -1.5 dBTP).
"""
import argparse
import json
import math
import os
import subprocess
import textwrap
import wave
import numpy as np
from PIL import Image, ImageDraw, ImageFont

W, H = 1080, 1920
FPS = 30
FFMPEG = "/opt/homebrew/opt/ffmpeg-full/bin/ffmpeg"

PALETTE = {
    "bg": (11, 15, 25),
    "surface": (19, 27, 46),
    "border": (45, 62, 102),
    "text": (244, 247, 252),
    "muted": (148, 163, 184),
    "accent": (77, 225, 255),
    "warn": (251, 191, 36),
    "hot": (248, 113, 113),
}

SPEAKER_COLORS = {
    "SAM": (77, 225, 255),
    "LEO": (251, 191, 36),
    "MIA": (192, 132, 252),
    "RAVI": (52, 211, 153),
}


def load_font(size, bold=True):
    candidates = [
        "/System/Library/Fonts/Supplemental/Arial Bold.ttf" if bold else "/System/Library/Fonts/Supplemental/Arial.ttf",
        "/System/Library/Fonts/Helvetica.ttc",
        "/Library/Fonts/Arial.ttf",
    ]
    for path in candidates:
        if os.path.exists(path):
            try:
                return ImageFont.truetype(path, size)
            except Exception:
                pass
    return ImageFont.load_default()


def ease_out_cubic(t):
    t = max(0.0, min(1.0, t))
    return 1.0 - (1.0 - t) ** 3


def extract_lines(pack_dir):
    dj_path = os.path.join(pack_dir, "dialogue.json")
    sm_path = os.path.join(pack_dir, "source_meta.json")
    title = os.path.basename(pack_dir.rstrip("/"))
    if os.path.exists(sm_path):
        sm = json.load(open(sm_path, encoding="utf-8"))
        title = sm.get("title") or title
    dj = json.load(open(dj_path, encoding="utf-8"))
    lines = []
    if "shots" in dj:
        for sh in dj["shots"]:
            for ln in sh.get("lines", []):
                txt = (ln.get("text") or "").strip()
                if txt:
                    lines.append({"who": ln.get("who", "SAM"), "text": txt})
    elif "lines" in dj:
        for ln in dj["lines"]:
            txt = (ln.get("text") or "").strip()
            if txt:
                lines.append({"who": ln.get("speaker", "SAM"), "text": txt})
    return title, lines


def build_audio_bed(out_wav, duration_s, beat_times, sr=48000):
    n = int(duration_s * sr)
    t = np.arange(n, dtype=np.float32) / sr
    # Subtle warm ambient drone
    sig = 0.035 * np.sin(2 * np.pi * 110.0 * t) + 0.02 * np.sin(2 * np.pi * 165.0 * t)
    # Soft rhythmic pulse on each beat cut
    for bt in beat_times:
        idx = int(bt * sr)
        plen = int(0.12 * sr)
        if idx < n:
            end = min(n, idx + plen)
            lt = np.arange(end - idx, dtype=np.float32) / sr
            env = np.exp(-lt * 28.0)
            sig[idx:end] += 0.16 * env * np.sin(2 * np.pi * (420.0 - 180.0 * lt) * lt)
    sig = np.clip(sig, -0.95, 0.95)
    pcm = (sig * 32767.0).astype(np.int16)
    with wave.open(out_wav, "wb") as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)
        wf.setframerate(sr)
        wf.writeframes(pcm.tobytes())


def render_pack(pack_dir, out_mp4, max_beats=6):
    title, all_lines = extract_lines(pack_dir)
    beats = all_lines[:max_beats] if all_lines else [{"who": "SAM", "text": title}]

    # Timing: ~2.4s per beat + 0.8s loop-seam tail echoing frame-0 hook
    beat_dur = 2.4
    seam_dur = 0.8
    beat_starts = [i * beat_dur for i in range(len(beats))]
    total_dur = len(beats) * beat_dur + seam_dur
    total_frames = int(total_dur * FPS)

    os.makedirs(os.path.dirname(out_mp4), exist_ok=True)
    tmp_wav = out_mp4 + ".tmp.wav"
    build_audio_bed(tmp_wav, total_dur, beat_starts)

    f_badge = load_font(30, bold=True)
    f_title = load_font(44, bold=True)
    f_speaker = load_font(34, bold=True)
    f_body = load_font(64, bold=True)
    f_small = load_font(26, bold=False)

    cmd = [
        FFMPEG, "-y",
        "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{W}x{H}", "-r", str(FPS), "-i", "-",
        "-i", tmp_wav,
        "-af", "loudnorm=I=-16:TP=-1.5:LRA=11",
        "-c:v", "libx264", "-preset", "veryfast", "-crf", "20", "-pix_fmt", "yuv420p",
        "-c:a", "aac", "-b:a", "192k", "-ar", "48000",
        "-shortest",
        out_mp4,
    ]
    proc = subprocess.Popen(cmd, stdin=subprocess.PIPE, stderr=subprocess.PIPE)

    for fi in range(total_frames):
        now = fi / FPS
        in_seam = now >= len(beats) * beat_dur
        if in_seam:
            bi = 0
            local_t = 0.0
            seam_p = (now - len(beats) * beat_dur) / seam_dur
        else:
            bi = min(len(beats) - 1, int(now / beat_dur))
            local_t = now - bi * beat_dur
            seam_p = 0.0

        beat = beats[bi]
        who = beat["who"]
        text = beat["text"]
        words = text.split()
        active_wi = min(len(words) - 1, int((local_t / beat_dur) * len(words))) if words else 0
        sp_color = SPEAKER_COLORS.get(who, PALETTE["accent"])
        enter = ease_out_cubic(local_t / 0.28) if not in_seam else 1.0

        img = Image.new("RGB", (W, H), PALETTE["bg"])
        d = ImageDraw.Draw(img)

        # Subtle animated grid lines (deterministic parallax)
        grid_shift = int((fi * 1.4) % 90)
        for gx in range(0, W, 90):
            d.line([(gx, 0), (gx, H)], fill=(17, 24, 39), width=1)
        for gy in range(grid_shift, H, 90):
            d.line([(0, gy), (W, gy)], fill=(17, 24, 39), width=1)

        # Top progress meter (safe zone y=140)
        prog = now / total_dur
        d.rounded_rectangle([80, 140, W - 80, 156], radius=8, fill=PALETTE["surface"])
        d.rounded_rectangle([80, 140, 80 + int((W - 160) * prog), 156], radius=8, fill=sp_color)

        # Header badge + title
        ep_tag = os.path.basename(pack_dir.rstrip("/")).split("-", 1)[0].upper()
        badge_txt = f"{ep_tag}  •  BEAT {bi + 1}/{len(beats)}" if not in_seam else f"{ep_tag}  •  LOOP"
        d.rounded_rectangle([80, 200, 420, 264], radius=16, fill=PALETTE["surface"], outline=sp_color, width=3)
        d.text((112, 214), badge_txt, font=f_badge, fill=sp_color)

        short_title = title if len(title) <= 34 else title[:31] + "..."
        d.text((80, 296), short_title, font=f_title, fill=PALETTE["text"])

        # Main kinetic card (centered in 9:16 safe zone)
        y_off = int((1.0 - enter) * 48)
        card_top = 460 + y_off
        card_bot = 1320 + y_off
        d.rounded_rectangle([70, card_top, W - 70, card_bot], radius=36, fill=PALETTE["surface"], outline=PALETTE["border"], width=3)

        # Speaker pill
        d.rounded_rectangle([120, card_top + 56, 320, card_top + 124], radius=34, fill=sp_color)
        d.text((168, card_top + 70), who, font=f_speaker, fill=PALETTE["bg"])

        # Word-level kinetic highlight text
        wrapped = textwrap.wrap(text, width=20)
        y_txt = card_top + 200
        word_cursor = 0
        for wline in wrapped[:6]:
            x_txt = 120
            for w in wline.split():
                col = sp_color if (word_cursor == active_wi and not in_seam) else PALETTE["text"]
                if word_cursor == active_wi and not in_seam:
                    bbox = d.textbbox((x_txt, y_txt), w, font=f_body)
                    d.rounded_rectangle([bbox[0] - 8, bbox[1] - 4, bbox[2] + 8, bbox[3] + 6], radius=10, fill=(30, 41, 59))
                d.text((x_txt, y_txt), w, font=f_body, fill=col)
                x_txt += d.textlength(w + " ", font=f_body)
                word_cursor += 1
            y_txt += 92

        # Bottom telemetry waveform bars (safe zone y=1420..1580)
        bar_base = 1560
        for bi_bar in range(24):
            phase = (fi * 0.22) + bi_bar * 0.55 + bi * 1.1
            bh = int(28 + 68 * (0.5 + 0.5 * math.sin(phase)))
            bx = 96 + bi_bar * 38
            bc = sp_color if bi_bar <= int(24 * ((bi + 1) / len(beats))) else PALETTE["border"]
            d.rounded_rectangle([bx, bar_base - bh, bx + 20, bar_base], radius=8, fill=bc)

        if in_seam:
            d.text((80, 1610), "REPLAYING HOOK...", font=f_small, fill=PALETTE["muted"])
        else:
            d.text((80, 1610), "CODE-GENERATED  •  1080x1920  •  30 FPS", font=f_small, fill=PALETTE["muted"])

        proc.stdin.write(img.tobytes())

    proc.stdin.close()
    err = proc.stderr.read().decode("utf-8", errors="ignore")
    rc = proc.wait()
    if os.path.exists(tmp_wav):
        os.remove(tmp_wav)
    if rc != 0:
        raise RuntimeError(f"ffmpeg failed ({rc}): {err[-500:]}")
    return {"pack": os.path.basename(pack_dir.rstrip("/")), "out": out_mp4, "duration_s": round(total_dur, 2), "beats": len(beats)}


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("packs", nargs="+", help="Pack directories to render")
    ap.add_argument("--out-dir", default="pipelines/code_kinetic/samples")
    ap.add_argument("--max-beats", type=int, default=6)
    args = ap.parse_args()
    os.makedirs(args.out_dir, exist_ok=True)
    for p in args.packs:
        ep = os.path.basename(p.rstrip("/")).split("-", 1)[0]
        out_mp4 = os.path.join(args.out_dir, f"{ep}_kinetic_card.mp4")
        res = render_pack(p, out_mp4, max_beats=args.max_beats)
        print(json.dumps(res))


if __name__ == "__main__":
    main()
