# Blender Realistic 9:16 Reels/Shorts Research (macOS / Apple Silicon / Blender 5.x)

> Research only — no edits to `base-map/`, `episodes/`, `genres/`, `shared/`, `CLAUDE.md`, `.agents/`, or `pipelines/blender/*.mp4`.

---

## 1. Set & Environment Creation
- **Kitbash + CC0 PBR vs. `bpy` primitives:** Pure `bpy` box/cube scripting looks flat and toy-like. Real creators use **Poly Haven** (CC0 models + interior HDRIs) and **ambientCG** (CC0 PBR wood/fabric/metal/drywall textures) via Blender's native **Asset Browser** (`Edit > Preferences > File Paths`).
- **Eevee Next / Blender 5.x on macOS (Metal):**
  - Run native `macos-arm64` build (Metal backend).
  - Enable **Ray Tracing** in Render Properties for true indirect bounce inside rooms.
  - Pair **Area Lights** (scaled to windows/ceiling troffers, *Jittered Shadows* on) with an **Irradiance Volume** (`Light Probe > Volume` → Bake Indirect Lighting) so corners never crush pitch-black or flicker.
  - Use bevels + PBR roughness/metalness maps on desks, monitors, and glass partitions.

## 2. Character & Motion Realism
- **Rigged camera hierarchy:** Never shake the camera directly. Parent/constrain it with **Damped Track** to a `Cam_Target` empty so comedic framing stays locked onto faces/props.
- **Procedural handheld feel:** Add **F-Curve Noise Modifiers** (Scale `25–50`, low Strength, staggered Phase per axis) and push them to an **NLA strip** so you can ease *Influence* `0.0 → 1.0` strictly on panic/punchline beats.
- **Shortcut:** **Camera Shakify** (Blender Extension) gives real-world handheld/impact profiles with an animatable Influence slider.
- **Pop-free visibility:** Prefer scaling to `0.001` over a 1–2 frame ease or moving off-frame instead of hard `hide_render` pops where motion blur is active.

## 3. Finishing & Compositing (9:16 Reels)
- **Color Management:** Set View Transform to **AgX** (`Medium High Contrast` or `Punchy` look) to prevent blown-out window/monitor highlights.
- **Bloom moved to Compositor:** EEVEE Next removed the legacy Bloom checkbox. Insert a **Glare** node (`Fog Glow`, tuned *Threshold*) between *Render Layers* and *Composite*.
- **Finishing pipeline:** Export clean `1080×1920` (30 or 60 fps) frames/ProRes from Blender, then keep our existing `ffmpeg` pass for `-16 LUFS` / `-2 dBTP` loudness normalization and burned active-word `captions.ass`.

## 4. Add-ons, MCP & Agent Tooling
- **`ahujasid/mcp-for-blender`** (formerly `blender-mcp`, **GPL-3.0**, actively maintained): Python MCP server (`uvx mcp-for-blender`) + Blender add-on (port `9876`) for live `bpy` execution and iterative viewport inspection from Claude Code / Cursor.
- **Poly Haven Asset Browser add-on** (CC0 library integration): drag-and-drop 1K previews, swap to 2K/4K on render.
- **Camera Shakify** (Blender Extensions): drop-in handheld/impact shakes with NLA-friendly Influence.

---

## Top 5 Upgrades to Test on `ep01` or `ep23` (Gain vs. Mac mini Cost)
1. **AgX + Compositor `Glare (Fog Glow)`** — near-zero render cost, instant elimination of flat plastic highlights.
2. **Poly Haven / ambientCG CC0 PBR materials** on floor, walls, and desks — huge realism jump at minimal Eevee Next cost.
3. **`Damped Track` target empty + NLA-eased Noise / Camera Shakify** — smoother comedic punchline framing and zero rigid linear pans.
4. **Eevee Next Ray Tracing + baked `Irradiance Volume` + Area Lights (*Jittered Shadows*)** — soft, Cycles-like interior bounce on Metal.
5. **`mcp-for-blender` (`uvx mcp-for-blender`)** — only after locking the base `.blend` office set so agents iterate via live viewport snapshots instead of blind `bpy` scripts.

---

## Adopt / Prototype / Skip Table

| Item | Decision | License / Compat | Caveat |
|---|---|---|---|
| **AgX + Compositor Glare (`Fog Glow`)** | **Adopt** | Built-in Blender 5.x / Metal | Legacy Eevee Bloom checkbox is removed in Eevee Next. |
| **Poly Haven + ambientCG CC0 Library** | **Adopt** | CC0 | Keep textures at 1K–2K on 16 GB Mac mini to avoid VRAM pressure. |
| **`Damped Track` + Camera Shakify** | **Adopt** | Built-in / Blender Extension | Animate *Influence* so dialogue beats stay calm. |
| **Eevee Next Ray Tracing + Irradiance Volume** | **Prototype** | Built-in / Metal | Benchmark bake + frame time on `ep01` first (10s test slice). |
| **`ahujasid/mcp-for-blender`** | **Prototype** | GPL-3.0 | Pair with structured scene summaries; don't let LLMs blindly regenerate sets. |
| **Pure `bpy` primitive-built office sets** | **Skip** | N/A | Loses to CC0 kitbashing in realism and looks visibly synthetic. |
| **Cycles-only heavy interior scenes** | **Skip** | N/A | Too slow per-frame for batch 9:16 Reels on Mac mini CPU/GPU. |
