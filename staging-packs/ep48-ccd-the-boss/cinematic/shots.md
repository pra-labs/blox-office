# EP48-CCD-THE-BOSS — v2 Shot & Beat Sheet

- **Duration:** 51.77s (9:16, 1080x1920)
- **Base Map:** `base-map/office_base_v2.rbxl` (`OfficeV2` enclosed shell, ceiling `Y=14.5`)
- **Primary Zone:** `pantry` (origin `[0, 0, 34]`)
- **Secondary Zone:** `dev_floor` (origin `[0, 0, 0]`)
- **Lighting Preset:** `dim_focus` (`clock_time: 19.5`, `brightness: 1.4`, `bloom: 0.35`, `dof_far: 0.38`)
- **Overhead Device:** Floating dim halo above each head that turns into a blinding vertical stage beam when a manager is CC'd.

| Shot | Time (s) | Zone / Anchor | Camera Motion (`pos` -> `look_at`, 9:16 FOV) | Character Pose | `V2DepthOfField` Target |
|---|---:|---|---|---|---|
| 01_HOOK | 0.00 | `pantry` `wide` | Dolly `[-14, 6.5, 42]` -> `[-10, 5.8, 39]`, look `[4, 4.4, 30]`, FOV `54` | Sam `sipping_coffee`, Mia/Leo `idle` | `pantry` center `[0, 4.6, 32]` (`InFocusRadius=12`, `FarIntensity=0.36`) |
| 02_RULE_PRINTER | 10.02 | `pantry` `espresso_counter` -> `dev_floor` | Cut `[0, 4.8, 39]` -> `[14, 4.6, 11]`, look `[10, 4.2, 6]`, FOV `48` | Sam `sipping_coffee`, Ravi `facepalm` | Ravi / `OfficePrinterProp` `[10, 4.4, 6]` (`InFocusRadius=6.5`, `FarIntensity=0.38`) |
| 03_RAVI_CC_VP | 19.22 | `dev_floor` `medium_leo` | Push `[10, 4.9, 11.5]` -> `[10, 4.7, 9.2]`, look `[10, 4.4, 6]`, FOV `44` | Ravi `typing` | Ravi `[10, 4.4, 6]` (`InFocusRadius=4.5`, `FarIntensity=0.42`) |
| 04_SPOTLIGHT_SLAM | 26.30 | `dev_floor` `medium_sam` | Snap/pull `[-10, 5.2, 6]` -> `[-10, 5.6, 9]`, look `[-10, 4.8, -4]`, FOV `50` | Sam `shocked_recoil` | Sam `[-10, 4.8, -4]` (`InFocusRadius=6`, `FarIntensity=0.36`) |
| 05_FOLLOW_TO_PANTRY | 33.16 | `pantry` `table_chat` | Track `[-10, 4.8, 36]` -> `[-6, 4.8, 34]`, look `[-2, 4.5, 30]`, FOV `48` | Sam `shocked_recoil` | Sam `[-4, 4.6, 30]` (`InFocusRadius=6`, `FarIntensity=0.38`) |
| 06_DONUT_EXPOSED | 36.40 | `pantry` `reaction_cu` | Tight `[6, 5.0, 31]` -> `[2, 4.9, 31.5]`, look `[-4, 4.4, 30]`, FOV `42` | Sam `shocked_recoil`, Leo `pointing` | `StolenDonutProp` `[-4, 4.2, 30]` (`InFocusRadius=4.5`, `FarIntensity=0.44`) |
| 07_PRINTER_FIXED | 42.76 | `dev_floor` `medium_leo` | Pan `[14, 5.0, 12]` -> `[12, 4.8, 10]`, look `[11, 4.2, 6]`, FOV `48` | Sam `typing`, Leo `idle`, Ravi `pointing` | `OfficePrinterProp` `[11, 4.2, 6]` (`InFocusRadius=7`, `FarIntensity=0.36`) |
| 08_ENDCARD | 48.90 | `pantry` `wide` | Lockoff `[-14, 6.5, 42]` -> `[-12, 6.5, 40]`, look `[0, 4.6, 30]`, FOV `54` | All `idle` | `pantry` center `[0, 4.6, 30]` (`InFocusRadius=16`, `FarIntensity=0.38`) |
