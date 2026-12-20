"""Build the hexagons under a picked card's number: art/ui/pick_badge.png (a card the choice
needs: charcoal, cream outline) and art/ui/pick_badge_opt.png (a card picked beyond that:
brushed silver, black outline).

The source pictures are two painted hexagons of the concept round (the charcoal and the
silver one of the pick number gallery), which the user chose after trying navy and black
("change needed to charcoal and optional to silver"). The sources are not in git
(art/preview/concepts/pick_number/cut); the built pictures are.

Run: python tools/make_pick_badge.py"""
import os
from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC = os.path.join(ROOT, "art", "preview", "concepts", "pick_number", "cut")
OUT = os.path.join(ROOT, "art", "ui")
SIZE = 256   # drawn 72 px wide at 900p, 173 px at 4K

for src, out in (("03_charcoal_cream.png", "pick_badge.png"), ("08_silver_black.png", "pick_badge_opt.png")):
	im = Image.open(os.path.join(SRC, src)).convert("RGBA")
	# Fill the square side to side: the hexagon, lying flat, is wider than tall.
	box = im.getchannel("A").point(lambda a: 255 if a > 8 else 0).getbbox()
	w, h = box[2] - box[0], box[3] - box[1]
	side = max(w, h) + 4
	sq = Image.new("RGBA", (side, side), (0, 0, 0, 0))
	sq.paste(im.crop(box), ((side - w) // 2, (side - h) // 2))
	sq.resize((SIZE, SIZE), Image.LANCZOS).save(os.path.join(OUT, out))
	print(out, "hexagon", w, "x", h, "in", side)
