"""Quick look for AI-image defects in an art grid: grain/noise level and cell layout.
usage: python tools/art_check.py [--grid COLSxROWS] <grid.png> [more.png ...]
The grid is 3x2, the square card art, unless said otherwise (--grid 1x2 for the wide
pictures).
Grain = median absolute difference between the image and a 3x3 median-filtered copy,
measured only in smooth areas (so outlines and real detail don't count). Clean cel
shading scores low; noisy/grainy output scores high."""
import sys
from PIL import Image, ImageFilter
import numpy as np

def grain(im):
    g = np.asarray(im.convert("L"), dtype=np.float32)
    med = np.asarray(im.convert("L").filter(ImageFilter.MedianFilter(3)), dtype=np.float32)
    blur = np.asarray(im.convert("L").filter(ImageFilter.GaussianBlur(4)), dtype=np.float32)
    gy, gx = np.gradient(blur)
    flat = np.hypot(gx, gy) < 1.5            # smooth regions only
    d = np.abs(g - med)[flat]
    return float(d.mean()), float((d > 3).mean() * 100), float(flat.mean() * 100)

def lines(im):
    """Where the dark divider lines are, as fractions of width/height."""
    g = np.asarray(im.convert("L"), dtype=np.float32)
    h, w = g.shape
    cols = [x / w for x in range(w // 6, w * 5 // 6) if g[:, x].mean() < 40]
    rows = [y / h for y in range(h // 4, h * 3 // 4) if g[y, :].mean() < 40]
    def groups(v):
        out = []
        for a in v:
            if out and a - out[-1][-1] < 0.01: out[-1].append(a)
            else: out.append([a])
        return [round(sum(o) / len(o), 3) for o in out]
    return groups(cols), groups(rows)

files = sys.argv[1:]
COLS, ROWS = 3, 2
if files and files[0] == "--grid":
    COLS, ROWS = (int(v) for v in files[1].lower().split("x"))
    files = files[2:]

for p in files:
    im = Image.open(p).convert("RGB")
    m, pct, flat = grain(im)
    c, r = lines(im)
    print(f"{p}: {im.size} grain={m:.2f} noisy={pct:.1f}% flat={flat:.0f}% vlines={c} hlines={r}")
    w, h = im.size
    for j in range(ROWS):
        for i in range(COLS):
            cell = im.crop((i * w // COLS, j * h // ROWS, (i + 1) * w // COLS, (j + 1) * h // ROWS))
            cm, cp, _ = grain(cell)
            print(f"   cell {j*COLS+i+1}: grain={cm:.2f} noisy={cp:.1f}%")
