"""Server hum (follows load) + packet clicks, from events.json, ducked under the voice."""
import json, wave
import numpy as np

SR = 48000
ev = json.load(open("events.json"))
n = 30 * SR; t = np.arange(n) / SR
load = np.interp(t, np.arange(len(ev["load"])) / 30, ev["load"])
with wave.open("vo.wav") as w:
    vo = np.frombuffer(w.readframes(w.getnframes()), np.int16).astype(float) / 32768
    ch = w.getnchannels(); assert w.getframerate() == SR
vo = vo.reshape(-1, ch).mean(1); vo = np.pad(vo, (0, max(0, n - len(vo))))[:n]
k = SR // 10
duck = 1 - 0.6 * np.clip(np.convolve(np.abs(vo), np.ones(k) / k, "same") / 0.05, 0, 1)
hum = sum(np.sin(2 * np.pi * f * t) * a for f, a in ((55, 1.0), (110, 0.5), (165, 0.25))) * (0.018 + 0.035 * load)
clicks = np.zeros(n)
m = int(0.03 * SR); tm = np.arange(m) / SR
blip = np.sin(2 * np.pi * 1800 * tm) * np.exp(-tm * 180) * 0.16
for c in ev["clicks"]:
    i = int(c * SR)
    if i + m < n: clicks[i:i + m] += blip
fade = np.minimum(1, np.minimum(t / 0.05, (t[-1] - t) / 0.05))
for name, x in (("hum", hum), ("clicks", clicks)):
    y = np.clip(x * duck * fade, -1, 1)
    with wave.open(f"audio/sfx/{name}.wav", "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((y * 32767).astype(np.int16).tobytes())
    print(name, "peak", round(float(np.abs(y).max()), 3))
