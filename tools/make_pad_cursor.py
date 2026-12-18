"""Draw the controller's pointer (art/ui/pad_cursor/arrow.png): the system's arrow in
shape, in gold, with a dark navy border that stands out on light and dark alike.

    python tools/make_pad_cursor.py [out.png]

256 x 256, the tip (the point clicked) at TIP pixels from the top-left; Pad scales it.
"""
import sys
from PIL import Image, ImageDraw, ImageFilter

SIZE = 256
SS = 8                      # drawn this many times larger, then shrunk: smooth edges
# The arrow, in the units of the system's 32-pixel cursor (tip at 0, 0).
ARROW = [(0, 0), (0, 16.6), (3.9, 12.9), (6.5, 19.0), (9.3, 17.9), (6.7, 11.9), (11.9, 11.9)]
UNIT = 10.4                 # pixels per unit at 256: the arrow is about 198 tall
BORDER = 0.85               # the dark border, in units (the system's is 1)
TIP = 24                    # where the tip sits, from the top and the left
GOLD_TOP = (255, 226, 140)
GOLD_LOW = (205, 140, 40)
NAVY = (14, 18, 40)


def main():
    out = sys.argv[1] if len(sys.argv) > 1 else "art/ui/pad_cursor/arrow.png"
    n = SIZE * SS
    u = UNIT * SS
    o = TIP * SS
    pts = [(o + x * u, o + y * u) for x, y in ARROW]
    shape = Image.new("L", (n, n), 0)
    ImageDraw.Draw(shape).polygon(pts, fill=255)
    # The border grows outward from the arrow's edge, rounded at the corners.
    grow = int(BORDER * u)
    outer = shape.filter(ImageFilter.MaxFilter(2 * grow + 1))
    outer = outer.filter(ImageFilter.GaussianBlur(grow * 0.4)).point(lambda v: 255 if v > 127 else 0)
    # Gold, light at the tip and deeper toward the tail, with a pale line just inside the edge.
    grad = Image.new("RGB", (1, n))
    for y in range(n):
        t = min(max((y - o) / (19.0 * u), 0.0), 1.0)
        grad.putpixel((0, y), tuple(int(a + (b - a) * t) for a, b in zip(GOLD_TOP, GOLD_LOW)))
    gold = grad.resize((n, n))
    inner = shape.filter(ImageFilter.MinFilter(2 * int(0.35 * u) + 1))
    shine = Image.new("RGB", (n, n), (255, 246, 214))
    img = Image.new("RGBA", (n, n), NAVY + (0,))
    img.putalpha(outer)
    img.paste(shine, (0, 0), shape)
    img.paste(gold, (0, 0), inner)
    # A soft shadow under it, down and right, as the system's has.
    sh = Image.new("RGBA", (n, n), (0, 0, 0, 0))
    a = outer.filter(ImageFilter.GaussianBlur(1.2 * u)).point(lambda v: int(v * 0.45))
    sh.putalpha(a)
    sh = sh.transform((n, n), Image.AFFINE, (1, 0, -0.9 * u, 0, 1, -1.2 * u))
    base = Image.new("RGBA", (n, n), (0, 0, 0, 0))
    base.alpha_composite(sh)
    base.alpha_composite(img)
    base.resize((SIZE, SIZE), Image.LANCZOS).save(out)
    print(out, "tip at", TIP)


if __name__ == "__main__":
    main()
