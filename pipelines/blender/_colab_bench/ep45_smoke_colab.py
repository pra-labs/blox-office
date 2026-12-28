#!/usr/bin/env python3
"""Colab smoke check for ps2 ep45 only: unpack bundle, run story.py in build mode. No render.

Upload pipelines/blender/_colab_bench/ep45_bundle.tar.gz alongside this script.
"""
import glob
import os
import shutil
import subprocess
import tarfile

WORK = "/content/blox_bench"
BLENDER_URL = "https://download.blender.org/release/Blender5.3/blender-5.3.1-linux-x64.tar.xz"
BLENDER_BIN = f"{WORK}/blender-5.3.1-linux-x64/blender"
EP = f"{WORK}/ps2_pilot/ep45"

def run(cmd, **kw):
    return subprocess.run(cmd, check=kw.pop("check", True), **kw)

os.makedirs(WORK, exist_ok=True)
run(["apt-get", "-qq", "update"])
run(["apt-get", "-qq", "install", "-y", "ffmpeg", "xvfb", "libegl1", "libgl1", "libxi6",
     "libxxf86vm1", "libxfixes3", "libxkbcommon0", "libsm6"])

# ffmpeg capability report (libass needed later for caption burn-in, not for build)
flt = subprocess.run(["ffmpeg", "-hide_banner", "-filters"], capture_output=True, text=True).stdout
print("FFMPEG_ASS_FILTER=" + str(any(l.split()[1:2] == ["ass"] or " subtitles " in l for l in flt.splitlines())))
print("FFMPEG_VERSION=" + subprocess.run(["ffmpeg", "-version"], capture_output=True, text=True).stdout.splitlines()[0])

if not os.path.isfile(BLENDER_BIN):
    tar_path = f"{WORK}/blender.tar.xz"
    run(["curl", "-sSL", "-o", tar_path, BLENDER_URL])
    run(["tar", "-xf", tar_path, "-C", WORK])
    os.remove(tar_path)

bundles = glob.glob("/content/**/ep45_bundle.tar.gz", recursive=True) + glob.glob("./ep45_bundle.tar.gz")
assert bundles, "ep45_bundle.tar.gz not found"
with tarfile.open(bundles[0], "r:gz") as t:
    t.extractall(WORK)

env = dict(os.environ, PS2_SKILL=f"{WORK}/ps2_skill", PS2_LIBRARY=f"{WORK}/ps2_skill/library")
p = subprocess.run(
    ["xvfb-run", "-a", BLENDER_BIN, "-b", "--factory-startup", "-P", "story.py", "--", "out", "build"],
    cwd=EP, env=env, capture_output=True, text=True,
)
lines = (p.stdout + p.stderr).splitlines()
keep = [l for l in lines if "CHECK" in l or "Error" in l or "Traceback" in l or "Warning" in l]
print("BLENDER_EXIT=" + str(p.returncode))
print("\n".join(keep[-60:]))
print("---- tail ----")
print("\n".join(lines[-25:]))
