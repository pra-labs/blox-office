# blox-office PBR Material Pipeline

Shared, CC0/free PBR reference data and Roblox Studio material specs for `base-map/` and future episodes.
*(Do **not** modify locked Episode 1: `episodes/sdet_reels/ep01-friday-deploy/`.)*

## Files

- [`pbr-materials.json`](./pbr-materials.json) — 34 office-relevant materials extracted from [`physicallybased.info`](https://physicallybased.info/) (`https://api.physicallybased.info/v2/materials`, **CC0-1.0**).
- [`OfficeMaterials.luau`](./OfficeMaterials.luau) — Reusable Luau module mapping office surfaces (`MonitorFrame`, `ChairBase`, `FloorConcrete`, `DeskSurface`, `CubicleFabric`, `GlassPartition`, `Chalkboard`, `ShippingBox`) to calibrated scalar properties and `SurfaceAppearance` texture slots.

## Baking Tileable Textures with Material Maker

1. Browse [`materialmaker.org/materials?type=material`](https://www.materialmaker.org/materials?type=material) and download `.ptex` files matching the `materialMakerQuery` field in `OfficeMaterials.luau` (e.g., `concrete`, `wood`, `fabric`, `cardboard`).
2. Open in **Material Maker** and export **1024×1024** seamless PNG maps:
   - `ColorMap` (Albedo, sRGB)
   - `NormalMap` (OpenGL tangent-space)
   - `RoughnessMap` (linear grayscale)
   - `MetalnessMap` (linear grayscale)
3. Upload the PNGs to Roblox via Asset Manager / `upload_image` and paste the returned `rbxassetid://...` URIs into `OfficeMaterials.Specs[key].textures`.
4. Call `OfficeMaterials.applyToPart(part, "FloorConcrete")` in Studio or a `base-map/` setup script.
