# The Connection Pool Drought (`ep94-the-connection-pool-drought`)

- **Cast mapping:** Leo=boss, Mia=businesswoman, Ravi=skater_guy, Sam=office_guy
- **Cameo cast:** jersey_guy
- **Primary set / zone:** dev_floor / cubicle_bay
- **Word count:** 60 words (spoken dialogue)
- **Target duration:** 28.0s
- **Visual state change:** Pool gauge drops to 0/100 free connections as every screen freezes with timeout errors.
- **Lower-third safe zone (`captions.ass`):** Keep bottom 22% (`y >= 1500` on 1080×1920) clear of faces, props, and board text.

## Spoken Dialogue
- **LEO** (1.0s): Shipped a fast webhook handler before lunch.
- **MIA** (4.2s): Your early-return skips closing the database client!
- **SAM** (7.4s): Pool just hit zero free connections across the floor.
- **RAVI** (11.2s): Even the cooler badge reader is timing out!
- **LEO** (14.8s): Doesn't garbage collection close open sockets eventually?
- **MIA** (17.9s): Not before taking down every checkout worker!
- **SAM** (21.1s): Wrapping his query inside a proper context manager.
- **LEO** (24.6s): Pool refilled! Shipping another webhook before lunch.
