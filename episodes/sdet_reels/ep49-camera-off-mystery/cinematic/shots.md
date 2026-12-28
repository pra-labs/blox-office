# EP49-CAMERA-OFF-MYSTERY — v2 Shot & Beat Sheet

- **Duration:** 50.085s (9:16, 1080x1920)
- **Base Map:** `base-map/office_base_v2.rbxl` (`OfficeV2` enclosed shell, ceiling `Y=14.5`)
- **Primary Zone:** `conference_room` (origin `[-42, 0, 0]`)
- **Secondary Zone:** `pantry` (origin `[0, 0, 34]`)
- **Lighting Preset:** `normal` (`clock_time: 14.5`, `brightness: 2.4`, `bloom: 0.25`, `dof_far: 0.22`)
- **Overhead Device:** Floating resolution badge above each head (4K to 144p) that degrades the character into a blocky grey cube.

| Shot | Time (s) | Zone / Anchor | Camera Motion (`pos` -> `look_at`, 9:16 FOV) | Character Pose | `V2DepthOfField` Target |
|---|---:|---|---|---|---|
| 01_HOOK | 0.00 | `conference_room` `wide` | Dolly `[-32, 6.2, 10]` -> `[-32, 6.2, 9.5]`, look `[-44, 4.4, -2]`, FOV `54` | Mia `typing`, Sam/Leo/Ravi `idle` | `conference_room` table `[-44, 4.4, -2]` (`InFocusRadius=14`, `FarIntensity=0.22`) |
| 02_RULE_SNACKS | 9.46 | `pantry` `wide` | Glide `[-14, 6.5, 42]` -> `[-10, 5.4, 38]`, look `[-4, 4.5, 30]`, FOV `48` | Sam `sipping_coffee` | Sam / `PantrySnackProp` `[-4, 4.6, 30]` (`InFocusRadius=7`, `FarIntensity=0.28`) |
| 03_SWEARS_OFF | 16.50 | `conference_room` `medium_presenter` | Push `[-35, 5.2, 4]` -> `[-39, 5.0, -1]`, look `[-48, 4.6, -8]`, FOV `46` | Leo `pointing` -> `idle` | Leo `[-48, 4.6, -8]` (`InFocusRadius=6`, `FarIntensity=0.32`) |
| 04_BLOCKY_144P | 22.72 | `conference_room` `over_shoulder` | Creep `[-33, 5.0, -4]` -> `[-38, 4.9, -5.5]`, look `[-48, 4.6, -8]`, FOV `44` | Leo `shocked_recoil` | Leo `[-48, 4.6, -8]` (`InFocusRadius=5`, `FarIntensity=0.38`) |
| 05_SHED_POLYGONS | 30.70 | `conference_room` `closeup_table` | Tight `[-42, 4.6, 8]` -> `[-45, 4.7, 0]`, look `[-48, 4.5, -8]`, FOV `42` | Leo `idle` (stiff) | Leo `[-48, 4.5, -8]` (`InFocusRadius=4.5`, `FarIntensity=0.42`) |
| 06_CUBE_COLLAPSE | 37.08 | `conference_room` `medium_presenter` | Drop `[-40, 4.4, -1]` -> `[-43, 4.0, -3]`, look `[-48, 3.2, -8]`, FOV `48` | Mia `shocked_recoil`, Sam `facepalm` | `LeoGreyCubeProp` `[-48, 2.5, -8]` (`InFocusRadius=5`, `FarIntensity=0.40`) |
| 07_PANTRY_CUBE | 40.60 | `pantry` `table_chat` | Follow `[-10, 4.8, 36]` -> `[-6, 4.0, 35]`, look `[0, 2.8, 31]`, FOV `46` | Mia `pointing` | `LeoGreyCubeProp` `[0, 2.4, 31]` (`InFocusRadius=5`, `FarIntensity=0.42`) |
| 08_ENDCARD | 48.30 | `conference_room` `wide` | Lockoff `[-32, 6.2, 10]` -> `[-31, 6.6, 10]`, look `[-44, 4.4, -2]`, FOV `54` | All `idle` | `conference_room` center `[-44, 4.4, -2]` (`InFocusRadius=15`, `FarIntensity=0.30`) |
