# EP21-RBAC-ROLE-FLIP — v2 Shot & Beat Sheet

- **Base Map:** `base-map/office_base_v2.rbxl` (`office_v2_zones.json`)
- **Primary / Secondary Zone:** `dev_floor` / `conference_room`
- **Lighting Preset:** `normal` (`ClockTime=14.5`, `Brightness=2.4`, `ExposureCompensation=0.1`, `V2Bloom=0.25`, `V2DepthOfField` active)
- **Duration:** 53.05s (9:16, 1080x1920)
- **Overhead Device:** Floating access rank badge (`RoleBadge`) displaying humble gray `GUEST` tags that explodes into blinding gold `CROWN: SUPERUSER` across all users.

| Shot / Beat | Time (s) | Zone & Anchor Coordinates (`pos -> look_at`) | Camera Motion | `V2DepthOfField` Focus Target | Character Poses & CineFX Action | Marker |
|---|---:|---|---|---|---|---|
| 01_HOOK | 0.00 | `dev_floor.wide`: `[0, 6.2, 14]` -> `[0, 4.2, -4]` | Smooth push-in to `[0, 6.2, 13]` (FOV 54) | `dev_floor` center `[0, 4.2, -4]` (`InFocusRadius=16`, `FarIntensity=0.18`) | Leo `[10,0,-4,0]` `typing`, Mia `[-10,0,6,180]` `typing`, Ravi `[10,0,6,180]` `idle`; `RoleBadge` spawns | LEAD_IN |
| 02_RULE | 9.55 | `conference_room.wide`: `[-32, 6.2, 10]` -> `[-44, 4.2, -2]` | Slow dolly across `GlassPartition_East` to `medium_presenter` `[-35, 5.2, 4]` (FOV 46) | Sam `[-42, 0, -2]` head (`InFocusRadius=8`, `FarIntensity=0.28`) | Sam `[-42,0,-2,0]` `idle` guarding gold `LOCKED: ADMIN` inside glass conference room | RULE |
| 03_INCITING | 19.10 | `dev_floor.medium_leo`: `[10, 5.2, 6]` -> `[10, 4.2, -6]` | Tight push-in to `[12.5, 4.8, 2]` (FOV 44) | Leo `[10, 0, -4]` head/monitor (`InFocusRadius=6`, `FarIntensity=0.34`) | Leo `typing` -> `pointing` on merge (`role = role ?? 'admin'`) | INCITING |
| 04_CROWN_FLIP | 26.76 | `dev_floor.medium_leo`: `[10, 5.2, 6]` -> `dev_floor.wide`: `[0, 6.2, 14]` | Whip pull-back + trauma shake (FOV 56) | Racks from Leo to `FloatingCrown_1..6` (`InFocusRadius=10`, `FarIntensity=0.25`) | Leo `shocked_recoil`; all `RoleBadge`s turn gold `CROWN: SUPERUSER`; `CrownExplosionBurst` | — |
| 05_ESCALATE | 30.77 | `dev_floor.closeup_monitor`: `[0, 4.8, -1]` -> `[0, 4.6, -12]` | Tilt up to `DeleteDbWallProp` `[0, 7.2, -16]` + lateral drift (FOV 52) | `DeleteDbWallProp` `[0, 7.2, -16]` (`InFocusRadius=12`, `FarIntensity=0.24`) | `FloatingCrown_1..6` orbit `dev_floor`; Ravi `[6,0,36,180]` `shocked_recoil` drops `PantryForkProp` | ESCALATE |
| 06_CLIMAX | 41.38 | `conference_room.over_shoulder`: `[-33, 5.0, -4]` -> `[-48, 4.4, -8]` | Tight push-in past `CatAdminBadgeProp` `[-44, 4.0, -5]` (FOV 46) | Sam `[-42, 0, -2]` & `CatAdminBadgeProp` (`InFocusRadius=6`, `FarIntensity=0.36`) | Sam `pointing` ("intern's cat a superadmin?"); cut to Leo `facepalm` | CLIMAX |
| 07_RESOLVE | 47.54 | `dev_floor.medium_sam`: `[-10, 5.2, 6]` -> `[-10, 4.2, -6]` | Push-in on Mia `[-10, 0, 6]` (FOV 46) | Mia `[-10, 0, 6]` head (`InFocusRadius=7`, `FarIntensity=0.32`) | Mia `pointing` freezing signups (`CYAN`); `SignupFreezeBurst` clears gold crowns | — |
| 08_ENDCARD | 50.45 | `dev_floor.wide`: `[0, 6.2, 14]` -> `[0, 4.2, -4]` | Slow pull-back lockoff to `[0, 7.8, 22]` (FOV 54) | Soft office depth (`InFocusRadius=12`, `FarIntensity=0.38`) | Dark scrim fade; upper-middle end card (`y=0.20..0.40`): `DEFAULT FALLBACKS SHOULD NEVER GRANT CROWNS.` | OFF |
