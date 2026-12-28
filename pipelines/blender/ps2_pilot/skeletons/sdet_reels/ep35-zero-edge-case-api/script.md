# Zero Edge Case API (`ep35-zero-edge-case-api`)

- **Cast mapping:** Leo=boss, Mia=businesswoman, Ravi=skater_guy, Sam=office_guy
- **Word count:** 48 words (spoken dialogue)
- **Target duration:** 27.5s
- **Overhead/board visual state change:** Overhead API response swaps from 200 OK to 500 Internal Server Error on quantity=0.
- **Lower-third safe zone (`captions.ass`):** Keep bottom 22% (`y >= 1500` on 1080×1920) clear of faces, props, and board text.

## Spoken Dialogue
- **MIA** (0.2s): QA broke checkout in four seconds.
- **RAVI** (3.4s): I literally just entered quantity zero.
- **SAM** (6.8s): The discount engine divided by item count.
- **LEO** (10.4s): Who orders zero of a shirt?
- **MIA** (14.3s): Bots, angry users, and every good tester.
- **SAM** (18.0s): Schema validation added. Rejects below one.
- **RAVI** (21.8s): Nice. Now try negative five.
- **LEO** (24.6s): Stop typing into prod. Test.
