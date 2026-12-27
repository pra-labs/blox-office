# EP24-MIDNIGHT-CERT-BOMB — v2 Shot & Beat Sheet

- **Base Map:** `base-map/office_base_v2.rbxl` (`office_v2_zones.json`)
- **Primary / Secondary Zone:** `server_room` / `pantry`
- **Lighting Preset:** `alert_red` (`ClockTime=21.0`, `Brightness=1.6`, `ExposureCompensation=-0.05`, `V2Bloom=0.55`, `V2DepthOfField` active)
- **Duration:** 52.90s (9:16, 1080x1920)
- **Overhead Device:** Floating SSL `PadlockTimer` above each head glowing emerald (`90d`) until renewal failure shatters it into crimson shards.

| Shot / Beat | Time (s) | Zone & Anchor Coordinates (`pos -> look_at`) | Camera Motion | `V2DepthOfField` Focus Target | Character Poses & CineFX Action | Marker |
|---|---:|---|---|---|---|---|
| 01_HOOK | 0.00 | `server_room.wide`: `[42, 6.2, 14]` -> `[42, 4.2, -6]` | Slow push down server aisle to `[42, 5.4, 8]` (FOV 54) | `server_room` aisle `[42, 4.2, -6]` (`InFocusRadius=14`, `FarIntensity=0.24`) | Sam `[40,0,-2,0]` `typing`, Leo `[44,0,-2,0]` `typing`; emerald `90d` padlocks glow | LEAD_IN |
| 02_RULE | 9.52 | `server_room.rack_closeup`: `[36, 4.8, -2]` -> `pantry.espresso_counter`: `[0, 4.8, 39]` | Cut from Mia `[39,0,6,180]` to Ravi `[6,0,36,180]` in pantry (FOV 48) | Mia `[39,0,6]` -> Ravi `[6,0,36]` (`InFocusRadius=7`, `FarIntensity=0.34`) | Mia `pointing`; Ravi `idle` ignoring calendar alerts | RULE |
| 03_INCITING | 19.04 | `pantry.reaction_cu`: `[6, 5.0, 31]` -> `server_room.aisle_push`: `[42, 4.8, 6]` | Tight push on Ravi `PadlockTimer` ticking `12d..0d` -> Leo checkout demo (FOV 46) | Ravi padlock -> Leo `[44,0,-2]` (`InFocusRadius=6`, `FarIntensity=0.36`) | Ravi padlock turns amber -> red `0d`; Leo `typing` checkout demo | INCITING |
| 04_SHATTER | 26.96 | `server_room.low_hero`: `[42, 2.8, 10]` -> `[42, 5.2, -6]` | Low-angle push + trauma shake (FOV 56) | Leo/Sam heads (`InFocusRadius=8`, `FarIntensity=0.34`) | All emerald `PadlockTimer`s shatter into red shards (`CertShatterBurst`) | — |
| 05_ESCALATE | 30.68 | `server_room.aisle_push`: `[42, 4.8, 6]` -> `[42, 4.6, -12]` | Fast dolly down rack aisle onto `WarningSkullWallProp` `[42, 7.5, -14]` (FOV 52) | `WarningSkullWallProp` (`InFocusRadius=10`, `FarIntensity=0.30`) | `SkullWallBurst`; server racks strobe crimson; Sam `facepalm`, Leo `shocked_recoil` | ESCALATE |
| 06_CLIMAX | 41.26 | `pantry.wide`: `[-14, 6.5, 42]` -> `[4, 4.2, 30]` | Tight push onto `Fridge` `[14, 3.75, 24.5]` (FOV 46) | Ravi peeking at `[11.5, 3.5, 27]` (`InFocusRadius=6`, `FarIntensity=0.38`) | Ravi `shocked_recoil` peeking behind pantry fridge ("Didn't that auto-renew?!") | CLIMAX |
| 07_CERTBOT_FIX | 44.60 | `server_room.rack_closeup`: `[36, 4.8, -2]` -> `[48, 4.6, -6]` | Push-in on Mia `[39, 0, 6]` running `certbot` live (FOV 46) | Mia `[39, 0, 6]` (`InFocusRadius=6`, `FarIntensity=0.36`) | Mia `pointing` -> `typing` muted cron fix; `CertRenewBurst` restores emerald `90d` | — |
| 08_ENDCARD | 50.30 | `server_room.wide`: `[42, 6.2, 14]` -> `[42, 4.2, -6]` | Slow pull-back lockoff to `[42, 6.6, 16]` (FOV 54) | Soft server aisle (`InFocusRadius=12`, `FarIntensity=0.40`) | Dark scrim fade; upper-middle end card (`y=0.20..0.40`): `AUTOMATE RENEWALS BEFORE CLOCKS STRIKE ZERO.` | OFF |
