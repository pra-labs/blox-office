# Code-Generated Vertical Reels Research & Inheritance Report

**Scope:** Pure web/site-indexing research (zero MCP calls, zero diffusion/video-gen models).
**Date:** 2026-12-29

## Phase 1 — Indexed Discovery (Public GitHub, Reddit, `SKILL.md`)

| Ecosystem | Representative Repos / Resources | Core Retention Primitives |
|---|---|---|
| **Remotion (React)** | `vshukla7/remotion-captions-themes`, `Fats403/remotion-captions-kit`, `AleBrito124356/remotion-video-templates`, `remocn.dev`, `npx create-video@latest --tiktok` | Themeable word-level karaoke highlighting, glowing pills, 1080x1920 safe-zone pagination, spring curves |
| **Manim / Motion Canvas / SVG** | `rohitg00/manim-video-generator`, `MathItYT/manim-svg-animations`, `motion-canvas/motion-canvas`, `anandsuraj/ai-content-creation-reels` | Native 9:16 vector math (`1080x1920`), smooth conceptual transformations, audio-first timeline sync |
| **FFmpeg + `SKILL.md` Workflows** | `remotion-ffmpeg-skill`, `video-to-shorts-skill`, `caption-styles` | FFmpeg measures/cuts/normalizes/verifies; active-word highlight shifted 1–2 frames ahead; 25–45s tight pacing |
| **Reddit Creator Insights** | r/remotion, r/manim, r/ffmpeg discussions | Pattern interrupts every 2–3s, zero dead air, high-contrast captions, beat-synced audio cues, raw Python→FFmpeg piping for fast deterministic loops |

*(Caveat: Public search indexing surfaces architectures and templates reliably, not verified live view counts per repo output. Treat retention claims as hypotheses to validate with 24h completion/rewatch metrics.)*

## Phase 2 — Proposed New Code-Native Reel Formats for `blox-office`

1. **Kinetic Card + Telemetry Meter (Implemented):** `pipelines/code_kinetic/render_kinetic_card.py` — dark editorial UI card, speaker color pill, word-level active-word highlight, animated top progress bar, live deterministic waveform bars, 0.8s loop-seam hook echo, raw Pillow→`ffmpeg-full` piping with `-16 LUFS / -1.5 dBTP` loudness normalization.
2. **Kinetic Terminal / Diff & Receipt Cards (Proposed):** Side-by-side red/green diff highlighting for engineering incident packs (`ep201`, `ep206`, `ep229`), advancing line-by-line on beat cuts.
3. **Procedural SVG/Canvas State-Machine Reels (Proposed):** Animated flowcharts, overhead meter gauges, and decision trees derived directly from `beats_stub.json` for `blender_roblox` and explainer packs.

## Phase 3 — Sample Renders (Unrendered Scripts)

Rendered 3 diverse unrendered scripts from `staging/scripts-bank/ps2_s2_s5_prep/`:
- `pipelines/code_kinetic/samples/ep151_kinetic_card.mp4` (`s3/ep151-oat-milk-shortage`)
- `pipelines/code_kinetic/samples/ep201_kinetic_card.mp4` (`s4/ep201-deleted-lockfile-explosion`)
- `pipelines/code_kinetic/samples/ep203_kinetic_card.mp4` (`s4/ep203-zombie-feature-flag`)

All 3 render at **1080×1920, 30 fps, 15.2 s (6 beats + 0.8 s loop seam), H.264/AAC 48 kHz** normalized via `loudnorm=I=-16:TP=-1.5:LRA=11`.
