#!/usr/bin/env python3
"""Reel scheduler: 3 reels a day (IST 08:00 breakfast, 13:00 lunch, 20:00 dinner).

Instagram has no native scheduling, so cron runs `run` every 10 minutes on OCI.
`run` publishes the oldest pending reel whose slot time has passed. Reels more than
60 minutes late are marked MISSED rather than posted. Publishing goes through
ig_publish.py, which does the checks and writes the receipt.

Modes:
  build   Create publish/queue.json from episodes ep02..ep20 (in order).
  run     Publish the next due reel (cron, every 10 min).
  status  Print queue counts.
"""
import argparse
import json
import os
import subprocess
import sys
from datetime import date, datetime, timedelta, timezone
from pathlib import Path

IST = timezone(timedelta(hours=5, minutes=30))
SLOT_TIMES = ["08:00", "13:00", "20:00"]  # IST: breakfast, lunch, dinner
START = date(2026, 12, 28)
MAX_LATE = timedelta(minutes=60)
ROOT = Path(__file__).resolve().parents[2]
QUEUE = ROOT / "publish" / "queue.json"
EPISODES = ROOT / "episodes" / "sdet_reels"
PACKS = ROOT / "staging" / "packs"
PUBLISHER = ROOT / "shared" / "tools" / "ig_publish.py"
# Host-specific: directory on the OCI host that serves finished mp4s to Instagram.
# Set BLOX_MEDIA_DIR in the host's environment (see shared/tools/ig.env.example). Unset = local episode folders only.
MEDIA_DIR = Path(os.environ["BLOX_MEDIA_DIR"]) if os.environ.get("BLOX_MEDIA_DIR") else None
FIRST, LAST = "ep02", "ep20"  # ep01 is already posted (slot ep01-friday-deploy-v2)


def utc_iso(dt):
    return dt.astimezone(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")


def parse(ts):
    return datetime.strptime(ts, "%Y-%m-%dT%H:%M:%SZ").replace(tzinfo=timezone.utc)


def load():
    return json.loads(QUEUE.read_text(encoding="utf-8")) if QUEUE.exists() else []


def save(items):
    QUEUE.parent.mkdir(parents=True, exist_ok=True)
    QUEUE.write_text(json.dumps(items, indent=2) + "\n", encoding="utf-8")


def build():
    folders = sorted(p.name for p in EPISODES.iterdir()
                     if p.is_dir() and FIRST <= p.name[:4] <= LAST)
    slots = []
    day = START
    while len(slots) < len(folders):
        for hhmm in SLOT_TIMES:
            h, m = map(int, hhmm.split(":"))
            slots.append(utc_iso(datetime(day.year, day.month, day.day, h, m, tzinfo=IST)))
        day += timedelta(days=1)
    items = [{"slot_id": f, "publish_at": slots[i], "status": "PENDING"}
             for i, f in enumerate(folders)]
    save(items)
    print(f"queue: {len(items)} reels, {items[0]['publish_at']} .. {items[-1]['publish_at']}")


def run():
    items = load()
    now = datetime.now(timezone.utc)
    due = [i for i in items if i["status"] == "PENDING" and parse(i["publish_at"]) <= now]
    if not due:
        print(f"{utc_iso(now)} nothing due")
        return 0
    item = min(due, key=lambda i: i["publish_at"])
    if now - parse(item["publish_at"]) > MAX_LATE:
        item["status"] = "MISSED"
        save(items)
        print(f"{utc_iso(now)} {item['slot_id']} missed (late > 60 min)")
        return 0
    folder = item["slot_id"]
    name = f"{folder[:4]}_final.mp4"
    candidates = [EPISODES / folder / name] + ([MEDIA_DIR / name] if MEDIA_DIR else [])
    video = next((p for p in candidates if p.exists()), None)
    if video is None:
        item["status"] = "FAILED"
        save(items)
        print(f"{utc_iso(now)} {folder} video not found")
        return 1
    social = PACKS / folder / "social_publish.txt"
    proc = subprocess.run([sys.executable, str(PUBLISHER), str(video), "--slot-id", folder,
                           "--social-file", str(social), "--live", "--confirm"],
                          capture_output=True, text=True)
    print(proc.stdout.strip())
    if proc.returncode == 0:
        item["status"] = "PUBLISHED"
    else:
        item["status"] = "FAILED"
        print(proc.stderr.strip()[-500:], file=sys.stderr)
    save(items)
    return proc.returncode


def status():
    items = load()
    counts = {}
    for i in items:
        counts[i["status"]] = counts.get(i["status"], 0) + 1
    print(json.dumps(counts))
    return 0


if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("mode", choices=["build", "run", "status"])
    args = ap.parse_args()
    if args.mode == "build":
        build()
        sys.exit(0)
    sys.exit({"run": run, "status": status}[args.mode]())
