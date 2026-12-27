# Ep 01 — The Friday Deploy

**Status: LOCKED (script approved).**

**Format:** 9:16, ~50 s, narrated Roblox Short. Free assets only (Creator Store / catalog, no ForgeGUI).
**Device:** a glowing BillboardGui number above every head = bugs shipped to production.
**Base map:** reusable modern tech office (cubicles, pantry, big monitor wall). Build once, reuse for future office/SDET shorts.
**Word count:** ~129 words, 16 lines.

## Narration

1. In this world, every engineer has a floating number above their head.
2. It counts how many bugs they shipped to production.
3. Senior devs flex their glowing zeros all day.
4. Interns hide in the pantry, glowing *red*.
5. I'm the SDET, so my number stays *zero*.
6. Until Friday at 4:59 PM.
7. Our lead dev pushed a "tiny CSS tweak."
8. He smiled and said, "Skip regression, it's just padding."
9. Instantly, his zero turned into a *one*.
10. Then ten. Then *four hundred*.
11. The checkout button vanished and the login page flipped upside down.
12. Alarms blared across the office floor.
13. Everyone froze and stared at his cubicle.
14. He whispered, "Can we just call it a *feature*?"
15. I sipped my coffee and filed a *P0*.
16. Never deploy on a Friday.

## Cast

| Name | Role | Look | Outfit | Device value |
|---|---|---|---|---|
| Leo | Lead dev (the culprit) | Short brown hair, headset | Navy hoodie, grey pants | starts 0, ends 400 |
| Mia | SDET (narrator, on-screen) | Long dark hair, glasses | Teal shirt, dark pants | 0 throughout |
| Sam | Senior dev | Bald-ish, beard | Blue shirt, dark slate pants | 0 (flexing) |
| Ravi | Intern (in the pantry) | Spiky hair | Red shirt, khaki pants | 22 (red) |

Narrator voice: `am_michael` (warm storyteller). Mia and Leo get distinct voices if the cast speaks (Leo: `am_onyx`).

## Sets

1. **Office floor** — 4 cubicles in a grid, one monitor wall (large screen with a red "PROD" banner), a glass meeting room. Lit like a golden-hour office, cool tint.
2. **Pantry** — small corner with a coffee machine and fridge. Ravi hides here (lines 4).
3. **Leo's cubicle** — his desk and monitor showing the checkout page, flips upside down on line 11.

## Beat sheet (timing from vo_timing.json, to be filled after voiceover)

| Lines | Shot | Camera | Action |
|---|---|---|---|
| 1 | Aerial establishing | slow drone push over the office | all devices glowing, numbers visible |
| 2 | Close-up number | push-in on Sam's "0" | device readable |
| 3 | Sam flexing | orbit | glow pulse |
| 4 | Pantry reveal | dolly into pantry | Ravi's red "22" |
| 5 | Mia, over-the-shoulder | close-up on Mia's "0" | calm sip |
| 6 | Clock / monitor wall | snap to "4:59 PM" on the wall | beat |
| 7–8 | Leo, mid shot | track Leo to his desk | smile |
| 9–10 | Leo's device counts up | close-up, number 1 → 10 → 400 | pops, shake on 400 |
| 11 | Checkout page flip | camera rolls with the flip | UI breaks |
| 12–13 | Office freezes | wide, orbit around cubicles | alarm flash, everyone turns |
| 14 | Leo whisper | close-up on Leo | "feature?" |
| 15 | Mia sips coffee | medium | P0 ticket appears above Mia |
| 16 | End card | pull-back, all numbers glow | "Never deploy on a Friday." |

## Assets (free route)

- **3D props:** Creator Store search, free models: cubicles, desk + monitor, coffee machine, fridge, big monitor wall, meeting-room glass, office plant. Delete scripts inside free models.
- **Clothing:** catalog Classic Shirts / Pants (hoodie, shirt, khakis) or bold body colours.
- **Faces:** `assets/DrawFace.lua` (code-drawn, no uploads).
- **Music / SFX:** left to editor (drop free tracks in `audio/` later).
