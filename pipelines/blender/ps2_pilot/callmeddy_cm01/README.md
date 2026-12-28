# callmeddy cm01 - PS2 contact-sheet pilot

Contact sheet: `out/stills/sheet.png` (9 stills, 360x640 each, one per shot at its midpoint).
Build: `PS2_SKILL=<agent-workspace>/skills/ps2-story-shorts blender -b --factory-startup -P story.py -- out build`
Stills: `blender -b --factory-startup out/callmeddy_cm01.blend -P <skill>/scripts/stills.py -- $PWD/out/stills <t...>` then `sheet.py out/stills 5`.

Timing is cm01's locked VO (`episodes/callmeddy_ai/cm01-evening-rush-token-14/preview/vo_timing.json`), copied into `timeline.json`. Nothing was voiced or rendered to video.

## Cast mapping (cast.json role -> library rig)

| cm01 cast | cast.json look | library rig | match |
|---|---|---|---|
| Priya (receptionist) | bun, headset, teal kurti | businesswoman | partial: hair down, blazer, no kurti |
| DoctorSahab | grey hair, glasses, white coat | boss | partial: no coat, no glasses |
| Ramesh | moustache, clipboard, light-blue shirt | office_guy | partial: glasses/tie, no moustache |
| Sunita (caller) | ponytail, mustard top, phone | young_woman | partial: red halter, no phone prop |
| Patient (background) | - | mom | seated extra |

The library has no South-Asian clinic looks. Matching the four cast needs four new ForgeGUI characters (one model + one rig each), which needs your go-ahead.

## Checks

- Head/body overlap is checked two ways. The numeric projection check in `story.py` prints `BAND` lines. It is unreliable for close shots: it puts s03/s04/s05/s07 heads in the caption band, but the stills show faces at roughly 0.2-0.5 of frame height. Treat the stills as ground truth.
- Caption band (captions.ass, Default style, MarginV 300, up to 2 lines): top-down 0.744-0.844 of frame height. Brand chip (Brand style, MarginV 190): 0.099-0.135.
- Wide shots (s01, s02, s08, s09): all faces sit at 0.27-0.52. Zero head overlap with the caption band or the brand chip. Legs, desk and floor run through the band.
- Medium and close shots (s03-s07): faces clear the band. Torsos and the counter monitor run through it. Burned captions sit over that area.
- Mux: `preview/vo_norm.wav` measures -16.2 LUFS integrated, -2.0 dBFS true peak, 30.000 s, 48 kHz stereo. It meets the -16 / -2 target.

## Mocap, camera and set issues

- Set is a generic office room (`sets.room` + `ceiling_panels`), not a clinic. No token board prop exists.
- s01/s02 show the grey void outside the room walls. The indoor preset has no backdrop.
- s05 and s07: the counter monitor partly covers Priya and Sunita.
- Motion (Talk_Loop, Idle_Loop) is not previewed. Only stills were checked.

## Overlay placement (for the mux/overlay step)

- Token 14 chip: top band, y 0.10-0.20 of frame height. Clear of all heads (lowest head top 0.27 in wide shots).
- WhatsApp ping: beside Sunita's phone hand at about y 0.50-0.60, not over her face.
- CTA `CallMeddy · Comment DEMO`: the Brand style chip, 0.099-0.135, s09 at 28.5-30.0 s.
- Lower-third captions: burn captions.ass as-is, 0.744-0.844.

## Batch readiness (cm02-cm15)

Not ready. CLAUDE.md holds cm02-cm15 until cm01 framing sign-off. Also missing: cast looks, a clinic set with a token board, and overlay tooling.
