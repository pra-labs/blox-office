# publish

Dry-run manifests, the Reels queue and the receipts log. Never raw renders: finished MP4s stay in their episode folders and are gitignored.

| File | Written by | Versioned |
|---|---|---|
| `queue.json` | `shared/tools/ig_schedule.py build` | no (gitignored) |
| `publish-receipts.jsonl` | `shared/tools/ig_publish.py --live --confirm` | no (gitignored) |
| `ig_batch.json` | `shared/tools/ig_batch_post.py` (built 2026-12-30) | no (gitignored; OCI only) |
| `captions/` | hand-written per slot | no (gitignored) |
| `README.md` | hand-written | yes |

Rules:
- Receipts are append-only. Do not edit or delete them. A slot with a PUBLISHED or UNKNOWN receipt is refused.
- Live runs belong to the OCI host cron. Do not run `ig_schedule.py run` from a laptop.
- The skill that owns this folder is `.agents/skills/publish-dry-run/`.
