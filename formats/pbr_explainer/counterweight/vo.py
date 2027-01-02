"""Fit vo_raw.wav to ~29.6 s, then word-time it and write vo_timing.json + captions.ass."""
import difflib, json, re, subprocess, wave
import numpy as np
from faster_whisper import WhisperModel

FF = "/opt/homebrew/opt/ffmpeg-full/bin/ffmpeg"

def dur(p):
    with wave.open(p) as w:
        return w.getnframes() / w.getframerate()

trim = "silenceremove=start_periods=1:start_threshold=-45dB,areverse,silenceremove=start_periods=1:start_threshold=-45dB,areverse"
subprocess.run([FF, "-y", "-v", "error", "-i", "vo_raw.wav", "-af", trim, "-ar", "48000", "vo_trim.wav"], check=True)
tempo = dur("vo_trim.wav") / 29.6
subprocess.run([FF, "-y", "-v", "error", "-i", "vo_trim.wav", "-af", f"atempo={tempo:.4f},apad=whole_dur=30", "-t", "30", "vo.wav"], check=True)
print("tempo", round(tempo, 3))

lines = open("script.txt").read().strip().splitlines()
pcm = subprocess.run([FF, "-v", "error", "-i", "vo.wav", "-f", "f32le", "-ac", "1", "-ar", "16000", "-"], capture_output=True, check=True).stdout
segs, _ = WhisperModel("small.en", compute_type="int8").transcribe(np.frombuffer(pcm, np.float32), word_timestamps=True)
heard = [(w.word, w.start, w.end) for s in segs for w in s.words]
norm = lambda s: re.sub(r"[^a-z]", "", s.lower())
words = [w for l in lines for w in l.split()]
sm = difflib.SequenceMatcher(a=[norm(w) for w in words], b=[norm(h[0]) for h in heard], autojunk=False)
times = [None] * len(words)
for a, b, n in sm.get_matching_blocks():
    for k in range(n):
        times[a + k] = heard[b + k][1:]
print("matched", sum(t is not None for t in times), "/", len(words))
i = 0
while i < len(words):  # spread unmatched words over the gap between matched neighbours
    if times[i] is None:
        j = i
        while j < len(words) and times[j] is None:
            j += 1
        s = times[i - 1][1] if i else 0.0
        e = times[j][0] if j < len(words) else 29.6
        for k in range(i, j):
            times[k] = (s + (e - s) * (k - i) / (j - i), s + (e - s) * (k - i + 1) / (j - i))
        i = j
    i += 1

timing, i = [], 0
for l in lines:
    n = len(l.split())
    ws = [[w, round(times[i + k][0], 2), round(times[i + k][1], 2)] for k, w in enumerate(l.split())]
    timing.append({"text": l, "start": ws[0][1], "end": ws[-1][2], "words": ws})
    i += n
json.dump(timing, open("vo_timing.json", "w"), indent=1)

def ts(t):
    return f"0:{int(t // 60):02d}:{t % 60:05.2f}"

head = """[Script Info]
ScriptType: v4.00+
PlayResX: 1080
PlayResY: 1920
[V4+ Styles]
Format: Name,Fontname,Fontsize,PrimaryColour,SecondaryColour,OutlineColour,BackColour,Bold,Italic,Underline,StrikeOut,ScaleX,ScaleY,Spacing,Angle,BorderStyle,Outline,Shadow,Alignment,MarginL,MarginR,MarginV,Encoding
Style: C,Arial,70,&H00FFFFFF,&H00FFFFFF,&H00101010,&H80000000,-1,0,0,0,100,100,0,0,1,6,2,2,80,80,300,1
[Events]
Format: Layer,Start,End,Style,Name,MarginL,MarginR,MarginV,Effect,Text
"""
ev = []
for li, ln in enumerate(timing):
    ws, chunks, cur = ln["words"], [], []
    for w in ws:
        cur.append(w)
        if len(cur) == 4 or w[0][-1] in ",.":
            chunks.append(cur); cur = []
    if cur:
        chunks.append(cur)
    for ci, c in enumerate(chunks):
        if ci + 1 < len(chunks):
            stop = chunks[ci + 1][0][1]
        else:
            stop = timing[li + 1]["start"] if li + 1 < len(timing) else 30.0
        for k, w in enumerate(c):
            end = c[k + 1][1] if k + 1 < len(c) else stop
            text = " ".join(("{\\c&H48BEFF&}" + x[0] + "{\\c&HFFFFFF&}") if x is w else x[0] for x in c)
            ev.append(f"Dialogue: 0,{ts(w[1] if k or ci or li else 0)},{ts(end)},C,,0,0,0,,{text}")
open("captions.ass", "w").write(head + "\n".join(ev) + "\n")
for l in timing:
    print(f"{l['start']:6.2f} {l['end']:6.2f} {l['text']}")
