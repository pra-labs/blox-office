# Blender Skills Cherry-Pick & Porting Plan

Read-only audit of three MIT-licensed repositories inspected on 2026-12-28 from `/tmp/blox-repo-eval/` (since deleted). **No files in `pipelines/blender/`, `.agents/skills/`, `~/.claude/skills/`, `base-map/`, `episodes/`, `staging/`, or `CLAUDE.md` were modified.**

## License, Compatibility & Paid API Check

| Repo | SPDX License | Blender 5.3.1 / Eevee Next / macOS Metal | Paid API Dependencies |
|---|---|---|---|
| `EL4CTEO/blender-skills` | `MIT` | Explicitly targets **Blender 5.2 LTS & 5.3.1** (`blender-core/references/api-changes-5x.md`). Runs headless via `blender -b --factory-startup --disable-autoexec --python-exit-code 1 -P <script>.py`. | None |
| `artemnovitckii/claude-animation-skills` | `MIT` | Engine-agnostic vertical-reel specs & camera/pacing rules (not tied to `bpy` API version). | None |
| `arjun988/blender-skills` | `MIT` | Notes `BLENDER_EEVEE_NEXT` → `BLENDER_EEVEE` fallback in `docs/local_skill_development.md`. | Optional paid keys exist in unrelated skills (`MESHY_API_KEY`, `BLENDERMCP_SKETCHFAB_API_KEY`, `BLENDERMCP_HYPER3D_API_KEY`) — **skip those skills**. |

## Guardrails Followed

- **No bulk install:** Do not import all 94 skills from `arjun988/blender-skills` or run external installers into `~/.claude/skills/`.
- **Zero interference with live renders:** Audit only; port incrementally after the active `ep51–ep100` Blender batch finishes.

## Top 7 Patterns / Tools to Cherry-Pick

1. **`EL4CTEO`: `blender-scene-setup/scripts/scene_audit.py`** — Headless `.blend` scene audit (cameras, lights, collections, missing assets, scale/origin checks) before committing to a full render.
   - **Target:** `pipelines/blender/` (pre-flight step alongside `--sheet` in `render_episode.py`).
   - **Effort:** Low (1–2h).

2. **`EL4CTEO`: `blender-asset-qa/scripts/qa_check.py` + `review_shots.py`** — Automated multi-angle QA & contact-sheet verification on saved `.blend` files.
   - **Target:** `pipelines/blender/render_episode.py` (`--sheet` QA pass) and `.agents/skills/blender-shorts-pipeline/`.
   - **Effort:** Low–Medium (2–3h).

3. **`EL4CTEO`: `blender-camera-framing/scripts/camera_frame.py`** — Headless camera framing helper to keep characters centered/rule-of-thirds inside the 9:16 vertical safe zone without manual trial-and-error.
   - **Target:** `pipelines/blender/ps2_pilot/_shared/` and `render_episode.py`.
   - **Effort:** Low (1–2h).

4. **`EL4CTEO`: `blender-animation/scripts/loop_check.py` + `bake_action.py`** — Verify action/keyframe continuity and cleanly bake procedural motion before batch rendering.
   - **Target:** `pipelines/blender/ps2_pilot/` (post-batch QA helper).
   - **Effort:** Low (1–2h).

5. **`EL4CTEO`: `blender-core/references/api-changes-5x.md`** — Reference checklist for Blender 4.x → 5.3.1 `bpy` migrations (geometry nodes, materials, rendering, animation).
   - **Target:** `.agents/skills/blender-shorts-pipeline/references/` (distilled excerpt only).
   - **Effort:** Minimal (30 min).

6. **`artemnovitckii`: `skills/ps2/SKILL.md` & `skills/roblox/SKILL.md` pacing/camera rules** — Distill vertical-reel shot cadence, subtle push-in timing, and silhouette/contrast taste rules for `ps2_pilot/`.
   - **Target:** `.agents/skills/blender-shorts-pipeline/` (rules only, not a raw skill drop).
   - **Effort:** Low (1h).

7. **`arjun988`: `camera-cinematography/SKILL.md` & `compositing/SKILL.md` checklists** — Extract only the lens guide, DoF constraints, and beauty-stack compositing pass rules (plus the `BLENDER_EEVEE_NEXT` → `BLENDER_EEVEE` note).
   - **Target:** `.agents/skills/blender-shorts-pipeline/`.
   - **Effort:** Minimal (30–45 min).

## Deferred / Skipped

- **Deferred until batch finishes:** `ahujasid/mcp-for-blender` (GPL-3.0, live tweaks only), `debpalash/VoiceStudio` (prototype on one scratch episode), `remotion` / `hyperframes` (parked for future 2D CTA/chip overlays).
- **Skipped:** `jamiepine/voicebox`, `domlysz/BlenderGIS`, `harry0703/MoneyPrinterTurbo`, `timoncool/speech-studio`, `openai/whisper`, `Zackriya-Solutions/meetily`, `selvoxel/corestrap`, `fofr/cog-face-to-many`, `illodev/drawn-by-code`.
