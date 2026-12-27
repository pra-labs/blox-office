"""Non-Roblox pre-viz for ep01 'The Friday Deploy'.

Blocky 9:16 placeholder scenes (PIL) + Kokoro VO (vo.wav from voiceover.py) +
word-timed ASS captions burned with ffmpeg-full. Purpose: check pacing, audio
level and caption timing before the Roblox Studio build.

Usage: python render_preview.py <preview_dir>   (needs vo.wav + vo_timing.json there)
"""
import json, math, os, subprocess, sys
from PIL import Image, ImageDraw, ImageFilter, ImageFont

W, H, FPS = 1080, 1920, 30
FFMPEG = "/opt/homebrew/opt/ffmpeg-full/bin/ffmpeg"
S = 0.8  # character scale

PREV = os.path.abspath(sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(__file__), "..", "preview"))
LINES = json.load(open(os.path.join(PREV, "vo_timing.json")))
DUR = 47.0
TOTAL_FRAMES = int(DUR * FPS)


def find_font(size, candidates):
    for p in candidates:
        if os.path.exists(p):
            return ImageFont.truetype(p, size)
    return ImageFont.load_default()


BOLD = ["/System/Library/Fonts/Supplemental/Arial Black.ttf",
        "/System/Library/Fonts/Supplemental/Arial Bold.ttf",
        "/Library/Fonts/Arial Bold.ttf"]
F_TITLE = find_font(54, BOLD)
F_SMALL = find_font(26, BOLD)
F_NUM = find_font(100, BOLD)
F_SUB = find_font(24, BOLD)
F_BIG = find_font(64, BOLD)
F_TINY = find_font(22, BOLD)
F_MICRO = find_font(19, BOLD)


def wt(line_idx, prefix):
    for w, s, e in LINES[line_idx]["words"]:
        if w.lower().startswith(prefix):
            return s
    raise SystemExit(f"word '{prefix}' not found in line {line_idx + 1}")


# Event times pulled from the real word timings, so visuals land on the words.
LEO_ONE = wt(8, "one")
LEO_TEN = wt(9, "ten")
LEO_400 = wt(9, "four")
CHECKOUT_GONE = wt(10, "vanished")
FLIP = wt(10, "upside")
ALARM = wt(11, "alarms")
FREEZE = wt(12, "everyone")
P0 = wt(14, "p0")
END = wt(15, "never")
LEO_CHANGES = [LEO_ONE, LEO_TEN, LEO_400]

MINT = (92, 255, 200)
RED = (255, 59, 59)
WHITE = (255, 255, 255)
SKIN = (238, 194, 160)
SKIN2 = (196, 140, 100)
DARK = (30, 30, 36)


def build_background():
    bg = Image.new("RGBA", (W, H), (20, 24, 34, 255))
    d = ImageDraw.Draw(bg)
    # floor grid
    d.rectangle((0, 560, W, H), fill=(30, 36, 50, 255))
    for x in range(0, W, 120):
        d.line((x, 560, x, H), fill=(40, 47, 64, 255), width=2)
    for y in range(560, H, 120):
        d.line((0, y, W, y), fill=(40, 47, 64, 255), width=2)
    # monitor wall
    d.rounded_rectangle((90, 190, 990, 340), radius=18, fill=(12, 15, 22, 255), outline=(70, 80, 100, 255), width=4)
    for i in range(4):
        x0 = 120 + i * 215
        d.rounded_rectangle((x0, 210, x0 + 190, 320), radius=8, fill=(34, 48, 80, 255))
    # cubicles (partition walls)
    walls = [(60, 560, 520, 960), (560, 560, 1020, 960), (60, 1000, 520, 1400), (560, 1000, 1020, 1400)]
    for x0, y0, x1, y1 in walls:
        d.rounded_rectangle((x0, y0, x1, y1), radius=12, fill=(70, 80, 100, 255))
        d.rectangle((x0 + 14, y0 + 14, x1 - 14, y1 - 14), fill=(46, 54, 72, 255))
    # desks
    for x0, y0 in [(80, 880), (580, 880), (80, 1320)]:
        d.rounded_rectangle((x0, y0, x0 + 420, y0 + 42), radius=8, fill=(122, 92, 62, 255))
    # pantry: counter, coffee machine, fridge
    d.rounded_rectangle((580, 1300, 1000, 1342), radius=8, fill=(150, 150, 160, 255))
    d.rounded_rectangle((600, 1200, 680, 1296), radius=10, fill=(60, 60, 70, 255))
    d.rectangle((625, 1215, 655, 1240), fill=(255, 200, 80, 255))
    d.rounded_rectangle((920, 1180, 1000, 1296), radius=10, fill=(215, 220, 230, 255))
    d.text((800, 1030), "PANTRY", font=F_TINY, fill=(120, 200, 140, 255), anchor="mm")
    d.text((300, 1030), "SAM", font=F_TINY, fill=(120, 130, 150, 255), anchor="mm")
    d.text((300, 1040 + 360), "MIA", font=F_TINY, fill=(120, 130, 150, 255), anchor="mm")
    d.text((740, 1040 - 80), "LEO", font=F_TINY, fill=(120, 130, 150, 255), anchor="mm")
    # HUD
    d.text((W // 2, 80), "THE FRIDAY DEPLOY", font=F_TITLE, fill=WHITE, anchor="mm")
    d.text((W // 2, 130), "EP 01 - PREVIZ (placeholder art)", font=F_SMALL, fill=(150, 160, 180, 255), anchor="mm")
    d.text((20, H - 26), "PLACEHOLDER PREVIZ - NOT ROBLOX", font=F_TINY, fill=(120, 130, 150, 255), anchor="ls")
    return bg


BG = build_background()


def draw_char(d, cx, feet, shirt, pants, hair, skin, bob=0.0):
    f = feet + bob
    s = lambda v: v * S
    d.rectangle((cx - s(62), f - s(180), cx - s(6), f), fill=pants)
    d.rectangle((cx + s(6), f - s(180), cx + s(62), f), fill=pants)
    d.rectangle((cx - s(70), f - s(22), cx - s(4), f), fill=DARK)
    d.rectangle((cx + s(4), f - s(22), cx + s(70), f), fill=DARK)
    d.rounded_rectangle((cx - s(80), f - s(350), cx + s(80), f - s(170)), radius=s(18), fill=shirt)
    d.rounded_rectangle((cx - s(112), f - s(340), cx - s(84), f - s(200)), radius=s(12), fill=shirt)
    d.rounded_rectangle((cx + s(84), f - s(340), cx + s(112), f - s(200)), radius=s(12), fill=shirt)
    hx0, hy0, hx1 = cx - s(62), f - s(470), cx + s(62)
    d.rounded_rectangle((hx0, hy0, hx1, f - s(350)), radius=s(16), fill=skin)
    d.rounded_rectangle((hx0 - s(6), hy0 - s(12), hx1 + s(6), hy0 + s(40)), radius=s(14), fill=hair)
    d.rectangle((cx - s(30), hy0 + s(55), cx - s(16), hy0 + s(70)), fill=(20, 20, 20))
    d.rectangle((cx + s(16), hy0 + s(55), cx + s(30), hy0 + s(70)), fill=(20, 20, 20))
    d.rectangle((cx - s(22), hy0 + s(88), cx + s(22), hy0 + s(96)), fill=(90, 35, 35))
    return hy0 - s(12)  # top of hair


def draw_label(base, cx, cy, number, red, scale=1.0):
    lw, lh = 300, 160
    col = RED if red else MINT
    lay = Image.new("RGBA", (lw, lh), (0, 0, 0, 0))
    ld = ImageDraw.Draw(lay)
    ld.rounded_rectangle((6, 6, lw - 6, lh - 6), radius=28, fill=(13, 17, 23, 235), outline=col + (255,), width=6)
    ld.text((lw / 2, 76), number, font=F_NUM, fill=WHITE + (255,), anchor="mm")
    ld.text((lw / 2, 136), "BUGS SHIPPED", font=F_SUB, fill=col + (255,), anchor="mm")
    pad = 60
    mask = Image.new("L", (lw + 2 * pad, lh + 2 * pad), 0)
    ImageDraw.Draw(mask).rounded_rectangle((pad, pad, pad + lw, pad + lh), radius=28, fill=int(255 * (0.95 if red else 0.7)))
    mask = mask.filter(ImageFilter.GaussianBlur(20))
    canvas = Image.new("RGBA", mask.size, (0, 0, 0, 0))
    canvas.putalpha(mask)
    glow = Image.new("RGBA", mask.size, col + (0,))
    glow.putalpha(mask)
    canvas = glow
    canvas.alpha_composite(lay, (pad, pad))
    if abs(scale - 1.0) > 1e-3:
        canvas = canvas.resize((int(canvas.width * scale), int(canvas.height * scale)), Image.BILINEAR)
    base.alpha_composite(canvas, (int(cx - canvas.width / 2), int(cy - canvas.height / 2)))


def pop(t, change_times):
    past = [c for c in change_times if c <= t]
    if not past:
        return 1.0
    dt = t - past[-1]
    return 1.0 + 0.35 * math.exp(-dt * 9)


def leo_number(t):
    if t < LEO_ONE:
        return "0", False
    if t < LEO_TEN:
        return "1", True
    if t < LEO_400:
        return "10", True
    return "400", True


def draw_monitor(base, t):
    d = ImageDraw.Draw(base)
    d.rounded_rectangle((880, 600, 1000, 720), radius=10, fill=(12, 15, 22, 255))
    scr = Image.new("RGBA", (100, 90), (31, 111, 235, 255))
    sd = ImageDraw.Draw(scr)
    if t < CHECKOUT_GONE:
        sd.rounded_rectangle((18, 36, 82, 62), radius=8, fill=(46, 204, 113, 255))
        sd.text((50, 49), "BUY", font=F_TINY, fill=WHITE, anchor="mm")
    elif t < FLIP:
        sd.rectangle((0, 0, 100, 90), fill=(60, 60, 70, 255))
        sd.text((50, 34), "NO", font=F_MICRO, fill=(255, 120, 120, 255), anchor="mm")
        sd.text((50, 56), "BUTTON", font=F_MICRO, fill=(255, 120, 120, 255), anchor="mm")
    else:
        sd.rectangle((0, 0, 100, 90), fill=(31, 111, 235, 255))
        sd.text((50, 30), "LOGIN", font=F_TINY, fill=WHITE, anchor="mm")
        sd.rounded_rectangle((20, 50, 80, 70), radius=6, fill=WHITE)
        scr = scr.rotate(180)
    base.alpha_composite(scr, (890, 610))


def render_frame(t):
    base = BG.copy()
    d = ImageDraw.Draw(base)
    bob = lambda ph: math.sin(t * 2.2 + ph) * 5

    # monitor wall: PROD banner after the alarm
    if t >= ALARM:
        d.rounded_rectangle((300, 240, 780, 300), radius=12, fill=(255, 59, 59, 255))
        d.text((540, 270), "PROD DOWN", font=F_SMALL, fill=WHITE, anchor="mm")
    else:
        d.text((540, 270), "DASHBOARD: all green", font=F_SMALL, fill=(120, 200, 140, 255), anchor="mm")

    draw_monitor(base, t)

    # characters
    cy_sam = draw_char(d, 290, 940, (60, 120, 220), (40, 50, 70), (40, 30, 25), SKIN, bob(0))
    cy_leo = draw_char(d, 740, 940, (30, 34, 44), (50, 56, 70), (110, 70, 40), SKIN2, bob(1))
    cy_mia = draw_char(d, 290, 1380, (40, 170, 160), (30, 30, 40), (20, 16, 14), SKIN, bob(2))
    cy_ravi = draw_char(d, 740, 1380, (220, 60, 60), (150, 130, 100), (230, 180, 60), SKIN, bob(3))

    # labels above heads
    leo_txt, leo_red = leo_number(t)
    label_changes = [LEO_ONE, LEO_TEN, LEO_400]
    draw_label(base, 290, 940 - 500 + bob(0), "0", False, pop(t, [0.0]))
    draw_label(base, 740, 940 - 500 + bob(1), leo_txt, leo_red, pop(t, label_changes))
    draw_label(base, 290, 1380 - 500 + bob(2), "0", False, pop(t, [0.0]))
    draw_label(base, 740, 1380 - 500 + bob(3), "22", True, pop(t, [0.0]))

    # line 12: alarm flash
    if ALARM <= t < ALARM + 2.0:
        flash = int(70 * (math.sin(t * 22) + 1) / 2)
        ov = Image.new("RGBA", (W, H), (255, 0, 0, flash))
        base.alpha_composite(ov)
        d = ImageDraw.Draw(base)
        d.rounded_rectangle((250, 1690, 830, 1750), radius=14, fill=(255, 59, 59, 255))
        d.text((540, 1720), "!!! ALARMS !!!", font=F_SMALL, fill=WHITE, anchor="mm")

    # line 13: everyone turns to look (exclamation bubbles)
    if FREEZE <= t < FREEZE + 2.4:
        for bx, by in [(430, 700), (430, 1140), (500, 1040)]:
            d.ellipse((bx - 34, by - 34, bx + 34, by + 34), fill=(255, 215, 0, 255))
            d.text((bx, by), "!", font=F_BIG, fill=(20, 20, 20, 255), anchor="mm")

    # line 15: P0 ticket filed
    if t >= P0:
        d.rounded_rectangle((130, 1000, 950, 1080), radius=14, fill=(255, 215, 0, 255), outline=(20, 20, 20, 255), width=4)
        d.text((540, 1040), "TICKET FILED: P0 - PROD ON FIRE", font=F_SMALL, fill=(20, 20, 20, 255), anchor="mm")

    # line 16: end card
    if t >= END:
        a = min(1.0, (t - END) / 0.6)
        ov = Image.new("RGBA", (W, H), (8, 10, 16, int(225 * a)))
        base.alpha_composite(ov)
        d = ImageDraw.Draw(base)
        if a > 0.6:
            d.text((540, 640), "NEVER DEPLOY", font=F_BIG, fill=WHITE, anchor="mm")
            d.text((540, 720), "ON A FRIDAY.", font=F_BIG, fill=RED, anchor="mm")

    # slow push-in camera
    z = 1.0 + 0.05 * t / DUR
    big = base.resize((round(W * z), round(H * z)), Image.BILINEAR)
    left, top = (big.width - W) // 2, (big.height - H) // 2
    return big.crop((left, top, left + W, top + H)).convert("RGB")


def ts(sec):
    h = int(sec // 3600); m = int((sec % 3600) // 60); s = sec % 60
    return f"{h}:{m:02d}:{s:05.2f}"


MARK = {"red", "zero", "one", "four", "hundred", "feature", "p0"}


def write_ass(path):
    events = []
    for ln in LINES:
        chunks, cur, chars = [], [], 0
        for w, s, e in ln["words"]:
            cur.append((w, s, e)); chars += len(w) + 1
            if chars >= 16 or len(cur) >= 3 or w.endswith((".", "!", "?", ",", '"')):
                chunks.append(cur); cur, chars = [], 0
        if cur:
            chunks.append(cur)
        for i, ch in enumerate(chunks):
            start = ch[0][1]
            nxt = chunks[i + 1][0][1] if i + 1 < len(chunks) else ln["end"] + 0.05
            end = min(ch[-1][2] + 0.12, nxt)
            parts = []
            for w, _, _ in ch:
                norm = "".join(c for c in w.lower() if c.isalnum())
                if norm in MARK:
                    parts.append("{\\c&H00FFFF&}" + w + "{\\c&HFFFFFF&}")
                else:
                    parts.append(w)
            events.append(f"Dialogue: 0,{ts(start)},{ts(end)},Default,,0,0,0,,{' '.join(parts)}")
    header = """[Script Info]
ScriptType: v4.00+
PlayResX: 1080
PlayResY: 1920
WrapStyle: 2
ScaledBorderAndShadow: yes

[V4+ Styles]
Format: Name, Fontname, Fontsize, PrimaryColour, SecondaryColour, OutlineColour, BackColour, Bold, Italic, Underline, StrikeOut, ScaleX, ScaleY, Spacing, Angle, BorderStyle, Outline, Shadow, Alignment, MarginL, MarginR, MarginV, Encoding
Style: Default,Arial Black,72,&H00FFFFFF,&H000000FF,&H00000000,&H64000000,-1,0,0,0,100,100,0,0,1,6,0,2,60,60,380,1

[Events]
Format: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text
"""
    with open(path, "w", encoding="utf-8") as f:
        f.write(header + "\n".join(events) + "\n")
    return len(events)


def measure_loudness(wav):
    p = subprocess.run([FFMPEG, "-hide_banner", "-nostats", "-i", wav,
                        "-af", "loudnorm=I=-16:TP=-2.0:LRA=11:print_format=json", "-f", "null", "-"],
                       capture_output=True, text=True)
    err = p.stderr
    return json.loads(err[err.rfind("{"): err.rfind("}") + 1])


def main():
    vo = os.path.join(PREV, "vo.wav")
    m = measure_loudness(vo)
    print("measured input:", m["input_i"], "LUFS, TP", m["input_tp"])
    norm_wav = os.path.join(PREV, "vo_norm.wav")
    af = (f"loudnorm=I=-16:TP=-2.0:LRA=11:measured_I={m['input_i']}:measured_TP={m['input_tp']}:"
          f"measured_LRA={m['input_lra']}:measured_thresh={m['input_thresh']}:offset={m['target_offset']}:linear=true")
    subprocess.run([FFMPEG, "-y", "-loglevel", "error", "-i", vo, "-af", af, "-ar", "48000", norm_wav], check=True)

    scene = os.path.join(PREV, "scene_nocaps.mp4")
    enc = subprocess.Popen([FFMPEG, "-y", "-loglevel", "error",
                            "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{W}x{H}", "-r", str(FPS), "-i", "-",
                            "-i", norm_wav, "-af", f"apad=whole_dur={DUR}", "-t", str(DUR),
                            "-c:v", "libx264", "-pix_fmt", "yuv420p", "-crf", "18", "-preset", "medium",
                            "-c:a", "aac", "-b:a", "192k", scene], stdin=subprocess.PIPE)
    sheet_times = [1.0, 9.0, 16.0, 25.5, 28.9, 31.8, 35.0, 37.5, 41.0, 44.8, 46.5]
    sheet = []
    sheet_idx = {round(t * FPS) for t in sheet_times}
    for i in range(TOTAL_FRAMES):
        fr = render_frame(i / FPS)
        if i in sheet_idx:
            sheet.append((i / FPS, fr.resize((270, 480))))
        enc.stdin.write(fr.tobytes())
    enc.stdin.close()
    if enc.wait() != 0:
        sys.exit("ffmpeg encode failed")

    # contact sheet for review
    cols = 4
    rows = math.ceil(len(sheet) / cols)
    grid = Image.new("RGB", (cols * 280, rows * 510), (10, 10, 10))
    gd = ImageDraw.Draw(grid)
    for k, (tt, im) in enumerate(sheet):
        x, y = (k % cols) * 280 + 5, (k // cols) * 510 + 5
        grid.paste(im, (x, y))
        gd.text((x + 6, y + 6), f"{tt:.1f}s", font=F_TINY, fill=(255, 255, 0))
    grid.save(os.path.join(PREV, "preview_sheet.png"))

    n = write_ass(os.path.join(PREV, "captions.ass"))
    print("caption events:", n)
    final = os.path.join(PREV, "ep01_preview.mp4")
    subprocess.run([FFMPEG, "-y", "-loglevel", "error", "-i", scene, "-vf", "subtitles=captions.ass",
                    "-c:v", "libx264", "-pix_fmt", "yuv420p", "-crf", "18", "-preset", "medium",
                    "-c:a", "copy", final], check=True, cwd=PREV)

    rep = subprocess.run([FFMPEG, "-hide_banner", "-nostats", "-i", final, "-af", "ebur128=peak=true",
                          "-f", "null", "-"], capture_output=True, text=True).stderr
    tail = rep[rep.rfind("Summary:"):]
    print(tail)


if __name__ == "__main__":
    main()
