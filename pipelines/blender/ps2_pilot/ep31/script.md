# The Live Schema Migration (`ep31-the-live-schema-migration`)

- **Cast mapping:** Leo=boss, Mia=businesswoman, Ravi=skater_guy, Sam=office_guy
- **Word count:** 47 words (spoken dialogue)
- **Target duration:** 29.0s
- **Overhead/board visual state change:** Overhead lock monitor snaps from 0 locks to TABLE LOCKED across 400 waiting threads.
- **Lower-third safe zone (`captions.ass`):** Keep bottom 22% (`y >= 1500` on 1080×1920) clear of faces, props, and board text.

## Spoken Dialogue
- **RAVI** (0.3s): Running ALTER TABLE on prod right now.
- **MIA** (3.7s): Without expand-and-contract? Stop!
- **SAM** (7.3s): Every checkout write just queued behind it.
- **LEO** (11.0s): How long does the table lock last?
- **MIA** (15.3s): Kill the migration. Add the column nullable.
- **RAVI** (19.1s): Backfill in batches, swap next release.
- **SAM** (23.3s): Locks cleared. Writes flowing again.
- **LEO** (26.2s): Next migration, rehearse twice. Ship.
