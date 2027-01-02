# Roblox Studio runbook

Moved from CLAUDE.md. Owns the Roblox Studio track (ep01–ep22). The cm01 Roblox place is legacy since 2026-12-28; cm01+ is Blender/PS2. Layout and commands are in `../../CLAUDE.md`; this file holds the Studio-side detail.

## Studio and cinematic

- Places: `base-map/office_base.rbxl` (v1) and `base-map/office_base_v2.rbxl` (v2) hold no episode content. `episodes/sdet_reels/ep01-friday-deploy/ep01_friday_deploy.rbxl` is v1 base + cast + counters + cinematic. All place files are local only, not published.
- Never save a Roblox built-in template (`list_place` source `templates`). Studio shows a save prompt for unsaved templates; close without saving.
- v2 cast: the R15 rigs have no `Motor6D` joints. They use `AnimationConstraint` joints with `Attachment0`/`Attachment1`, which is the current R15 format. `HumanoidRootPart` is anchored. Rebuild a rig with `Players:CreateHumanoidModelFromDescription(HumanoidDescription.new(), R15)`, copy body colors, add a Head `face` Decal, and keep the names `Sam`, `Leo`, `Mia`, `Ravi`.
- Lighting: `Lighting.Technology = Future` fails from scripts with "lacking capability RobloxScript". Guard it with `pcall`. Studio has also migrated some places from Compatibility to Voxel lighting and added a `ColorGrading` child. Scripts cannot read `Technology` at all, so the `Future` line does nothing on a migrated place.
- Camera anchors: check each shot's start and end position with `workspace:Raycast` toward its target. A prop in the line makes the shot wrong (ep22 shots 04 and 07 were fixed this way).
- Free Creator Store models are community uploads and may contain scripts. Inspect them before inserting.
- `episodes/sdet_reels/ep01-friday-deploy/cinematic/Ep01Cinematic.lua` is the repo copy of the LocalScript `Ep01Cinematic`. Editing the file does not change the place: apply the same edit through the `Roblox_Studio` MCP and keep both in sync.
- `shared/studio-scripts/BugCounterClient.lua` is the repo copy of the counter LocalScript. Install it as `StarterPlayer.StarterPlayerScripts.BugCounterClient`.
- `shared/studio-scripts/ChairFollow.client.lua` keeps a chair under each seated cast member and slides it aside when they stand. It claims a chair on first sit, because the cinematic places the cast after the script starts. Install it as `StarterPlayer.StarterPlayerScripts.ChairFollow` on v2 maps (`setup_ep.sh` does this).
- Sam and Leo sit at yaw 0 on the dev floor and face -Z, so a shot from +Z shows their backs. Frame them from the monitor side (e.g. Leo from `(12.5, 5.4, -8.8)`) or change the `put(...)` yaw to 180.
- Moving a place file: `save_place`, `close_place`, move the file, then `open_place` from the new path. Otherwise Studio keeps the old path.
- The cinematic is deterministic: state is a pure function of `t` (voiceover seconds), so any shot can be entered cold. Per-frame state goes in `events(t)`; shot-specific animation and camera go in that `shot`'s `enter` / `update`.
- It expects `Workspace.Cast.{Sam,Leo,Mia,Ravi}` and the office root (`Workspace.OfficeBase` on v1, `Workspace.OfficeV2` on v2), and writes only each cast member's `Bugs` attribute; the overhead `BugCounter` BillboardGui reacts to that. Missing monitor/checkout/login props are created as fallback parts under `Workspace.CineFX`.
- Studio's `screen_capture` / `video_capture` do not draw BillboardGuis. To verify counters, record the Studio window with `shared/tools/capture_studio_window.sh` during Play (it captures BillboardGuis; `screen_capture` does not).

## Audio & Voice Casting Spec

Canonical rules: `CLAUDE.md`, "Audio & Voice Casting Spec". New voice work casts by named character. ep01-22 keep their narrated `am_michael` cut; do not re-voice them.

## callmeddy_ai (clinic Shorts)

- Places: `base-map/clinic_base_v1.rbxl` is Studio-authored and hand-edited. `genres/callmeddy_ai/build_clinic_base.luau` no longer reproduces it, so do not regenerate the base from that script without reconciling the two. Episode places are clones of the base (`cp`, then `inject_cinematic.luau`, then validate). Cast names are `Priya`, `DoctorSahab`, `Ramesh` and `Sunita`.
- Cast rigs: rebuild with `Players:CreateHumanoidModelFromDescription(HumanoidDescription.new(), R15)`, parent the rig, then set colours. `MeshPart.Color` does not survive a save/reload, so set `BodyColors` (`TorsoColor3`, `LeftArmColor3`, `LeftLegColor3`, and so on) and check the value after reopening. Remove the `Animate` LocalScript from non-player rigs.
- SurfaceGuis: set `SizingMode = PixelsPerStud` with `PixelsPerStud = 50` on every branded or text GUI. Without it the text stretches on wide parts.
- Token board: the base ships TextLabels in `TokenBoardGui`, `TokenBadgeGui` and `StatusBannerGui`. Update their text in place, not by adding new labels.
- Spawn: the base `SpawnLocation` sits outside the room at `(0, 0.5, 40)`, with a hidden `SpawnPad` under it. Otherwise the default avatar spawns at the camera start and blocks the shot.
- Framing: Studio's Client capture is landscape. The 9:16 check is a centre crop, which is correct because FieldOfView is vertical. The room has no front wall, so shots toward +z show sky. Shots from +z also show a cast member's back. Verify each shot with a capture before signing off.
- Testing a shot: set `CineStartAt` to the shot's midpoint on Workspace in Edit, press Play, capture the Client view, then stop. Clear the attribute before saving.
- Staging: `genres/callmeddy_ai/` holds saved web HTML and JS from the source sites. Do not add files from it to git. The 171 files already tracked (as of `9ed9862`) are still in the index. Untracking them (`git rm --cached` plus a `.gitignore` rule) is a pending decision for the user.
- Studio tooling: `close_place` can time out on a save prompt. Dismiss it without saving, then retry. `open_place` returns a new `studio_id`, so call `list_roblox_studios` when a call fails with "not connected".
- Open: cm01 framing sign-off (shot 4 needs a front-facing camera; shot 1 has a cast member in the lower foreground).
