# `sdet_reels` Asset Intake Catalog (Staging)

Generated: 2026-12-30  
Scope: Read-only discovery for `sdet_reels`, `formats/ps2`, and `formats/blender_roblox`.  
Locked paths untouched: `base-map/`, `episodes/sdet_reels/ep01-friday-deploy/`, `CLAUDE.md`, `.agents/`, `publish/`, `/Users/abhipro/Developer/Github/agent-workspace/skills/ps2-story-shorts/`.

## Counts by Status
- **`ready_cc0`**: 4 sources
- **`local_reuse`**: 9 local assets/sets (already in repo)
- **`blocked_auth_or_license`**: 8 sources (5 Sketchfab collections = 501 models + 3 external leads)
- **`skipped`**: 1 source (`3dvalley.com`, mixed third-party aggregator)
- **Motion Shelf reference skills (synthesized)**: 58 `SKILL.md` drafts in scratchpad (no paid Gumroad ZIPs accessed)

## Top `sdet_reels`-Ready Candidates
1. **`UAL1_Standard.glb`** (`local_reuse`) — `blender-story-shorts/assets/animations/UAL1_Standard.glb` (Quaternius UAL, native `rig.py` `ual` profile)
2. **4 PBR Material Sets** (`local_reuse`) — `pipelines/blender/assets/{desk_wood,floor_wood,wall_plaster,brushed_metal}/` (`Diffuse.jpg`, `Rough.jpg`, `nor_gl.jpg`)
3. **`CoffeeCart_01.gltf`** (`local_reuse`) — `shared/assets/3d/props/CoffeeCart_01.gltf` + 1K PBR maps
4. **2 Studio/Building HDRIs** (`local_reuse`) — `shared/assets/3d/hdri/{modern_buildings_2_1k.hdr,studio_small_09_1k.hdr}`
5. **Quaternius** (`ready_cc0`) — `https://quaternius.com` (CC0-1.0, FBX/GLTF/OBJ, matches `rig.py` `ual` skeleton)
6. **`founden-bot/free-rigged-game-characters`** (`ready_cc0`) — `https://github.com/founden-bot/free-rigged-game-characters` (CC0-1.0, GLB/FBX)
7. **KayKit** (`ready_cc0`) — `https://kaykit.itch.io` (CC0-1.0, stylized characters & props)
8. **Kenney** (`ready_cc0`) — `https://kenney.nl` (CC0-1.0, modular office/environment props in GLTF/FBX)

## Local Blender & Rig Compatibility (`rig.py`)
`blender-story-shorts/scripts/rig.py` supports 3 canonical humanoid bone maps (`CANON`):
- `meshy` (`Hips`, `Spine02`, `LeftArm`, `LeftUpLeg`, ...)
- `mixamo` (`mixamorig:Hips`, `mixamorig:Spine`, `mixamorig:LeftUpLeg`, ...)
- `ual` (`pelvis`, `spine_01`, `upperarm_l`, `thigh_l`, ...)

Local Blender binary confirmed at `/opt/homebrew/bin/blender`.

## Starter Pack Staging Command
Copy 4 local PBR sets + `CoffeeCart_01` + `UAL1_Standard.glb` into a test project's `assets/` folder:

```bash
TEST_ASSETS=/tmp/sdet_test_proj/assets && mkdir -p "$TEST_ASSETS/pbr" "$TEST_ASSETS/props" "$TEST_ASSETS/animations" \
  && cp -R pipelines/blender/assets/{desk_wood,floor_wood,wall_plaster,brushed_metal} "$TEST_ASSETS/pbr/" \
  && cp shared/assets/3d/props/CoffeeCart_01.* "$TEST_ASSETS/props/" \
  && cp blender-story-shorts/assets/animations/UAL1_Standard.glb "$TEST_ASSETS/animations/"
```

## 1-Frame Headless Import & Rig Audit Command
Run a 1-frame headless Blender import/audit log against any candidate `.glb` before copying it into an episode:

```bash
/opt/homebrew/bin/blender --background --python-expr "import bpy, sys; bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.gltf(filepath='/Users/abhipro/Developer/Github/blox-office/blender-story-shorts/assets/animations/UAL1_Standard.glb'); arms=[o for o in bpy.data.objects if o.type=='ARMATURE']; print('ARMATURES:', [a.name for a in arms]); print('BONES_SAMPLE:', [b.name for b in arms[0].data.bones[:12]] if arms else []); print('ACTIONS:', [a.name for a in bpy.data.actions])"
```
