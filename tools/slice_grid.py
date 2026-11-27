"""Slice a cols x rows illustration grid into individual card art files.
usage: python slice_grid.py [--aspect W:H] <grid.png> <cols> <rows> <out_dir> name1 name2 ...
--aspect trims each cell to that shape around its centre (16:9 for the wide card
pictures, whose cells are wider than that and lose a strip at each side).
"""
import sys, os
from PIL import Image

args = sys.argv[1:]
aspect = 0.0
if args and args[0] == "--aspect":
    w, h = args[1].split(":")
    aspect = float(w) / float(h)
    args = args[2:]
src, cols, rows, out = args[0], int(args[1]), int(args[2]), args[3]
names = args[4:]
im = Image.open(src).convert("RGB")


def dividers(n, along_x):
    """Where the grid's dark dividing lines really are (pixels), or evenly spaced if
    they cannot be found: the image model does not always make the cells equal."""
    import numpy as np
    g = np.asarray(im.convert("L"), dtype=np.float32)
    size = im.width if along_x else im.height
    even = [size * k / n for k in range(1, n)]
    dark = g.mean(axis=0 if along_x else 1) < 40
    found = []
    for e in even:
        lo, hi = int(e - size * 0.12 / n * 2), int(e + size * 0.12 / n * 2)
        hits = [k for k in range(max(lo, 0), min(hi, size)) if dark[k]]
        if not hits:
            return even
        # the run of dark rows or columns nearest the even position
        best = min(hits, key=lambda k: abs(k - e))
        run = [k for k in hits if abs(k - best) < 12]
        found.append(sum(run) / len(run))
    return found


xs = [0.0] + dividers(cols, True) + [float(im.width)]
ys = [0.0] + dividers(rows, False) + [float(im.height)]
inset = 0.035
os.makedirs(out, exist_ok=True)
for i, name in enumerate(names):
    c, r = i % cols, i // cols
    cw, ch = xs[c + 1] - xs[c], ys[r + 1] - ys[r]
    x0, y0, x1, y1 = xs[c] + inset * cw, ys[r] + inset * ch, xs[c + 1] - inset * cw, ys[r + 1] - inset * ch
    if aspect > 0.0:
        w, h = x1 - x0, y1 - y0
        if w / h > aspect:
            x0, x1 = (x0 + x1 - h * aspect) / 2, (x0 + x1 + h * aspect) / 2
        else:
            y0, y1 = (y0 + y1 - w / aspect) / 2, (y0 + y1 + w / aspect) / 2
    box = (int(x0), int(y0), int(x1), int(y1))
    im.crop(box).save(os.path.join(out, name + ".png"))
    print(name, box)
