# Zone Gap Proposal — S2–S5 Prep Packs

Existing zones in `pipelines/blender/ps2_pilot/batch/zones.py`:
- `dev_floor`
- `server_room`
- `conference_room`
- `pantry_cooler`

**Status:** Proposal only. `zones.py` has NOT been modified; awaiting owner approval.

## Unknown Zones Across All S2–S5 Packs

| Season | Unknown `primary_set` | `ps2_reels` | `blender_roblox` | `roblox_studio` (held) | Total |
|---|---|---|---|---|---|
| s3 | `lobby_control` | 5 | 7 | 2 | 14 |
| s4 | `exterior_courtyard` | 4 | 4 | 5 | 13 |
| s5 | `lobby_control` | 5 | 4 | 4 | 13 |
| s5 | `exterior_beach_gag` | 4 | 5 | 4 | 13 |
| **Total** | **3 unique zones** | **18** | **20** | **15** | **53** |

*(No unknown zones in `s2`.)*

## Mapping Proposal

| Unknown Zone | Closest Existing Zone | New Zone Build Needed? | One-Line Reason |
|---|---|---|---|
| `lobby_control` | `conference_room` | Optional (alias acceptable for now) | Both are bright, open shared indoor spaces with a central focal point; a dedicated `lobby_control` reception desk/badge-gate zone can be added later if desired. |
| `exterior_courtyard` | `dev_floor` | **Yes (recommended)** | An indoor office cubicle shell does not read as an outdoor courtyard; needs a sky dome/sunlight exterior ground plane with planters and benches. |
| `exterior_beach_gag` | `pantry_cooler` | **Yes (recommended)** | Closest warm/bright palette among indoor sets, but a beach gag clearly needs a dedicated sand/water/umbrella exterior zone to land visually. |

## Affected `ps2_reels` Packs (18)

### s3 / `lobby_control` (5)
- `ep164-the-5pm-ice-cream-rush`
- `ep178-sprint-carryover-anchor`
- `ep187-shadow-oncall-trap`
- `ep189-postmortem-amnesia`
- `ep195-the-war-room-echo`

### s4 / `exterior_courtyard` (4)
- `ep206-terraform-state-drift`
- `ep226-csp-unsafe-inline`
- `ep238-needs-new-premise`
- `ep250-needs-new-premise`

### s5 / `lobby_control` (5)
- `ep252-needs-new-premise`
- `ep264-needs-new-premise`
- `ep276-needs-new-premise`
- `ep288-needs-new-premise`
- `ep300-needs-new-premise`

### s5 / `exterior_beach_gag` (4)
- `ep255-needs-new-premise`
- `ep267-needs-new-premise`
- `ep279-needs-new-premise`
- `ep291-needs-new-premise`

## Affected `blender_roblox` Packs (20)

- **s3 / `lobby_control` (7):** `ep151-oat-milk-shortage`, `ep155-the-fridge-cleanout-purge`, `ep157-the-cold-brew-keg`, `ep159-the-dishwasher-standoff`, `ep161-the-standing-desk-flex`, `ep173-promo-xp-ladder`, `ep197-the-zombie-alert-rule`
- **s4 / `exterior_courtyard` (4):** `ep218-the-auto-increment-ceiling`, `ep222-nginx-open-env`, `ep234-needs-new-premise`, `ep246-needs-new-premise`
- **s5 / `exterior_beach_gag` (5):** `ep251-needs-new-premise`, `ep263-needs-new-premise`, `ep275-needs-new-premise`, `ep287-needs-new-premise`, `ep299-needs-new-premise`
- **s5 / `lobby_control` (4):** `ep260-needs-new-premise`, `ep272-needs-new-premise`, `ep284-needs-new-premise`, `ep296-needs-new-premise`
