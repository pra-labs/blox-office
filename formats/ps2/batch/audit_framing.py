"""Framing audit for one ps2 episode folder: build, render a still at each shot's middle, flag near-uniform frames.

    python batch/audit_framing.py ep25

A flat (blank wall) still has very low grey-level spread. Flagged shots need a camera fix before rendering.
"""
import json, os, subprocess, sys
from PIL import Image, ImageStat

HERE = os.path.dirname(os.path.abspath(__file__))
PILOT = os.path.dirname(HERE)
STILLS = os.path.expanduser("~/.claude/skills/ps2-story-shorts/scripts/stills.py")
BLENDER = "blender"
FLAT_STD = 14.0


def audit(ep):
    d = os.path.join(PILOT, ep)
    b = subprocess.run([BLENDER, "-b", "--factory-startup", "-P", "story.py", "--", "out", "build"],
                       cwd=d, capture_output=True, text=True)
    txt = b.stdout + b.stderr
    if "CHECK OK" not in txt or "Traceback" in txt:
        return {"ep": ep, "status": "BUILD_FAIL", "detail": txt[-300:]}
    tl = json.load(open(os.path.join(d, "timeline.json")))
    times = [round(s["t0"] + 0.6 * (s["t1"] - s["t0"]), 2) for s in tl["shots"]]
    outdir = os.path.join(d, "out", "audit")
    subprocess.run([BLENDER, "-b", os.path.join(d, "out", f"{ep}.blend"), "-P", STILLS, "--", outdir] + [str(t) for t in times],
                   capture_output=True, text=True)
    flagged = []
    for t in times:
        p = os.path.join(outdir, f"s_{t:06.2f}.png")
        g = Image.open(p).convert("L")
        std = ImageStat.Stat(g).stddev[0]
        if std < FLAT_STD:
            flagged.append((t, round(std, 1)))
    return {"ep": ep, "status": "FLAT_SHOTS" if flagged else "OK", "flagged": flagged, "shots": len(times)}


if __name__ == "__main__":
    for ep in sys.argv[1:]:
        print(json.dumps(audit(ep)))
