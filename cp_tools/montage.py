"""Grid of rollout snapshots with time labels.  usage: montage.py out.jpg <snap_dir> <episode> <cam> <step> [<step> ...]"""
import os, sys
from PIL import Image, ImageDraw, ImageFont

out, d, ep, cam, steps = sys.argv[1], sys.argv[2], int(sys.argv[3]), sys.argv[4], [int(s) for s in sys.argv[5:]]
tiles = []
for s in steps:
    im = Image.open(os.path.join(d, f"ep{ep:03d}_t{s:05d}_{cam}.jpg")).convert("RGB").resize((320, 240))
    dr = ImageDraw.Draw(im)
    try:
        font = ImageFont.truetype("DejaVuSans-Bold.ttf", 18)
    except OSError:
        font = ImageFont.load_default()
    dr.rectangle([0, 0, 92, 26], fill=(0, 0, 0))
    dr.text((6, 3), f"t = {s / 60:.0f} s", fill=(255, 255, 255), font=font)
    tiles.append(im)
cols = min(len(tiles), 4); rows = (len(tiles) + cols - 1) // cols
sheet = Image.new("RGB", (cols * 320 + (cols - 1) * 4, rows * 240 + (rows - 1) * 4), "white")
for i, im in enumerate(tiles):
    sheet.paste(im, ((i % cols) * 324, (i // cols) * 244))
sheet.save(out, quality=88); print("wrote", out, sheet.size)
