# The Missing Index (`ep28-the-missing-index`)

- **Cast mapping:** Leo=boss, Mia=businesswoman, Ravi=skater_guy, Sam=office_guy
- **Word count:** 49 words (spoken dialogue)
- **Target duration:** 26.5s
- **Overhead/board visual state change:** Overhead query plan flips from Seq Scan 900K rows red to Index Scan 3 rows green.
- **Lower-third safe zone (`captions.ass`):** Keep bottom 22% (`y >= 1500` on 1080×1920) clear of faces, props, and board text.

## Spoken Dialogue
- **MIA** (0.2s): Why is user search melting the CPU?
- **SAM** (3.4s): Let me run EXPLAIN right now.
- **RAVI** (6.8s): Zero index on the email column.
- **LEO** (10.2s): Reads the whole table every keystroke?
- **SAM** (13.8s): Creating a concurrent index. Hold tight.
- **MIA** (17.3s): Four milliseconds flat. CPU dropped sixty percent.
- **LEO** (20.8s): One line saved a server upgrade.
- **RAVI** (23.7s): Now index your brain. Deploy.
