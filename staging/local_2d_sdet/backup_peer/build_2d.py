"""Local 2D SDET pack: turnarounds, cutouts and 6-frame contact sheets.

Run: ~/.roblox-shorts-venv/bin/python staging/local_2d_sdet/build_2d.py
Writes only under staging/local_2d_sdet/{turnarounds,contact_sheets}/.
Figures are placeholder flat-vector bodies in the locked cast colours from
staging/style_matrix/cast_spec.json. They are gate previews, not final art.
Frames are rendered in memory; no temp frame folders are written.

Lanes:
  code_kinetic    dark tech wrapper, code card clipped to the top band
  pycairo_cutout  cream card, cel outline, sticker rim, dark caption plate
  ref_stills      raster-composites the transparent front-view cutouts onto a
                  flat office set, no outline (reference-locked stills)
"""
import json
import math
import os

import cairo
from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
CAST = json.load(open(os.path.join(HERE, "..", "style_matrix", "cast_spec.json"), encoding="utf-8"))["cast"]
PLOTS = json.load(open(os.path.join(HERE, "plots_10_8step.json"), encoding="utf-8"))["plots"]
W, H = 1080, 1920
GROUND = 1420
CAP_Y_STD = int(H * 0.855)
FONT_BOLD = "/System/Library/Fonts/Supplemental/Arial Bold.ttf"
BASE_H = 1000

LANES = {
    "code_kinetic": dict(outline=(0.02, 0.03, 0.05), ow=5, sticker=0, cap_y=1690, cap_fill=(255, 190, 72)),
    "pycairo_cutout": dict(outline=(0.10, 0.10, 0.10), ow=8, sticker=26, cap_y=CAP_Y_STD, cap_fill=(255, 255, 255)),
    "ref_stills": dict(outline=None, ow=0, sticker=0, cap_y=CAP_Y_STD, cap_fill=(255, 255, 255)),
}

# Speaker per beat, scale, pose and the one partner kept in frame (no crowd).
BEATS = [
    ("hook_0_2s", "owen", 1.0, {"R": -160}, "alex"),
    ("alex_crack", "alex", 1.0, {"R": -60, "L": 8}, "owen"),
    ("owen_pushback", "owen", 1.0, {"R": -100}, "alex"),
    ("maya_twist", "maya", 1.0, {"R": -70}, "owen"),
    ("panic_beat", "owen", 1.15, {}, "maya"),
    ("abhinav_verdict", "me", 1.15, {}, "maya"),
]
SPEAKER_X = 0.42
PARTNER = (0.84, 0.72)
CODE_LINES = ["retries: 3", "assert pipeline.green", "z-index: 99999;", "catch (e) {}"]


def rgb(hexstr):
    h = hexstr.lstrip("#")
    return tuple(int(h[i:i + 2], 16) / 255 for i in (0, 2, 4))


def rrect(cr, x, y, w, h, r):
    r = min(r, w / 2, h / 2)
    cr.new_sub_path()
    cr.arc(x + w - r, y + r, r, -math.pi / 2, 0)
    cr.arc(x + w - r, y + h - r, r, 0, math.pi / 2)
    cr.arc(x + r, y + h - r, r, math.pi / 2, math.pi)
    cr.arc(x + r, y + r, r, math.pi, 1.5 * math.pi)
    cr.close_path()


def paint(cr, color, lane):
    """Lane treatment on the current path: sticker rim, fill, cel outline."""
    if lane["sticker"]:
        cr.set_source_rgb(1, 1, 1)
        cr.set_line_width(lane["sticker"])
        cr.stroke_preserve()
    cr.set_source_rgb(*color)
    if lane["outline"]:
        cr.fill_preserve()
        cr.set_source_rgb(*lane["outline"])
        cr.set_line_width(lane["ow"])
        cr.stroke()
    else:
        cr.fill()
    cr.new_path()


def figure(cr, key, cx, ground, h, view, lane, pose=None):
    c = {k: rgb(v) for k, v in CAST[key]["colors"].items()}
    pose = pose or {}
    u = h / 7.5
    vw = {"front": 1.0, "3q": 0.82, "side": 0.5}[view]
    top = ground - h
    sh_y = top + 1.6 * u
    torso_col = c.get("polo") or c.get("blazer") or c.get("hoodie") or c.get("shirt")
    pants = c["pants"] if "pants" in c else c["chinos"]
    hair_col = c["hair"]

    def arm(side_sign, angle, sleeve):
        sx = cx + side_sign * 1.25 * u * vw if view != "side" else cx + 0.4 * u
        cr.save()
        cr.translate(sx, sh_y)
        cr.rotate(math.radians(angle))
        rrect(cr, -0.3 * u, 0, 0.6 * u, 2.7 * u, 0.3 * u)
        paint(cr, sleeve, lane)
        rrect(cr, -0.28 * u, 2.0 * u, 0.56 * u, 0.7 * u, 0.28 * u)
        paint(cr, c["skin"], lane)
        cr.restore()
        a = math.radians(angle)
        return sx - 2.7 * u * math.sin(a), sh_y + 2.7 * u * math.cos(a)

    if key == "maya":
        rrect(cr, cx - 0.95 * u, top + 0.4 * u, 1.9 * u, 1.9 * u, 0.6 * u)
        paint(cr, hair_col, lane)
    for dx in ([-0.5, 0.5] if view != "side" else [0.0]):
        rrect(cr, cx + dx * u - 0.42 * u, top + 4.3 * u, 0.84 * u, 3.2 * u, 0.3 * u)
        paint(cr, pants, lane)
        rrect(cr, cx + dx * u - 0.5 * u, ground - 0.35 * u, 1.0 * u, 0.35 * u, 0.15 * u)
        paint(cr, (0.08, 0.08, 0.09), lane)
    rrect(cr, cx - 1.1 * u * vw, top + 1.5 * u, 2.2 * u * vw, 2.9 * u, 0.45 * u)
    paint(cr, torso_col, lane)
    if key == "alex":
        rrect(cr, cx - 0.45 * u * vw, top + 1.5 * u, 0.9 * u * vw, 1.1 * u, 0.2 * u)
        paint(cr, c["tee"], lane)
        if view == "front":
            rrect(cr, cx - 0.12 * u, top + 2.6 * u, 0.24 * u, 1.2 * u, 0.1 * u)
            paint(cr, c["lanyard"], lane)
    if key == "maya" and view == "front":
        cr.move_to(cx - 0.5 * u, sh_y)
        cr.line_to(cx, top + 3.2 * u)
        cr.line_to(cx + 0.5 * u, sh_y)
        cr.close_path()
        paint(cr, c["top"], lane)
    if key == "owen":
        rrect(cr, cx - 1.0 * u * vw, top + 4.15 * u, 2.0 * u * vw, 0.25 * u, 0.1 * u)
        paint(cr, c["belt"], lane)
    la = pose.get("L", 0)
    ra = pose.get("R", 0)
    if view != "side":
        arm(-1, la, torso_col)
    right_hand = arm(1, ra, torso_col)
    if key == "alex" and "mug" not in pose:
        pose = dict(pose, mug=True)
    if pose.get("mug"):
        mx, my = right_hand
        rrect(cr, mx - 0.3 * u, my - 0.25 * u, 0.6 * u, 0.55 * u, 0.1 * u)
        paint(cr, c["mug"], lane)
    rrect(cr, cx - 0.3 * u, top + 1.2 * u, 0.6 * u, 0.5 * u, 0.1 * u)
    paint(cr, c["skin"], lane)
    hx = cx + (0.12 * u if view == "3q" else 0)
    hy = top + 0.75 * u
    r = 0.7 * u
    cr.arc(hx, hy, r, 0, 2 * math.pi)
    paint(cr, c["skin"], lane)
    cr.arc(hx, hy, r * 1.04, math.pi, 2 * math.pi)
    cr.close_path()
    paint(cr, hair_col, lane)
    if key == "owen":
        cr.arc(hx, hy, r * 1.04, math.pi * 1.1, math.pi * 1.45)
        cr.line_to(hx, hy - r * 0.9)
        cr.close_path()
        paint(cr, (0.45, 0.42, 0.40), lane)
    if view in ("front", "3q"):
        gx = hx + (0.3 * u if view == "front" else 0.2 * u)
        for ex in ([hx - 0.3 * u, hx + 0.3 * u] if view == "front" else [hx + 0.05 * u, gx + 0.12 * u]):
            cr.arc(ex, hy + 0.05 * u, 0.07 * u, 0, 2 * math.pi)
            paint(cr, (0.07, 0.07, 0.08), lane)
        if key in ("me", "maya"):
            for ex in ([hx - 0.3 * u, hx + 0.3 * u] if view == "front" else [hx + 0.05 * u]):
                rrect(cr, ex - 0.24 * u, hy - 0.12 * u, 0.48 * u, 0.34 * u, 0.12 * u)
                cr.set_source_rgb(*c["glasses"])
                cr.set_line_width(0.07 * u)
                cr.stroke()
                cr.new_path()
    else:
        cr.move_to(hx + r * 0.95, hy)
        cr.line_to(hx + r * 1.2, hy + 0.12 * u)
        cr.line_to(hx + r * 0.95, hy + 0.22 * u)
        cr.close_path()
        paint(cr, c["skin"], lane)
        if key in ("me", "maya"):
            rrect(cr, hx + r * 0.2, hy - 0.12 * u, 0.4 * u, 0.3 * u, 0.1 * u)
            cr.set_source_rgb(*c["glasses"])
            cr.set_line_width(0.07 * u)
            cr.stroke()
            cr.new_path()


def shadow(cr, cx, ground, h):
    cr.save()
    cr.translate(cx, ground)
    cr.scale(h * 0.35, h * 0.04)
    cr.arc(0, 0, 1, 0, 2 * math.pi)
    cr.restore()
    cr.set_source_rgba(0, 0, 0, 0.25)
    cr.fill()


def background(cr, kind):
    if kind == "dark":
        g = cairo.LinearGradient(0, 0, 0, H)
        g.add_color_stop_rgb(0, *rgb("#0A0D17"))
        g.add_color_stop_rgb(1, *rgb("#12162A"))
        cr.set_source(g)
        cr.paint()
        # code card, clipped so nothing reaches the character band below y=260
        cr.save()
        rrect(cr, 60, 70, W - 120, 180, 18)
        cr.set_source_rgb(*rgb("#0E1322"))
        cr.fill_preserve()
        cr.set_source_rgb(*rgb("#1E2740"))
        cr.set_line_width(3)
        cr.stroke_preserve()
        cr.clip()
        cr.select_font_face("Menlo", cairo.FONT_SLANT_NORMAL, cairo.FONT_WEIGHT_NORMAL)
        cr.set_font_size(30)
        cr.set_source_rgba(0.45, 0.58, 0.82, 0.9)
        for i, line in enumerate(CODE_LINES):
            cr.move_to(100, 120 + i * 38)
            cr.show_text(line)
        cr.restore()
    elif kind == "cream":
        cr.set_source_rgb(*rgb("#EFE6D2"))
        cr.paint()
        cr.set_source_rgb(*rgb("#FBF6EA"))
        cr.move_to(60, 140)
        for x in range(60, W - 60, 60):
            cr.line_to(x + 30, 120 if (x // 60) % 2 else 160)
        cr.line_to(W - 60, 140)
        cr.line_to(W - 60, 1560)
        cr.line_to(60, 1560)
        cr.close_path()
        cr.fill()
    else:  # set: flat office wall, window, floor and desk for the ref stills
        g = cairo.LinearGradient(0, 0, 0, GROUND)
        g.add_color_stop_rgb(0, *rgb("#6A7280"))
        g.add_color_stop_rgb(1, *rgb("#4E5562"))
        cr.set_source(g)
        cr.rectangle(0, 0, W, GROUND)
        cr.fill()
        cr.set_source_rgb(*rgb("#9FC3E6"))
        rrect(cr, 640, 220, 340, 420, 10)
        cr.fill()
        cr.set_source_rgb(*rgb("#3F444F"))
        cr.rectangle(0, GROUND, W, H - GROUND)
        cr.fill()
        cr.set_source_rgb(*rgb("#7A5C3E"))
        rrect(cr, 120, 1180, 840, 60, 14)
        cr.fill()


def wrap(draw, text, font):
    words, lines, cur = text.split(), [], ""
    for w in words:
        trial = (cur + " " + w).strip()
        if draw.textlength(trial, font=font) > W - 110 and cur:
            lines.append(cur)
            cur = w
        else:
            cur = trial
    lines.append(cur)
    return lines


def caption(img, text, y, fill):
    """Auto-size to at most 3 lines, on a dark plate. Never truncates dialogue."""
    draw = ImageDraw.Draw(img)
    for size in range(64, 35, -4):
        font = ImageFont.truetype(FONT_BOLD, size)
        lines = wrap(draw, text, font)
        if len(lines) <= 3:
            break
    step = size + 14
    widest = max(draw.textlength(line, font=font) for line in lines)
    block_h = step * (len(lines) - 1) + size
    pad = 30
    plate = Image.new("RGBA", img.size, (0, 0, 0, 0))
    pd = ImageDraw.Draw(plate)
    x0, x1 = W / 2 - widest / 2 - pad, W / 2 + widest / 2 + pad
    y0, y1 = y - block_h / 2 - pad, y + block_h / 2 + pad
    pd.rounded_rectangle((x0, y0, x1, y1), radius=22, fill=(8, 10, 18, 170))
    base = img.convert("RGBA")
    img.paste(Image.alpha_composite(base, plate).convert("RGB"))
    draw = ImageDraw.Draw(img)
    for i, line in enumerate(lines):
        cy = y + (i - (len(lines) - 1) / 2) * step
        draw.text((W / 2, cy), line, font=font, anchor="mm", fill=fill, stroke_width=4, stroke_fill=(0, 0, 0))


def surface_to_pil(surf):
    return Image.frombuffer("RGBA", (surf.get_width(), surf.get_height()), bytes(surf.get_data()), "raw", "BGRA", surf.get_stride(), 1).convert("RGB")


def cutout_path(key):
    return os.path.join(HERE, "turnarounds", f"{key}_front_cutout.png")


def render_vector_frame(lane_name, speaker, scale, pose, text, partner):
    lane = LANES[lane_name]
    surf = cairo.ImageSurface(cairo.FORMAT_ARGB32, W, H)
    cr = cairo.Context(surf)
    background(cr, {"code_kinetic": "dark", "pycairo_cutout": "cream", "ref_stills": "set"}[lane_name])
    pkey, pscale = partner
    ph = BASE_H * pscale
    shadow(cr, PARTNER[0] * W, GROUND, ph)
    figure(cr, pkey, PARTNER[0] * W, GROUND, ph, "front", lane)
    h = BASE_H * scale
    sx = SPEAKER_X * W if scale < 1.1 else 0.5 * W
    shadow(cr, sx, GROUND, h)
    figure(cr, speaker, sx, GROUND, h, "front", lane, pose)
    img = surface_to_pil(surf)
    caption(img, text, lane["cap_y"], lane["cap_fill"])
    return img


def paste_cutout(img, key, cx, scale):
    cut = Image.open(cutout_path(key)).convert("RGBA")
    k = BASE_H * scale / cut.height
    cut = cut.resize((round(cut.width * k), round(cut.height * k)), Image.LANCZOS)
    # soft ground shadow under the cutout
    sh = Image.new("RGBA", img.size, (0, 0, 0, 0))
    sd = ImageDraw.Draw(sh)
    sw = int(cut.width * 0.7)
    sd.ellipse((cx - sw / 2, GROUND - 14, cx + sw / 2, GROUND + 14), fill=(0, 0, 0, 90))
    base = Image.alpha_composite(img.convert("RGBA"), sh)
    layer = Image.new("RGBA", img.size, (0, 0, 0, 0))
    layer.paste(cut, (round(cx - cut.width / 2), round(GROUND - cut.height)), cut)
    return Image.alpha_composite(base, layer).convert("RGB")


def render_stills_frame(speaker, scale, text, partner):
    surf = cairo.ImageSurface(cairo.FORMAT_ARGB32, W, H)
    cr = cairo.Context(surf)
    background(cr, "set")
    img = surface_to_pil(surf)
    pkey, pscale = partner
    img = paste_cutout(img, pkey, PARTNER[0] * W, pscale)
    sx = SPEAKER_X * W if scale < 1.1 else 0.5 * W
    img = paste_cutout(img, speaker, sx, scale)
    caption(img, text, LANES["ref_stills"]["cap_y"], LANES["ref_stills"]["cap_fill"])
    return img


def render_frame(lane_name, speaker, scale, pose, text, partner):
    if lane_name == "ref_stills":
        return render_stills_frame(speaker, scale, text, partner)
    return render_vector_frame(lane_name, speaker, scale, pose, text, partner)


def turnaround(key, out_path, cut_path):
    surf = cairo.ImageSurface(cairo.FORMAT_ARGB32, 1500, 700)
    cr = cairo.Context(surf)
    cr.set_source_rgb(*rgb("#9A9A9A"))
    cr.paint()
    lane = LANES["ref_stills"]
    for i, view in enumerate(["front", "3q", "side"]):
        figure(cr, key, 250 + i * 500, 640, 560, view, lane)
    surf.write_to_png(out_path)
    # transparent front-view cutout for the ref_stills lane
    cut = cairo.ImageSurface(cairo.FORMAT_ARGB32, 560, 640)
    cc = cairo.Context(cut)
    figure(cc, key, 280, 600, 560, "front", lane)
    cut.write_to_png(cut_path)


def contact_sheet(plot, lane_name, out_path):
    thumbs = []
    for beat, speaker, scale, pose, partner in BEATS:
        img = render_frame(lane_name, speaker, scale, pose, plot[beat]["text"], (partner, PARTNER[1]))
        thumbs.append(img.resize((360, 640), Image.LANCZOS))
    sheet = Image.new("RGB", (3 * 360 + 4 * 12, 2 * 640 + 3 * 12), (20, 20, 20))
    for i, t in enumerate(thumbs):
        sheet.paste(t, (12 + (i % 3) * (360 + 12), 12 + (i // 3) * (640 + 12)))
    sheet.save(out_path, quality=90)


def main():
    tdir = os.path.join(HERE, "turnarounds")
    cdir = os.path.join(HERE, "contact_sheets")
    os.makedirs(tdir, exist_ok=True)
    os.makedirs(cdir, exist_ok=True)
    for key in ("me", "alex", "maya", "owen"):
        turnaround(key, os.path.join(tdir, f"{key}_turnaround.png"), cutout_path(key))
    by_id = {p["id"]: p for p in PLOTS}
    for pid in ("s1-01", "s1-02"):
        for lane_name in LANES:
            contact_sheet(by_id[pid], lane_name, os.path.join(cdir, f"{pid}_{lane_name}.jpg"))
    print("done")


if __name__ == "__main__":
    main()
