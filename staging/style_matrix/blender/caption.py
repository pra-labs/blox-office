"""Burn the shared lower-third captions onto blender/raw/<style>/f*.png -> frames/<style>/."""
import json, os, sys
from PIL import Image, ImageDraw, ImageFont

M = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SPEC = json.load(open(os.path.join(M, "cast_spec.json")))
font = ImageFont.truetype("/System/Library/Fonts/Supplemental/Arial Bold.ttf", 38)
for style in sys.argv[1:]:
    os.makedirs(f"{M}/frames/{style}", exist_ok=True)
    for fr in SPEC["frames"]:
        img = Image.open(f"{M}/blender/raw/{style}/f{fr['id']}.png").convert("RGB")
        d = ImageDraw.Draw(img)
        lines, cur = [], ""
        for word in fr["caption"].split():
            if cur and d.textlength(f"{cur} {word}", font=font) > 540 - 90:
                lines.append(cur)
                cur = word
            else:
                cur = f"{cur} {word}".strip()
        lines += [cur] if cur else []
        for i, line in enumerate(lines):
            y = 960 - 150 - (len(lines) - 1 - i) * 48
            d.text((270, y), line, font=font, anchor="ms", fill="white", stroke_width=4, stroke_fill="black")
        img.save(f"{M}/frames/{style}/f{fr['id']}.png")
