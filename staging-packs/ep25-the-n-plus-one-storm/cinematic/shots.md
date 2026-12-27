# EP25-THE-N-PLUS-ONE-STORM — v2 Shot & Beat Sheet

- **Base Map:** `base-map/office_base_v2.rbxl` (`office_v2_zones.json`)
- **Primary / Secondary Zone:** `dev_floor` / `pantry`
- **Lighting Preset:** `dim_focus` (`ClockTime=19.5`, `Brightness=1.4`, `ExposureCompensation=-0.1`, `V2Bloom=0.35`, `V2DepthOfField` active)
- **Duration:** 51.92s (9:16, 1080x1920)
- **Overhead Device:** Floating `QueryDrone` swarm above each head humming as one calm blue orb on a `JOIN` and splitting into `RedWasp_1..24` (`500 WASPS!`) on N+1 loops.

| Shot / Beat | Time (s) | Zone & Anchor Coordinates (`pos -> look_at`) | Camera Motion | `V2DepthOfField` Focus Target | Character Poses & CineFX Action | Marker |
|---|---:|---|---|---|---|---|
| 01_HOOK | 0.00 | `dev_floor.wide`: `[0, 6.2, 14]` -> `[0, 4.2, -4]` | Smooth push-in to `[0, 6.2, 13]` (FOV 54) | `dev_floor` center `[0, 4.2, -4]` (`InFocusRadius=15`, `FarIntensity=0.28`) | Sam `[-10,0,-4,0]` `typing`, Leo `[10,0,-4,0]` `typing`; calm blue `QueryDrone` orbs | LEAD_IN |
| 02_RULE | 9.35 | `pantry.table_chat`: `[-10, 4.8, 36]` -> `[6, 4.2, 34]` | Pan on Ravi -> cut to `dev_floor.medium_sam` `[-10, 5.2, 6]` (FOV 48) | Ravi `[6,0,36]` -> Mia `[-10,0,6]` (`InFocusRadius=7`, `FarIntensity=0.38`) | Ravi `shocked_recoil` dodging `YellowDrone_1..3`; Mia `pointing` checking SQL counts | RULE |
| 03_INCITING | 18.69 | `dev_floor.medium_leo`: `[10, 5.2, 6]` -> `[10, 4.2, -6]` | Tight push-in on Leo's `for o in orders:` loop (FOV 44) | Leo `[10, 0, -4]` (`InFocusRadius=6`, `FarIntensity=0.42`) | Leo `typing` order history dashboard firing per-order queries | INCITING |
| 04_WASP_SPLIT | 26.32 | `dev_floor.medium_leo`: `[10, 5.2, 6]` -> `[0, 6.0, 12]` | Whip pull-back + trauma shake (FOV 56) | `RedWasp_1..24` cloud around Leo (`InFocusRadius=8`, `FarIntensity=0.36`) | Leo `shocked_recoil`; orb splits into `RedWasp_1..24` (`WaspSplitBurst`) | — |
| 05_ESCALATE | 30.11 | `dev_floor.closeup_monitor`: `[0, 4.8, -1]` -> `[0, 4.6, -12]` | Sweep through wasp swarm onto `DbSpikeWallProp` `[0, 7.2, -16]` (FOV 54) | `DbSpikeWallProp` (`InFocusRadius=12`, `FarIntensity=0.30`) | `RedWasp_1..24` flood `dev_floor`; `DB POOL 501/50` spikes red (`DbSpikeBurst`) | ESCALATE |
| 06_CLIMAX | 40.50 | `pantry.espresso_counter`: `[0, 4.8, 39]` -> `dev_floor.medium_leo`: `[10, 5.2, 6]` | Cut from Ravi behind `EspressoBagStack` to Leo shouting through wings (FOV 48) | Ravi `[4,0,34]` -> Leo `[10,0,-4]` (`InFocusRadius=6`, `FarIntensity=0.40`) | Ravi `facepalm` behind `EspressoBagStack`; Leo `pointing` ("ORM looked clean!") | CLIMAX |
| 07_COLLAPSE | 44.16 | `dev_floor.medium_sam`: `[-10, 5.2, 6]` -> `dev_floor.wide`: `[0, 6.2, 14]` | Push on Mia `pointing` -> pull-back as wasps implode into 1 blue orb (FOV 50) | Mia `[-10,0,6]` -> Leo orb (`InFocusRadius=9`, `FarIntensity=0.36`) | Mia `pointing` eager `JOIN`; `RedWasp_1..24` collapse (`WaspCollapseBurst`) | — |
| 08_ENDCARD | 49.32 | `dev_floor.wide`: `[0, 6.2, 14]` -> `[0, 4.2, -4]` | Slow pull-back lockoff to `[0, 7.8, 22]` (FOV 54) | Soft office depth (`InFocusRadius=12`, `FarIntensity=0.42`) | Dark scrim fade; upper-middle end card (`y=0.20..0.40`): `JOIN ONCE, NEVER LOOP QUERIES.` | OFF |
