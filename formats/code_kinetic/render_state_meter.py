#!/usr/bin/env python3
"""Code-generated Format 3: Procedural State-Machine & Escalation Meter Reels (1080x1920, 30 fps).

Draws animated state nodes, escalation gauge arc, beat-synced arrows, and
word-level kinetic captions with --sample-clip-sec (5-10s) fast-preview mode.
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

BG = (13, 12, 24)
SURFACE = (26, 24, 46)
BORDER = (72, 66, 118)
TEXT = (246, 245, 255)
MUTED = (160, 154, 196)
STATES = [
    ("HOOK", (77, 225, 255)),
    ("ESCALATE", (251, 191, 36)),
    ("CHAOS", (248, 113, 113)),
    ("FIX", (52, 211, 153)),
]


def load_font(size, bold=True):
    paths = (
        ["/System/Library/Fonts/Supplemental/Arial Bold.ttf", "/System/Library/Fonts/Helvetica.ttc"]
        if bold
        else ["/System/Library/Fonts/Supplemental/Arial.ttf", "/System/Library/Fonts/Helvetica.ttc"]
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
                    out.append({"who": ln.get("who", "SAM"), "text": ln["text"].strip()})
    elif "lines" in dj:
        for ln in dj["lines"]:
            if ln.get("text", "").strip():
                out.append({"who": ln.get("speaker", "SAM"), "text": ln["text"].strip()})
    return title, out


def build_audio(out_wav, duration_s, cuts, sr=48000):
    n = int(duration_s * sr)
    t = np.arange(n, dtype=np.float32) / sr
    sig = 0.03 * np.sin(2 * np.pi * 130.8 * t) + 0.018 * np.sin(2 * np.pi * 196.0 * t)
    for idx_c, c in enumerate(cuts):
        idx = int(c * sr)
        plen = int(0.11 * sr)
        if idx < n:
            end = min(n, idx + plen)
            lt = np.arange(end - idx, dtype=np.float32) / sr
            freq = 330.0 + idx_c * 75.0
            sig[idx:end] += 0.15 * np.exp(-lt * 26.0) * np.sin(2 * np.pi * freq * lt)
    pcm = (np.clip(sig, -0.95, 0.95) * 32767.0).astype(np.int16)
    with wave.open(out_wav, "wb") as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)
        wf.setframerate(sr)
        wf.writeframes(pcm.tobytes())


def render_state_meter(pack_dir, out_mp4, sample_clip_sec=8.0):
    title, lines = extract_lines(pack_dir)
    total_dur = max(5.0, min(10.0, float(sample_clip_sec)))
    n_beats = 4
    beats = (lines[:n_beats] if len(lines) >= n_beats else lines + [{"who": "SAM", "text": title}] * n_beats)[:n_beats]
    seam_dur = 0.6
    beat_dur = (total_dur - seam_dur) / n_beats
    cuts = [i * beat_dur for i in range(n_beats)]
    total_frames = int(round(total_dur * FPS))

    os.makedirs(os.path.dirname(out_mp4), exist_ok=True)
    tmp_wav = out_mp4 + ".tmp.wav"
    build_audio(tmp_wav, total_dur, cuts)

    f_badge = load_font(30, True)
    f_title = load_font(42, True)
    f_node = load_font(28, True)
    f_cap = load_font(56, True)
    f_pct = load_font(68, True)
    f_small = load_font(26, False)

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
        st_name, st_col = STATES[bi]
        beat = beats[bi]

        img = Image.new("RGB", (W, H), BG)
        d = ImageDraw.Draw(img)

        # Header
        d.rounded_rectangle([80, 140, 420, 200], radius=16, fill=SURFACE, outline=st_col, width=3)
        d.text((110, 154), f"{ep_id}  •  {st_name}", font=f_badge, fill=st_col)
        short_t = title if len(title) <= 32 else title[:29] + "..."
        d.text((80, 228), short_t, font=f_title, fill=TEXT)

        # Procedural escalation arc gauge
        cx, cy, r = W // 2, 590, 210
        d.arc([cx - r, cy - r, cx + r, cy + r], start=140, end=400, fill=SURFACE, width=34)
        pct = min(1.0, (bi + 0.15 + 0.85 * (local_t / max(beat_dur, 0.01))) / n_beats) if not in_seam else 0.05
        end_deg = 140 + int(260 * pct)
        d.arc([cx - r, cy - r, cx + r, cy + r], start=140, end=end_deg, fill=st_col, width=34)
        pct_txt = f"{int(pct * 100)}%"
        tw = d.textlength(pct_txt, font=f_pct)
        d.text((cx - tw / 2, cy - 42), pct_txt, font=f_pct, fill=TEXT)
        sub_txt = "CHAOS METER" if bi < 3 else "RESOLVED"
        stw = d.textlength(sub_txt, font=f_small)
        d.text((cx - stw / 2, cy + 44), sub_txt, font=f_small, fill=st_col)

        # 4-node state machine row
        node_y = 950
        xs = [165, 415, 665, 915]
        for idx_n in range(3):
            line_col = STATES[idx_n][1] if idx_n < bi else BORDER
            d.line([(xs[idx_n] + 70, node_y), (xs[idx_n + 1] - 70, node_y)], fill=line_col, width=8)
        for idx_n, (n_label, n_col) in enumerate(STATES):
            active = idx_n == bi
            done = idx_n < bi
            fill_c = n_col if active else (SURFACE if not done else (40, 44, 68))
            out_c = n_col if (active or done) else BORDER
            rr = 74 if active else 62
            d.ellipse([xs[idx_n] - rr, node_y - rr, xs[idx_n] + rr, node_y + rr], fill=fill_c, outline=out_c, width=5)
            lw = d.textlength(n_label[:4], font=f_node)
            d.text((xs[idx_n] - lw / 2, node_y - 16), n_label[:4], font=f_node, fill=BG if active else TEXT)

        # Caption card (safe zone)
        d.rounded_rectangle([72, 1120, W - 72, 1540], radius=32, fill=SURFACE, outline=st_col, width=3)
        words = beat["text"].split()
        active_wi = min(len(words) - 1, int((local_t / max(beat_dur, 0.01)) * len(words))) if words else 0
        yc = 1190
        wc = 0
        for cl in textwrap.wrap(beat["text"], width=22)[:4]:
            xc = 114
            for w in cl.split():
                col = st_col if (wc == active_wi and not in_seam) else TEXT
                d.text((xc, yc), w, font=f_cap, fill=col)
                xc += d.textlength(w + " ", font=f_cap)
                wc += 1
            yc += 78

        foot = "LOOPING TO HOOK..." if in_seam else f"STATE_METER  •  {beat['who']}  •  1080x1920 30FPS"
        d.text((80, 1610), foot, font=f_small, fill=MUTED)
        proc.stdin.write(img.tobytes())

    proc.stdin.close()
    err = proc.stderr.read().decode("utf-8", errors="ignore")
    rc = proc.wait()
    if os.path.exists(tmp_wav):
        os.remove(tmp_wav)
    if rc != 0:
        raise RuntimeError(f"ffmpeg failed ({rc}): {err[-400:]}")
    return {"format": "state_meter", "out": out_mp4, "duration_s": round(total_dur, 2), "frames": total_frames}


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("pack_dir")
    ap.add_argument("--out", required=True)
    ap.add_argument("--sample-clip-sec", type=float, default=8.0)
    args = ap.parse_args()
    print(json.dumps(render_state_meter(args.pack_dir, args.out, args.sample_clip_sec)))


if __name__ == "__main__":
    main()
