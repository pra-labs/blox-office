# base-map

Immutable Roblox place templates. Episodes clone from here; nothing in this folder is edited by episode work.

Hashes and roles are in `MANIFEST.json`. Check the hash before every clone.

| Base | Used by | Notes |
|---|---|---|
| `office_base.rbxl` | ep01–ep21 (v1) | Canonical SHA-256 `b5cdd2ab…`. `setup_ep.sh` aborts on mismatch. |
| `office_base_v2.rbxl` | ep22+ fallback | Built by `upgrade_office_v2.lua` from `office_v2_zones.json`. The saved file is the source of truth. |
| `office_base_v2_detailed.rbxl` | ep22+ default | Cast-facing monitors, lights, classic-mesh heads. Clone target of `setup_ep.sh`. |
| `clinic_base_v1.rbxl` | callmeddy_ai (cm01+) | Studio-authored. Do not regenerate from `genres/callmeddy_ai/build_clinic_base.luau`. |

Rules:
- Do not edit a base in place. Open it in Studio for inspection only, and close without saving.
- Never save a Roblox built-in template over these files.
- The v1 and v2 office bases have different world roots (`Workspace.OfficeBase` vs `Workspace.OfficeV2`). Check the root before injecting a cinematic.
