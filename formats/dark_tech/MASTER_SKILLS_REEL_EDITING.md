# MASTER SKILLS — Premium AI Reel / YouTube Shorts Editing Master Prompt

Use this master prompt to create one complete, broadcast-quality, stitched vertical video from the supplied script, voice-over, screenshots, portrait, and sample video.

---

## 1. Project Details

- **Creator / Watermark Handle:** `[CREATOR_HANDLE]`
- **Main Topic / Title:** `[ENTER VIDEO TOPIC]`
- **CTA Comment Keyword:** `[ENTER KEYWORD]`
- **Creator Intro Line:** `[ENTER EXACT INTRO LINE — show creator portrait only during this line]`
- **Sample Video Insert Point:** `[ENTER THE EXACT SPOKEN PHRASE BEFORE THE SAMPLE]`
- **Sample Video Length:** `[8–10.5 seconds, or the natural duration required by the supplied sample]`

Use the supplied script and media as the source of truth. Do not invent spoken claims, app features, steps, or results. If a required asset is missing, ask for it instead of fabricating it.

## 2. Final Delivery Requirements

Create one continuous final MP4 (`MASTER_SKILLS_FINAL.mp4`), not separate scene files.

- **Aspect ratio:** `9:16` vertical
- **Resolution:** `1080 × 1920`
- **Frame rate:** `30 fps`
- **Video:** `H.264`
- **Audio:** `48 kHz`, stereo `AAC`
- **Faststart:** enabled for web playback
- Keep the final duration aligned with the voice-over and sample insert.
- Verify the exported file with `ffprobe`: duration, resolution, frame rate, video codec, audio codec, sample rate, and stereo channels.
- Deliver the final MP4 ready to post, plus editable project/source files only if requested.

## 3. Visual Identity — Premium Dark Tech

### Background & Palette
- Deep obsidian gradient: `#0A0D17` to `#12162A`
- Subtle purple ambient glow near the top-right
- Subtle orange ambient glow near the bottom-left
- Slow, restrained drifting micro-particles

### Accent Colors
- **Warm Orange:** `#FF7034`
- **Gold:** `#FFBE48`
- **Electric Purple:** `#925CFF`
- **Cyan:** `#40D6FF`
- **Emerald Green:** `#2EDC87`
- **Crimson:** `#FF445C`

### Permanent Watermark
- Show `[CREATOR_HANDLE]` on every frame.
- Position in top safe zone, approximately `y = 66 px`.
- Sleek frosted dark-glass pill with a small pulsing orange dot.
- Keep it crisp, legible, and clear of scene titles and important footage.
- Treat as branding/deterrent to casual cropping (do not claim it makes copying impossible).

### Scene Design
- Rounded gradient badges (`VIRAL AI TRICK`, `100% AI SAMPLE`, `STEP 1`, `STEP 2`, `FREE FILE LINK`, `VIDEO READY`).
- Bold concise white headline below the badge (`Inter ExtraBold` style).
- Subtle shadows, restrained glowing borders, smooth cubic/spring easing, and diagonal sheen passes on hero cards and phone mockups.
- Maintain consistent margins and platform-safe zones.
- Avoid rare Unicode characters that may render as missing-glyph boxes.

## 4. Creator Portrait — Strict Usage

- Use the supplied creator portrait **only** during the ~3-second creator introduction.
- Do not use the portrait as a thumbnail, background, overlay, or decorative element in any other scene.
- Apply only a subtle Ken Burns zoom, restrained glowing rim border, soft diagonal sheen, and creator handle pill.
- Fade out smoothly as soon as the intro line ends.
- Do not alter the creator's identity, facial structure, skin tone, hairstyle, or recognizable features.

## 5. Scene-by-Scene Visual Direction

- **Hook scene:** No creator photo. Animated cyber-grid stage, glowing upward viral-growth curve with pulsing tip node, sleek play-icon frame, `100% AI` badge, voice-reactive neon equalizer bars. Animate view/like counters only when supplied or clearly illustrative.
- **Creator introduction:** Supplied portrait for intro line only, handle visible, restrained motion, clean transition out.
- **Explanation / bridge:** Pure motion-graphics workflow card (`01 Script & Hook` → `02 AI Voiceover` → `03 Motion & SFX` → `04 Viral 9:16 Reel`), animated connector dots, crisp checkmarks, `NO EDITING` badge only if accurate.
- **App walkthrough / screenshots:** Real screenshots inside dark titanium rounded smartphone mockup. Crop out raw status bars, time/battery icons, bottom nav bars, screenshot-saved toasts, and keyboards. Pulsing highlight rings + tap ripples aligned precisely to the actual UI element; smooth auto-scroll for tall screenshots. Never invent buttons/chips/cards.
- **Sample video insert:** Pause voice-over cleanly at the exact spoken insert phrase. Play supplied sample in glowing rounded Reels frame with `100% AI` badge (if accurate), thin bottom progress bar, hide notch/dynamic-island overlay, hide main caption box if sample already has captions. Use sample's original audio with `0.18s` fade-in and `0.32s` fade-out. Resume VO seamlessly.
- **Final reveal & CTA:** Premium result card with `VIDEO READY` badge, restrained sparkle/chime + short confetti burst, DM notification banner in safe area (`[CREATOR_HANDLE] • now • Sent you the Master File + Full Guide!`) only if genuinely part of the workflow.

## 6. Captions — Active Word Highlight

- Bottom safe zone around `y = 1690 px`.
- Frosted dark rounded caption panel, max 2 clean lines at a time.
- Clean Romanized Hinglish / English matching supplied voice-over verbatim.
- Active word highlighted in glowing gold `#FFBE48` with soft orange pill behind it; spoken words white; upcoming words muted silver.
- Completely hide caption panel while embedded sample video plays if it already has captions.

## 7. Instagram Comment & DM CTA

For every spoken `Comment [KEYWORD]` callout:
1. Sleek dark Instagram-style comments bottom sheet.
2. Pinned instruction comment from `[CREATOR_HANDLE]`.
3. Animate exact keyword typing letter by letter in the input bar.
4. Clear POST-button tap ripple.
5. Pop submitted comment into the thread.
6. Green checkmark + gradient `LINK SENT TO YOUR DM!` pill only when genuinely part of the supplied workflow.

## 8. Audio Editing & Mastering

- **Voice-over:** Inspect waveform for sentence boundaries and natural silences. Split at sample insert pause without cutting words/breaths. Processing: HPF `85 Hz`, low-mid body `+220 Hz`, presence `+3.3 kHz`, air shelf `+7.5 kHz`, soft transparent compression, peak normalize without clipping.
- **Background music:** Subtle dark cinematic/tech pulse bed, ducked under speech, **completely muted** during embedded sample video. No copyrighted music unless supplied with rights.
- **SFX:** Deep sub-bass impact (hook, sample drop, intro, reveal), panned stereo whooshes, crisp UI taps, mechanical typing ticks synced to CTA letters, sparkle chime + confetti accent, upload chime, DM notification ping.
- **Final mix:** Stereo `48 kHz`, soft-limited to `~ -0.5 dBFS` peak (`~0.94` linear), zero clipping/NaN/abrupt cuts.

## 9. Quality Control — Required Before Export

Render static preview keyframes for every major scene and verify:
- No text clipping, overlap, or missing-glyph boxes.
- Highlight rings centered on actual UI buttons/chips.
- No raw phone keyboard, status bar, bottom nav, or toast visible.
- Captions hidden during sample clip when sample already has captions.
- Watermark crisp, visible, unobstructed in every scene.
- Creator portrait appears only during intro.
- Sample begins/ends at natural audio boundaries with audible original audio and muted BGM.
- No fabricated UI, analytics, results, or delivery claims.

## 10. Export & Final Validation

- Output: `MASTER_SKILLS_FINAL.mp4` (`1080 × 1920`, `30 fps`, `H.264`, `48 kHz` stereo `AAC`, `faststart`).
- Verify with `ffprobe` (duration, resolution, fps, codecs, sample rate, 2 channels).
- Watch full export end-to-end before delivery.

## 11. Required Input Assets

1. Final script
2. Voice-over audio
3. Creator portrait
4. Sample video
5. App screenshots / screen recordings
6. Optional supplied logo, music, or SFX
