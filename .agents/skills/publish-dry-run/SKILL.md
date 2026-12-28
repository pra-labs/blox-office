---
name: publish-dry-run
description: Safety gate for Instagram Reels publishing in blox-office (shared/tools/ig_publish.py and ig_schedule.py). Dry-run by default; live posting needs --live --confirm and explicit user approval; the OCI cron host owns scheduled runs. Use before any publish, schedule, build or status action.
---

# publish-dry-run

## Contract

Inputs:
- Episode folder with `social_publish.txt` (the `[INSTAGRAM REELS]` block holds the caption) and a finished `*_final.mp4`.
- `shared/tools/ig.env` (gitignored, holds the token). Never print it.

Outputs:
- A dry-run report from `ig_publish.py` with no network posting.
- `publish/queue.json` updated by `ig_schedule.py build`.
- `publish/publish-receipts.jsonl` appended only on a live run.

## Rules

1. `ig_publish.py <episode>` is dry-run unless `--live --confirm` is passed. Run dry-run first and show the output.
2. A slot with a PUBLISHED or UNKNOWN receipt is refused. Do not work around this.
3. `ig_schedule.py` keeps 3 slots a day in IST: 08:00, 13:00, 20:00. `run` belongs to the OCI host cron. Do not run `run` from a laptop.
4. Do not post live from a laptop without the user's explicit go-ahead in this conversation. An earlier approval does not carry over.
5. Never write the token, host names or media URLs into the repo. The media directory and URL are in the host's local config.

## Steps

1. Dry-run (default, no posting). The video is positional, `--slot-id` is required:
   `~/.roblox-shorts-venv/bin/python shared/tools/ig_publish.py <final.mp4> --slot-id <slot-id> --social-file <episode>/social_publish.txt`
2. Queue status: `~/.roblox-shorts-venv/bin/python shared/tools/ig_schedule.py status`
3. Schedule build (writes the queue only): `~/.roblox-shorts-venv/bin/python shared/tools/ig_schedule.py build`
4. Live post, only with approval: add `--live --confirm` to step 1.

`ig_schedule.py` takes one mode: `build`, `run` or `status`.

## Verify

```bash
~/.roblox-shorts-venv/bin/python -m py_compile shared/tools/ig_publish.py shared/tools/ig_schedule.py && echo "publish tools compile"
~/.roblox-shorts-venv/bin/python shared/tools/ig_schedule.py --help | head -5
```
