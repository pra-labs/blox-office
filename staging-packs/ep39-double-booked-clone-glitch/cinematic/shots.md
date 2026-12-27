# EP39-DOUBLE-BOOKED-CLONE-GLITCH — Shot & Beat Sheet (office_base_v2)

- **Duration:** 49.19s (9:16, 1080x1920)
- **Base Map:** `base-map/office_base_v2.rbxl`
- **Primary Zone:** `dev_floor` | **Secondary Zone:** `pantry` | **Lighting Preset:** `alert_red` (transitions from `normal` at `19.20s`)
- **Overhead Device:** Glowing attendance orb above each head (solid single sphere normally, splits and flickers violently when double-booked)

| Shot | Time (s) | Zone / Anchor | Camera Coords & Motion (9:16) | DepthOfField Target | Cast Poses & Action |
|---|---:|---|---|---|---|
| 01_HOOK | 0.00 | `dev_floor.wide` | `[0, 6.2, 14]` -> `[0, 6.2, 14]`, look `[0, 4.2, -4]` (smooth push-in, FOV 56) | `FocusDistance=22`, `InFocusRadius=12`, `FarIntensity=0.18` (wide dev floor) | `Sam [-10,0,-4,0]` `typing`, `Leo [10,0,-4,0]` `idle`, `Mia [-10,0,6,180]` `typing`, `Ravi [10,0,6,180]` `idle`; solid white attendance orbs spawn |
| 02_RULE | 9.60 | `dev_floor.medium_sam` -> `closeup_monitor` | `[-10, 5.2, 6]` -> `[0, 4.8, -1]`, look `[-10, 4.2, -6]` -> `[0, 4.6, -12]` (tight pan, FOV 48) | `FocusDistance=11`, `InFocusRadius=6`, `FarIntensity=0.28` (`Mia` -> `MonitorWallCalendarProp`) | `Mia` `pointing` declines conflict in cubicle; monitor wall shows `1 BLOCK / CLEAN` |
| 03_INCITING | 15.72 | `dev_floor.medium_sam` | `[-10, 5.2, 6]` -> `[-10, 4.8, 2.5]`, look `[-10, 4.2, -4]` (tight push-in, FOV 46) | `FocusDistance=8`, `InFocusRadius=4`, `FarIntensity=0.36` (`Sam` head & splitting orb) | `Sam` `typing` -> `shocked_recoil` at `19.20s` as orb splits into red `SplitOrbLeft`/`SplitOrbRight` + `StaticZapBurst` |
| 04_ESCALATE_DEV | 22.22 | `dev_floor.medium_sam` <-> `medium_leo` | `[-10, 5.2, 6]` whip-pan to `[10, 5.2, 6]`, look `[-10, 4.2, -4]` -> `[10, 4.2, -4]` (whip-pan + micro-shake, FOV 50) | `FocusDistance=10`, `InFocusRadius=5`, `FarIntensity=0.32` (`SamAfterimageGhost` & `Leo`) | `Sam` flickers between chairs nodding at `Leo` (`pointing`), `alert_red` lighting engages |
| 05_ESCALATE_PANTRY | 28.16 | `pantry.reaction_cu` -> `pantry.wide` | `[6, 5.0, 31]` -> `[-14, 6.5, 42]`, look `[0, 4.6, 35]` -> `[4, 4.2, 30]` (pull-back reveal, FOV 52) | `FocusDistance=9`, `InFocusRadius=4.5`, `FarIntensity=0.34` (`Ravi [6,0,36,180]` & blinking `SamAfterimageGhost`) | `Ravi` `sipping_coffee` beside espresso counter as `Sam` blinks in pantry; split orbs spin violently |
| 06_CLIMAX | 37.52 | `dev_floor.medium_sam` | `[-10, 4.8, 3.2]` -> `[-10, 5.0, 5.4]`, look `[-10, 4.5, -4]` (handheld shake -> freeze, FOV 46) | `FocusDistance=7`, `InFocusRadius=3.5`, `FarIntensity=0.42` (`Sam` upside-down -> `Mia` plug pull) | `Sam` `shocked_recoil` freezes upside down at `40.84s`; `Mia` `pointing` pulls plug at `44.24s` (`PlugPullBurst`) |
| 07_ENDCARD | 46.94 | `dev_floor.wide` | `[0, 6.2, 14]` -> `[0, 6.2, 14]`, look `[0, 4.2, -4]` (centered pull-back lockoff, FOV 56) | `FocusDistance=18`, `InFocusRadius=10`, `FarIntensity=0.45` (softened office backdrop) | All `idle`; upper-middle safe-band card (`y=0.20..0.42`): `Never accept two overlapping calls.` |
