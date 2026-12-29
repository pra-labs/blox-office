# The Retry Avalanche (`ep97-rate-limit-storm`)

- **Cast mapping:** Leo=boss, Mia=businesswoman, Ravi=skater_guy, Sam=office_guy
- **Cameo cast:** old_man
- **Primary set / zone:** pantry_cooler / espresso_counter
- **Word count:** 56 words (spoken dialogue)
- **Target duration:** 27.8s
- **Visual state change:** API gateway graph spikes to 10,000 req/sec from a single desk inside the pantry.
- **Lower-third safe zone (`captions.ass`):** Keep bottom 22% (`y >= 1500` on 1080×1920) clear of faces, props, and board text.

## Spoken Dialogue
- **RAVI** (1.0s): Payment endpoint threw one four-twenty-nine throttle error.
- **MIA** (4.3s): Add exponential backoff before retrying, Ravi.
- **RAVI** (7.3s): Nah, wrote a tight while-true retry loop.
- **SAM** (10.7s): Ten thousand requests per second just hit our gateway!
- **LEO** (14.6s): Running in! We are under a massive cyberattack!
- **MIA** (18.3s): No, that attack is coming from the cooler.
- **SAM** (22.0s): Pointing straight at Ravi's sparking laptop.
- **RAVI** (24.9s): Oops. Killing loop. Wait—another four-twenty-nine?
