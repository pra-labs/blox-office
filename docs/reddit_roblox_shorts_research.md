# Reddit Research: Roblox Animated Shorts & Story Workflows (2025–2026)

> **Target Subreddits:** `r/Robloxanimation`, `r/ROBLOXStudio`, `r/RobloxDevelopers`, `r/RobloxAiDevelopers`, `r/NewTubers`, `r/shorts`.  
> **Goal:** Extract concrete tools, settings, creator post-mortems, and algorithmic patterns applicable to `blox-office`'s repeatable 9:16 pipeline (`office_base_v2` + Luau cinematics + OBS `1080×1920` + FFmpeg). Research only — nothing installed or modified.

---

## 1. Creator Tech Stack Breakdown

| Layer | Manual Single-Video Creators | Automated / Batch Pipelines (Fits `blox-office`) |
|---|---|---|
| **Animation & Staging** | Moon Animator 2 ($30, timeline + Lunar Sound addon) or Blender (higher visual fidelity, steeper learning curve). | Programmatic Luau cinematics (`EpXXCinematic.lua`), reusable pose helpers, `AnimationConstraint` R15 rigs, MCP-synced edits (`InstanceFileSyncService` / Studio MCP). |
| **Facial / Lip-Sync** | Sprite-sheet / `SurfaceGui` face swaps inside Moon Animator 2 for dialogue-heavy skits. | Decal / `Head.face` swaps synced to `vo_timing.json` word timestamps (zero manual keyframing). |
| **Lighting & Camera** | `Future` / Unified Realistic lighting, `Atmosphere` density `0.1–0.3`, `DepthOfField`, custom FOV `50–70` (telephoto `30–50` for dramatic close-ups). | Per-shot `V2DepthOfField` + preset lighting (`normal`, `dim_focus`, `alert_red`) + `Enum.CameraType.Scriptable` CFrame moves. |
| **Capture (9:16)** | OBS Studio (`1080×1920` canvas + Window Capture + Option-crop) or **Aitum Vertical** plugin for dual horizontal/vertical recording. | OBS `1080×1920` Apple VT H.264 hardware encoding — replaces focus-sensitive `screencapture`. |
| **Voice & Audio** | ElevenLabs (highest realism, manual pacing checks) or CapCut built-in TTS (fastest all-in-one). | Kokoro-82M (`am_michael` local, `$0`) + `faster-whisper` word timings + FFmpeg two-pass `loudnorm` (`-16 LUFS`, `-2 dBTP`). |
| **Captions & Editing** | CapCut / DaVinci Resolve / Premiere with word-by-word pop-up captions (scale + color highlight). | FFmpeg burned `captions.ass` (`1080×1920`, centered upper-safe/lower-third non-overlapping bands). |
| **Publishing** | Cross-posting Shorts + Reels + TikTok; heavy focus on first 2–3s visual hook. | Pre-generated `social_publish.txt` packs per episode ready for scheduled batch upload. |

---

## 2. High-Leverage Tricks We Should Steal

1. **Tighter Vertical FOV (`50–60`, `35–45` on punchline close-ups):** Default Roblox FOV `70` warps walls and cubicles inside narrow 9:16 crops; narrowing FOV gives an instant cinematic lens look.
2. **Word-by-Word Highlight Captions:** Creators on `r/NewTubers` consistently report jumping retention from `15–20%` to `30–50%+` simply by switching from static blocks to kinetic, word-timed highlighted captions.
3. **Drop Straight Into the Hook (0.0s–2.0s):** Never open with slow establishing pans or greetings — show the glowing overhead device and inciting conflict in frame 1.
4. **Aitum Vertical / Dedicated `1080×1920` OBS Canvas:** Guarantees pixel-clean vertical captures with zero macOS display-scaling blur and no focus loss.
5. **Logical Visual Loops:** End frames that match the opening camera anchor / mood push AVD past 100%, *only* when the transition makes narrative sense (not cheap fades).

---

## 3. What Creators Complain About / Avoid

- **"AI Slop" Backlash & View Jail:** Late-2026 feeds punish repetitive, low-effort automated templates (stationary cameras, generic TTS, zero visual variety) with flatlined `0–200` view jail and viewer backlash.
- **Overblown Atmosphere & Highlights in 9:16:** Lighting tuned for widescreen maps blows out bloom/fog when cropped vertically; keep `Bloom` and `Atmosphere.Density` restrained.
- **Moon Animator Cost & Custom Camera Shadow Bugs:** Moon Animator 2's $30 paywall frustrates creators, and poorly parented script cameras can drop shadow maps.
- **Delayed Algorithm Testing & High-Frequency Burnout:** Posting 2–3×/day with identical templates causes erratic spikes and sudden collapses; consistent quality + distinct visual sets outperform raw volume spam.

---

## 4. Actionable Upgrades for `blox-office` (Impact vs. Effort)

| Rank | Upgrade | Effort | Impact | Next Step |
|---|---|---|---|---|
| **1** | **Switch capture to OBS `1080×1920` (Apple VT H.264)** | Low | **Very High** | Eliminates `screencapture` focus stalls and blurry crops. |
| **2** | **Lower `Camera.FieldOfView` to `50–58` (`40` on close-ups)** | Very Low | **High** | Add 1 line per shot in `EpXXCinematic.lua` (`v2` template). |
| **3** | **Kinetic highlight `captions.ass` (active word color pop)** | Low | **High** | Upgrade `build_ass()` to emit `\c&H0000FFFF&` karaoke/active-word styling. |
| **4** | **Distinct zone variety (`office_base_v2`) + reaction face swaps** | Medium | **High** | Keeps the series clearly distinguishable from generic "AI slop" feeds. |
| **5** | **1-second visual-hook cold open + clean loopable end frame** | Low | **Medium-High** | Match shot 1 and final beat framing so replays loop naturally. |
