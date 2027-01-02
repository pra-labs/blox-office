# How I Make My AI Skits — Reference Workflow

> Source: `https://app.notion.com/p/How-I-make-my-AI-skits-40671fb1e01c8148bac8de63302f22cd`
> Scraped: 2026-12-30 via Firecrawl (`waitFor: 3000`).

## One-Line Process

> **character sheet → set → 6 stills → script → voices → Claude Code animates and edits it all in code.**

## Tool Stack

| Tool | What it's for |
| --- | --- |
| **ImagineArt (Nano Banana Pro model)** | Characters, empty set, and the 6 reference-locked stills |
| **ElevenLabs v3** | Voices with emotional control per line |
| **Claude Code** | Writes the code that animates and edits the video |
| **Remotion** *(free, open source)* | Turns that code into a video |
| **Whisper** *(free)* | Word-by-word timing for captions and lip sync |
| **FFmpeg** *(free)* | Audio cleanup and video handling |

### Tool-Swap Notes
- **Images:** Any AI image tool works as long as it lets you upload reference images (that keeps the character consistent across every shot).
- **Voices:** Any AI voice tool works as long as it sounds natural and lets you control the emotion of each line.

## 10-Step Outline

1. **Make your character sheet** *(full details below)*
2. **Fix it with words**
3. **Make your sidekick**
4. **Build the set (empty)**
5. **Put the characters in the set**
6. **Generate the 6 shots**
7. **Write the script**
8. **Generate the voices**
9. **Animate and edit with Claude Code**
10. **Post it**

## Step 1: Make Your Character Sheet

Every scene uses this sheet so your character never changes.

**Inputs (3 reference images, 16:9 aspect ratio):**
1. One clear photo of you (face visible, good light, no sunglasses).
2. Two pictures of the style you want (screenshots of any 3D animated look you like).

**Prompt:**
```text
Character turnaround sheet of ONE character shown three times side by side on a plain warm grey studio background: front view, three-quarter view, side profile view. Full upper body, standing, neutral relaxed pose.

The character is the person from the first reference photo (the real photo), recreated in the EXACT art style of the other two reference images: [describe the style, e.g. low-poly faceted 3D animation style, matte clay-like materials with visible flat polygon facets, soft simplified shapes, very simple face with small black dot eyes and a tiny short line mouth, warm soft studio lighting].

Keep their identity: [your hair], [glasses or not], [facial hair], [skin tone]. They wear [your outfit].

Same proportions and style as the characters in the style references, but with their own features. No text, no labels, no logos, no watermark.
```

---

*Note: Notion lazy-loaded the page content below Step 1 during the initial scrape, so Steps 2–10 are captured as headings only.*
