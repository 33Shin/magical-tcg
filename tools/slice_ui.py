"""Cut a sheet of generated UI pieces into one picture per piece.

The pieces lie apart on a transparent background, in rows and columns. The sheet is cut
along fully transparent rows and columns again and again (an XY cut) until no piece can
be split further; each piece is then cropped to what it covers, with a little room.

A sheet with a painted background instead of transparency (ChatGPT sometimes paints a
grey and white checkerboard) is first keyed: pale grey pixels that join the edge of the
sheet become transparent. With --key-all every pale grey pixel does, also those shut
inside a piece (the inside of an empty frame); only for pieces with no pale grey of
their own.

usage: python tools/slice_ui.py <sheet.png> <out_dir> <name> [<name> ...] [--key | --key-all]
       the names are given in reading order: top to bottom, left to right in a row.
       With no names it only prints the pieces it finds.
"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageFilter

PAD = 6
SOLID = 12      # alpha above this counts as part of a piece
MIN_GAP = 6     # a gap must be this many empty lines to cut along
MIN_SIZE = 24   # smaller bits are specks


def key_out(im: Image.Image, everywhere=False) -> Image.Image:
    rgb = np.array(im.convert("RGB")).astype(int)
    pale = (rgb.min(axis=2) > 222) & ((rgb.max(axis=2) - rgb.min(axis=2)) < 14)
    if everywhere:
        return _with_alpha(im, pale)
    # Grow the background in from the edge of the sheet, through pale pixels only.
    bg = np.zeros_like(pale)
    bg[0, :], bg[-1, :], bg[:, 0], bg[:, -1] = pale[0, :], pale[-1, :], pale[:, 0], pale[:, -1]
    while True:
        grown = bg.copy()
        grown[1:] |= bg[:-1]
        grown[:-1] |= bg[1:]
        grown[:, 1:] |= bg[:, :-1]
        grown[:, :-1] |= bg[:, 1:]
        grown &= pale
        if (grown == bg).all():
            break
        bg = grown
    return _with_alpha(im, bg)


def _with_alpha(im: Image.Image, bg: np.ndarray) -> Image.Image:
    alpha = Image.fromarray(np.where(bg, 0, 255).astype(np.uint8), "L")
    # A soft edge, a pixel wide, instead of a hard cut.
    alpha = alpha.filter(ImageFilter.MinFilter(3)).filter(ImageFilter.GaussianBlur(0.8))
    out = im.convert("RGBA")
    out.putalpha(alpha)
    return out


def _runs(filled: np.ndarray) -> list:
    """Stretches of filled lines, split where at least MIN_GAP lines are empty."""
    runs, start, gap = [], None, 0
    for i, f in enumerate(filled):
        if f:
            if start is None:
                start = i
            gap = 0
            end = i
        elif start is not None:
            gap += 1
            if gap >= MIN_GAP:
                runs.append((start, end + 1))
                start = None
    if start is not None:
        runs.append((start, end + 1))
    return runs


def cut(solid: np.ndarray, x0: int, y0: int, rows_first=True) -> list:
    rows = _runs(solid.any(axis=1))
    cols = _runs(solid.any(axis=0))
    if len(rows) <= 1 and len(cols) <= 1:
        if not rows or not cols:
            return []
        (r0, r1), (c0, c1) = rows[0], cols[0]
        if r1 - r0 < MIN_SIZE or c1 - c0 < MIN_SIZE:
            return []
        return [(x0 + c0, y0 + r0, x0 + c1, y0 + r1)]
    out = []
    if len(rows) > 1 and (rows_first or len(cols) <= 1):
        for r0, r1 in rows:
            out += cut(solid[r0:r1], x0, y0 + r0, False)
    else:
        for c0, c1 in cols:
            out += cut(solid[:, c0:c1], x0 + c0, y0, True)
    return out


def reading_order(boxes: list) -> list:
    """Top to bottom; boxes whose middles share a band are one row, left to right."""
    boxes = sorted(boxes, key=lambda b: (b[1] + b[3]) / 2)
    rows, out = [], []
    for b in boxes:
        mid = (b[1] + b[3]) / 2
        if rows and abs(rows[-1][0] - mid) < (b[3] - b[1]) / 2:
            rows[-1][1].append(b)
        else:
            rows.append([mid, [b]])
    for _, r in rows:
        out += sorted(r, key=lambda b: b[0])
    return out


def main(argv: list) -> None:
    keyed = "--key" in argv
    key_all = "--key-all" in argv
    argv = [a for a in argv if a not in ("--key", "--key-all")]
    sheet, out_dir, names = Path(argv[0]), Path(argv[1]), argv[2:]
    im = Image.open(sheet)
    if key_all:
        im = key_out(im, True)
    elif keyed or im.mode != "RGBA":
        im = key_out(im)
    else:
        im = im.convert("RGBA")
    solid = np.array(im)[..., 3] > SOLID
    boxes = reading_order(cut(solid, 0, 0))
    for i, b in enumerate(boxes):
        print(i, b, "%dx%d" % (b[2] - b[0], b[3] - b[1]), names[i] if i < len(names) else "")
    if not names:
        return
    if len(names) != len(boxes):
        sys.exit("%d names for %d pieces" % (len(names), len(boxes)))
    out_dir.mkdir(parents=True, exist_ok=True)
    w, h = im.size
    for n, b in zip(names, boxes):
        if n == "-":
            continue
        box = (max(b[0] - PAD, 0), max(b[1] - PAD, 0), min(b[2] + PAD, w), min(b[3] + PAD, h))
        im.crop(box).save(out_dir / (n + ".png"))


if __name__ == "__main__":
    main(sys.argv[1:])
