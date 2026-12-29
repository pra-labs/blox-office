# Short-Form Video Production Playbook (Unified, Brand-Free)

A unified, brand-neutral reference combining four vertical video workflows — categorized by **how videos are actually produced**, with concrete mapping to our **`blox-office`** repo and local studio stack (`VoiceStudio :3900`, `Blender 5.3.1 EEVEE`, `ffmpeg-full`, `assets/3d/`, `staging/scripts-bank/`).

> All third-party channel names, handles, watermarks, and promotional links have been stripped. Replace `[CREATOR_HANDLE]` with your own handle only where a watermark or CTA is explicitly desired.

---

## 1. Taxonomy — How Each Workflow Actually Creates Videos

| # | Format Archetype | Visual Engine (How Frames Are Made) | Motion Method | Audio & Timing Stack | Ideal `blox-office` Fit |
|---|---|---|---|---|---|
| **A** | **AI Skit / Character-Locked Stills → Code Edit** | Reference-locked AI image stills (1 character sheet + 1 empty set + 6 stills) | Code-driven camera motion, cuts, lip-sync & captions in Remotion | ElevenLabs / VoiceStudio TTS + Whisper word timestamps + FFmpeg | `formats/realistic/` (character-sheet + shot manifest + compositor) |
| **B** | **Pure Code 2D Vector Paper-Cutout (Nostalgia)** | 100% Python/PyCairo procedural 2D vector rigs (`vector_rig_v8/v7`, white sticker-cutout rim, cel shading) — **zero AI image gen** | Eyelid blinking, RMS lip-sync, head nods, 5-mode torn-paper transitions (`lr/rl/tb/bt/split`), extreme macro eye close-up | Clean VO + SFX-only (`ZERO BGM` by default) + NaN-safe numpy envelopes | `formats/code_kinetic/` / new PyCairo 2D cutout lane for Hindi/Hinglish storytelling |
| **C** | **Premium Dark-Tech Tutorial / Edit Wrapper** | Motion-graphics stage (`#0A0D17→#12162A`), smartphone mockup wrapping real screenshots, embedded sample Reels frame | Spring/cubic easing, pulsing highlight rings, letter-by-letter CTA typing, auto-scrolling tall screenshots | Processed VO (`HPF 85Hz`, `+220Hz`, `+3.3kHz`, `+7.5kHz`) + ducked tech pulse BGM (muted during sample) + UI SFX | `formats/code_kinetic/` wrapper for tool demos, walkthroughs & sample-video showcase reels |
| **D** | **Animated Horror Story Script & Packaging Engine** | 2D dark desi vector illustration (first-person narrator, flat no-outline gradients, vignette smoke) | Slow horror pacing (`15–800` breath-length caption lines), `*clue*` / `^danger^` / `CAPS` highlight marks | Deep, slow whispering VO with `"..."` dramatic pauses | `staging/scripts-bank/` scripting template + packaging/thumbnail spec for serialized horror shorts |

---

## 2. How Each Fits Into Our Repo & Studio

| Repo Asset / Lane | Current Status | What to Inherit From This Playbook |
|---|---|---|
| `formats/realistic/` | Built (`generate_realistic_shots.py`, `compose_realistic_reel.py`), `CHARACTER_BIBLE` locked | Inherit **Archetype A**'s 3-reference turnaround sheet (1 portrait + 2 style refs, 16:9) before generating any multi-shot pack so faces/outfits never drift. |
| `formats/local_3d/` + `assets/3d/` | Asset-driven Blender 5.3.1 EEVEE loader + Poly Haven CC0 HDRIs & `CoffeeCart_01.gltf` smoke-tested | Swap AI stills for rigged `.glb`/`.fbx` Mixamo/RPM characters + room sets; reuse the exact same VoiceStudio + word-timestamp caption compositor. |
| `formats/code_kinetic/` | `kinetic_card`, `terminal_diff`, `state_meter` working (`1080x1920`, `30 fps`, `-16 LUFS`) | Inherit **Archetype C**'s dark-tech mastering chain (`HPF 85Hz`, `+3.3kHz` presence, `-0.5 dBFS` soft limit), frosted caption panel (`y=1690px`), active gold `#FFBE48` word pill, and sample-video insert rules (hide captions if sample has captions, mute BGM during sample). |
| `VoiceStudio (127.0.0.1:3900)` | Live locally, OpenAI-compatible `/v1/audio/speech` + `/v1/audio/voices` | Drop-in replacement for ElevenLabs v3 across all 4 archetypes with distinct voices per speaker (`RAVI=ash`, `MIA=nova`, `LEO=onyx`, `SAM=alloy`). |
| `staging/scripts-bank/` | S2–S5 packs (`beats_stub.json`, `dialogue.json`, `script.md`) | Inherit **Archetype B**'s 7-beat emotional arc & seamless open-loop ending + **Archetype D**'s breath-length caption lines and `*clue*` / `^danger^` markup. |

---

## 3. Archetype A — Reference-Locked AI Skits Workflow

**Core pipeline:** `character sheet → empty set → 6 stills → script → voices → code animates & edits`

### Tool Mapping
| Role | Generic Reference | Our Local Equivalent |
|---|---|---|
| Images | Nano Banana Pro / any ref-locked generator | Nano Banana (`image-generator`) / Flux / ComfyUI |
| Voices | ElevenLabs v3 | VoiceStudio (`127.0.0.1:3900`) |
| Animation & Edit | Claude Code + Remotion | `compose_realistic_reel.py` / Remotion / `ffmpeg-full` |
| Word Timing | Whisper | `vo_timing.json` / Whisper ASR |
| Audio Cleanup | FFmpeg | `/opt/homebrew/opt/ffmpeg-full/bin/ffmpeg` (`loudnorm`) |

### 10-Step Process
1. Make character turnaround sheet (3 refs: 1 clear face photo + 2 style refs, 16:9).
2. Fix details with words.
3. Make sidekick character sheet.
4. Build the empty set.
5. Place characters in the set.
6. Generate 6 reference-locked shots.
7. Write the script.
8. Generate per-line voices.
9. Animate and edit in code (word-synced captions, camera motion, cuts).
10. Export & post.

### Character Turnaround Sheet Prompt
```text
Character turnaround sheet of ONE character shown three times side by side on a plain warm grey studio background: front view, three-quarter view, side profile view. Full upper body, standing, neutral relaxed pose.

The character is the person from the first reference photo (the real photo), recreated in the EXACT art style of the other two reference images: [describe the style, e.g. low-poly faceted 3D animation style, matte clay-like materials with visible flat polygon facets, soft simplified shapes, very simple face with small black dot eyes and a tiny short line mouth, warm soft studio lighting].

Keep their identity: [your hair], [glasses or not], [facial hair], [skin tone]. They wear [your outfit].

Same proportions and style as the characters in the style references, but with their own features. No text, no labels, no logos, no watermark.
```

---

## 4. Archetype B — Pure Code 2D Vector Paper-Cutout (Nostalgia Studio)

**Core pipeline:** `10-slot unique topic menu → format/duration/VO mode → original Hindi script → pure Python/PyCairo render + torn-paper transitions + SFX-only → opt-in SEO pack`

### Non-Negotiable Rules
1. **Zero horror:** pure childhood nostalgia, friendship, family sacrifice, or hidden emotional truth.
2. **Pure code vector rendering:** zero AI static image slideshows; crisp cel-shaded outlines, white sticker-cutout rim + drop shadow, blinking eyelids, RMS lip-sync, macro eye close-up.
3. **5-mode multi-directional torn-paper transitions:** rotate `'lr'`, `'rl'`, `'tb'`, `'bt'`, and `'split'` between scene cuts.
4. **SFX-only by default (zero BGM):** clean VO + paper-rip whooshes, impact thumps, macro pulses, rain bed; wrap `np.sin(...)` envelopes with `np.maximum(0.0, ...)` before fractional powers to prevent NaN audio glitches.
5. **Safe caption layout:** characters above `y = 1420`, captions at `H * 0.855` in `3–5` word chunks (no edge clipping, no raw emojis in display fonts).

### 7-Beat Viral Emotional Arc
1. **Counter-Intuitive Hook (`0–5s`)** — flip a childhood assumption.
2. **Surface Myth (`5–15s`)** — 2–3 iconic funny/mischievous moments.
3. **Emotional Pivot Question (`15–18s`)** — paired with extreme macro eye close-up.
4. **Hidden Burden / Backstory (`18–39s`)** — unseen struggle or quiet sacrifice.
5. **Heroic Proof / Climax (`39–49s`)** — who stepped up silently.
6. **Universal Human Truth (`49–55s`)** — heartwarming takeaway.
7. **Seamless Open-Loop Ending (`55–57s`)** — bridge phrase returning to frame `0:00`.

### Thumbnail Rule
Never generate unrelated generic characters for thumbnails — composite directly from the exact rendered characters, outfits, and props in the video (`9:16` `1080x1920` for Shorts, `16:9` `1920x1080` for Long-Form).

---

## 5. Archetype C — Premium Dark-Tech Editing Wrapper

**Delivery spec:** single continuous `1080×1920`, `30 fps`, `H.264`, `48 kHz` stereo `AAC`, `faststart` MP4.

### Visual Identity
- Background gradient `#0A0D17 → #12162A` with subtle purple (top-right) and orange (bottom-left) ambient glows + drifting micro-particles.
- Accents: Orange `#FF7034`, Gold `#FFBE48`, Purple `#925CFF`, Cyan `#40D6FF`, Emerald `#2EDC87`, Crimson `#FF445C`.
- Optional top-safe watermark pill at `y = 66 px` (`[CREATOR_HANDLE]`) with pulsing orange dot.
- Creator portrait restricted **strictly** to the ~3s intro line only (fade out immediately after).

### Scene Structure
1. **Hook:** cyber-grid, upward curve, play-icon frame, voice-reactive equalizer bars (no portrait).
2. **Creator Intro:** portrait + subtle Ken Burns + rim glow + handle pill.
3. **Bridge:** 4-step workflow card (`01 Script & Hook → 02 AI Voiceover → 03 Motion & SFX → 04 Viral 9:16 Reel`) with traveling connector dots.
4. **Walkthrough:** real screenshots inside dark titanium phone mockup; crop out status bar, nav bar, toast, keyboard; align pulsing highlight rings & tap ripples to real UI controls only.
5. **Sample Video Insert:** pause VO cleanly, play sample in glowing rounded frame with thin bottom progress bar, hide notch/captions if sample already has captions, use sample's original audio (`0.18s` fade-in, `0.32s` fade-out), **mute BGM**.
6. **CTA / Comment Sheet:** dark comments bottom sheet, letter-by-letter keyword typing, POST tap ripple, DM notification banner only when genuinely delivered.

### Caption & Audio Mastering Spec
- Captions at `y = 1690 px` in frosted dark rounded panel (max 2 lines); active word glowing gold `#FFBE48` on soft orange pill, spoken white, upcoming muted silver.
- VO chain: `HPF 85 Hz`, low-mid body `+220 Hz`, presence `+3.3 kHz`, air shelf `+7.5 kHz`, soft compression, peak normalize.
- Final stereo mix: `48 kHz`, soft-limited to `~ -0.5 dBFS` peak (zero clipping/NaN).

---

## 6. Archetype D — Animated Horror Story Script & Packaging Engine

**Format:** First-person narrator (`"Main"`), dark desi setting, slow pacing, one breath-length caption line per line.

### Interactive Intake Order (One Question at a Time)
1. **Q1 Topic:** 12 fresh ideas (1 per category below).
2. **Q2 Language:** `Hindi` / `Hinglish` / `English`.
3. **Q3 Duration:** `30–45s` / `60s` / `75–95s` / `3–5 min` / `8–12 min` / `15–25 min`.
4. **Q4 Aspect Ratio:** `9:16` / `16:9` / `1:1` / `4:5`.
5. **Q5 Narrator:** `Boy` / `Girl` / `Man` / `Woman`.
6. **Q6 Parts:** only if `>= 3 min` (~85s per part).
7. **Q7 Caption Highlight Marks:** `*clue*`, `^danger^`, single `CAPS` shock word.

### 12 Topic Categories
1. Ghar ka niyam (house rule)  
2. Darr / pure supernatural (impostor)  
3. Real-story inspired (`"log kehte hain"` + disclaimer)  
4. Lok-katha / folklore monster (Munjya, Brahmarakshas, Chudail, Daayan, Pishach, Vetal, Nishi Daak, Jinn, Petni, Bhoot-Pret)  
5. Gaon (village) horror  
6. Purkhon ka paap (family curse)  
7. Psychological horror  
8. Haunted object  
9. Urban / tech horror  
10. Travel / road horror  
11. Mystery + horror  
12. Twist / time-loop horror

### Pacing Table
| Duration | Words (HI/Hinglish) | Words (EN) | Caption Lines | Structure |
|---|---:|---:|---:|---|
| `30–45 sec` | `70–100` | `80–110` | `15–22` | 1 part: hook → rule → break → twist |
| `60 sec` | `130–150` | `140–160` | `30–34` | 1 part |
| `75–95 sec` | `170–210` | `180–220` | `38–48` | 1 episode |
| `3–5 min` | `400–650` | `420–700` | `90–150` | 2–3 parts |
| `8–12 min` | `1000–1550` | `1050–1650` | `240–380` | 6–8 parts (~85s each) |
| `15–25 min` | `1900–3200` | `2000–3400` | `450–800` | 10–15 parts (~85s each) |

### Script & Thumbnail Rules
- **Craft:** Line 1 = hook; rule within 15s; break rule same night; impostor trope per part; physical sensations (no gore); recurring scary time + clue object; folklore logic + weakness; twist ending + comment/PART X outro.
- **Safety:** No graphic gore, sexual content, child harm details, suicide/self-harm, real ritual instructions, or mocking religion/community.
- **Thumbnail (Prompt A baked-in text + Prompt B no text):** Flat 2D vector cartoon illustration, bold simple shapes, no outlines, dark red/black vignette + smoke, left 55% text / right 45% chest-up scare focal point (split face / glowing red eyes / mirror face / red circle + arrow), `#F5C518` yellow hook box, empty bottom-right corner, max 5 big words.
