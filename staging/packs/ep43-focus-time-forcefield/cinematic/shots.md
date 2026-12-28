# EP43-FOCUS-TIME-FORCEFIELD — Shot & Beat Sheet (office_base_v2)

- **Duration:** 47.82s (9:16, 1080x1920)
- **Base Map:** `base-map/office_base_v2.rbxl`
- **Primary Zone:** `dev_floor` | **Secondary Zone:** `pantry` | **Lighting Preset:** `dim_focus`
- **Overhead Device:** Translucent purple dome halo over each head (blocks notifications until broken by a physical desk tap)

| Shot | Time (s) | Zone / Anchor | Camera Coords & Motion (9:16) | DepthOfField Target | Cast Poses & Action |
|---|---:|---|---|---|---|
| 01_HOOK | 0.00 | `dev_floor.wide` | `[0, 6.2, 14]` -> `[0, 5.8, 13]`, look `[0, 4.2, -4]` (smooth push-in, FOV 56) | `FocusDistance=19`, `InFocusRadius=10`, `FarIntensity=0.32` (glowing purple focus domes) | `Sam [-10,0,-4,0]`, `Mia [-10,0,6,180]` `typing`, `Leo [10,0,-4,0]`, `Ravi [10,0,6,180]` `idle`; purple domes glow overhead |
| 02_RULE | 7.46 | `dev_floor.medium_sam` -> `closeup_monitor` | `[-10, 5.2, 6]` -> `[0, 4.8, -1]`, look `[-10, 4.2, 6]` -> `[0, 4.6, -12]` (pan, FOV 48) | `FocusDistance=10.5`, `InFocusRadius=5.5`, `FarIntensity=0.34` (`Mia` shield -> `Sam` wall) | `Mia` & `Sam` `typing` inside Focus Time shields while chat pings bounce away |
| 03_INCITING | 15.74 | `dev_floor.medium_sam` | `[-10, 5.2, 6]` -> `[-8.5, 4.8, 9]`, look `[-10, 4.5, 6]` (tight orbit around `Mia`, FOV 46) | `FocusDistance=7.5`, `InFocusRadius=4`, `FarIntensity=0.38` (`FocusDomeSphere` around `Mia`) | `Mia` `typing` raises brightest `FocusDomeSphere`; `ChatPingBall_1..8` bounce off (`PingBounceBurst`) |
| 04_ESCALATE_APPROACH | 22.46 | `pantry.wide` -> `dev_floor.medium_leo` | `[-14, 6.5, 42]` cut to `[10, 5.2, 6]` tracking `Leo` toward `[-6, 4.6, 6]` (tracking walk, FOV 50) | `FocusDistance=9`, `InFocusRadius=4.5`, `FarIntensity=0.36` (`Leo` with `CoffeeCupProp`) | `Leo` `sipping_coffee` strolls from pantry holding `CoffeeCupProp`; at `25.48s` taps `Mia`'s cubicle glass |
| 05_ESCALATE_SHATTER | 28.48 | `dev_floor.medium_sam` | `[-7, 4.8, 9.5]` -> `[-6, 4.6, 8.2]`, look `[-10, 4.6, 6]` (tight crash zoom + impact shake, FOV 44) | `FocusDistance=6`, `InFocusRadius=3.2`, `FarIntensity=0.44` (`Mia` cracking shield) | `Leo` `pointing` ("Got two quick minutes?"); cracks race across dome -> shatters at `34.04s` (`DomeShatterBurst`, `Mia` `shocked_recoil`) |
| 06_CLIMAX | 37.12 | `dev_floor.closeup_monitor` -> `medium_sam` | `[0, 4.8, -1]` look `[0, 4.6, -12]`, cut `[-7, 4.8, 9.5]` look `[-9, 4.5, 6]` (FOV 46) | `FocusDistance=8`, `InFocusRadius=4`, `FarIntensity=0.40` (40 pings -> `EmailNoteProp`) | 40 pings flood screen; `Ravi` `shocked_recoil` ducks; at `43.00s` `Mia` `pointing` hands `Leo` (`facepalm`) `EmailNoteProp` (`SEND AN EMAIL`) |
| 07_ENDCARD | 46.08 | `dev_floor.wide` | `[0, 5.8, 13]` -> `[0, 6.2, 14]`, look `[0, 4.2, -4]` (lockoff pull-back, FOV 56) | `FocusDistance=18`, `InFocusRadius=10`, `FarIntensity=0.46` (softened dev floor) | Cast `idle`; upper-middle safe-band card (`y=0.20..0.42`): `Respect the purple focus dome.` |
