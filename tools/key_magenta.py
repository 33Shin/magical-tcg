"""Cut a battleground asset painted on flat magenta (#FF00FF) out to a transparent PNG.

    python tools/key_magenta.py SRC.png OUT.png [--pad 12] [--max 1024]
    python tools/key_magenta.py --defringe CUT.png [CUT2.png ...]   (fix cut-outs in place)

Alpha comes from how magenta a pixel is (its red and blue both above its green); the colour of
edge pixels is then un-mixed from the magenta behind them, so no pink fringe is left. The result
is trimmed to the object plus `pad` pixels and shrunk to at most `max` pixels on its long side.
"""
import argparse

import numpy as np
from PIL import Image, ImageFilter


def _box(x: np.ndarray, r: int) -> np.ndarray:
	"""Mean over a (2r+1) square around each pixel (edges clamped), for 2-D or 3-D arrays."""
	for ax in (0, 1):
		n = x.shape[ax]
		c = np.cumsum(np.concatenate([np.zeros_like(x.take([0], ax)), x], ax), ax)
		hi = np.minimum(np.arange(n) + r + 1, n)
		lo = np.maximum(np.arange(n) - r, 0)
		x = (c.take(hi, ax) - c.take(lo, ax)) / (hi - lo).reshape([-1 if i == ax else 1 for i in range(x.ndim)])
	return x


def defringe(rgba: np.ndarray) -> np.ndarray:
	"""Give every edge pixel (partly see-through, or touching one) the colour of the solid
	object just inside it. Un-mixing the key alone overshoots there: taking a little too
	much magenta (red + blue) away leaves a green line, too little a purple one. Edge pixels
	too far from anything solid (a flame's wide glow) keep their colour, with any green
	that rises above both red and blue pulled down. `rgba` is float 0..1, h x w x 4."""
	fg, a = rgba[..., :3].copy(), rgba[..., 3]
	solid = (a >= 0.98).astype(np.float32)
	solid = (_box(solid, 1) > 0.999).astype(np.float32)  # one pixel in from the edge
	edge = (a > 0.0) & (solid < 0.5)
	todo = edge.copy()
	for r in (1, 2, 4, 8, 16):
		den = _box(solid, r)
		num = _box(fg * solid[..., None], r)
		ok = todo & (den > 0.02)
		fg[ok] = num[ok] / den[ok][:, None]
		todo &= ~ok
	g = fg[..., 1]
	fg[..., 1] = np.where(todo, np.minimum(g, np.maximum(fg[..., 0], fg[..., 2])), g)
	# The invisible pixels keep a colour too, and the game's filtering and mipmaps blend it
	# into the edge: un-mixing leaves them green. Spread the object's own colour into them.
	seen = (a > 0).astype(np.float32)
	free = a <= 0
	if seen.any():
		for r in (1, 2, 4, 8, 16, 32, 64):
			den = _box(seen, r)
			num = _box(fg * seen[..., None], r)
			ok = free & (den > 0.002)
			fg[ok] = num[ok] / den[ok][:, None]
			free &= ~ok
		fg[free] = fg[a > 0].mean(0)
	return np.dstack([fg, a])


def key(src: str, out: str, pad: int = 12, longest: int = 1024) -> tuple[int, int]:
	c = np.asarray(Image.open(src).convert("RGB")).astype(np.float32) / 255.0
	r, g, b = c[..., 0], c[..., 1], c[..., 2]
	# Magenta-ness: how far red and blue both rise above green (1 on the pure key, 0 on neutrals).
	m = np.clip(np.minimum(r, b) - g, 0.0, 1.0)
	# Pixels of the key have m near 1; the object's own colours stay well below 0.45.
	a = 1.0 - np.clip((m - 0.25) / (0.75 - 0.25), 0.0, 1.0)
	# A flame's glow painted over the key comes out salmon to pink. Near a flame core (a bright,
	# almost white spot), a pixel whose blue rises above its green is orange light mixed with
	# magenta: orange's own blue is about 0.4 of its green, so the rest of the blue is the key.
	core = (r > 0.95) & (g > 0.9) & (b > 0.75)
	if core.any():
		near = Image.fromarray(core.astype(np.uint8) * 255).filter(ImageFilter.GaussianBlur(40))
		near = np.asarray(near) > 2
		glow = near & (r > 0.75) & (b > g)
		a = np.where(glow, np.minimum(a, np.clip(1.0 + 0.4 * g - b, 0.0, 1.0)), a)
	# Un-mix the key from partly covered pixels: c = a * fg + (1 - a) * key.
	keyc = np.array([1.0, 0.0, 1.0], np.float32)
	safe = np.maximum(a, 1e-3)[..., None]
	fg = np.clip((c - (1.0 - a)[..., None] * keyc) / safe, 0.0, 1.0)
	# Any magenta tint left on the object's edge: pull red and blue down to green's level.
	spill = np.clip(np.minimum(fg[..., 0], fg[..., 2]) - fg[..., 1], 0.0, 1.0) * (a < 0.98)
	fg[..., 0] -= spill
	fg[..., 2] -= spill
	rgba = defringe(np.dstack([fg, a]))
	ys, xs = np.nonzero(a > 0.02)
	y0, y1 = max(ys.min() - pad, 0), min(ys.max() + pad + 1, a.shape[0])
	x0, x1 = max(xs.min() - pad, 0), min(xs.max() + pad + 1, a.shape[1])
	im = Image.fromarray((rgba[y0:y1, x0:x1] * 255.0 + 0.5).astype(np.uint8), "RGBA")
	if max(im.size) > longest:
		im.thumbnail((longest, longest), Image.LANCZOS)
	im.save(out, optimize=True)
	return im.size


if __name__ == "__main__":
	import sys
	if len(sys.argv) > 1 and sys.argv[1] == "--defringe":
		for f in sys.argv[2:]:
			px = np.asarray(Image.open(f).convert("RGBA")).astype(np.float32) / 255.0
			Image.fromarray((defringe(px) * 255.0 + 0.5).astype(np.uint8), "RGBA").save(f, optimize=True)
			print("defringed", f)
		sys.exit(0)
	p = argparse.ArgumentParser()
	p.add_argument("src")
	p.add_argument("out")
	p.add_argument("--pad", type=int, default=12)
	p.add_argument("--max", type=int, default=1024)
	a = p.parse_args()
	print(a.out, key(a.src, a.out, a.pad, a.max))
