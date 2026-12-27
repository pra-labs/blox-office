# Ep01 "The Friday Deploy": cinematic shot list

Source of all times: `preview/vo_timing.json` (word starts). Shot window = line start to next line start. END_T = 47.0 s.
Engine: `Ep01Cinematic.lua` (same file directory). Every shot's state is a pure function of t.

| Line | VO range (vo_timing) | Shot window | Shot size | Camera move | Visible | Attribute / prop events (word start) | Notes |
|---|---|---|---|---|---|---|---|
| 1 | 0.00 to 3.75 | 0.00 to 4.17 | Wide aerial | Drone-style push from high-left over the floor toward the cubicles | Sam, Leo, Mia, Ravi (all four) | Bugs: Sam 0, Leo 0, Mia 0, Ravi 22 | Establishes all four counters |
| 2 | 4.17 to 6.60 | 4.17 to 7.02 | Close-up | Push-in on Sam's head | Sam | Sam Bugs 0 | Device readable |
| 3 | 7.02 to 9.68 | 7.02 to 10.10 | Medium close-up | Orbit around Sam (about 80 degrees) | Sam | Sam Bugs 0; Sam plays "point" (flex) | Replaces "glow pulse" with a gesture |
| 4 | 10.10 to 12.47 | 10.10 to 12.89 | Wide, then medium on Ravi | Dolly from outside the pantry to Ravi | Ravi (in pantry) | Ravi Bugs 22 | Pantry at x 12..40, z -36..-18 |
| 5 | 12.89 to 15.36 | 12.89 to 15.78 | Close-up | Three-quarter push on Mia | Mia | Mia Bugs 0 | Replaces over-the-shoulder with a three-quarter close-up |
| 6 | 15.78 to 18.42 | 15.78 to 18.84 | Wide on back wall | Snap to monitor wall, slow zoom from FOV 70 to 52 | None in frame (wall only) | Bugs unchanged (Leo 0) | No "4:59 PM" clock exists in the world; the caption carries the time |
| 7 | 18.84 to 21.26 | 18.84 to 21.56 | Medium, tracking | Side-tracking camera while Leo walks to desk (18.84 to 24.90) | Leo | Leo Bugs 0; Leo walks (walk anim until 24.90) | Leo moves from (-18,-2) to desk (-8,-8) |
| 8 | 21.56 to 24.61 | 21.56 to 24.91 | Medium, side profile | Slight arc on Leo | Leo | Leo Bugs 0; Leo idle | Replaces "smile" (no face system) |
| 9 | 24.91 to 27.27 | 24.91 to 27.69 | Close-up | Push-in on Leo's device | Leo | **Leo Bugs 0 to 1 at 26.96 ("one.")**; sparkle burst at 26.96 | |
| 10 | 27.69 to 29.52 | 27.69 to 29.94 | Tight close-up | Tighter push, shake decays from 28.97 | Leo | **Leo Bugs 1 to 10 at 28.62 ("ten.")**; **Leo Bugs 10 to 400 at 28.97 ("four")**; burst at each; shake on 400 | Shake amp 0.25, decays over 0.5 s |
| 11 | 29.94 to 33.63 | 29.94 to 34.05 | Medium on monitor | Camera on the monitor; rolls +10 degrees with the login flip | Leo's monitor (Leo partly in frame) | **Checkout button hides at 30.64 ("vanished")**; **login page flips 0 to 180 degrees at 32.66 ("upside")** over 0.5 s, eased | Checkout and login are fallback parts (see report) |
| 12 | 34.05 to 36.06 | 34.05 to 36.48 | Wide orbit | Orbit of the office (46 studs), slow sweep | All four | **Red flash and "PROD DOWN" banner at 34.06 ("Alarms")**; StatusScreen1..4 turn red | Flash pulses about 10 Hz, alpha 0.6 to 0.85 |
| 13 | 36.48 to 38.87 | 36.48 to 39.29 | Wide, slow dolly | Dolly from (-40,6,26) to (-22,6,26) toward Leo's cubicle | All four | **"!" reactions at 36.52 ("Everyone")** on Sam, Mia, Ravi; Sam, Mia and Ravi snap to face Leo | Leo stays at 400 |
| 14 | 39.29 to 41.41 | 39.29 to 41.71 | Close-up | Side push-in on Leo's head | Leo | Leo Bugs 400 | Replaces "feature?" beat with a plain close-up |
| 15 | 41.71 to 44.08 | 41.71 to 44.50 | Medium | Three-quarter medium on Mia | Mia | **P0 ticket appears at 43.38 ("P0.")** above Mia | Ticket is a BillboardGui on Mia's Head |
| 16 | 44.50 to 46.11 | 44.50 to 47.00 | Wide pull-back | Pull back and up over the floor, all numbers in frame | All four | End card overlay starts at 44.48 ("Never") | Hold to END_T |
| End card | 44.48 to 46.11 (overlay) | 44.48 to 47.00 | Full-screen card | Black fade to 80% alpha over 0.5 s, then holds | None (overlay) | **End card at 44.48 ("Never")**: "NEVER DEPLOY ON A FRIDAY" | Overlay, not a camera shot. Captions stay above it |

## Counter timeline (Bugs attribute)

| Name | 0 to 26.96 | 26.96 to 28.62 | 28.62 to 28.97 | 28.97 to end |
|---|---|---|---|---|
| Leo | 0 | 1 | 10 | 400 |
| Ravi | 22 | 22 | 22 | 22 |
| Sam | 0 | 0 | 0 | 0 |
| Mia | 0 | 0 | 0 | 0 |

## Caption cues (line starts)

0.00, 4.17, 7.02, 10.10, 12.89, 15.78, 18.84, 21.56, 24.91, 27.69, 29.94, 34.05, 36.48, 39.29, 41.71, 44.50 (16 lines, text inlined in the Lua).
