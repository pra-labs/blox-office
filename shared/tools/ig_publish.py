#!/usr/bin/env python3
"""Publish a finished Reel to an Instagram Professional account via the Graph API.

Dry-run is the default. Nothing is posted unless --live AND --confirm are passed.

Config comes from environment variables only (see docs/instagram-reels-api.md):
  IG_USER_ID, IG_ACCESS_TOKEN, IG_GRAPH_API_VERSION (default v21.0),
  MEDIA_STAGING_BASE_URL (public HTTPS folder where the mp4 is served).

Usage:
  ig_publish.py <final.mp4> --slot-id ep20-jwt-never-expires --caption-file caption.txt
  ig_publish.py <final.mp4> --slot-id ... --caption-file ... --live --confirm
"""
import argparse
import datetime as dt
import json
import os
import subprocess
import sys
import time
import urllib.error
import urllib.parse
import urllib.request
from pathlib import Path

import shutil
FFPROBE = next((p for p in ("/opt/homebrew/opt/ffmpeg-full/bin/ffprobe",) if Path(p).exists()),
               shutil.which("ffprobe") or "ffprobe")
RECEIPTS = Path(__file__).resolve().parents[2] / "publish" / "publish-receipts.jsonl"
MAX_CAPTION = 2200
MAX_BYTES = 300 * 1024 * 1024


def now():
    return dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")


def log_receipt(entry):
    RECEIPTS.parent.mkdir(parents=True, exist_ok=True)
    with RECEIPTS.open("a", encoding="utf-8") as f:
        f.write(json.dumps({"ts": now(), "platform": "instagram", **entry}) + "\n")


def already_published(slot_id):
    if not RECEIPTS.exists():
        return None
    hit = None
    for line in RECEIPTS.read_text(encoding="utf-8").splitlines():
        try:
            r = json.loads(line)
        except json.JSONDecodeError:
            continue
        if r.get("slot_id") == slot_id and r.get("state") in ("PUBLISHED", "UNKNOWN"):
            hit = r
    return hit


def probe(path):
    out = subprocess.run(
        [FFPROBE, "-v", "error", "-show_entries",
         "stream=codec_type,codec_name,width,height,sample_rate,channels:format=duration,size",
         "-of", "json", str(path)],
        capture_output=True, text=True, check=True).stdout
    data = json.loads(out)
    v = next(s for s in data["streams"] if s.get("codec_type") == "video")
    a = next((s for s in data["streams"] if s.get("codec_type") == "audio"), None)
    return {
        "vcodec": v.get("codec_name"), "w": v.get("width"), "h": v.get("height"),
        "acodec": a.get("codec_name") if a else None,
        "duration": float(data["format"]["duration"]),
        "bytes": int(data["format"]["size"]),
    }


def check_media(info):
    problems = []
    if info["vcodec"] != "h264":
        problems.append(f"video codec {info['vcodec']} (need h264)")
    if info["acodec"] != "aac":
        problems.append(f"audio codec {info['acodec']} (need aac)")
    ratio = info["w"] / info["h"]
    if not (0.01 <= ratio <= 10):
        problems.append("aspect ratio out of range")
    if not (3 <= info["duration"] <= 90):
        problems.append(f"duration {info['duration']:.2f}s outside 3–90 s")
    if info["bytes"] > MAX_BYTES:
        problems.append("file larger than 300 MB")
    return problems


def check_public_url(url):
    req = urllib.request.Request(url, method="HEAD")
    try:
        with urllib.request.urlopen(req, timeout=20) as r:
            ctype = r.headers.get("Content-Type", "")
            return r.status == 200 and "video" in ctype, f"HTTP {r.status} {ctype}"
    except urllib.error.URLError as e:
        return False, str(e.reason)


class Graph:
    def __init__(self, token, version):
        self.token = token
        self.base = f"https://graph.facebook.com/{version}"

    def _req(self, method, path, fields=None):
        url = f"{self.base}/{path}"
        body = None
        headers = {"Authorization": f"Bearer {self.token}"}
        if fields is not None:
            body = urllib.parse.urlencode(fields).encode()
            headers["Content-Type"] = "application/x-www-form-urlencoded"
        if method == "GET" and fields:
            url += "?" + urllib.parse.urlencode(fields)
            body = None
        req = urllib.request.Request(url, data=body, headers=headers, method=method)
        try:
            with urllib.request.urlopen(req, timeout=60) as r:
                return json.loads(r.read().decode())
        except urllib.error.HTTPError as e:
            # Never echo the token; the Graph error body does not contain it.
            raise RuntimeError(f"Graph {method} {path} failed: HTTP {e.code} {e.read().decode()[:400]}")

    def get(self, path, **fields):
        return self._req("GET", path, fields or None)

    def post(self, path, **fields):
        return self._req("POST", path, fields)


def caption_from_social(path):
    """Take the Instagram Reels caption block from a social_publish.txt pack."""
    lines = Path(path).read_text(encoding="utf-8").splitlines()
    start = next(i for i, l in enumerate(lines) if l.strip() == "[INSTAGRAM REELS]")
    body, grab = [], False
    for l in lines[start + 1:]:
        if l.startswith("[") and l.strip().endswith("]"):
            break
        if l.strip() == "Caption:":
            grab = True
            continue
        if grab:
            body.append(l)
    return "\n".join(body).strip()


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("video", type=Path)
    ap.add_argument("--slot-id", required=True)
    ap.add_argument("--caption-file", type=Path)
    ap.add_argument("--social-file", type=Path, help="social_publish.txt; uses its INSTAGRAM REELS caption")
    ap.add_argument("--live", action="store_true")
    ap.add_argument("--confirm", action="store_true")
    ap.add_argument("--share-to-feed", action="store_true", default=True)
    args = ap.parse_args()

    mode = "live" if (args.live and args.confirm) else "dry-run"
    if args.live and not args.confirm:
        sys.exit("--live needs --confirm too. Nothing was posted.")

    if args.social_file:
        caption = caption_from_social(args.social_file)
    elif args.caption_file:
        caption = args.caption_file.read_text(encoding="utf-8").strip()
    else:
        sys.exit("give --social-file or --caption-file")
    problems = []
    if len(caption) > MAX_CAPTION:
        problems.append(f"caption {len(caption)} chars (max {MAX_CAPTION})")
    if not args.video.exists():
        sys.exit(f"missing video: {args.video}")

    info = probe(args.video)
    problems += check_media(info)

    prior = already_published(args.slot_id)
    if prior:
        problems.append(f"slot already {prior['state']} (media_id {prior.get('media_id')})")

    staging = os.environ.get("MEDIA_STAGING_BASE_URL", "").rstrip("/")
    if not staging:
        problems.append("MEDIA_STAGING_BASE_URL not set")
        video_url = None
    else:
        video_url = f"{staging}/{args.video.name}"
        ok, detail = check_public_url(video_url)
        if not ok:
            problems.append(f"staged URL not reachable as video: {detail}")

    summary = {
        "slot_id": args.slot_id, "file": args.video.name, "mode": mode,
        "duration_s": round(info["duration"], 2), "size_mb": round(info["bytes"] / 1e6, 1),
        "caption_chars": len(caption), "video_url": video_url, "problems": problems,
    }
    print(json.dumps(summary, indent=2))

    if problems:
        log_receipt({"slot_id": args.slot_id, "mode": mode, "media_type": "REELS",
                     "state": "FAILED", "problems": problems})
        sys.exit(1)

    if mode == "dry-run":
        log_receipt({"slot_id": args.slot_id, "mode": "dry-run", "media_type": "REELS",
                     "state": "PLANNED", "staged_url": video_url})
        print("DRY RUN: checks passed. Re-run with --live --confirm to post.")
        return

    token = os.environ.get("IG_ACCESS_TOKEN")
    user_id = os.environ.get("IG_USER_ID")
    version = os.environ.get("IG_GRAPH_API_VERSION", "v21.0")
    if not token or not user_id:
        sys.exit("IG_ACCESS_TOKEN and IG_USER_ID must be set in the environment.")

    g = Graph(token, version)
    quota = g.get(f"{user_id}/content_publishing_limit", fields="config,quota_usage")
    data = quota.get("data", [{}])[0]
    used, total = data.get("quota_usage", 0), data.get("config", {}).get("quota_total", 0)
    if total and used >= total:
        sys.exit(f"publishing quota exhausted ({used}/{total}); aborting.")

    container = g.post(f"{user_id}/media", media_type="REELS", video_url=video_url,
                       caption=caption, share_to_feed="true" if args.share_to_feed else "false")
    cid = container["id"]
    log_receipt({"slot_id": args.slot_id, "mode": "live", "media_type": "REELS",
                 "state": "CONTAINER_CREATED", "container_id": cid})

    delay, status = 5, "IN_PROGRESS"
    for _ in range(20):
        time.sleep(delay)
        st = g.get(cid, fields="status_code,status")
        status = st.get("status_code")
        if status == "FINISHED":
            break
        if status in ("ERROR", "EXPIRED"):
            log_receipt({"slot_id": args.slot_id, "mode": "live", "state": "FAILED",
                         "container_id": cid, "status": st.get("status")})
            sys.exit(f"container {status}: {st.get('status')}")
        delay = min(delay + 5, 20)
    if status != "FINISHED":
        log_receipt({"slot_id": args.slot_id, "mode": "live", "state": "UNKNOWN",
                     "container_id": cid, "note": "still processing after polling"})
        sys.exit("container still processing; not published. Check manually before retrying.")

    try:
        media = g.post(f"{user_id}/media_publish", creation_id=cid)
    except RuntimeError as e:
        log_receipt({"slot_id": args.slot_id, "mode": "live", "state": "UNKNOWN",
                     "container_id": cid, "error": str(e)[:300]})
        sys.exit("publish call failed; state recorded as UNKNOWN. Do not blindly retry.")
    log_receipt({"slot_id": args.slot_id, "mode": "live", "media_type": "REELS",
                 "state": "PUBLISHED", "container_id": cid, "media_id": media.get("id")})
    print(f"PUBLISHED media_id={media.get('id')}")


if __name__ == "__main__":
    main()
