# PS2 ep45-ep50 on Colab: feasibility (2026-12-28)

**Bundle (ep45 smoke only):** `ep45_bundle.tar.gz` (53 MB, 70 files). Contains `ps2_pilot/ep45/` (minus `out/`, `*.mp4`, `*.blend*`), `ps2_pilot/_shared/`, and a pruned `ps2_skill/` (`scripts/`, `assets/animations/` UAL1 + mixamo, `library/library.json` + 5 props + 4 characters: boss, office_guy, businesswoman, skater_guy). ep46-ep50 need the same skill and `_shared` plus their own cast; the prune list must be extended per episode.

**Mac-only paths:**
- `ps2_pilot/_shared/finish_ps2.py` hardcodes `/opt/homebrew/opt/ffmpeg-full/bin/{ffmpeg,ffprobe}` (post-render caption burn-in). Not used by the build step. Rewrite to `PATH` ffmpeg on Colab.
- `story.py` defaults `SKILL` to `~/.claude/skills/ps2-story-shorts`. Set `PS2_SKILL`.
- `sets.py` resolves `library/` relative to the skill; `PS2_LIBRARY` overrides it.
- Skill scripts (`dialogue.py`, `voiceover.py`, `ps2_finish.py`) call bare `ffmpeg`, so they need no rewrite.

**ffmpeg/libass:** not verified this session. Ubuntu's apt ffmpeg is normally built with libass, so the `subtitles`/`ass` filters are expected to be present. The smoke script prints `FFMPEG_ASS_FILTER` to confirm. Only the burn-in step needs it, not the Blender build.

**Risks:**
1. Colab quota: `colab_status` reports a 0.00 compute-unit balance. Session provisioning failed twice for ep45 (one 180 s timeout, then "Failed to provision"). This is the blocker.
2. Pruned library: any missing asset fails the build. Re-add files from the error if needed.
3. EEVEE needs GL: the bench uses `xvfb-run` plus libEGL; the smoke run uses the same.
4. The ep24 bench patches only the render path. A new script must patch `finish_ps2.py` too if the burn-in runs there.
5. Smoke only builds. No render has been validated for ep45-ep50.
