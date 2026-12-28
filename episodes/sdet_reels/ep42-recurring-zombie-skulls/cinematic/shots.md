# EP42-RECURRING-ZOMBIE-SKULLS — Shot & Beat Sheet (office_base_v2)

- **Duration:** 48.98s (9:16, 1080x1920)
- **Base Map:** `base-map/office_base_v2.rbxl`
- **Primary Zone:** `conference_room` | **Secondary Zone:** `dev_floor` | **Lighting Preset:** `dim_focus`
- **Overhead Device:** Floating pale green skull calendar icon above each head (stays dormant until a canceled series resurrects every week)

| Shot | Time (s) | Zone / Anchor | Camera Coords & Motion (9:16) | DepthOfField Target | Cast Poses & Action |
|---|---:|---|---|---|---|
| 01_HOOK | 0.00 | `conference_room.wide` | `[-32, 6.2, 10]` -> `[-33, 6.2, 9]`, look `[-44, 4.2, -2]` (slow eerie push-in, FOV 56) | `FocusDistance=17`, `InFocusRadius=9`, `FarIntensity=0.30` (`ConferenceTable` & cast) | `Sam [-42,0,-2,0]`, `Leo [-48,0,-8,180]`, `Mia [-38,0,4,-90]`, `Ravi [-46,0,4,90]` `idle`; pale green zombie skulls hover |
| 02_RULE | 7.70 | `dev_floor.medium_sam` -> `closeup_monitor` | `[-10, 5.2, 6]` -> `[0, 4.8, -1]`, look `[-10, 4.2, -6]` -> `[0, 4.6, -12]` (pan, FOV 48) | `FocusDistance=11`, `InFocusRadius=5`, `FarIntensity=0.32` (`Mia` clearing series -> `Sam` wall) | `Mia` `typing` clears hers in cubicle; `Sam` `pointing` sweeps dead series off monitor wall |
| 03_INCITING | 15.52 | `pantry.reaction_cu` | `[6, 5.0, 31]` -> `[4, 4.8, 32.5]`, look `[0, 4.6, 35]` (tight push-in + cold flicker, FOV 46) | `FocusDistance=7.5`, `InFocusRadius=3.8`, `FarIntensity=0.40` (`PantryMugProp` & `ZombieSkull3D_1`) | Lights flicker cold at 10:00; at `18.90s` green skull erupts out of `PantryMugProp` (`SkullEruptBurst`); `Ravi` `shocked_recoil` |
| 04_ESCALATE_DRIFT | 22.24 | `dev_floor.wide` -> `conference_room.wide` | `[0, 6.2, 14]` -> `[-32, 6.2, 10]`, look `[-26, 4.5, 0]` -> `[-44, 4.2, -2]` (tracking drift through glass partition, FOV 56) | `FocusDistance=14`, `InFocusRadius=7`, `FarIntensity=0.34` (drifting cast & `ZombieSkull3D_1..6`) | Skulls pop above Leo, Sam, Mia; cast (`shocked_recoil`) drifts toward `conference_room` meeting zone |
| 05_ESCALATE_REGROW | 30.74 | `conference_room.closeup_table` | `[-42, 4.6, 8]` -> `[-42, 4.4, 5.5]`, look `[-42, 3.8, -2]` (tight push-in + micro-shake, FOV 48) | `FocusDistance=8.5`, `InFocusRadius=4.2`, `FarIntensity=0.38` (`Sam` & `Leo` multiplying skulls) | `Sam` `typing` (`Delete Today` -> 2 skulls regrow); `Leo` `facepalm` (`Leave Series` -> skulls laugh louder) |
| 06_CLIMAX | 37.14 | `conference_room.over_shoulder` | `[-33, 5.0, -4]` -> `[-35, 5.0, -2]`, look `[-48, 4.4, -8]` (over-shoulder push-in, FOV 46) | `FocusDistance=8`, `InFocusRadius=4`, `FarIntensity=0.40` (`OrganizerWallProp` -> `Mia` purge) | `OrganizerWallProp` flashes `WAITING FOR ORGANIZER (APRIL)`; `Mia` `typing` -> `pointing` purges series (`43.60s`, `SeriesPurgeBurst`) |
| 07_ENDCARD | 46.86 | `conference_room.wide` | `[-33, 6.2, 9]` -> `[-32, 6.2, 10]`, look `[-44, 4.2, -2]` (lockoff pull-back, FOV 56) | `FocusDistance=16`, `InFocusRadius=9`, `FarIntensity=0.46` (softened conference backdrop) | Cast `idle`; upper-middle safe-band card (`y=0.20..0.42`): `Delete the series, not just today.` |
