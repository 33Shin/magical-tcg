"""Put the player avatars into the game from the concept folder.

Reads art/preview/concepts/avatars (briefs.py for the order and the names, cells/av_NNN.png for
the paintings; that folder is not in git) and writes:
  art/avatars/<id>.jpg         the portrait, 512 x 512
  art/avatars/small/<id>.jpg   the same at 192 x 192, for a grid of many
  data/avatars.json            the list the game reads (scripts/avatars.gd)

An avatar's id is its name in lower case with underscores (wind_cheetah); "n" is its number on the
concept gallery. Run from the project folder:  python tools/make_avatars.py

The order of the list is the order the game shows the avatars in, and it is the list's own: it
was shuffled once, so that the gallery's groups (all the martens, all the birds) are mixed, and
a later run keeps whatever order data/avatars.json has, with new avatars at the end.
  python tools/make_avatars.py --shuffle    mix them all again, at random
"""
import json, os, random, re, sys

from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC = os.path.join(ROOT, "art", "preview", "concepts", "avatars")
OUT = os.path.join(ROOT, "art", "avatars")
LIST = os.path.join(ROOT, "data", "avatars.json")
BIG, SMALL = 512, 192
# The avatar a new player has until they pick one.
DEFAULT = "marten_the_novice"
LOWER = {"of", "the", "and", "a", "an", "in"}

sys.path.insert(0, SRC)
from briefs import GROUPS, DROP  # noqa: E402


def title(name: str) -> str:
	"""'blue-and-gold macaw' -> 'Blue-and-Gold Macaw'; small words stay small except in front."""
	def word(w: str, first: bool) -> str:
		parts = w.split("-")
		return "-".join(p if (p in LOWER and not (first and i == 0)) else p[:1].upper() + p[1:] for i, p in enumerate(parts))
	words = name.split(" ")
	return " ".join(word(w, i == 0) for i, w in enumerate(words))


def ident(name: str) -> str:
	return re.sub(r"[^a-z0-9]+", "_", name.lower().replace("'", "")).strip("_")


def ordered(rows: list, shuffle: bool) -> list:
	"""The rows in the order the list on disk has them (new ones last), or mixed at random."""
	if shuffle:
		rows = list(rows)
		random.SystemRandom().shuffle(rows)
		return rows
	old = []
	if os.path.exists(LIST):
		with open(LIST, encoding="utf-8") as f:
			old = [a.get("id") for a in json.load(f).get("avatars", [])]
	at = {aid: i for i, aid in enumerate(old)}
	return sorted(rows, key=lambda r: at.get(r["id"], len(old) + r["n"]))


def main() -> None:
	os.makedirs(os.path.join(OUT, "small"), exist_ok=True)
	rows, cell, seen = [], 0, set()
	for group in GROUPS:
		for item in group[4]:
			cell += 1
			if cell in DROP:
				continue
			name = title(item[0])
			aid = ident(item[0])
			if aid in seen:
				sys.exit("two avatars would share the id %s" % aid)
			seen.add(aid)
			src = os.path.join(SRC, "cells", "av_%03d.png" % cell)
			im = Image.open(src).convert("RGB")
			if im.width != im.height:
				side = min(im.size)
				left, top = (im.width - side) // 2, (im.height - side) // 2
				im = im.crop((left, top, left + side, top + side))
			im.resize((BIG, BIG), Image.LANCZOS).save(os.path.join(OUT, aid + ".jpg"), quality=92, optimize=True)
			im.resize((SMALL, SMALL), Image.LANCZOS).save(os.path.join(OUT, "small", aid + ".jpg"), quality=90, optimize=True)
			rows.append({"id": aid, "name": name, "n": len(rows) + 1})
	if DEFAULT not in seen:
		sys.exit("the default avatar %s is not in the list" % DEFAULT)
	# Pictures of avatars no longer in the list.
	for folder in (OUT, os.path.join(OUT, "small")):
		for f in os.listdir(folder):
			base, ext = os.path.splitext(f)
			if ext == ".jpg" and base not in seen:
				os.remove(os.path.join(folder, f))
				if os.path.exists(os.path.join(folder, f + ".import")):
					os.remove(os.path.join(folder, f + ".import"))
	shuffle = "--shuffle" in sys.argv[1:]
	rows = ordered(rows, shuffle)
	lines = ",\n".join("\t\t" + json.dumps(r, ensure_ascii=False) for r in rows)
	with open(LIST, "w", encoding="utf-8", newline="\n") as f:
		f.write('{\n\t"default": %s,\n\t"avatars": [\n%s\n\t]\n}\n' % (json.dumps(DEFAULT), lines))
	print("%d avatars -> art/avatars, data/avatars.json%s" % (len(rows), " (order shuffled)" if shuffle else ""))


if __name__ == "__main__":
	main()
