---
name: instagram-reels-publish
description: Publish or schedule a finished Reel to @cheifbugofficer with the repo's ig_publish.py and ig_schedule.py tools. Use when the user asks to post, dry-run, schedule or check a Reel.
---

# Instagram Reels publishing

- Target account `@cheifbugofficer`. Setup and token handling: `docs/instagram-reels-api.md`. `shared/tools/ig.env` holds the token. Never print it.
- `shared/tools/ig_publish.py <video.mp4> --slot-id <id> --social-file <social_publish.txt>` is dry-run by default. Posting needs `--live --confirm`. Captions come from the `[INSTAGRAM REELS]` block of `social_publish.txt`. Receipts go to `publish/publish-receipts.jsonl`, and a slot with a PUBLISHED or UNKNOWN receipt is refused.
- `shared/tools/ig_schedule.py` (`build`, `run`, `status`) keeps `publish/queue.json`: 3 slots a day in IST (08:00, 13:00, 20:00). It runs from cron on the OCI host, which serves the videos over HTTPS (host name, URL and media path are in the host's local config, not in this repo). Do not post live from this Mac without the user's go-ahead.
