# EP40-ACTION-ITEM-ANVIL-STACK — Shot & Beat Sheet (office_base_v2)

- **Duration:** 50.17s (9:16, 1080x1920)
- **Base Map:** `base-map/office_base_v2.rbxl`
- **Primary Zone:** `conference_room` | **Secondary Zone:** `dev_floor` | **Lighting Preset:** `normal`
- **Overhead Device:** Floating stack of glowing green task clipboards above each head (grows heavier and tilts as tasks pile on)

| Shot | Time (s) | Zone / Anchor | Camera Coords & Motion (9:16) | DepthOfField Target | Cast Poses & Action |
|---|---:|---|---|---|---|
| 01_HOOK | 0.00 | `conference_room.wide` | `[-32, 6.2, 10]` -> `[-33, 6.0, 9]`, look `[-44, 4.2, -2]` (dolly-in, FOV 56) | `FocusDistance=18`, `InFocusRadius=10`, `FarIntensity=0.20` (`ConferenceTable` & cast) | `Sam [-42,0,-2,0]`, `Leo [-48,0,-8,180]`, `Mia [-38,0,4,-90]`, `Ravi [-46,0,4,90]` `idle`; green clipboards float overhead |
| 02_RULE | 7.04 | `conference_room.medium_presenter` -> `dev_floor.medium_sam` | `[-35, 5.2, 4]` look `[-48, 4.5, -8]`, then cut `[-10, 5.2, 6]` look `[-10, 4.2, 6]` (FOV 48) | `FocusDistance=11`, `InFocusRadius=5.5`, `FarIntensity=0.26` (`Leo` empty sky -> `Mia` cubicle) | `Leo` `pointing` brainstorming with empty sky; `Mia` `typing` notes in `dev_floor` cubicle |
| 03_INCITING | 16.52 | `conference_room.over_shoulder` -> `dev_floor.medium_sam` | `[-33, 5.0, -4]` look `[-48, 4.4, -8]`, whip to `[-10, 5.2, 6]` at `23.42s` (push-in + slam shake, FOV 48) | `FocusDistance=9`, `InFocusRadius=4.5`, `FarIntensity=0.30` (`Leo` pitch -> `Mia` clipboard stack) | `Leo` `pointing` pitches 10 wild features; at `23.42s` 10 clipboards slam onto `Mia` (`facepalm`, `ClipboardSlamBurst`) |
| 04_ESCALATE_STACK | 27.22 | `pantry.table_chat` -> `dev_floor.wide` | `[-10, 4.8, 36]` look `[6, 4.2, 34]`, then `[0, 6.2, 14]` tilt-up look `[-10, 8.5, 6]` (tilt-up ceiling pan, FOV 54) | `FocusDistance=12`, `InFocusRadius=6`, `FarIntensity=0.28` (`ClipboardTower_1..30` scraping ceiling) | `Ravi` `pointing` tosses 5 tweaks from pantry; tower grows 15 -> 20 -> 30 clipboards scraping `Ceiling_Main`; `Mia` `shocked_recoil` |
| 05_ESCALATE_CATCH | 35.52 | `dev_floor.medium_sam` | `[-10, 5.2, 6]` -> `[-10, 4.6, 3.5]`, look `[-10, 4.2, 6]` (tight push-in, FOV 46) | `FocusDistance=7.5`, `InFocusRadius=4`, `FarIntensity=0.35` (`Sam` catching tipping `Mia`) | `Sam` `shocked_recoil` rushes to steady `Mia` as 30-clipboard stack sways |
| 06_CLIMAX | 38.42 | `conference_room.medium_presenter` | `[-35, 5.2, 4]` -> `[-38, 5.0, 2]`, look `[-48, 4.5, -8]` (push-in + lateral shove, FOV 48) | `FocusDistance=8.5`, `InFocusRadius=4.5`, `FarIntensity=0.38` (`Leo` empty sky -> buried under tower) | `Leo` `idle` claps with zero clipboards; at `44.82s` `Mia` `pointing` shoves all 30 clipboards onto `Leo` (`shocked_recoil`, `TowerTransferBurst`) |
| 07_ENDCARD | 48.00 | `conference_room.closeup_table` | `[-42, 4.6, 8]` -> `[-42, 5.4, 11]`, look `[-42, 3.8, -2]` (pull-back lockoff, FOV 54) | `FocusDistance=14`, `InFocusRadius=8`, `FarIntensity=0.42` (softened conference backdrop) | Cast `idle`; upper-middle safe-band card (`y=0.20..0.42`): `Assign owners, not just ideas.` |
