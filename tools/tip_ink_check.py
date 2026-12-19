"""Lay each tip's words (saved by tools/tip_fit_check.gd --ink=DIR) over the loading
screen's note and count the pixels where they are written on something they should not be:
the gold (the title strip, the corner sprays, the border lines), or off the paper.

    python tools/tip_ink_check.py DIR [--near=4] [--show=OUT_DIR]

A tip passes when no pixel of its ink is within --near pixels of gold or off the note.
Prints one line per failing tip and the count; exit code 1 if any fails. --show saves
each failing tip drawn on the note, the bad pixels in red."""
import glob
import os
import sys

import numpy as np
from PIL import Image, ImageFilter

NOTE = os.path.join(os.path.dirname(__file__), "..", "art", "ui", "loading", "note.png")


def main() -> int:
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    opts = dict(a[2:].split("=", 1) for a in sys.argv[1:] if a.startswith("--"))
    near = int(opts.get("near", 4))
    show = opts.get("show", "")
    note = Image.open(NOTE).convert("RGBA")
    n = np.asarray(note).astype(float)
    r, b, a = n[..., 0], n[..., 2], n[..., 3]
    # Gold and navy are far less blue, or far darker, than the parchment.
    taken = (a < 128) | (b < 0.58 * r) | (r < 120)
    grown = np.asarray(Image.fromarray((taken * 255).astype(np.uint8)).filter(ImageFilter.MaxFilter(2 * near + 1))) > 0
    bad = 0
    files = sorted(glob.glob(os.path.join(args[0], "*_tip*.png")))
    for f in files:
        ink = np.asarray(Image.open(f).convert("RGBA"))[..., 3] > 96
        if ink.shape != taken.shape:
            print("SIZE", os.path.basename(f), ink.shape)
            bad += 1
            continue
        if not ink.any():
            print("EMPTY", os.path.basename(f))
            bad += 1
            continue
        hit = ink & grown
        if hit.any():
            bad += 1
            ys, xs = np.where(hit)
            print("BAD %s: %d pixels of ink on or within %d px of gold, in x %d..%d, y %d..%d" % (
                os.path.basename(f), hit.sum(), near, xs.min(), xs.max(), ys.min(), ys.max()))
            if show:
                os.makedirs(show, exist_ok=True)
                out = note.copy()
                out.alpha_composite(Image.open(f).convert("RGBA"))
                o = np.asarray(out).copy()
                o[hit] = (255, 0, 0, 255)
                Image.fromarray(o).save(os.path.join(show, os.path.basename(f)))
    print("%d of %d tips are written on gold or off the note" % (bad, len(files)))
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
