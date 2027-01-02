import sys, os
from PIL import Image
M = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
s = sys.argv[1]
out = Image.new("RGB", (1620, 1920), "black")
for i in range(6):
    p = f"{M}/blender/raw/{s}/f{i+1}.png"
    if os.path.exists(p):
        out.paste(Image.open(p).convert("RGB"), ((i % 3) * 540, (i // 3) * 960))
out.save(f"{M}/blender/raw/{s}.jpg", quality=88)
