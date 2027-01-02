#!/usr/bin/env python3
"""Tile frames/<style>/f1..f6.png into sheets/<style>.jpg and frame 5 of all styles into the master sheet."""
import json, os
from PIL import Image, ImageDraw, ImageFont

M = os.path.dirname(os.path.abspath(__file__))
spec = json.load(open(os.path.join(M, "cast_spec.json")))
FONT = "/System/Library/Fonts/Supplemental/Arial Black.ttf"


def label(style):
    n, name = style.split("_", 1)
    return f"{int(n)}) {name.replace('_', ' ').title()}".replace("3D", "3D").replace("3d", "3D")


def grid(paths, titles, cols, cell, heading=None):
    w, h, bar = cell[0], cell[1], 44
    rows = (len(paths) + cols - 1) // cols
    top = 60 if heading else 0
    out = Image.new("RGB", (cols * w + (cols + 1) * 8, top + rows * (h + bar) + (rows + 1) * 8), "#111216")
    d = ImageDraw.Draw(out)
    if heading:
        d.text((16, 14), heading, font=ImageFont.truetype(FONT, 28), fill="#ffd94a")
    for i, (p, t) in enumerate(zip(paths, titles)):
        x, y = 8 + (i % cols) * (w + 8), top + 8 + (i // cols) * (h + bar + 8)
        d.text((x + 6, y + 8), t, font=ImageFont.truetype(FONT, 22), fill="white")
        if os.path.exists(p):
            out.paste(Image.open(p).convert("RGB").resize((w, h), Image.LANCZOS), (x, y + bar))
        else:
            d.text((x + 20, y + bar + h // 2), "MISSING", font=ImageFont.truetype(FONT, 30), fill="red")
    return out


if __name__ == "__main__":
    for s in spec["styles"]:
        paths = [os.path.join(M, "frames", s, f"f{i}.png") for i in range(1, 7)]
        if any(map(os.path.exists, paths)):
            grid(paths, [f"Frame {i}" for i in range(1, 7)], 3, (360, 640), label(s)).save(
                os.path.join(M, "sheets", s + ".jpg"), quality=90)
    grid([os.path.join(M, "frames", s, "f5.png") for s in spec["styles"]], [label(s) for s in spec["styles"]], 5,
         (432, 768), "100% TEST COVERAGE: 10 styles, frame 5").save(
        os.path.join(M, "MASTER_10_STYLES_COMPARE.jpg"), quality=92)
    print("sheets written")
