# Heisenbug Vanish (`ep33-heisenbug-vanish`)

- **Cast mapping:** Leo=boss, Mia=businesswoman, Ravi=skater_guy, Sam=office_guy
- **Word count:** 49 words (spoken dialogue)
- **Target duration:** 26.5s
- **Overhead/board visual state change:** Overhead trace flips from Crash Reproducible to Vanished the instant console.log is added.
- **Lower-third safe zone (`captions.ass`):** Keep bottom 22% (`y >= 1500` on 1080×1920) clear of faces, props, and board text.

## Spoken Dialogue
- **RAVI** (0.2s): It crashes every single time in prod.
- **MIA** (3.4s): Open the debugger and show me.
- **SAM** (6.8s): Wait, it vanished after one log.
- **LEO** (10.2s): So our fix is leaving it?
- **MIA** (13.8s): Classic race condition. Your log slowed execution.
- **RAVI** (17.3s): Await the promise before reading state.
- **SAM** (20.8s): Fixed cleanly. Removed the magic log.
- **LEO** (23.6s): Wait, prod just blinked. Again.
