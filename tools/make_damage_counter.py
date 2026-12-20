"""Make the game's damage counter from the picked design, an impact burst
(art/preview/concepts/damage_counter/raw/dc_sheet_b.png, top left):
  art/ui/damage_counter.png       the burst in the middle of a 512 px square, FILL of it wide,
                                  the middle of its body (where the number goes) in the middle;
                                  colour is carried out under the clear part, so the edge does
                                  not darken when the picture is drawn small; its border is
                                  made bright (a pale gold edge, a cream rim, a thin dark line)
  art/ui/damage_counter_glow.png  how far each point is outside the burst's outline, for the
                                  pick-up glow that hugs it (shaders/counter_glow.gdshader):
                                  black on the burst, white GLOW_REACH of the burst's picture
                                  away. The glow's square is GLOW_SQUARE times the picture's.
Card.COUNTER_ART, COUNTER_GLOW in scripts/card.gd and the shader's numbers go with these.
Run: python tools/make_damage_counter.py [classic|gold]"""
import os
import sys
import numpy as np
from PIL import Image
from scipy import ndimage

ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
# The painted sheet the burst is cut from (ChatGPT, four counters on flat green; not in git).
HERE = os.path.join(ROOT, "art", "preview", "concepts", "damage_counter")
SIZE, FILL = 512, 0.78
# The look: "classic" = the first counter's colours on the burst (its red inside, its
# near-black border); "gold" = the painted crimson with a pale gold edge, a cream rim and
# a thin dark line. The game has "classic".
STYLE = sys.argv[1] if len(sys.argv) > 1 else "classic"
GLOW_SQUARE, GLOW_REACH = 1.7, 0.46

im = np.asarray(Image.open(os.path.join(HERE, "raw", "dc_sheet_b.png")).convert("RGB")).astype(np.float32)
im = im[:im.shape[0] // 2, :im.shape[1] // 2]
r, g, b = im[..., 0], im[..., 1], im[..., 2]
over = g - np.maximum(r, b)
key = float(np.median(over[:12, :12]))
a = 1.0 - np.clip((over - 0.15 * key) / (0.45 * key), 0.0, 1.0)
rgb = np.stack([r, np.where(over > 0, np.maximum(r, b), g), b], -1)
lab, k = ndimage.label(a > 0.5)
sizes = ndimage.sum(np.ones_like(a), lab, range(1, k + 1))
a *= ndimage.binary_dilation(lab == (1 + int(np.argmax(sizes))), iterations=3)
# colour bleed: every clear pixel takes the colour of the nearest solid one
solid = a > 0.9
_, (iy, ix) = ndimage.distance_transform_edt(~solid, return_indices=True)
rgb = np.where(solid[..., None], rgb, rgb[iy, ix])
ys, xs = np.where(a > 0.02)
box = (xs.min(), ys.min(), xs.max() + 1, ys.max() + 1)
# the middle of the body (where a circle fits deepest) goes in the middle of the square
dist = ndimage.distance_transform_edt(a > 0.5)
cy, cx = np.unravel_index(int(np.argmax(dist)), dist.shape)
half = int(max(cx - box[0], box[2] - cx, cy - box[1], box[3] - cy)) + 1
pad = half + 8
big = np.zeros((a.shape[0] + 2 * pad, a.shape[1] + 2 * pad, 4), np.float32)
full = np.pad(rgb, ((pad, pad), (pad, pad), (0, 0)), mode="edge")
big[..., :3] = full
big[pad:-pad, pad:-pad, 3] = a * 255.0
sq = Image.fromarray(big[cy + pad - half:cy + pad + half, cx + pad - half:cx + pad + half].clip(0, 255).astype(np.uint8), "RGBA")
side = round(SIZE * FILL)
piece = np.asarray(sq.resize((side, side), Image.LANCZOS)).astype(np.float32)
out = np.zeros((SIZE, SIZE, 4), np.float32)
o = (SIZE - side) // 2
out[o:o + side, o:o + side] = piece
# The border, to stand out on any card picture (red and dark ones swallowed the painted
# dark gold edge): the gold is lifted to a bright pale gold, a cream rim goes round the
# outline, and a thin dark line round that, for light pictures. Rim and line are the
# burst's own outline made larger about its middle (RIM and LINE times), so the points
# stay sharp...
RIM, LINE = 1.10, 1.135
a0 = out[..., 3] / 255.0
inside = ndimage.distance_transform_edt(a0 > 0.5)
c0 = out[..., :3]
lum = c0 @ np.array([0.3, 0.59, 0.11], np.float32) / 255.0
gold = ndimage.gaussian_filter(np.clip((c0[..., 1] - 70.0) / 70.0, 0, 1) * np.clip(1.0 - inside / 30.0, 0, 1), 1.2)[..., None] * 0.85
if STYLE == "gold":
    c0 = c0 * (1 - gold) + np.array([255, 236, 150], np.float32) * (0.72 + 0.28 * np.clip(lum * 1.6, 0, 1))[..., None] * gold
else:
    # The first counter's two colours, flat as it was: its red all over the burst (the
    # painted middle and gold edge painted over), its near-black for the border.
    c0 = np.zeros_like(c0) + np.array([219, 33, 31], np.float32)


def grown(k):
    """The outline `k` times as large about the picture's middle."""
    m = Image.fromarray((a0 * 255.0).astype(np.uint8), "L")
    return np.asarray(m.transform((SIZE, SIZE), Image.AFFINE, (1 / k, 0, SIZE / 2 * (1 - 1 / k), 0, 1 / k, SIZE / 2 * (1 - 1 / k)), Image.BICUBIC)).astype(np.float32) / 255.0


# ...and never thinner than RIM_MIN px of rim and LINE_MIN px of line, along the sides of
# the points, where growing about the middle adds next to nothing.
RIM_MIN, LINE_MIN = 9, 4
outside = ndimage.distance_transform_edt(a0 <= 0.5)
a1 = np.maximum(np.maximum(grown(RIM), a0), np.clip(RIM_MIN + 0.5 - outside, 0, 1))
a2 = np.maximum(np.maximum(grown(LINE), a1), np.clip(LINE_MIN + 0.5 - ndimage.distance_transform_edt(a1 <= 0.5), 0, 1))
if STYLE == "gold":
    c = np.zeros_like(c0) + np.array([30, 10, 16], np.float32)
    c = c * (1 - a1[..., None]) + np.array([255, 250, 214], np.float32) * a1[..., None]
else:
    c = np.zeros_like(c0) + np.array([31, 5, 5], np.float32)
c = c * (1 - a0[..., None]) + c0 * a0[..., None]
out[..., :3] = c
out[..., 3] = a2 * 255.0
# bleed once more over the new clear border
solid = out[..., 3] > 230
_, (iy, ix) = ndimage.distance_transform_edt(~solid, return_indices=True)
out[..., :3] = np.where(solid[..., None], out[..., :3], out[..., :3][iy, ix])
Image.fromarray(out.clip(0, 255).astype(np.uint8), "RGBA").save(os.path.join(ROOT, "art", "ui", "damage_counter.png"))
al = out[..., 3] > 128
d = ndimage.distance_transform_edt(al)
ys, xs = np.where(al)
print("burst %d to %d px of %d, body radius %.0f px, middle %s" % (xs.min(), xs.max(), SIZE, d.max(), np.unravel_index(int(d.argmax()), d.shape)))

# The glow's picture: the same burst in a square GLOW_SQUARE times as wide, each point's
# distance outside the outline (in picture widths, over GLOW_REACH) as its brightness.
g = 512
inner = round(g / GLOW_SQUARE)
mask = np.zeros((g, g), np.float32)
o = (g - inner) // 2
mask[o:o + inner, o:o + inner] = np.asarray(Image.fromarray(out[..., 3].clip(0, 255).astype(np.uint8)).resize((inner, inner), Image.LANCZOS)) / 255.0
away = ndimage.distance_transform_edt(mask < 0.5) / (inner * GLOW_REACH)
Image.fromarray((np.clip(away, 0.0, 1.0) * 255.0 + 0.5).astype(np.uint8), "L").save(os.path.join(ROOT, "art", "ui", "damage_counter_glow.png"))
print("glow: burst picture %d px of %d, white %d px from the outline, %d px of room at the sides" % (inner, g, inner * GLOW_REACH, o + xs.min() * inner // SIZE))

# How big a number fits: the largest letters (in pixels of the 512 picture: height of a
# digit) whose box stays on the calm red middle, for 2, 3 and 4 digits.
rr, gg, bb = out[..., 0], out[..., 1], out[..., 2]
calm = al & (rr > 80) & (gg < 75) & (bb < 75) & ((rr < 205) | (STYLE != "gold"))
calm = ndimage.binary_opening(calm, iterations=2)
for digits, ratio in ((2, 1.60), (3, 2.45), (4, 3.3)):
    best = 0
    for h in range(20, 300):
        w = h * ratio
        x0, x1 = int(SIZE / 2 - w / 2), int(SIZE / 2 + w / 2)
        y0, y1 = int(SIZE / 2 - h / 2), int(SIZE / 2 + h / 2)
        if x0 < 0 or calm[y0:y1, x0:x1].mean() < 0.985:
            break
        best = h
    print("%d digits: digit height up to %d px of %d (%.3f of the picture)" % (digits, best, SIZE, best / SIZE))
