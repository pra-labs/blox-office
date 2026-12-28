"""Lower-third ASS captions for PS2 shorts (1080x1920). Replaces ps2-story-shorts' top pixel band.

Word timing: faster-whisper aligns each dialogue line's words inside its timeline span (the same approach as the
voiceover tool); words fall back to a proportional split by length when Whisper finds nothing.
Style: bold white, active word pops in #FFE14D, bottom-centre, MarginV 300 (keeps the carpet/blue floor clear).

    python captions_ass.py <project_dir> [--vo vo.wav] [--timeline timeline.json] [--out captions_v2.ass]
"""
import argparse, difflib, json, os, re

HDR = """[Script Info]
ScriptType: v4.00+
PlayResX: 1080
PlayResY: 1920
WrapStyle: 2
ScaledBorderAndShadow: yes

[V4+ Styles]
Format: Name, Fontname, Fontsize, PrimaryColour, SecondaryColour, OutlineColour, BackColour, Bold, Italic, Underline, StrikeOut, ScaleX, ScaleY, Spacing, Angle, BorderStyle, Outline, Shadow, Alignment, MarginL, MarginR, MarginV, Encoding
Style: Lower,Arial,76,&H00FFFFFF,&H0000FFFF,&H00000000,&H80000000,-1,0,0,0,100,100,0,0,1,6,2,2,90,90,300,1

[Events]
Format: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text
"""
YELLOW = r"{\c&H004DE1FF&}"   # #FFE14D in ASS BGR
WHITE = r"{\c&H00FFFFFF&}"
CHUNK = 3                     # words visible at once (lower-third rhythm)


def norm(w):
    return re.sub(r"[^a-z0-9']", "", w.lower())


def ts(s):
    h, m = int(s // 3600), int((s % 3600) // 60)
    return f"{h}:{m:02d}:{s - h * 3600 - m * 60:05.2f}"


def whisper_words(vo_path):
    try:
        import numpy as np, soundfile as sf
        from faster_whisper import WhisperModel
        x, sr = sf.read(vo_path, dtype="float32")
        if x.ndim > 1:
            x = x.mean(1)
        n16 = int(len(x) * 16000 / sr)
        a16 = np.interp(np.linspace(0, len(x) - 1, n16), np.arange(len(x)), x).astype(np.float32)
        wm = WhisperModel("base.en", device="cpu", compute_type="int8")
        segs, _ = wm.transcribe(a16, word_timestamps=True, language="en")
        return [(w.word.strip(), w.start, w.end) for s in segs for w in (s.words or [])]
    except Exception as e:  # noqa
        print(f"whisper unavailable ({e.__class__.__name__}); using proportional word timing")
        return []


def line_words(text, t0, t1, heard):
    words = text.split()
    lens = [max(1, len(norm(w))) for w in words]
    tot = sum(lens)
    prop, t = [], t0
    for L in lens:
        d = (t1 - t0) * L / tot
        prop.append([t, t + d]); t += d
    inside = [h for h in heard if t0 - 0.05 <= (h[1] + h[2]) / 2 <= t1 + 0.05]
    if not inside:
        return list(zip(words, prop))
    sm = difflib.SequenceMatcher(a=[norm(w) for w in words], b=[norm(h[0]) for h in inside], autojunk=False)
    times = [None] * len(words)
    for blk in sm.get_matching_blocks():
        for k in range(blk.size):
            h = inside[blk.b + k]
            times[blk.a + k] = [h[1], h[2]]
    for i in range(len(words)):
        if times[i] is None:
            times[i] = prop[i]
    return list(zip(words, times))


def build(project, vo, timeline_path, out_path):
    tl = json.load(open(timeline_path, encoding="utf-8"))
    heard = whisper_words(vo) if vo and os.path.isfile(vo) else []
    events = []
    for shot in tl["shots"]:
        for ln in shot["lines"]:
            t0, t1 = ln["t"], ln["t"] + ln["d"]
            ww = line_words(ln["text"], t0, t1, heard)
            # Whisper word ends can run past the next word's start; force monotonic starts and clip each
            # word to the next word's start so no two events overlap on screen.
            starts, prev = [], 0.0
            for (_, (ws, _)) in ww:
                prev = max(prev, ws)
                starts.append(prev)
            for i in range(0, len(ww), CHUNK):
                grp = ww[i:i + CHUNK]
                for j, (w, (s, e)) in enumerate(grp):
                    gi = i + j
                    s = starts[gi]
                    s_end = starts[gi + 1] if gi + 1 < len(ww) else max(e, s + 0.05)
                    parts = [(YELLOW + x.upper() + WHITE) if k == j else x.upper() for k, (x, _) in enumerate(grp)]
                    events.append((s, max(s + 0.05, s_end), " ".join(parts)))
    # drop zero-length events that share a start with the next event (same text flashed for <0.1 s)
    events = [e for k, e in enumerate(events) if not (k + 1 < len(events) and abs(events[k + 1][0] - e[0]) < 1e-6)]
    with open(out_path, "w", encoding="utf-8") as f:
        f.write(HDR)
        for s, e, txt in events:
            f.write(f"Dialogue: 0,{ts(s)},{ts(e)},Lower,,0,0,0,,{txt}\n")
    print(f"wrote {out_path}: {len(events)} events, whisper words={len(heard)}")


if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("project")
    ap.add_argument("--vo", default=None)
    ap.add_argument("--timeline", default=None)
    ap.add_argument("--out", default=None)
    a = ap.parse_args()
    p = a.project
    build(p, a.vo or os.path.join(p, "vo.wav"), a.timeline or os.path.join(p, "timeline.json"),
          a.out or os.path.join(p, "captions_v2.ass"))
