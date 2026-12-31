# publish

Dry-run manifests, the Reels queue and the receipts log. Never raw renders: finished MP4s stay in their episode folders and are gitignored.

| File | Written by | Versioned |
|---|---|---|
| `queue.json` | `shared/tools/ig_schedule.py build` | no (gitignored) |
| `publish-receipts.jsonl` | `shared/tools/ig_publish.py --live --confirm` | no (gitignored) |
| `ig_batch.json` | `shared/tools/ig_batch_post.py` (built 2026-12-30) | no (gitignored; OCI only). 83 of 83 PUBLISHED as of 2026-12-31 13:42 UTC |
| `captions/` | hand-written per slot | no (gitignored). Backups of pre-approval captions in `captions/pre-approved-backup-20261231/` |
| `pending_blender_captions_review.{json,md}` | hand-drafted, slug-based, `[UNMAPPED / SLUG-BASED]` | no (gitignored). These 15 captions were written to OCI and posted 2026-12-31 |
| `live_captions_audit.json`, `LIVE_CAPTIONS_AUDIT.md` | read-only audit of live captions (146 posts, 2026-12-31) | no (gitignored) |
| `account_page_snapshot.json` | read-only snapshot of Pages, profile, comments and insights (2026-12-31) | no (gitignored) |
| `README.md` | hand-written | yes |

Rules:
- Receipts are append-only. Do not edit or delete them. A slot with a PUBLISHED or UNKNOWN receipt is refused. Backfills use `slot_id` `backfill-<media_id>` and a `note`.
- Live runs belong to the OCI host cron. Do not run `ig_schedule.py run` from a laptop.
- Published Reels cannot be caption-edited through the Graph API (`(#3) Unknown method`). Captions are fixed before posting.
- Posting is 2 a day (cron at 03:00 and 15:00 UTC). A fast loop is not an approved mode. See `STATUS.md` (2026-12-31).
- The skill that owns this folder is `.agents/skills/publish-dry-run/`.
