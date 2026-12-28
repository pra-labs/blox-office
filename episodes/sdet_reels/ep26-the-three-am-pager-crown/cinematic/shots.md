# EP26-THE-THREE-AM-PAGER-CROWN — v2 Shot & Beat Sheet

- **Base Map:** `base-map/office_base_v2.rbxl` (`office_v2_zones.json`)
- **Primary / Secondary Zone:** `dev_floor` / `pantry`
- **Lighting Preset:** `dim_focus` (`ClockTime=19.5`, `Brightness=1.4`, `ExposureCompensation=-0.1`, `V2Bloom=0.35`, `V2DepthOfField` active)
- **Duration:** 49.64s (9:16, 1080x1920)
- **Overhead Device:** Floating `PagerCrown` above each head (cool blue `OFF-DUTY` halo, screaming spinning crimson `PagerSirenBeacon` at 03:02 AM).

| Shot / Beat | Time (s) | Zone & Anchor Coordinates (`pos -> look_at`) | Camera Motion | `V2DepthOfField` Focus Target | Character Poses & CineFX Action | Marker |
|---|---:|---|---|---|---|---|
| 01_HOOK | 0.00 | `dev_floor.wide`: `[0, 6.2, 14]` -> `[0, 4.2, -4]` | Smooth push-in to `[0, 6.2, 13]` (FOV 54) | `dev_floor` center `[0, 4.2, -4]` (`InFocusRadius=15`, `FarIntensity=0.30`) | Sam `[-10,0,-4,0]` `idle`, Ravi `[10,0,6,180]` `idle`; peaceful blue halos | LEAD_IN |
| 02_RULE | 8.93 | `pantry.table_chat`: `[-10, 4.8, 36]` -> `[6, 4.2, 34]` | Pan on Mia -> cut to `dev_floor.medium_leo` `[10, 5.2, 6]` (FOV 48) | Mia `[-6,0,36]` -> Leo `[10,0,-4]` (`InFocusRadius=7`, `FarIntensity=0.40`) | Mia `sipping_coffee` (tea in quiet pantry); Leo `pointing` 5 PM crown handoff | RULE |
| 03_INCITING | 17.87 | `dev_floor.medium_leo`: `[10, 5.2, 6]` -> `[10, 4.2, -6]` | Push-in on Ravi `[10,0,6]` -> trauma shake on 3:02 AM snap (FOV 48) | Ravi `[10, 0, 6]` (`InFocusRadius=6`, `FarIntensity=0.44`) | Ravi `idle` -> `shocked_recoil`; `CrownSnapBurst` + `PagerSirenBeacon` (`SirenEruptBurst`) | INCITING |
| 04_ESCALATE | 28.79 | `dev_floor.closeup_monitor`: `[0, 4.8, -1]` -> `[0, 4.6, -12]` | Tilt up onto `PagerWallBleedProp` `[0, 7.2, -16]` bleeding red (FOV 52) | `PagerWallBleedProp` (`InFocusRadius=11`, `FarIntensity=0.34`) | `03:02 AM PAGER STORM / CHECKOUT TABLES LOCKED` floods dark `dev_floor` | ESCALATE |
| 05_RAVI_SPRINT | 34.68 | `dev_floor.wide`: `[0, 6.2, 14]` -> `[0, 4.2, -4]` | Tracking pan following Ravi sprinting back from `pantry` into `[10, 0, 6]` (FOV 50) | Ravi moving `[10, 0, 18 -> 6]` (`InFocusRadius=8`, `FarIntensity=0.36`) | Ravi `walk` clutching `ColdCoffeeCup` -> `shocked_recoil` at desk | — |
| 06_CLIMAX | 38.72 | `dev_floor.medium_leo`: `[10, 5.2, 6]` -> `[10, 4.2, -6]` | Heavy shake push-in as siren doubles (FOV 52) | Ravi siren (`InFocusRadius=6`, `FarIntensity=0.42`) | Leo text on screen; `PagerSirenBeacon` scales 1.65x (`SirenDoubleBurst`); Ravi `facepalm` | CLIMAX |
| 07_GIT_BLAME | 45.08 | `pantry.reaction_cu`: `[6, 5.0, 31]` -> `dev_floor.medium_sam`: `[-10, 5.2, 6]` | Quick cut to Mia checking `git blame -> LEO` (FOV 46) | Mia `[-6, 0, 36]` (`InFocusRadius=6`, `FarIntensity=0.40`) | Mia `pointing` accusingly at Leo's commit | — |
| 08_ENDCARD | 47.04 | `dev_floor.wide`: `[0, 6.2, 14]` -> `[0, 4.2, -4]` | Slow pull-back lockoff to `[0, 7.8, 22]` (FOV 54) | Soft office depth (`InFocusRadius=12`, `FarIntensity=0.44`) | Dark scrim fade; upper-middle end card (`y=0.20..0.40`): `QUIET SHIFTS NEVER STAY QUIET.` | OFF |
