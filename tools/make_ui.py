"""Draw the menu screens' icons into art/ui: plain white shapes, which the screens tint.

    python tools/make_ui.py            every icon
    python tools/make_ui.py cond_burn  only the ones named

Each icon_<name>.png is 96x96, drawn four times larger and scaled down so its edges
are smooth. Everything else on those screens is drawn by scripts/ui_kit.gd and
shaders/ui_box.gdshader, not painted.
"""
import math, os, sys
from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "art", "ui")
S = 4
N = 96 * S
ON = 255


def canvas():
    im = Image.new("L", (N, N), 0)
    return im, ImageDraw.Draw(im)


def P(*pts):
    return [(x * S, y * S) for x, y in pts]


def line(d, pts, w, fill=ON):
    """A stroke with round ends and round corners."""
    pts = P(*pts)
    d.line(pts, fill=fill, width=int(w * S), joint="curve")
    r = w * S / 2
    for x, y in pts:
        d.ellipse([x - r, y - r, x + r, y + r], fill=fill)


def rrect(d, box, r, fill=ON, outline=None, w=0):
    x0, y0, x1, y1 = [v * S for v in box]
    d.rounded_rectangle([x0, y0, x1, y1], radius=r * S, fill=fill, outline=outline, width=int(w * S))


def save(im, name):
    a = im.resize((96, 96), Image.LANCZOS)
    out = Image.new("RGBA", (96, 96), (255, 255, 255, 0))
    out.putalpha(a)
    out.save(os.path.join(OUT, "icon_%s.png" % name))


def plus():
    im, d = canvas()
    line(d, [(48, 20), (48, 76)], 12)
    line(d, [(20, 48), (76, 48)], 12)
    save(im, "plus")


def search():
    im, d = canvas()
    d.ellipse(P((14, 14), (62, 62)), outline=ON, width=9 * S)
    line(d, [(60, 60), (80, 80)], 11)
    save(im, "search")


def trash():
    im, d = canvas()
    line(d, [(18, 28), (78, 28)], 8)
    line(d, [(38, 28), (40, 17), (56, 17), (58, 28)], 7)
    d.polygon(P((25, 36), (71, 36), (67, 80), (29, 80)), fill=ON)
    rrect(d, (27, 70, 69, 84), 6)
    for x in (39, 48, 57):
        line(d, [(x, 46), (x, 72)], 5, fill=0)
    save(im, "trash")


def copy():
    im, d = canvas()
    rrect(d, (16, 14, 60, 66), 8, fill=0, outline=ON, w=7)
    rrect(d, (30, 26, 80, 84), 9, fill=0, outline=0, w=0)
    rrect(d, (33, 29, 77, 81), 8, fill=ON)
    save(im, "copy")


def edit():
    im, d = canvas()
    # A pencil from the lower left up to the right.
    d.polygon(P((60, 14), (82, 36), (38, 80), (16, 58)), fill=ON)
    d.polygon(P((16, 58), (38, 80), (12, 84)), fill=ON)
    line(d, [(52, 26), (70, 44)], 5, fill=0)
    d.polygon(P((10, 86), (14, 70), (26, 82)), fill=ON)
    save(im, "edit")


def creature():
    im, d = canvas()
    for cx, cy, rx, ry in ((21, 44, 8.5, 11), (38, 27, 9, 12), (58, 27, 9, 12), (75, 44, 8.5, 11)):
        d.ellipse(P((cx - rx, cy - ry), (cx + rx, cy + ry)), fill=ON)
    d.ellipse(P((28, 46), (68, 82)), fill=ON)
    d.ellipse(P((22, 58), (48, 84)), fill=ON)
    d.ellipse(P((48, 58), (74, 84)), fill=ON)
    save(im, "creature")


def star(d, cx, cy, r, waist=0.3):
    pts = []
    for i in range(8):
        a = math.pi / 4 * i - math.pi / 2
        k = r if i % 2 == 0 else r * waist
        pts.append((cx + math.cos(a) * k, cy + math.sin(a) * k))
    d.polygon(P(*pts), fill=ON)


def tactic():
    im, d = canvas()
    star(d, 42, 52, 36)
    star(d, 76, 22, 16)
    save(im, "tactic")


def gear():
    im, d = canvas()
    # A shield.
    d.polygon(P((48, 10), (80, 21), (80, 46), (72, 66), (48, 86), (24, 66), (16, 46), (16, 21)), fill=ON)
    d.polygon(P((48, 22), (48, 72), (32, 59), (27, 45), (27, 29)), fill=0)
    save(im, "gear")


def field():
    im, d = canvas()
    d.polygon(P((6, 80), (36, 26), (52, 54), (62, 40), (90, 80)), fill=ON)
    d.polygon(P((36, 26), (45, 43), (38, 39), (33, 46), (27, 41)), fill=0)
    d.ellipse(P((62, 12), (82, 32)), fill=ON)
    save(im, "field")


def energy():
    im, d = canvas()
    d.polygon(P((48, 6), (76, 40), (48, 90), (20, 40)), fill=ON)
    line(d, [(20, 40), (48, 48), (76, 40)], 4, fill=0)
    line(d, [(48, 6), (48, 90)], 4, fill=0)
    save(im, "energy")


def back():
    """An arrow pointing left: the Back button in the top left corner of a screen."""
    im, d = canvas()
    line(d, [(78, 48), (22, 48)], 11)
    line(d, [(44, 24), (20, 48), (44, 72)], 11)
    save(im, "back")


def bez(p0, p1, p2, p3, n=24):
    """Points along a cubic curve, without its last one."""
    out = []
    for i in range(n):
        t = i / n
        u = 1 - t
        out.append((u ** 3 * p0[0] + 3 * u * u * t * p1[0] + 3 * u * t * t * p2[0] + t ** 3 * p3[0],
                    u ** 3 * p0[1] + 3 * u * u * t * p1[1] + 3 * u * t * t * p2[1] + t ** 3 * p3[1]))
    return out


def ashes():
    """A gravestone: the Ashes, the graveyard where spent and defeated cards go (a duelist's panel)."""
    im, d = canvas()
    # The stone: an arched slab.
    d.pieslice(P((22, 8), (74, 60)), 180, 360, fill=ON)
    d.rectangle(P((22, 34), (74, 76)), fill=ON)
    # A cross cut into it.
    line(d, [(48, 26), (48, 62)], 8, fill=0)
    line(d, [(36, 38), (60, 38)], 8, fill=0)
    # The ground it stands in.
    rrect(d, (10, 78, 86, 90), 6)
    save(im, "ashes")


def clock():
    """A clock face: the time left of a turn (a duelist's panel)."""
    im, d = canvas()
    d.ellipse(P((10, 10), (86, 86)), outline=ON, width=10 * S)
    line(d, [(48, 27), (48, 48), (62, 58)], 9)
    save(im, "clock")


def cond_poison():
    """A drop of venom with two bubbles rising off it: Poisoned (the card preview's
    Special Conditions frame)."""
    im, d = canvas()
    # The drop: a round foot drawn up into a point.
    d.ellipse(P((16, 40), (68, 92)), fill=ON)
    d.polygon(P((19, 56), (42, 6), (65, 56)), fill=ON)
    # A highlight cut into it.
    line(d, [(30, 64), (32, 76)], 6, fill=0)
    d.ellipse(P((66, 14), (86, 34)), outline=ON, width=6 * S)
    d.ellipse(P((76, 40), (88, 52)), fill=ON)
    save(im, "cond_poison")


def cond_burn():
    """A flame: Burned."""
    im, d = canvas()
    outer = bez((48, 92), (8, 88), (10, 54), (30, 30)) + bez((30, 30), (30, 46), (38, 50), (42, 40)) \
        + bez((42, 40), (40, 24), (50, 12), (56, 4)) + bez((56, 4), (58, 26), (88, 40), (82, 66)) \
        + bez((82, 66), (78, 86), (62, 92), (48, 92))
    d.polygon(P(*outer), fill=ON)
    inner = bez((48, 84), (30, 82), (30, 62), (44, 50)) + bez((44, 50), (44, 60), (52, 62), (56, 56)) \
        + bez((56, 56), (68, 66), (64, 84), (48, 84))
    d.polygon(P(*inner), fill=0)
    save(im, "cond_burn")


def cond_asleep():
    """A large Z and a small one: Asleep."""
    im, d = canvas()
    line(d, [(8, 46), (48, 46), (8, 88), (48, 88)], 10)
    line(d, [(60, 8), (88, 8), (60, 36), (88, 36)], 8)
    save(im, "cond_asleep")


def cond_paralyzed():
    """A lightning bolt: Paralyzed."""
    im, d = canvas()
    d.polygon(P((58, 4), (18, 54), (44, 54), (34, 92), (78, 38), (52, 38), (66, 4)), fill=ON)
    save(im, "cond_paralyzed")


def cond_confused():
    """A spiral: Confused."""
    im, d = canvas()
    pts = []
    for i in range(0, 200):
        t = i / 199.0
        a = t * 2.4 * 2 * math.pi
        r = 5 + t * 35
        pts.append((48 + r * math.cos(a), 48 + r * math.sin(a)))
    line(d, pts, 9)
    save(im, "cond_confused")


ALL = (plus, search, trash, copy, edit, creature, tactic, gear, field, energy, back, ashes, clock,
       cond_poison, cond_burn, cond_asleep, cond_paralyzed, cond_confused)
# Names on the command line draw only those (python tools/make_ui.py cond_burn).
want = sys.argv[1:]
for f in ALL:
    if not want or f.__name__ in want:
        f()
print("icons written to", OUT)
