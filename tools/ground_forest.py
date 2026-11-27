"""Lay out the Enchanted Forest battleground and write data/grounds/forest.json.

    python tools/ground_forest.py [seed]

The forest is a painted board: plain dark soil to play on, a border of roots, vines and
ferns, and a band of roots and rune stones across its middle (art/grounds/forest/ground.png, made with ChatGPT; the
prompt is in art/grounds/forest/ground_prompt.txt) and a wood around it: trees along the
edges and grass wherever no card ever lies. Change the seed for another arrangement,
or edit the JSON by hand afterwards (running this again overwrites it).
"""
import json, math, os, random, sys
from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ART = os.path.join(ROOT, "art", "grounds", "forest")
random.seed(int(sys.argv[1]) if len(sys.argv) > 1 else 7)

# Where cards lie (x0, x1, z0, z1). A plant stands at its base and leans away from the
# viewer, so on screen it covers the ground from its base up to about 0.9 x its height.
KEEP = [
    (-2.4, 2.6, -2.7, 2.7),      # the two Active spots and what is attached to them
    (-5.1, 5.5, 2.3, 4.4), (-5.1, 5.5, -4.4, -2.3),      # Benches
    (-7.85, -5.0, 2.3, 4.5), (-7.85, -5.0, -4.5, -2.3),  # decks and discard piles
    (-7.2, -5.6, -0.9, 0.9),     # the Field card
    (5.45, 7.85, -3.75, 3.7),     # Prizes
    (-5.0, 5.0, 4.3, 9.0),       # your hand
    (-3.0, 3.0, -9.0, -4.2),     # the opponent's hand
]


size = {}
def aspect(t):
    if t not in size:
        w, h = Image.open(os.path.join(ART, t + ".png")).size
        size[t] = w / h
    return size[t]


props = []
def free(t, x, z, h, pad=0.0):
    w = h * aspect(t)
    x0, x1, z0, z1 = x - w * 0.4, x + w * 0.4, z - h * 0.9, z + 0.05
    for a0, a1, b0, b1 in KEEP:
        if x0 < a1 + pad and x1 > a0 - pad and z0 < b1 + pad and z1 > b0 - pad:
            return False
    return True


def spaced(x, z, d):
    return all((p["x"] - x) ** 2 + (p["z"] - z) ** 2 > (d * p.get("_r", 1.0)) ** 2 for p in props)


SWAY = {"grass": 0.07, "tallgrass": 0.07, "daisy": 0.06, "tree": 0.01, "willow": 0.03, "magic": 0.01}


def add(t, x, z, h, r=1.0):
    p = {"t": t, "x": round(x, 2), "z": round(z, 2), "h": round(h, 2), "_r": r}
    for k, v in SWAY.items():
        if t.startswith(k):
            p["sway"] = v
    if random.random() < 0.5:
        p["flip"] = True
    props.append(p)


def scatter(kinds, n, where, gap, tries=60):
    """Place n plants picked from kinds [(name, min height, max height, weight)]."""
    names = [k[0] for k in kinds]
    for _ in range(n):
        for _ in range(tries):
            t, lo, hi, _w = random.choices(kinds, [k[3] for k in kinds])[0]
            x, z = where()
            h = random.uniform(lo, hi)
            if free(t, x, z, h) and spaced(x, z, gap):
                add(t, x, z, h, r=max(h / 1.0, 0.6))
                break


def anywhere():
    return random.uniform(-12.5, 12.5), random.uniform(-7.5, 9.0)


def rim():
    # The outer ring, where the big trees stand.
    while True:
        x, z = anywhere()
        if abs(x) > 8.3 or z < -4.6 or z > 5.6:
            return x, z


TREES = [("tree_3", 2.6, 3.3, 4), ("tree_5", 2.4, 3.2, 3), ("willow_1", 2.5, 3.1, 3), ("tree_2", 2.6, 3.3, 2),
         ("tree_6", 2.5, 3.1, 2), ("magic_tree_1", 2.5, 3.0, 2)]
GRASS = [("grass_1", 0.45, 0.7, 3), ("grass_2", 0.45, 0.65, 3), ("grass_3", 0.45, 0.7, 4), ("daisy_grass_1", 0.45, 0.65, 3)]

# Trees stand where the table shows between the card zones and the edge of the view:
# down both sides, in the corners and along the far edge. These are placed by hand so
# the view is framed the same way every time; more are scattered behind them.
for t, x, z, h in [("willow_1", -9.7, -0.3, 2.9), ("tree_3", -9.8, 2.5, 3.0), ("tree_5", -9.9, -2.9, 3.0),
                   ("magic_tree_1", -8.6, 6.3, 2.9), ("tree_6", -6.6, 6.9, 2.6),
                   ("tree_3", 9.9, -0.5, 3.0), ("tree_5", 9.8, 2.5, 3.1), ("willow_1", 10.0, -3.0, 2.9),
                   ("tree_2", 8.7, 6.4, 3.0), ("tree_6", 6.5, 6.9, 2.6),
                   ("tree_2", -6.3, -4.7, 2.8), ("tree_3", 4.6, -4.6, 2.8), ("magic_tree_1", 7.4, -4.7, 2.8), ("willow_1", -4.0, -4.6, 2.6)]:
    add(t, x, z, h, r=1.5)
scatter(TREES, 22, rim, 2.0)


# Grass grows in clumps at the foot of the trees; the board itself is left clear.
def clump(cx, cz, n, spread):
    for _ in range(n):
        for _ in range(30):
            t, lo, hi, _w = random.choices(GRASS, [k[3] for k in GRASS])[0]
            x, z = random.gauss(cx, spread), random.gauss(cz, spread * 0.7)
            h = random.uniform(lo, hi)
            if free(t, x, z, h) and spaced(x, z, 0.3):
                add(t, x, z, h, r=0.7)
                break


for p in [q for q in props if q["h"] > 2.0]:
    clump(p["x"], p["z"] + 0.25, 5, 0.7)
props.sort(key=lambda p: p["z"])
for p in props:
    p.pop("_r")

ground = {
    "id": "forest",
    "name": "Enchanted Forest",
    "floor": "ground",
    "floor_size": [18.2, 12.13],
    "floor_mid": [0.5, 0.498],
    "mid_glow": 0.35,
    "mid_color": "#7dff5a",
    "shade": "#d6dcea",
    "props": props,
}
NL = chr(10)
rows = lambda items: "[" + NL + ("," + NL).join("  " + json.dumps(i) for i in items) + NL + " ]"
out = ["{"]
for k, v in ground.items():
    out.append(' %s: %s,' % (json.dumps(k), rows(v) if k == "props" else json.dumps(v)))
out[-1] = out[-1].rstrip(",")
out.append("}")
open(os.path.join(ROOT, "data", "grounds", "forest.json"), "w", encoding="utf-8", newline=NL).write(NL.join(out) + NL)
print("%d plants" % len(props))
