# EP23-SELECT-STAR-OVERLOAD — v2 Shot & Beat Sheet

- **Base Map:** `base-map/office_base_v2.rbxl` (`office_v2_zones.json`)
- **Primary / Secondary Zone:** `dev_floor` / `pantry`
- **Lighting Preset:** `normal` (`ClockTime=14.5`, `Brightness=2.4`, `ExposureCompensation=0.1`, `V2Bloom=0.25`, `V2DepthOfField` active)
- **Duration:** 53.01s (9:16, 1080x1920)
- **Overhead Device:** Floating `PayloadCrate` above each head hovering like a `2 KB` paper envelope on lean projections and swelling into a crushing `ConcreteContainerProp` on `SELECT *`.

| Shot / Beat | Time (s) | Zone & Anchor Coordinates (`pos -> look_at`) | Camera Motion | `V2DepthOfField` Focus Target | Character Poses & CineFX Action | Marker |
|---|---:|---|---|---|---|---|
| 01_HOOK | 0.00 | `dev_floor.wide`: `[0, 6.2, 14]` -> `[0, 4.2, -4]` | Smooth push-in to `[0, 6.2, 13]` (FOV 54) | `dev_floor` center `[0, 4.2, -4]` (`InFocusRadius=16`, `FarIntensity=0.18`) | Sam `[-10,0,-4,0]` `typing`, Leo `[10,0,-4,0]` `typing`; `PayloadCrate` floats light | LEAD_IN |
| 02_RULE | 9.54 | `pantry.wide`: `[-14, 6.5, 42]` -> `[4, 4.2, 30]` | Pan to `Fridge` `[14, 3.75, 24.5]` then cut to `dev_floor.medium_sam` `[-10, 5.2, 6]` (FOV 48) | Ravi `[6,0,36]` -> Mia `[-10,0,6]` (`InFocusRadius=8`, `FarIntensity=0.28`) | Ravi `idle` holding `RaviSnackBoxProp`; Mia `pointing` trimming payloads | RULE |
| 03_INCITING | 19.08 | `dev_floor.medium_leo`: `[10, 5.2, 6]` -> `[10, 4.2, -6]` | Tight push-in on Leo monitor (`SELECT * FROM users`) (FOV 44) | Leo `[10, 0, -4]` (`InFocusRadius=6`, `FarIntensity=0.34`) | Leo `typing` `SELECT *` hitting massive audit blob table | INCITING |
| 04_INFLATE | 27.10 | `dev_floor.medium_leo`: `[10, 5.2, 6]` -> `[0, 6.0, 12]` | Pull-back + trauma shake as crate swells (FOV 56) | `ConcreteContainerProp` `[10, 5.0, -4]` (`InFocusRadius=8`, `FarIntensity=0.30`) | `ConcreteContainerProp` crushes Leo (`CrateInflateBurst`); `NetworkWire_1..4` snap (`WireSnapBurst`) | — |
| 05_ESCALATE | 30.74 | `dev_floor.closeup_monitor`: `[0, 4.8, -1]` -> `[0, 4.6, -12]` | Tilt up to `ApiMemoryWallProp` `[0, 7.2, -16]` (FOV 52) | `ApiMemoryWallProp` (`InFocusRadius=12`, `FarIntensity=0.25`) | `API MEMORY: 99% OOM`; Sam ducks under desk in `dev_floor` | ESCALATE |
| 06_PANTRY_DROP | 38.28 | `pantry.reaction_cu`: `[6, 5.0, 31]` -> `[0, 4.6, 35]` | Quick pan to `table_chat` `[-10, 4.8, 36]` (FOV 48) | Ravi `[6, 0, 36]` & `RaviSnackBoxProp` (`InFocusRadius=7`, `FarIntensity=0.34`) | Ravi `shocked_recoil` drops `RaviSnackBoxProp` beside `Fridge` | — |
| 07_CLIMAX | 41.35 | `dev_floor.medium_leo`: `[10, 5.2, 6]` -> `dev_floor.medium_sam`: `[-10, 5.2, 6]` | Push-in on Mia `pointing` -> pull-back to Leo shrinking crate (FOV 46) | Leo `[10,0,-4]` -> Mia `[-10,0,6]` (`InFocusRadius=6`, `FarIntensity=0.36`) | Leo `facepalm` wheezing; Mia `pointing` rewrites 2 columns; `ShrinkCleanBurst` | CLIMAX |
| 08_ENDCARD | 50.41 | `dev_floor.wide`: `[0, 6.2, 14]` -> `[0, 4.2, -4]` | Slow pull-back lockoff to `[0, 7.8, 22]` (FOV 54) | Soft office depth (`InFocusRadius=12`, `FarIntensity=0.36`) | Dark scrim fade; upper-middle end card (`y=0.20..0.40`): `SELECT ONLY WHAT YOU NEED.` | OFF |
