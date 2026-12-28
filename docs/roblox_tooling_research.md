# Roblox Tooling Research for `blox-office` (9:16 Animated Shorts Pipeline)

> **Scope:** macOS (Apple Silicon), Roblox Studio `0.75x+`, dual-agent (`agy` + `claude` CLI), programmatic `.rbxl` (`office_base_v2.rbxl`), R15 `AnimationConstraint` rigs (NOT legacy `Motor6D`), `Future` lighting, automated 9:16 (`1080×1920`) capture. Research only — nothing installed or modified.

---

## 1. Comparison Matrix (4 Tracks)

### Track 1 — Roblox Studio MCP Servers & CLI Bridges
| Tool / Repo | License | Maintenance | `AnimationConstraint` / `0.75x+` | Value to `blox-office` |
|---|---|---|---|---|
| **Built-in Official Roblox Studio MCP** | Proprietary (built into Studio) | Active (2026) | Native `0.75x+` | Already active in our pipeline (`execute_luau`, `screen_capture`, `start_stop_play`, `script_read`, `multi_edit`, `insert_asset`). Keep as primary Studio bridge. |
| [`Roblox/studio-rust-mcp-server`](https://github.com/Roblox/studio-rust-mcp-server) | Reference / Official | Official reference | Yes | Standalone Rust stdio MCP reference; superseded for day-to-day work by Studio's built-in MCP. |
| [`Chrrxs/robloxstudio-mcp`](https://github.com/Chrrxs/robloxstudio-mcp) | Community (verify SPDX before fork) | Active (2025–2026) | Yes | Adds `eval_server_runtime` / `eval_client_runtime`, deep profiler/memory reports, and multi-agent debugging. Best optional supplement if built-in MCP lacks runtime split eval. |
| [`lune-org/lune`](https://github.com/lune-org/lune) | **MPL-2.0** | Active | N/A (headless `.rbxl`/`.rbxm`) | Standalone Luau runtime for headless `.rbxl` inspection, validation, and CI checks **without** opening Studio. |
| [`rojo-rbx/rojo`](https://github.com/rojo-rbx/rojo) | **MPL-2.0** | Active | N/A (sync/build) | Industry-standard sync & `rojo build` for Luau script trees (`EpXXCinematic.lua`). |
| [`rojo-rbx/rbx-dom`](https://github.com/rojo-rbx/rbx-dom) | **MIT** | Active | N/A (Rust DOM) | Rust library for programmatic `.rbxl`/`.rbxlx` inspection/editing if we ever build a custom validator. |
| [`argon-rbx/argon`](https://github.com/argon-rbx/argon) | **Apache-2.0** | Active | N/A (sync/build) | Alternative to Rojo with live sync and permissive Apache-2.0 license. |

### Track 2 — AI Agent Skills & Luau Knowledge Packs
| Repo / Skill Pack | License | Focus | Value to `blox-office` |
|---|---|---|---|
| [`EL4CTEO/roblox-skills`](https://github.com/EL4CTEO/roblox-skills) | Check SPDX on clone | 23 modular `SKILL.md` packs incl. `roblox-studio-mcp`, animation, physics, UI, strict Luau | Highest-signal skill pack for keeping `agy`/`claude` off deprecated APIs (`wait()`, `BodyVelocity`, legacy Chat) and reinforcing Studio MCP workflows. |
| [`andrian-syh/roblox-best-practices-skill`](https://github.com/andrian-syh/roblox-best-practices-skill) | Check SPDX on clone | Framework-agnostic Luau review card + Studio MCP/Open Cloud safety | Compact on-demand review checklist for `EpXXCinematic.lua` code quality and safety. |
| [`gamedev-skills/awesome-gamedev-agent-skills`](https://github.com/gamedev-skills/awesome-gamedev-agent-skills) | Check SPDX on clone | Cross-engine router + `roblox-luau/SKILL.md` | Useful strict-mode Luau (`--!strict`) rules; less Roblox-3D-specific than `EL4CTEO/roblox-skills`. |
| [`AshExplained/roblox-skills`](https://github.com/AshExplained/roblox-skills) | Check SPDX on clone | Claude Code gameplay/ProfileService/RemoteEvent workflows | Gameplay-heavy (less relevant to pure cinematic shorts). |

### Track 3 — Cinematics, Set-Detailing, R15 Posing & Lighting
| Resource / Repo | License | `AnimationConstraint` Safe? | Value to `blox-office` |
|---|---|---|---|
| [`bstummer/CutsceneService`](https://github.com/bstummer/CutsceneService) | **MIT** | Yes (camera only) | Smooth multi-point spline camera paths with preview plugin and GoodSignal cleanup. |
| [`bstummer/bezier`](https://github.com/bstummer/bezier) | **MIT** | Yes (math only) | Arc-length-parameterized `Vector3` Bézier curves for constant-speed dolly/push-in shots. |
| [`Kvil-git/Luau-Catmull-Rom-Spline`](https://github.com/Kvil-git/Luau-Catmull-Rom-Spline) | Check SPDX | Yes (math only) | Lightweight typed Luau Catmull-Rom spline for smooth camera waypoints. |
| **DevForum `AnimationConstraint` / Avatar Joint Upgrade** | Reference Only | Core spec | Use `HumanoidDescription` + `RigidConstraint` / `RigAttachment` offsets — **avoid** legacy `C0`/`C1` `Motor6D` hacks and watch for layered-clothing accessories overriding neck joints. |
| **DevForum `Future` Interior Office Lighting Recipes** | Reference Only | N/A | Key parameters: `Technology = Future`, `Brightness = 2–3`, low neutral `Ambient (40,40,45)`, `Atmosphere.Density = 0.1–0.3`, `ColorCorrection.Contrast = 0.05–0.15`, `DepthOfField.InFocusRadius = 10–25`, selective `CastShadow` on key lights only. |

### Track 4 — Studio Capture, Viewport Resolution & macOS Automation
| Method | Cost / Tool | Reliability on macOS Apple Silicon | Notes |
|---|---|---|---|
| **OBS Studio (Window Capture + Option-crop)** | Free / GPL-2.0 | **High** | Set Canvas/Output to `1080×1920` (60/30 fps), encoder **Apple VT H.264 Hardware Encoder**, Option-drag crop to Studio 3D viewport only. Avoids macOS display-scaling blur and focus-loss issues of raw `screencapture`. |
| **Studio Device Emulator / `UIAspectRatioConstraint = 0.5625`** | Built-in | High | Locks framing to exact 9:16 inside Studio so camera and captions match final crop. |
| **`screencapture -v` (current)** | Built-in macOS | Medium | Works well **only** when Studio stays frontmost (`cmux` stealing focus stalled `ep14`). |

---

## 2. Adopt Now (Top 4 Highest ROI)
1. **Lune (`lune-org/lune`, MPL-2.0)** — headless `.rbxl` inspection/validation without needing Studio open:
   ```bash
   brew install lune   # or aftman add lune-org/lune
   ```
2. **OBS Studio (macOS, Apple VT H.264)** — replace fragile frontmost-only `screencapture` for clean `1080×1920` 9:16 capture:
   ```bash
   brew install --cask obs
   ```
3. **`EL4CTEO/roblox-skills`** — keep `claude` and `agy` aligned on modern non-deprecated Luau + Studio MCP workflows:
   ```bash
   npx skills add EL4CTEO/roblox-skills -a claude -y
   ```
4. **`bstummer/bezier` or `bstummer/CutsceneService` (MIT)** — upgrade linear `Lerp` camera pans in `EpXXCinematic.lua` to arc-length-parameterized smooth spline moves.

---

## 3. Reference Only (Learn, Do Not Copy Directly)
- DevForum `Future` interior office lighting tuning guides (already mirrored in our `office_base_v2.rbxl` presets).
- DevForum **Avatar Joint Upgrade / `AnimationConstraint`** migration notes (especially `RigidConstraint` accessory offsets vs. legacy `Motor6D`).
- `Roblox/studio-rust-mcp-server` (use Studio's built-in MCP instead unless building a custom Rust bridge).

---

## 4. Skip List
- **Any legacy `Motor6D` / `C0`–`C1` posing/accessory script:** breaks on `0.75x+` `AnimationConstraint` R15 rigs.
- **`boshyxd/robloxstudio-mcp`:** older early iteration; superseded by built-in Studio MCP and `Chrrxs/robloxstudio-mcp`.
- **`AshExplained/roblox-skills`:** focused on gameplay/ProfileService/RemoteEvents rather than 3D cinematic shorts.
- **Unlicensed or pre-2024 PyAutoGUI/macro capture repos:** fragile focus behavior and fails maintenance/license checks.
