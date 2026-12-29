# Vertical-Reel Pacing, Camera & Compositing Rules

Distilled rules (no raw external skill imports) from `artemnovitckii/claude-animation-skills` (MIT) and `arjun988/blender-skills` (MIT) for `blox-office` 9:16 Shorts (`ps2_pilot/` & `render_episode.py`).

## Pacing & Camera (`ps2` / `roblox` vertical shorts)
- Cut on action or VO beats every **1.8–3.5 s**; avoid static locked-off shots longer than 4 s.
- Use subtle slow **push-ins** (3–8% FOV/distance move) on dialogue punchlines and reaction beats.
- Keep hero faces/torsos inside the **center 60% vertical safe zone** (leave top margin for hooks and bottom 22–28% clear for `captions.ass` + Instagram UI).
- Lens guide for 9:16 indoor office/clinic scenes: `35 mm` wide establishing, `50 mm` medium two-shot, `70–85 mm` tight reaction/punchline.

## Compositing & Lookdev Checklist
- Keep a minimal beauty stack: subtle glare/bloom (threshold > 1.0, low mix), gentle vignette, and restrained grade — never crush shadow detail on dark PS2/office sets.
- Use consistent 3-point separation (key, soft fill, rim) so dark-clothed characters pop cleanly off office/clinic walls.
- Verify at least one **contact sheet (`--sheet`)** before running a full frame render.
