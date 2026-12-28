# EP46-THE-FAKE-GREEN-DOT — v2 Shot & Beat Sheet

- **Duration:** 49.935s (9:16, 1080x1920)
- **Base Map:** `base-map/office_base_v2.rbxl` (`OfficeV2` enclosed shell, ceiling `Y=14.5`)
- **Primary Zone:** `dev_floor` (origin `[0, 0, 0]`)
- **Secondary Zone:** `pantry` (origin `[0, 0, 34]`)
- **Lighting Preset:** `dim_focus` (`clock_time: 19.5`, `brightness: 1.4`, `bloom: 0.35`, `dof_far: 0.38`)
- **Overhead Device:** Floating Slack status orb above each head (green active, yellow away, glitching rainbow when faked).

| Shot | Time (s) | Zone / Anchor | Camera Motion (`pos` -> `look_at`, 9:16 FOV) | Character Pose | `V2DepthOfField` Target |
|---|---:|---|---|---|---|
| 01_HOOK | 0.00 | `dev_floor` `wide` | Dolly `[0, 6.2, 14]` -> `[0, 6.2, 15]`, look `[0, 4.4, -2]`, FOV `54` | Sam/Leo/Mia `typing`, Ravi `idle` | `dev_floor` center `[0, 4.5, -2]` (`InFocusRadius=14`, `FarIntensity=0.38`) |
| 02_RULE_PANTRY | 9.18 | `pantry` `wide` | Glide `[-14, 6.5, 42]` -> `[-8, 5.2, 38]`, look `[4, 4.4, 30]`, FOV `48` | Mia `typing`, Ravi `idle` (sneaking) | Ravi pantry `[6, 4.6, 36]` (`InFocusRadius=7`, `FarIntensity=0.36`) |
| 03_TAPE_MOUSE | 15.24 | `dev_floor` `medium_sam` | Push `[-10, 5.2, 6]` -> `[-10, 4.2, 1.5]`, look `[-10, 3.6, -5.2]`, FOV `44` | Sam `pointing` | `VibratingCoffeeMugProp` `[-10, 3.5, -5.2]` (`InFocusRadius=4.5`, `FarIntensity=0.42`) |
| 04_CUBICLE_NAP | 21.16 | `dev_floor` low under-desk | Creep `[-13.5, 2.4, 1.5]` -> `[-11.5, 2.6, 0.5]`, look `[-10, 2.4, -4]`, FOV `46` | Sam `facepalm` (napping) | Sam `[-10, 2.4, -4]` (`InFocusRadius=5`, `FarIntensity=0.40`) |
| 05_MUG_RATTLES | 27.92 | `dev_floor` tight desk | Shake-push `[-7.5, 4.4, -2.5]` -> `[-8.5, 3.8, -3.5]`, look `[-10, 3.4, -5.5]`, FOV `42` | Sam `shocked_recoil` | `VibratingCoffeeMugProp` `[-10, 3.4, -5.5]` (`InFocusRadius=4`, `FarIntensity=0.44`) |
| 06_SPACES_WALL | 34.72 | `dev_floor` `closeup_monitor` | Pull `[0, 4.8, -1]` -> `[0, 5.6, 5]`, look `[0, 6.2, -14]`, FOV `54` | Mia `shocked_recoil` | `SevenHundredSpacesWall` `[0, 6.2, -14]` (`InFocusRadius=10`, `FarIntensity=0.34`) |
| 07_BUSTED_CLIMAX | 38.94 | `dev_floor` `medium_sam` | Reveal `[-14, 3.4, 2]` -> `[-10, 4.6, 4]`, look `[-10, 3.2, -4]`, FOV `48` | Mia `pointing`, Leo `pointing`, Sam `shocked_recoil` | Sam `[-10, 3.2, -4]` (`InFocusRadius=6.5`, `FarIntensity=0.38`) |
| 08_ENDCARD | 47.72 | `dev_floor` `wide` | Lockoff `[0, 6.8, 17]` -> `[0, 6.8, 15.5]`, look `[0, 4.4, -4]`, FOV `54` | All `idle` | `dev_floor` center `[0, 4.4, -4]` (`InFocusRadius=16`, `FarIntensity=0.40`) |
