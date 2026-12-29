# The Stale Read Replica (`ep93-the-stale-read-replica`)

- **Cast mapping:** Leo=boss, Mia=businesswoman, Ravi=skater_guy, Sam=office_guy
- **Cameo cast:** young_woman
- **Primary set / zone:** server_room / rack_aisle
- **Word count:** 62 words (spoken dialogue)
- **Target duration:** 28.0s
- **Visual state change:** Twin database clocks drift 40 seconds apart while password reset retries spike red.
- **Lower-third safe zone (`captions.ass`):** Keep bottom 22% (`y >= 1500` on 1080×1920) clear of faces, props, and board text.

## Spoken Dialogue
- **LEO** (1.0s): Built instant password resets! Writes primary, reads replica.
- **MIA** (4.6s): Never read a replica right after writing!
- **LEO** (7.6s): Replicas scale cleanly for zero extra cost.
- **SAM** (10.6s): Bulk analytics just pushed replica lag to forty seconds.
- **RAVI** (14.3s): Users reset passwords, log in, and get locked out!
- **LEO** (18.2s): Impossible! It literally saved two milliseconds ago!
- **MIA** (21.4s): Routing post-write reads to primary. Queues clearing.
- **SAM** (24.5s): Saved cleanly. Never trust an instant password reset.
