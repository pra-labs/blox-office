#!/usr/bin/env python3
"""
Colab Free T4 benchmark script for ep24-midnight-cert-bomb (Blender 5.3.1, Eevee, 16 samples).
Upload pipelines/blender/_colab_bench/ep24_bundle.tar.gz to /content/ep24_bundle.tar.gz first.
"""
import json
import os
import shutil
import subprocess
import time

WORK = "/content/blox_bench"
BUNDLE = "/content/ep24_bundle.tar.gz"
BLENDER_URL = "https://download.blender.org/release/Blender5.3/blender-5.3.1-linux-x64.tar.xz"
BLENDER_DIR = f"{WORK}/blender-5.3.1-linux-x64"
BLENDER_BIN = f"{BLENDER_DIR}/blender"

t_all = time.time()

# 1. Setup (headless GL deps + Blender 5.3.1 tarball + unpack bundle)
t0 = time.time()
os.makedirs(WORK, exist_ok=True)
subprocess.run(["nvidia-smi", "--query-gpu=name,memory.total", "--format=csv,noheader"], check=False)
subprocess.run(
    ["apt-get", "-qq", "update"],
    check=True,
)
subprocess.run(
    ["apt-get", "-qq", "install", "-y", "ffmpeg", "xvfb", "libegl1", "libgl1", "libxi6", "libxxf86vm1", "libxfixes3", "libxkbcommon0", "libsm6"],
    check=True,
)
if not os.path.isfile(BLENDER_BIN):
    tar_path = f"{WORK}/blender.tar.xz"
    subprocess.run(["curl", "-sSL", "-o", tar_path, BLENDER_URL], check=True)
    subprocess.run(["tar", "-xf", tar_path, "-C", WORK], check=True)
    os.remove(tar_path)

subprocess.run(["tar", "-xzf", BUNDLE, "-C", WORK], check=True)

# Patch macOS Homebrew ffmpeg paths to Linux system ffmpeg/ffprobe inside the temp copy
render_py = f"{WORK}/blender-pilot/render_episode.py"
with open(render_py, "r", encoding="utf-8") as f:
    src = f.read()
src = src.replace("/opt/homebrew/opt/ffmpeg-full/bin/ffmpeg", shutil.which("ffmpeg") or "ffmpeg")
src = src.replace("/opt/homebrew/opt/ffmpeg-full/bin/ffprobe", shutil.which("ffprobe") or "ffprobe")
with open(render_py, "w", encoding="utf-8") as f:
    f.write(src)

mix_sh = f"{WORK}/staging-packs/ep24-midnight-cert-bomb/audio/mix.sh"
if os.path.isfile(mix_sh):
    with open(mix_sh, "r", encoding="utf-8") as f:
        ms = f.read()
    ms = ms.replace("/opt/homebrew/opt/ffmpeg-full/bin/ffmpeg", shutil.which("ffmpeg") or "ffmpeg")
    ms = ms.replace("/opt/homebrew/opt/ffmpeg-full/bin/ffprobe", shutil.which("ffprobe") or "ffprobe")
    with open(mix_sh, "w", encoding="utf-8") as f:
        f.write(ms)

setup_s = time.time() - t0

# 2. Render + Encode + Mix + Burn + Cleanup (xvfb-run provides EGL/GLX display for Eevee headless)
t1 = time.time()
subprocess.run(
    [
        "xvfb-run", "-a",
        BLENDER_BIN, "--background", "--python", render_py,
        "--", "--pack", f"{WORK}/staging-packs/ep24-midnight-cert-bomb", "--render",
    ],
    check=True,
)
render_post_s = time.time() - t1

total_s = time.time() - t_all
out_mp4 = f"{WORK}/blender-pilot/ep24-midnight-cert-bomb/ep24-midnight-cert-bomb_blender.mp4"
print("BENCH_RESULT=" + json.dumps({
    "setup_s": round(setup_s, 2),
    "render_post_s": round(render_post_s, 2),
    "total_s": round(total_s, 2),
    "out_mp4": out_mp4,
    "out_mb": round(os.path.getsize(out_mp4) / (1024 * 1024), 2) if os.path.isfile(out_mp4) else 0,
}))
