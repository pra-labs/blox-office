#!/usr/bin/env python3
"""VO + word timing + lip-sync RMS + SFX mix for one character intro.

    ~/.roblox-shorts-venv/bin/python audio.py me [--lang hinglish|hindi] [--reuse-raw]
Needs VoiceStudio on 127.0.0.1:3900 and the local faster-whisper large-v3. Writes audio/<char>_<lang>/.
"""
import argparse, difflib, glob, json, os, re, subprocess, sys, unicodedata, urllib.request, wave

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
FF = "/opt/homebrew/opt/ffmpeg-full/bin/ffmpeg"
MODEL = os.path.expanduser("~/Developer/VoiceStudio/models/models--Systran--faster-whisper-large-v3/snapshots/*/")
SR, FPS, SPF = 48000, 30, 1600
LEAD, TAIL, MIN_S, MAX_S = 0.4, 0.9, 10.0, 13.0
I, TP = -16.0, -2.0


def ff(*a, data=None):
    p = subprocess.run([FF, "-hide_banner", "-nostats", "-y", *a], input=data, capture_output=True)
    if p.returncode:
        sys.exit(p.stderr.decode()[-2000:])
    return p


def pcm(path, sr=SR, ch=1):
    return np.frombuffer(ff("-v", "error", "-i", path, "-vn", "-ac", str(ch), "-ar", str(sr), "-f", "f32le", "-").stdout,
                         np.float32)


def save(path, x):
    """x: float32, shape (n, 2)."""
    with wave.open(path, "wb") as w:
        w.setnchannels(x.shape[1])
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes((np.clip(x, -1, 1) * 32767).astype("<i2").tobytes())


def loudnorm(src, dst, n):
    """Two-pass loudnorm to exactly n samples of 48 kHz stereo (loudnorm offsets pts, so re-stamp before trimming)."""
    base = f"loudnorm=I={I}:TP={TP}:LRA=11"
    err = ff("-i", src, "-af", base + ":print_format=json", "-f", "null", "-").stderr.decode()
    m = json.loads(err[err.rindex("{"):err.rindex("}") + 1])
    af = (f"{base}:measured_I={m['input_i']}:measured_TP={m['input_tp']}:measured_LRA={m['input_lra']}:"
          f"measured_thresh={m['input_thresh']}:offset={m['target_offset']}:linear=true,"
          f"aresample={SR},asetpts=N/SR/TB,apad,atrim=end_sample={n}")
    ff("-i", src, "-af", af, "-ar", str(SR), "-ac", "2", "-c:a", "pcm_s16le", dst)
    got = len(pcm(dst))
    if got != n:
        sys.exit(f"{dst}: {got} samples, expected {n}")


def measure(path):
    e = ff("-i", path, "-af", "ebur128=peak=true", "-f", "null", "-").stderr.decode()
    e = e[e.rindex("Summary:"):]
    return float(re.search(r"I:\s+(\S+) LUFS", e)[1]), float(re.search(r"Peak:\s+(\S+) dBFS", e)[1])


def sfx(kind):
    rng = np.random.default_rng(7)
    t = lambda d: np.arange(int(d * SR)) / SR
    if kind == "whoosh":
        x = t(0.45)
        noise = np.convolve(rng.standard_normal(len(x)), np.ones(24) / 24, "same")
        return noise * np.sin(np.pi * x / 0.45) ** 2 * 0.5
    if kind == "pop":
        x = t(0.12)
        return np.sin(2 * np.pi * (420 * x + 1800 * x * x)) * np.exp(-x * 38) * 0.35
    if kind == "laptop_shut":
        x = t(0.25)
        click = rng.standard_normal(len(x)) * np.exp(-x * 160) * 0.35
        return click + np.sin(2 * np.pi * 95 * x) * np.exp(-x * 24) * 0.55
    if kind == "mug_clink":
        x = t(0.4)
        return sum(np.sin(2 * np.pi * f * x) for f in (2093, 3250, 4410)) * np.exp(-x * 14) * 0.09
    if kind == "alert_ding":
        x = t(0.6)
        return (np.sin(2 * np.pi * 880 * x) + 0.6 * np.sin(2 * np.pi * 1318.5 * x)) * np.exp(-x * 7) * 0.2
    raise ValueError(kind)


KOKORO = os.path.expanduser("~/.faceless-shorts/kokoro/")


def synth(voice, text, out, speed):
    if voice["engine"] == "kokoro":
        from kokoro_onnx import Kokoro
        k = Kokoro(KOKORO + "kokoro-v1.0.onnx", KOKORO + "voices-v1.0.bin")
        style = sum(k.get_voice_style(v) * w for v, w in voice["mix"].items())
        samples, sr = k.create(text, voice=style, speed=speed, lang="hi")
        with wave.open(out, "wb") as w:
            w.setnchannels(1)
            w.setsampwidth(2)
            w.setframerate(sr)
            w.writeframes((np.clip(samples, -1, 1) * 32767).astype("<i2").tobytes())
        return
    body = {"model": "omnivoice", "input": text, "response_format": "wav", "language": "Hindi", "speed": speed,
            **{k: voice[k] for k in ("voice", "instruct", "seed")}}
    req = urllib.request.Request("http://127.0.0.1:3900/v1/audio/speech", json.dumps(body).encode(),
                                 {"Content-Type": "application/json"})
    with open(out, "wb") as f:
        f.write(urllib.request.urlopen(req, timeout=900).read())


def median_f0(x):
    """Rough autocorrelation median F0 of 16 kHz mono voiced frames."""
    out = []
    for i in range(0, len(x) - 1024, 256):
        s = x[i:i + 1024]
        if np.sqrt((s ** 2).mean()) < 0.03:
            continue
        s = s - s.mean()
        a = np.correlate(s, s, "full")[1023:]
        lo, hi = 16000 // 400, 16000 // 65
        w = a[lo:hi]
        m = w.max()
        if m < 0.45 * a[0]:
            continue
        p = [j for j in range(1, len(w) - 1) if w[j] >= w[j - 1] and w[j] >= w[j + 1] and w[j] > 0.85 * m]
        if p:
            out.append(16000 / (lo + p[0]))
    return int(round(float(np.median(out))))


def norm(w):
    """Letters, digits and combining marks only (Devanagari vowel signs are marks)."""
    return "".join(c for c in w.lower() if unicodedata.category(c)[0] in "LNM" and c != "\u093c")


def match(tokens, heard):
    """Character-level alignment of the TTS tokens to Whisper's words; unmatched tokens are interpolated."""
    hc, ht = "", []
    for w in heard:
        s = norm(w.word)
        for k, c in enumerate(s):
            d = (w.end - w.start) / len(s)
            hc += c
            ht.append((w.start + k * d, w.start + (k + 1) * d))
    parts = [norm(t) or "x" for t in tokens]
    sc = "".join(parts)
    at = [None] * len(sc)
    for b in difflib.SequenceMatcher(a=sc, b=hc, autojunk=False).get_matching_blocks():
        for k in range(b.size):
            at[b.a + k] = ht[b.b + k]
    times, pos = [], 0
    for p in parts:
        hit = [x for x in at[pos:pos + len(p)] if x]
        times.append([hit[0][0], hit[-1][1]] if len(hit) >= max(1, len(p) // 3) else None)
        pos += len(p)
    return times


def fill(tokens, times, voiced):
    parts = [norm(t) or "x" for t in tokens]
    i = 0
    while i < len(times):
        if times[i] is None:
            j = i
            while j < len(times) and times[j] is None:
                j += 1
            a = times[i - 1][1] if i else voiced[0]
            b = times[j][0] if j < len(times) else voiced[1]
            weight = np.cumsum([0] + [len(parts[k]) for k in range(i, j)])
            for k in range(i, j):
                times[k] = [a + (max(b, a) - a) * weight[k - i] / weight[-1],
                            a + (max(b, a) - a) * weight[k - i + 1] / weight[-1]]
            i = j
        i += 1
    return times


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("char")
    ap.add_argument("--lang", choices=["hinglish", "hindi"], default="hinglish")
    ap.add_argument("--reuse-raw", action="store_true")
    a = ap.parse_args()
    spec = json.load(open(os.path.join(HERE, "scripts_hinglish.json")))[a.char]
    pre = "hindi_" if a.lang == "hindi" else ""
    caps, tts, say, sent = [], [], [], []
    for i, s in enumerate(spec["sentences"]):
        c, t = s[pre + "caption"].split(), s[pre + "tts"].split()
        assert len(c) == len(t), s
        caps += c
        tts += t
        say += s[(pre + "tts") if pre else "tts_deva"].split()
        sent += [i] * len(c)
    out = os.path.join(HERE, "audio", f"{a.char}_{a.lang}")
    os.makedirs(out, exist_ok=True)
    raw = os.path.join(out, "raw.wav")
    voice = spec["voice"]
    speed = voice["speed"]
    for _ in range(3):
        if not (a.reuse_raw and os.path.exists(raw)):
            synth(voice, " ".join(say).replace("_", " "), raw, speed)  # "_" keeps spelled-out letters one token
        secs = len(pcm(raw)) / SR
        if secs <= MAX_S - LEAD - TAIL + 0.3 or a.reuse_raw:
            break
        speed = round(speed * secs / (MAX_S - LEAD - TAIL), 2)
    x = pcm(raw)
    if voice["nudge_st"]:
        x = np.frombuffer(ff("-v", "error", "-i", raw, "-af", f"rubberband=pitch={2 ** (voice['nudge_st'] / 12):.5f}:"
                             "formant=preserved:pitchq=quality", "-ac", "1", "-ar", str(SR), "-f", "f32le", "-").stdout,
                          np.float32)
    if voice.get("eq"):
        x = np.frombuffer(ff("-v", "error", "-f", "f32le", "-ar", str(SR), "-ac", "1", "-i", "-", "-af", voice["eq"],
                             "-f", "f32le", "-", data=x.tobytes()).stdout, np.float32)
    loud = np.flatnonzero(np.abs(x) > 0.012)
    if not len(loud):
        sys.exit("TTS returned silence; try another seed")
    x = x[max(0, loud[0] - int(0.03 * SR)):loud[-1] + int(0.12 * SR)]
    tempo = max(1.0, len(x) / SR / (MAX_S - LEAD - TAIL))
    if tempo > 1.2:
        sys.exit(f"speech is {len(x) / SR:.1f}s, too long for {MAX_S}s")
    trimmed = os.path.join(out, "trim.wav")
    save(trimmed, np.repeat(x[:, None], 2, 1))
    if tempo > 1.0:
        x = np.frombuffer(ff("-v", "error", "-i", trimmed, "-af", f"atempo={tempo:.4f}", "-ac", "1", "-f", "f32le",
                             "-").stdout, np.float32)
    dur = min(MAX_S, max(MIN_S, LEAD + len(x) / SR + TAIL))
    frames = int(round(dur * FPS))
    n = frames * SPF
    padded = np.zeros(n, np.float32)
    lead = int(LEAD * SR)
    padded[lead:lead + len(x)] = x[:n - lead]
    save(trimmed, np.repeat(padded[:, None], 2, 1))
    vo = os.path.join(out, "vo.wav")
    loudnorm(trimmed, vo, n)
    os.remove(trimmed)

    mono = pcm(vo)
    r = np.sqrt((mono[:n].reshape(frames, SPF) ** 2).mean(1))
    r = np.clip(r / np.percentile(r[r > 0.01], 95), 0, 1)
    r[r < 0.08] = 0

    from faster_whisper import WhisperModel
    model = WhisperModel(glob.glob(MODEL)[0], device="cpu", compute_type="int8", local_files_only=True)
    segs, _ = model.transcribe(pcm(vo, 16000), language="hi", word_timestamps=True, condition_on_previous_text=False,
                               beam_size=5)
    heard = [w for s in segs for w in (s.words or [])]
    voiced = (float(np.flatnonzero(r)[0]) / FPS, float(np.flatnonzero(r)[-1] + 1) / FPS)
    # Whisper writes English words in Latin, so match against both spellings
    mixed, deva = match(tts, heard), match(say, heard)
    times = fill(say, [m or d for m, d in zip(mixed, deva)], voiced)
    # start = Whisper's word start; only a start that lands in silence moves to the next energy onset
    on = np.flatnonzero(r)
    raw_starts, prev = [t[0] for t in times], -0.05
    for t in times:
        k = np.searchsorted(on, int(t[0] * FPS + 1e-6))
        if k < len(on) and on[k] > int(t[0] * FPS + 1e-6):
            t[0] = on[k] / FPS
        t[0] = prev = max(t[0], prev + 0.05)
    for i, t in enumerate(times):
        t[1] = max(t[1], t[0] + 0.08)
        if i + 1 < len(times):
            t[1] = min(t[1], times[i + 1][0])
    words = [{"w": c, "start": round(float(t[0]), 3), "end": round(float(t[1]), 3), "sentence": s}
             for c, t, s in zip(caps, times, sent)]

    cues = []
    for kind, word, *offset in spec["cues"]:
        hits = [w["start"] for c, w in zip([s for s in spec["sentences"] for s in s["caption"].split()], words)
                if c.startswith(word)]
        if not hits:
            sys.exit(f"cue word {word!r} not found")
        t = round(hits[0] + (offset[0] if offset else 0), 3)
        cues.append({"t": t, "type": kind})
    fx = np.zeros(n)
    for c in cues:
        s = sfx(c["type"])
        k = int(c["t"] * SR)
        s = s[:n - k]
        fx[k:k + len(s)] += s
    premix = os.path.join(out, "premix.wav")
    save(premix, pcm(vo, ch=2).reshape(-1, 2) + (0.28 * fx)[:, None])
    mix = os.path.join(out, "mix.wav")
    loudnorm(premix, mix, n)

    # verify after AAC, which shifts loudness and raises true peak; trim the wav until the encode passes
    gain, limit, m4a = 0.0, TP - 0.5, os.path.join(out, "check.m4a")
    for _ in range(6):
        ff("-i", mix, "-af", f"volume={gain:.2f}dB,alimiter=limit={10 ** (limit / 20):.4f}:level=false:latency=true,"
           f"apad,atrim=end_sample={n}", "-c:a", "pcm_s16le", "-ar", str(SR), premix)
        ff("-i", premix, "-c:a", "aac", "-b:a", "192k", m4a)
        lufs, peak = measure(m4a)
        if abs(lufs - I) <= 0.2 and peak <= TP - 0.05:
            break
        gain += I - lufs
        if peak > TP - 0.05:
            limit -= peak - TP + 0.2
    else:
        sys.exit(f"could not reach target: {lufs} LUFS {peak} dBTP")
    os.replace(premix, mix)
    os.remove(m4a)
    assert len(pcm(mix)) == n

    transcript = " ".join(w.word.strip() for w in heard)
    json.dump({"voice": voice["label"] + f", speed {speed}", "f0_hz": median_f0(pcm(vo, 16000)), "duration": frames / FPS, "frames": frames, "fps": FPS,
               "rms": [round(float(v), 3) for v in r], "words": words, "cues": cues, "tempo": round(tempo, 3),
               "heard": transcript, "lufs_aac": lufs, "tp_aac": peak},
              open(os.path.join(out, "vo_timing.json"), "w"), ensure_ascii=False, indent=1)
    print(f"{out}: {frames / FPS:.2f}s tempo {tempo:.3f} {lufs} LUFS {peak} dBTP")
    print("F0    :", median_f0(pcm(vo, 16000)), "Hz  speed", speed, " tempo", round(tempo, 3))
    print("DELTA :", [(w["w"], round(w["start"] - rs, 3)) for w, rs in zip(words, raw_starts)
                      if w["w"].strip("'.,?!…") in ("aur", "Friday", "Mere", "Sapne")])
    print("SCRIPT:", " ".join(say))
    print("HEARD :", transcript)
    print("WORDS :", [(w["w"], w["start"], w["end"]) for w in words])
    print("CUES  :", cues)


if __name__ == "__main__":
    main()
