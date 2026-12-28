# EP41-WORKING-LUNCH-PLATE-METER — Shot & Beat Sheet (office_base_v2)

- **Duration:** 47.55s (9:16, 1080x1920)
- **Base Map:** `base-map/office_base_v2.rbxl`
- **Primary Zone:** `pantry` | **Secondary Zone:** `dev_floor` | **Lighting Preset:** `normal`
- **Overhead Device:** Floating lunch-plate stamina ring above each head (warm golden fork icon that crumbles into grey dust when booked over noon)

| Shot | Time (s) | Zone / Anchor | Camera Coords & Motion (9:16) | DepthOfField Target | Cast Poses & Action |
|---|---:|---|---|---|---|
| 01_HOOK | 0.00 | `pantry.wide` | `[-14, 6.5, 42]` -> `[-10, 5.8, 39]`, look `[4, 4.2, 30]` (slow dolly-in, FOV 56) | `FocusDistance=18`, `InFocusRadius=10`, `FarIntensity=0.20` (`EspressoCounter` & cast) | `Sam [-4,0,30,0]`, `Leo [4,0,30,0]`, `Mia [-6,0,36,180]`, `Ravi [6,0,36,180]` `idle`; warm golden lunch plates spawn overhead |
| 02_RULE | 7.22 | `pantry.espresso_counter` -> `dev_floor.closeup_monitor` | `[0, 4.8, 39]` look `[0, 4.2, 26]`, cut `[0, 4.8, -1]` look `[0, 4.6, -12]` (FOV 48) | `FocusDistance=11`, `InFocusRadius=5.5`, `FarIntensity=0.25` (`Ravi` microwave -> `MonitorNoonBlockProp`) | `Ravi` `idle` guards plate by `PantryMicrowaveProp`; `Mia` `typing` in cubicle; monitor wall shows `12:00-13:00 BLOCKED` |
| 03_INCITING | 15.70 | `dev_floor.medium_leo` | `[10, 5.2, 6]` -> `[10, 4.8, 2.5]`, look `[10, 4.2, -6]` (push-in on culprit, FOV 46) | `FocusDistance=8.5`, `InFocusRadius=4.5`, `FarIntensity=0.32` (`Leo` scheduling invite) | `Leo` `pointing` books `12:00-13:00 Optional Working Lunch Sync` |
| 04_ESCALATE_CRUMBLE | 21.48 | `pantry.reaction_cu` | `[6, 5.0, 31]` -> `[4, 4.8, 32.5]`, look `[0, 4.6, 35]` (tight shock zoom + shake, FOV 46) | `FocusDistance=7.5`, `InFocusRadius=4`, `FarIntensity=0.36` (`SamSandwichProp` & crumbling plate) | Golden plates crumble to grey dust (`GreyDustCrumbleBurst`) onto `SamSandwichProp`; `Sam` `facepalm`, `Ravi` `shocked_recoil` |
| 05_ESCALATE_MELT | 28.20 | `pantry.table_chat` | `[-10, 4.8, 36]` -> `[-7, 4.8, 35]`, look `[6, 4.2, 34]` (lateral slide, FOV 48) | `FocusDistance=9.5`, `InFocusRadius=4.5`, `FarIntensity=0.34` (`MeltingForkProp` above `Ravi`) | `MeltingForkProp` droops above `Ravi` (`facepalm`); `Mia` `facepalm` as hunger grows |
| 06_CLIMAX | 34.90 | `pantry.espresso_counter` | `[0, 4.8, 39]` -> `[0, 5.0, 41]`, look `[0, 4.2, 26]` (dolly-out confrontation, FOV 50) | `FocusDistance=8`, `InFocusRadius=4`, `FarIntensity=0.38` (`Leo` with `BurritoProp` -> shoved out) | `Leo` `idle` chews `BurritoProp`; `Mia` `pointing` glares (`40.64s`); three grey plates shove `Leo` (`shocked_recoil`, `PlateShoveBurst` at `43.30s`) |
| 07_ENDCARD | 46.08 | `pantry.wide` | `[-10, 5.8, 39]` -> `[-14, 6.5, 42]`, look `[4, 4.2, 30]` (lockoff pull-back, FOV 56) | `FocusDistance=16`, `InFocusRadius=9`, `FarIntensity=0.44` (softened pantry backdrop) | Cast `idle`; upper-middle safe-band card (`y=0.20..0.42`): `Never book over lunch hour.` |
