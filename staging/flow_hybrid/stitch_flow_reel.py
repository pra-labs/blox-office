#!/usr/bin/env python3
"""Stitch Google Flow clips into a captioned 9:16 reel. Offline: ffmpeg-full + local faster-whisper large-v3.

    ~/.roblox-shorts-venv/bin/python stitch_flow_reel.py --zip SDET.zip --out <dir> --name <stem> \
        --clip "Manager announces" --clip "Alex confronts Owen" --clip "Maya addresses"

--clip values are video file paths or filename prefixes inside --zip, in playback order. <out>/corrections.json ({"heard": "fixed"},
whole words, punctuation ignored) fixes ASR typos; rerun with --captions-only to reapply without re-transcribing.
"""
import argparse, contextlib, glob, json, os, re, subprocess, sys, zipfile

sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "..", "formats", "ps2", "_shared"))
from captions_ass import HDR, WHITE, YELLOW, ts  # noqa: E402

FF = "/opt/homebrew/opt/ffmpeg-full/bin/ffmpeg"
PROBE = "/opt/homebrew/opt/ffmpeg-full/bin/ffprobe"
MODEL = os.path.expanduser("~/Developer/VoiceStudio/models/models--Systran--faster-whisper-large-v3/snapshots/*/")
FPS, I, TP, LRA = 30, -16.0, -2.0, 11
MAX_WORDS, MAX_CHARS, HOLD = 4, 22, 0.8


def run(*a, cwd=None):
    p = subprocess.run(a, capture_output=True, text=True, cwd=cwd)
    if p.returncode:
        sys.exit(f"{os.path.basename(a[0])} failed:\n{p.stderr[-2000:]}")
    return p


def duration(path):
    return float(run(PROBE, "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", path).stdout)


def loudness(path):
    """(integrated LUFS, true peak dBTP) from the ebur128 summary."""
    e = run(FF, "-hide_banner", "-nostats", "-i", path, "-vn", "-af", "ebur128=peak=true", "-f", "null", "-").stderr
    e = e[e.rindex("Summary:"):]
    return float(re.search(r"I:\s+(\S+) LUFS", e)[1]), float(re.search(r"Peak:\s+(\S+) dBFS", e)[1])


def prep(src, dst):
    """Upscale to 1080x1920@30 and two-pass loudnorm one clip. PCM audio so the concat is gapless."""
    # the video stream sets the length; Flow audio runs about 40 ms longer
    frames = round(float(run(PROBE, "-v", "error", "-select_streams", "v:0", "-show_entries", "stream=duration",
                             "-of", "csv=p=0", src).stdout) * FPS)
    dur = frames / FPS
    base = f"loudnorm=I={I}:TP={TP}:LRA={LRA}"
    err = run(FF, "-hide_banner", "-i", src, "-vn", "-af", base + ":print_format=json", "-f", "null", "-").stderr
    m = json.loads(err[err.rindex("{"):err.rindex("}") + 1])
    af = (f"{base}:measured_I={m['input_i']}:measured_TP={m['input_tp']}:measured_LRA={m['input_lra']}:"
          f"measured_thresh={m['input_thresh']}:offset={m['target_offset']}:linear=true,"
          f"aresample=48000,asetpts=N/SR/TB,apad,atrim=end_sample={frames * 48000 // FPS}")  # loudnorm offsets pts
    vf = f"fps={FPS},scale=1080:1920:flags=lanczos,unsharp=5:5:0.4:5:5:0.0,setsar=1,format=yuv420p"
    # audio in its own pass: with -frames:v in the same command, ffmpeg cut the delayed loudnorm audio short
    wav = dst + ".wav"
    run(FF, "-y", "-i", src, "-vn", "-af", af, "-c:a", "pcm_s16le", "-ar", "48000", "-ac", "2", wav)
    run(FF, "-y", "-i", src, "-i", wav, "-map", "0:v", "-map", "1:a", "-vf", vf, "-frames:v", str(frames),
        "-c:v", "libx264", "-crf", "10", "-preset", "medium", "-c:a", "copy", dst)
    got = len(subprocess.run([FF, "-v", "error", "-i", dst, "-vn", "-ac", "1", "-f", "s16le", "-"],
                             capture_output=True, check=True).stdout) // 2
    if got != frames * 48000 // FPS:
        sys.exit(f"{dst}: {got} audio samples, expected {frames * 48000 // FPS}")
    return dur


def encode(master, dst, audio_filter, ass=None):
    vf = ["-vf", f"ass={os.path.basename(ass)}"] if ass else []
    run(FF, "-y", "-i", os.path.abspath(master), *vf, "-af", audio_filter, "-c:v", "libx264", "-crf", "18",
        "-preset", "slow", "-pix_fmt", "yuv420p", "-r", str(FPS), "-c:a", "aac", "-b:a", "192k", "-ar", "48000",
        "-ac", "2", "-movflags", "+faststart", os.path.abspath(dst), cwd=os.path.dirname(os.path.abspath(dst)))


def final_audio_filter(master, work):
    """Trim the joined track to target after AAC (which shifts loudness and raises true peak)."""
    gain, limit = 0.0, TP - 0.5
    test = os.path.join(work, "audiotest.m4a")
    for _ in range(6):
        af = f"volume={gain:.2f}dB,alimiter=limit={10 ** (limit / 20):.4f}:level=false:latency=true"
        run(FF, "-y", "-i", master, "-vn", "-af", af, "-c:a", "aac", "-b:a", "192k", "-ar", "48000", test)
        i, peak = loudness(test)
        if abs(i - I) <= 0.2 and peak <= TP - 0.05:
            return af
        gain += I - i
        if peak > TP - 0.05:
            limit -= peak - TP + 0.2
    sys.exit(f"could not reach {I} LUFS / {TP} dBTP (got {i} / {peak})")


def transcribe(media, out_json):
    import numpy as np
    from faster_whisper import WhisperModel
    paths = glob.glob(MODEL)
    if not paths:
        sys.exit(f"local whisper model missing: {MODEL}")
    model = WhisperModel(paths[0], device="cpu", compute_type="int8", local_files_only=True)
    # decode with ffmpeg: this venv's PyAV is too new for faster-whisper's own decoder
    pcm = subprocess.run([FF, "-v", "error", "-i", media, "-vn", "-ac", "1", "-ar", "16000", "-f", "f32le", "-"],
                         capture_output=True, check=True).stdout
    segs, _ = model.transcribe(np.frombuffer(pcm, np.float32), language="en", word_timestamps=True, condition_on_previous_text=False,
                               beam_size=5)
    words = [{"word": w.word.strip(), "start": round(w.start, 3), "end": round(w.end, 3),
              "prob": round(w.probability, 3)} for s in segs for w in (s.words or [])]
    with open(out_json, "w") as f:
        json.dump({"words": words}, f, indent=1)


def write_ass(words, cuts, fixes, path):
    """Active-word yellow pop. Chunks break at punctuation, pauses, clip cuts and width limits."""
    key = lambda w: re.sub(r"[^a-z0-9']", "", w.lower())
    fixes = {key(k): v for k, v in fixes.items()}
    ws, merged = [], []
    for w in words:  # Whisper splits "100%" into two tokens
        if merged and w["word"].startswith("%"):
            merged[-1] = {**merged[-1], "word": merged[-1]["word"] + w["word"], "end": w["end"]}
        else:
            merged.append(w)
    for w in merged:
        k = key(w["word"])
        text = w["word"]
        if k in fixes:
            punct = re.search(r"[.,!?]*$", text)[0]
            text = fixes[k] + punct
        clip = sum(w["start"] >= c for c in cuts[:-1])
        ws.append((text, w["start"], w["end"], clip))
    chunks, cur = [], []
    for w in ws:
        if cur and (len(cur) >= MAX_WORDS or len(" ".join(x[0] for x in cur + [w])) > MAX_CHARS
                    or w[3] != cur[-1][3] or w[1] - cur[-1][2] > HOLD or cur[-1][0][-1:] in ".!?"):
            chunks.append(cur)
            cur = []
        cur.append(w)
    chunks.append(cur)
    flat = [w for c in chunks for w in c]
    events, n = [], 0
    for c in chunks:
        for j, w in enumerate(c):
            nxt = flat[n + 1] if n + 1 < len(flat) else None
            end = w[2] + 0.3
            if nxt and nxt[3] == w[3] and nxt[1] - w[2] <= HOLD:
                end = nxt[1]
            end = min(end, cuts[w[3]], nxt[1] if nxt else cuts[-1])
            text = " ".join((YELLOW + x[0].upper() + WHITE) if k == j else x[0].upper() for k, x in enumerate(c))
            if end - w[1] >= 0.01:
                events.append(f"Dialogue: 0,{ts(w[1])},{ts(end)},Lower,,0,0,0,,{text}\n")
            n += 1
    with open(path, "w") as f:
        f.write(HDR.replace("WrapStyle: 2", "WrapStyle: 0") + "".join(events))


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--zip")
    ap.add_argument("--clip", action="append", required=True)
    ap.add_argument("--out", required=True)
    ap.add_argument("--name", required=True)
    ap.add_argument("--captions-only", action="store_true")
    a = ap.parse_args()
    out = os.path.abspath(a.out)
    work = os.path.join(out, "work")
    os.makedirs(work, exist_ok=True)
    master = os.path.join(work, "master.mkv")
    nocaps = os.path.join(out, a.name.split("_")[0] + "_nocaps.mp4")
    timing = os.path.join(out, "vo_timing.json")
    final = os.path.join(out, a.name + "_final.mp4")
    ass = os.path.join(out, "captions.ass")
    cuts_path = os.path.join(work, "cuts.json")

    if not a.captions_only:
        cuts, parts = [], []
        with zipfile.ZipFile(a.zip) if a.zip else contextlib.nullcontext() as z:
            for n, prefix in enumerate(a.clip, 1):
                if os.path.isfile(prefix):
                    with open(prefix, "rb") as f:
                        data = f.read()
                else:
                    hits = [m for m in (z.namelist() if z else []) if m.replace("_", " ").startswith(prefix)]
                    if len(hits) != 1:
                        sys.exit(f"--clip {prefix!r}: not a file, and matched {hits} in the zip")
                    data = z.read(hits[0])
                src = os.path.join(work, f"src{n}.mp4")  # fixed names: archive paths are untrusted
                with open(src, "wb") as f:
                    f.write(data)
                part = os.path.join(work, f"clip{n}.mkv")
                d = prep(src, part)
                cuts.append((cuts[-1] if cuts else 0) + d)
                parts.append(part)
                i, peak = loudness(part)
                print(f"clip{n}: {d:.3f}s {i} LUFS {peak} dBTP")
        listing = os.path.join(work, "concat.txt")
        with open(listing, "w") as f:
            f.write("".join(f"file '{os.path.basename(p)}'\n" for p in parts))
        run(FF, "-y", "-f", "concat", "-safe", "0", "-i", listing, "-c", "copy", master)
        with open(cuts_path, "w") as f:
            json.dump(cuts, f)
        af = final_audio_filter(master, work)
        with open(os.path.join(work, "audio_filter.txt"), "w") as f:
            f.write(af)
        encode(master, nocaps, af)
        transcribe(master, timing)

    cuts = json.load(open(cuts_path))
    words = json.load(open(timing))["words"]
    cpath = os.path.join(out, "corrections.json")
    fixes = json.load(open(cpath)) if os.path.exists(cpath) else {}
    write_ass(words, cuts, fixes, ass)
    encode(master, final, open(os.path.join(work, "audio_filter.txt")).read(), ass)

    sheet = os.path.join(out, "contact_sheet.jpg")
    total = cuts[-1]
    times = [total * (k + 0.5) / 6 for k in range(6)] if total < 22 else [2, 6, 10, 14, 18, 22]
    inputs = [x for t in times for x in ("-ss", f"{t:.3f}", "-i", final)]
    graph = "".join(f"[{k}:v]scale=360:640[v{k}];" for k in range(6))
    graph += "".join(f"[v{k}]" for k in range(6)) + "xstack=inputs=6:layout=0_0|w0_0|w0+w1_0|0_h0|w0_h0|w0+w1_h0"
    run(FF, "-y", *inputs, "-filter_complex", graph, "-frames:v", "1", "-q:v", "3", sheet)

    i, peak = loudness(final)
    print(run(PROBE, "-v", "error", "-show_entries",
              "stream=codec_name,width,height,r_frame_rate,pix_fmt,sample_rate,channels:format=duration",
              "-of", "compact", final).stdout.strip())
    print(f"final: {i} LUFS, {peak} dBTP -> {'PASS' if abs(i - I) <= 0.3 and peak <= TP else 'FAIL'}")
    print("TRANSCRIPT:", " ".join(w["word"] for w in words))
    print("LOW-CONFIDENCE:", [(w["word"], w["start"], w["prob"]) for w in words if w["prob"] < 0.6])
    print(final)


if __name__ == "__main__":
    main()
