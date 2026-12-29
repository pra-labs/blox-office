#!/usr/bin/env python3
"""Code-generated Format 2: Kinetic Terminal / Diff Receipt Cards (1080x1920, 30 fps).

Deterministic line-by-line progressive reveal with red/green diff badges,
word-level kinetic captions, and optional --sample-clip-sec (5-10s) fast-preview mode.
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

BG = (10, 13, 18)
TERM_BG = (16, 22, 31)
TERM_HDR = (24, 32, 46)
BORDER = (48, 60, 82)
TEXT = (232, 238, 247)
MUTED = (130, 145, 168)
RED_BG = (60, 22, 28)
RED_FG = (255, 118, 128)
GRN_BG = (18, 52, 36)
GRN_FG = (88, 228, 152)
CYAN = (82, 214, 255)


def load_font(size, mono=False):
    paths = (
        ["/System/Library/Fonts/Menlo.ttc", "/System/Library/Fonts/Courier.dfont", "/Library/Fonts/Arial.ttf"]
        if mono
        else ["/System/Library/Fonts/Supplemental/Arial Bold.ttf", "/System/Library/Fonts/Helvetica.ttc"]
    )
    for p in paths:
        if os.path.exists(p):
            try:
                return ImageFont.truetype(p, size)
            except Exception:
                pass
    return ImageFont.load_default()


def extract_lines(pack_dir):
    title = os.path.basename(pack_dir.rstrip("/"))
    sm = os.path.join(pack_dir, "source_meta.json")
    if os.path.exists(sm):
        title = json.load(open(sm, encoding="utf-8")).get("title") or title
    dj = json.load(open(os.path.join(pack_dir, "dialogue.json"), encoding="utf-8"))
    out = []
    if "shots" in dj:
        for sh in dj["shots"]:
            for ln in sh.get("lines", []):
                if ln.get("text", "").strip():
                    out.append({"who": ln.get("who", "DEV"), "text": ln["text"].strip()})
    elif "lines" in dj:
        for ln in dj["lines"]:
            if ln.get("text", "").strip():
                out.append({"who": ln.get("speaker", "DEV"), "text": ln["text"].strip()})
    return title, out


def build_audio(out_wav, duration_s, cuts, sr=48000):
    n = int(duration_s * sr)
    t = np.arange(n, dtype=np.float32) / sr
    sig = 0.025 * np.sin(2 * np.pi * 92.5 * t) + 0.015 * np.sin(2 * np.pi * 138.6 * t)
    for c in cuts:
        idx = int(c * sr)
        plen = int(0.08 * sr)
        if idx < n:
            end = min(n, idx + plen)
            lt = np.arange(end - idx, dtype=np.float32) / sr
            sig[idx:end] += 0.14 * np.exp(-lt * 40.0) * np.sin(2 * np.pi * 660.0 * lt)
    pcm = (np.clip(sig, -0.95, 0.95) * 32767.0).astype(np.int16)
    with wave.open(out_wav, "wb") as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)
        wf.setframerate(sr)
        wf.writeframes(pcm.tobytes())


def render_terminal_diff(pack_dir, out_mp4, sample_clip_sec=8.0):
    title, lines = extract_lines(pack_dir)
    total_dur = max(5.0, min(10.0, float(sample_clip_sec)))
    n_beats = 4
    beats = (lines[:n_beats] if len(lines) >= n_beats else lines + [{"who": "FIX", "text": title}] * n_beats)[:n_beats]
    seam_dur = 0.6
    beat_dur = (total_dur - seam_dur) / n_beats
    cuts = [i * beat_dur for i in range(n_beats)]
    total_frames = int(round(total_dur * FPS))

    os.makedirs(os.path.dirname(out_mp4), exist_ok=True)
    tmp_wav = out_mp4 + ".tmp.wav"
    build_audio(tmp_wav, total_dur, cuts)

    f_hdr = load_font(30, mono=True)
    f_title = load_font(42, mono=False)
    f_code = load_font(36, mono=True)
    f_cap = load_font(54, mono=False)
    f_small = load_font(26, mono=True)

    cmd = [
        FFMPEG, "-y",
        "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{W}x{H}", "-r", str(FPS), "-i", "-",
        "-i", tmp_wav,
        "-af", "loudnorm=I=-16:TP=-2.0:LRA=11",
        "-c:v", "libx264", "-preset", "veryfast", "-crf", "20", "-pix_fmt", "yuv420p",
        "-c:a", "aac", "-b:a", "192k", "-ar", "48000",
        "-shortest",
        out_mp4,
    ]
    proc = subprocess.Popen(cmd, stdin=subprocess.PIPE, stderr=subprocess.PIPE)
    ep_id = os.path.basename(pack_dir.rstrip("/")).split("-", 1)[0].upper()

    for fi in range(total_frames):
        now = fi / FPS
        in_seam = now >= (total_dur - seam_dur)
        bi = 0 if in_seam else min(n_beats - 1, int(now / beat_dur))
        local_t = 0.0 if in_seam else (now - bi * beat_dur)
        beat = beats[bi]

        img = Image.new("RGB", (W, H), BG)
        d = ImageDraw.Draw(img)

        # Progress bar (safe zone)
        d.rounded_rectangle([72, 130, W - 72, 144], radius=7, fill=TERM_HDR)
        d.rounded_rectangle([72, 130, 72 + int((W - 144) * (now / total_dur)), 144], radius=7, fill=GRN_FG if bi == n_beats - 1 else RED_FG)

        # Title
        d.text((72, 180), f"$ incident diff --ep {ep_id}", font=f_hdr, fill=CYAN)
        st = title if len(title) <= 32 else title[:29] + "..."
        d.text((72, 232), st, font=f_title, fill=TEXT)

        # Terminal card
        tx1, ty1, tx2, ty2 = 64, 340, W - 64, 1180
        d.rounded_rectangle([tx1, ty1, tx2, ty2], radius=26, fill=TERM_BG, outline=BORDER, width=3)
        d.rounded_rectangle([tx1, ty1, tx2, ty1 + 68], radius=26, fill=TERM_HDR)
        d.rectangle([tx1, ty1 + 40, tx2, ty1 + 68], fill=TERM_HDR)
        for idx_dot, dc in enumerate([(255, 95, 86), (255, 189, 46), (39, 201, 63)]):
            cx = tx1 + 40 + idx_dot * 34
            d.ellipse([cx - 10, ty1 + 24, cx + 10, ty1 + 44], fill=dc)
        d.text((tx1 + 150, ty1 + 18), f"diff_{ep_id.lower()}.patch", font=f_hdr, fill=MUTED)

        # Progressive diff lines
        y_ln = ty1 + 104
        for li in range(bi + 1):
            is_fix = li == n_beats - 1
            bg_c = GRN_BG if is_fix else RED_BG
            fg_c = GRN_FG if is_fix else RED_FG
            prefix = "+ " if is_fix else "- "
            wrapped = textwrap.wrap(f"{prefix}[{beats[li]['who']}] {beats[li]['text']}", width=36)[:2]
            row_h = 56 * len(wrapped) + 28
            d.rounded_rectangle([tx1 + 28, y_ln, tx2 - 28, y_ln + row_h], radius=12, fill=bg_c)
            for wl_i, wl in enumerate(wrapped):
                d.text((tx1 + 48, y_ln + 12 + wl_i * 52), wl, font=f_code, fill=fg_c)
            y_ln += row_h + 24

        # Kinetic caption strip (safe zone y=1260..1580)
        words = beat["text"].split()
        active_wi = min(len(words) - 1, int((local_t / max(beat_dur, 0.01)) * len(words))) if words else 0
        c_lines = textwrap.wrap(beat["text"], width=22)[:3]
        yc = 1280
        wc = 0
        for cl in c_lines:
            xc = 80
            for w in cl.split():
                col = CYAN if (wc == active_wi and not in_seam) else TEXT
                d.text((xc, yc), w, font=f_cap, fill=col)
                xc += d.textlength(w + " ", font=f_cap)
                wc += 1
            yc += 74

        foot = "LOOPING TO HOOK..." if in_seam else f"TERMINAL_DIFF  •  BEAT {bi+1}/{n_beats}  •  1080x1920 30FPS"
        d.text((72, 1620), foot, font=f_small, fill=MUTED)
        proc.stdin.write(img.tobytes())

    proc.stdin.close()
    err = proc.stderr.read().decode("utf-8", errors="ignore")
    rc = proc.wait()
    if os.path.exists(tmp_wav):
        os.remove(tmp_wav)
    if rc != 0:
        raise RuntimeError(f"ffmpeg failed ({rc}): {err[-400:]}")
    return {"format": "terminal_diff", "out": out_mp4, "duration_s": round(total_dur, 2), "frames": total_frames}


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("pack_dir")
    ap.add_argument("--out", required=True)
    ap.add_argument("--sample-clip-sec", type=float, default=8.0)
    args = ap.parse_args()
    print(json.dumps(render_terminal_diff(args.pack_dir, args.out, args.sample_clip_sec)))


if __name__ == "__main__":
    main()
