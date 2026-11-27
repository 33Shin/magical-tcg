"""Prompts for the card art (ChatGPT image generation).

Card art is square, six pictures to a 3x2 grid, each subject drawn large and filling
its cell. A card's art window is as wide as the card and as tall as its rules leave room
for; on nearly every card that is close to square, and where it is wider the picture
loses a little at the top and more at the bottom.

The exception is a creature with an Ability and two attacks: its window is about 16:9,
where a square picture would lose far too much. Those cards are listed in
WIDE and get a 16:9 picture of their own, which fills the window (scripts/card_face.gd
crops any picture to fit). Add a card to WIDE when its window comes out wider than
about 1.5.

Tried and dropped (2026-11): asking for a margin of plain backdrop around each subject
so that the crop never touches it. The figures came out small in a lot of flat colour
and the set looked weaker than this one.

How the art is made:
  1. START A NEW CHAT FOR EVERY IMAGE. A chat that has already made an image drifts:
     later images lose quality and turn grainy. Never ask for "another one in the same
     style" in the same chat. Each prompt printed here is complete on its own.
  2. Paste the prompt for one grid, wait for the image (about a minute), save it as
     art/sheets/grid_NN.png (art/sheets/wide.png for the wide one) straight away.
  3. Check it:  python tools/art_check.py art/sheets/grid_NN.png
                python tools/art_check.py --grid 1x2 art/sheets/wide.png
  4. Slice it:  python tools/slice_grid.py art/sheets/grid_NN.png 3 2 art/cards $(python tools/art_prompts.py NN names)
                python tools/slice_grid.py --aspect 16:9 art/sheets/wide.png 1 2 art/cards $(python tools/art_prompts.py wide names)
     Slice the wide one last: it replaces the square pictures of the WIDE cards.

The pictures are listed from the card pool (see "the cards" below): one for each
creature whatever its level, one for each Alternate printing, one for each other card.
Grid numbers stay the same until cards are added to or removed from data/cards.

usage: python tools/art_prompts.py            list the grids and which are done
       python tools/art_prompts.py todo       list only the grids with pictures missing
       python tools/art_prompts.py <n>        print the prompt for grid n (1-based)
       python tools/art_prompts.py <n> names  print the file names grid n is sliced into
       python tools/art_prompts.py wide [names]   the same for the 16:9 pictures
"""
import glob, json, os, re, sys

# Pictures to a grid.
PER_GRID = 6

# Cards whose art window is wide (an Ability and two attacks): they get a 16:9 picture.
WIDE = []

LOOK = (
    "Style: polished anime-style fantasy illustration. Bold clean dark outlines of even "
    "weight, flat cel shading with crisp hard-edged shadow shapes, vibrant saturated colours, "
    "ornate and charming costume and prop design with brass gears, small lanterns, leaves and "
    "gems as accents, expressive anime faces. Background of each cell: a simple flat stylized "
    "backdrop in one or two colours that suit the subject, with only a few large simple "
    "shapes, so the subject stands out. All surfaces are spotless smooth flat colour: no "
    "stains, no scratches, no weathering, no speckles. NOT photorealistic, NOT painterly, no grit, no dirt, "
    "no grain, no noise, no rough textures, no muddy colours. Absolutely no text, letters, "
    "numbers, card frames or watermarks anywhere. "
)

STYLE = (
    "Create one image in 3:2 landscape format: a grid of six square illustrations, 3 columns "
    "by 2 rows, every cell exactly the same size, separated by thin black lines. "
    + LOOK +
    "Each cell shows one subject, large and "
    "centred, fully inside its cell: the whole head and face always visible with clear "
    "space above it, nothing important cut off by the cell edge. "
    "{who}The cells, left to right, top row first, then the bottom row:" + chr(10)
)

# The 16:9 pictures. The cells of this grid are three times as wide as tall and are
# trimmed at the sides when sliced, so the subject has to keep to the middle.
STYLE_WIDE = (
    "Create one image in 3:2 landscape format: {n} very wide panoramic illustrations stacked "
    "one above the other, each as wide as the whole image and exactly the same height, "
    "separated by a thin black line. "
    + LOOK +
    "Composition of each cell, which matters a great deal because each picture is later "
    "cropped to its middle: one wide scene with one subject, exactly centred. The whole "
    "subject, with its whole head and face and anything it holds, stays inside the middle "
    "third of the cell's width. The left third and the right third of the cell show only "
    "the backdrop continuing, with nothing important in them and no second subject. The "
    "subject fits the cell's height completely, from the top of its head, hat, horns or "
    "antlers down to its feet, with a little backdrop above and below: nothing is cut off "
    "by the cell edge, so draw the figure small enough to fit. "
    "{who}The cells, from the top:" + chr(10)
)

# Added for the grids of characters and creatures, and the wide one.
COOL = (
    "Character direction: the characters and creatures must look cool, proud and heroic "
    "rather than frightening: confident poses, standing tall with head held high, the "
    "small ones cute and eager, the strongest ones with a glowing aura of their element "
    "behind them. Only a creature whose cell says it is deadly or fearsome may look menacing. "
)

# ── the cards ────────────────────────────────────────────────────────────────
# The list of pictures is read from the card pool (data/cards/*.json), so it follows the
# cards. Every level of a creature shares one picture ("Spark Kit • Lv. 12" and "• Lv. 16"
# both use spark_kit.png); an Alternate printing has its own. The game looks for a card's
# picture the same way (DB.art_names in scripts/db.gd).
#
# What a picture shows is written here from the card's name, element, stage and flavour
# text. To describe one by hand instead, add it to tools/art_subjects.json:
#     {"Crownfire Wyrm": "a vast crowned dragon coiled around a glowing kiln, ..."}

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ART = os.path.join(ROOT, "art", "cards")
BULLET = " • "

ELEM_LOOK = {
    "ember": "fire, forges and embers; warm reds and oranges",
    "tide": "water, sea and bells; blues and teals",
    "grove": "forest, leaves and roots; fresh greens",
    "storm": "lightning, wind and clouds; yellows and golds",
    "void": "shadow, stars and moonlight; violets",
    "neutral": "stone, brass and parchment; pale silver and cream",
}
FOLK = ["a fox", "an owl", "a cat", "a rabbit", "an otter", "a badger", "a raven", "a mouse", "a frog", "a hedgehog",
        "a deer", "a squirrel", "a lizard", "a wolf", "a heron", "a raccoon", "a bat", "a goat", "a tortoise"]
STAGE_LOOK = [
    "a small young creature, cute and eager",
    "a grown creature in its prime, confident",
    "a mighty fully-grown creature, grand and powerful",
]


def slug(n):
    """The file name of a card's picture; the same rule as DB.slug in scripts/db.gd."""
    return n.lower().replace(BULLET, "_").replace(" ", "_").replace("'", "").replace("’", "").replace(".", "")


def art_name(n):
    """The name a card's picture goes under: the card's name without its level."""
    return re.sub(" • Lv\\. \\d+$", "", n)


def load_cards():
    out = []
    for f in sorted(glob.glob(os.path.join(ROOT, "data", "cards", "*.json"))):
        out += json.load(open(f, encoding="utf-8"))
    return out


def load_subjects():
    p = os.path.join(ROOT, "tools", "art_subjects.json")
    return json.load(open(p, encoding="utf-8")) if os.path.exists(p) else {}


def describe(name, c):
    """What the picture of card `c` (art name `name`) shows."""
    look = ELEM_LOOK[c["elem"]]
    if c["type"] == "unit":
        who = "a legendary guardian beast, majestic" if " Prime" in name else STAGE_LOOK[min(int(c["stage"]), 2)]
        alt = " An alternate depiction: a different pose and setting from the usual one." if "Alternate" in name else ""
        # An Evolution must be the same kind of animal as the card it grows from; the
        # image model changes species along a line unless it is told not to.
        evo = (" It is the grown-up form of \"%s\" in the cell before it: clearly the very same kind of animal or being, "
               "with the same colours and markings, only older and grander." % c["evolves"].split(BULLET)[0]) if c.get("evolves") else ""
        return "\"%s\": %s, of the %s element (%s).%s Lore to draw from: %s%s" % (
            name.split(BULLET)[0], who, c["elem"], look, evo, c.get("text", "").strip(), alt)
    if c["type"] == "energy":
        return "\"%s\": one large faceted crystal glowing from within, floating over a simple backdrop, of the %s element (%s)" % (name, c["elem"], look)
    divine = " It is a divine working: radiant gold light and an air of great power." if c.get("kind") == "divine" else ""
    # Nobody in this world is human: every character is one of the animal folk.
    folk = FOLK[sum(ord(ch) for ch in name) % len(FOLK)]
    return ("\"%s\": a character, object or scene that brings the name of this spell card to life (if the name is a "
            "person's title, show that character). Any character shown is a magical animal-folk creature, here %s "
            "with a fully animal head, fur or feathers, dressed for the part: never a human, an elf or a human with animal ears.%s "
            "What the card does, for mood only: %s" % (name, folk, divine, c.get("text", "").strip()))


def pictures():
    """Every picture the card pool needs, in a fixed order: (art name, description, type)."""
    subjects = load_subjects()
    seen = {}
    for c in load_cards():
        n = art_name(c["name"])
        if n not in seen:
            seen[n] = (n, subjects.get(n) or describe(n, c), c["type"])
    order = {"unit": 0, "tactic": 1, "gear": 1, "field": 1, "energy": 2}
    return sorted(seen.values(), key=lambda p: order.get(p[2], 1))


# Pictures nobody uses, to fill the last grid up.
SPARE = [
    ("", "a lamplit wizard's workshop interior at night", ""),
    ("", "a lantern-lit cobbled street in the rain", ""),
    ("", "a harbour at dusk full of lanterns", ""),
    ("", "a ruined bell tower under a starry sky", ""),
    ("", "a mossy stone circle in a forest clearing", ""),
]

CARDS = pictures()
GRIDS = [CARDS[i:i + PER_GRID] for i in range(0, len(CARDS), PER_GRID)]
GRIDS[-1] += SPARE[:PER_GRID - len(GRIDS[-1])]
WIDE_CARDS = [c for c in CARDS if c[0] in WIDE]
assert len(WIDE_CARDS) == len(WIDE), "a card in WIDE is not in the card pool"


def has_art(name):
    return any(os.path.exists(os.path.join(ART, slug(name) + e)) for e in (".png", ".jpg", ".webp"))


def missing(g):
    return [c[0] for c in g if c[0] and not has_art(c[0])]


def cells(cards):
    return chr(10).join("%d. %s." % (k + 1, c[1][0].upper() + c[1][1:].rstrip(".")) for k, c in enumerate(cards))


def prompt(i):
    # Grids of creatures get the character direction.
    creatures = sum(1 for c in GRIDS[i] if c[2] == "unit") * 2 >= len(GRIDS[i])
    return STYLE.format(who=COOL if creatures else "") + cells(GRIDS[i])


def prompt_wide():
    return STYLE_WIDE.format(n={2: "two", 3: "three"}.get(len(WIDE_CARDS), str(len(WIDE_CARDS))), who=COOL) + cells(WIDE_CARDS)


def listing(only_todo):
    left = 0
    for i, g in enumerate(GRIDS):
        m = missing(g)
        left += len(m)
        if only_todo and not m:
            continue
        names = [c[0] for c in g if c[0]]
        state = "done" if not m else ("to do" if len(m) == len(names) else "%d of %d to do" % (len(m), len(names)))
        print("%3d  [%s]  %s" % (i + 1, state, ", ".join(names)))
    if WIDE_CARDS:
        print("wide", ", ".join(c[0] for c in WIDE_CARDS))
    total = len(CARDS)
    print("%d pictures in %d grids; %d done, %d to do" % (total, len(GRIDS), total - left, left))


if __name__ == "__main__":
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8")
    args = sys.argv[1:]
    if not args or args[0] == "todo":
        listing(bool(args))
    elif args[0] == "wide":
        print(" ".join(slug(c[0]) for c in WIDE_CARDS) if len(args) > 1 else prompt_wide())
    elif len(args) > 1:
        print(" ".join(slug(c[0]) for c in GRIDS[int(args[0]) - 1] if c[0]))
    else:
        print(prompt(int(args[0]) - 1))
