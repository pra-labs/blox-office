"""Motor hum + cable roll driven by motion.json (written by scene.py), ducked under the voice."""
import json, wave
import numpy as np

SR = 48000
m = np.array(json.load(open("motion.json")))            # per frame: cabin z, stall 0..1
n = len(m) * SR // 30
t = np.arange(n) / SR
up = lambda a: np.interp(t, np.arange(len(a)) / 30, a)
speed = up(np.clip(np.abs(np.gradient(m[:, 0])) * 30 / 1.5, 0, 1))
stall = up(m[:, 1])

with wave.open("vo.wav") as w:
    vo = np.frombuffer(w.readframes(w.getnframes()), np.int16).astype(float) / 32768
    ch, sr = w.getnchannels(), w.getframerate()
assert sr == SR
vo = vo.reshape(-1, ch).mean(1)
vo = np.pad(vo, (0, max(0, n - len(vo))))[:n]
k = SR // 10
env = np.convolve(np.abs(vo), np.ones(k) / k, "same")
duck = 1 - 0.6 * np.clip(env / 0.05, 0, 1)

# motor: low harmonics; pitch sags and wobbles while stalled
phase = 2 * np.pi * np.cumsum(62 - 16 * stall + 5 * stall * np.sin(2 * np.pi * 9 * t)) / SR
hum = sum(np.sin(phase * h) / h for h in (1, 2, 3, 5))
hum *= np.clip(speed * 1.5 + stall, 0, 1) * 0.045
# cable: band-limited noise with a ticking flutter that follows cabin speed
noise = np.random.default_rng(5).standard_normal(n)
noise = np.convolve(noise, np.ones(12) / 12, "same") - np.convolve(noise, np.ones(120) / 120, "same")
roll = noise * (0.7 + 0.3 * np.sin(2 * np.pi * np.cumsum(14 * speed) / SR)) * speed * 0.09

fade = np.minimum(1, np.minimum(t / 0.05, (t[-1] - t) / 0.05))
for name, x in (("hum", hum), ("roll", roll)):
    y = np.clip(x * duck * fade, -1, 1)
    with wave.open(f"audio/sfx/{name}.wav", "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes((y * 32767).astype(np.int16).tobytes())
    print(name, "peak", round(float(np.abs(y).max()), 3))
