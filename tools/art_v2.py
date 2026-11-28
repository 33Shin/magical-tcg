"""The card pictures in the style of tools/art_lines.json (see its 'about').

  python tools/art_v2.py                 the sheets and what is on them
  python tools/art_v2.py <n>             the prompt of sheet n
  python tools/art_v2.py <n> names       the file names of sheet n's cells, for slice_grid.py
  python tools/art_v2.py cells <card>... the prompt of a repair sheet of the named cards
"""
import json, os, sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DATA = json.load(open(os.path.join(ROOT, "tools", "art_lines.json"), encoding="utf-8"))

BODY = {
    "paws": "Anatomy: exactly four legs, two front and two hind, each ending in a paw, and exactly one tail unless the cell says otherwise.",
    "cat1": "Anatomy: exactly four legs ending in paws, and exactly ONE tail, the one described; no second tail and no separate lightning bolt or flame beside it.",
    "hooves": "Anatomy: exactly four long legs, two front and two hind, each ending in a hoof, all four clearly drawn, and exactly one tail.",
    "claws4": "Anatomy: a long lizard-like body with exactly four sturdy legs, two at the shoulders and two at the hips, each ending in a clawed foot, all four clearly drawn and standing on the ground; no wings, no other limbs, exactly one tail.",
    "bird": "Anatomy: exactly two wings, two legs with clawed feet, one head and one tail.",
    "bat": "Anatomy: exactly two wings that are also its arms, two small hind feet, one head.",
    "biped": "Anatomy: exactly two arms and two legs.",
    "snake": "Anatomy: a single unbroken snake body with no legs, in one simple curve that never crosses itself.",
    "fish": "Anatomy: a fish-like body with fins and exactly one tail, no legs.",
    "flippers": "Anatomy: exactly four flippers, two front and two hind, no legs.",
    "hippocampus": "Anatomy: exactly two forelegs, no hind legs, and one long fish tail in a simple curve.",
    "jelly": "Anatomy: one bell with tendrils hanging below it.",
    "crab": "Anatomy: a round shell, exactly two claws and eight small legs.",
    "octopus": "Anatomy: one domed head and curling arms, no legs.",
    "insect": "Anatomy: exactly six legs (the front pair may be the arms described), one pair of antennae.",
    "wyvern": "Anatomy: exactly two wings that are also its arms, two hind legs, one long head.",
    "ghost": "Anatomy: a floating figure with a head, two arms and no legs, its body trailing away below.",
    "snail": "Anatomy: one soft body with a spiral shell on its back and two eye stalks, no legs.",
    "dragon4": "Anatomy: a dragon with exactly four sturdy legs, two at the shoulders and two at the hips, each ending in a clawed foot, exactly two wings growing from its back behind the shoulders, one head on one long neck and exactly one tail; the wings are separate from the legs.",
    "none": "",
    "mage": "Anatomy: a humanoid creature, never a human: it stands upright on exactly two legs, with exactly two arms ending in hands, and has the fully animal head of its kind (muzzle or beak, no human face, no human skin, no human hair), its fur, feathers or skin all over, and exactly one tail if its kind has one; no wings apart from feathers hanging from the arms.",
    "relic": "No creature in this cell: a magical relic, large and centred.",
}
PLACE = {"h": "its wild home: ", "r": "ancient ruins: ", "d": "a divine, heavenly state: ", "p": ""}


def cell_text(line, cell):
    name, body, subject, rest, back = cell
    kind, tint, scene = back.split("|")
    same = subject.startswith("=")
    subject = subject.lstrip("=")
    art = "" if subject.startswith(("a ", "an ", "one ", "two ")) else "the " if subject.startswith("same ") else "group of " and "a " if subject.startswith("group") else ("an " if subject[0] in "aeiou" else "a ")
    out = ("The same creature as the cell before it, now: " if same else "") + (art + subject).capitalize() if not same else "The same creature as the cell before it, now " + art + subject
    out += ". "
    if line["coat"]:
        out += "Colours: " + line["coat"] + ". "
    out += rest.rstrip(".") + ". "
    if kind == "d" and body != "relic":
        out += "Legendary: much larger and grander than the other cells, with a thin radiant halo ring behind its head. "
    if BODY[body]:
        out += BODY[body] + " "
    out += "Backdrop: %s, %s%s" % (tint, PLACE[kind], scene)
    return name, out


def sheets():
    """Lines packed six cells to a sheet, in order, never splitting a line."""
    out, cur = [], []
    pending = [l for l in DATA["lines"]]
    while pending:
        # the first line that still fits, so a short line can fill a gap
        for i, l in enumerate(pending):
            if len(cur) + len(l["cells"]) <= 6:
                cur += [cell_text(l, c) for c in l["cells"]]
                pending.pop(i)
                break
        else:
            out.append(cur)
            cur = []
            continue
        if len(cur) == 6:
            out.append(cur)
            cur = []
    if cur:
        out.append(cur)
    return out


def prompt(cells):
    cells = list(cells) + [("", "An empty cell: only a plain soft cream gradient, nothing else")] * (6 - len(cells))
    return DATA["style"] + " " + " ".join("(%d) %s." % (k + 1, c[1].rstrip(".")) for k, c in enumerate(cells))


def slug(n):
    return n.lower().replace(" • ", "_").replace(" ", "_").replace("'", "").replace("’", "").replace(".", "")


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    S = sheets()
    a = sys.argv[1:]
    if not a:
        for i, s in enumerate(S):
            print("%2d  %s" % (i + 1, ", ".join(c[0] for c in s)))
    elif a[0] == "cells":
        every = {c[0]: (l, c) for l in DATA["lines"] for c in l["cells"]}
        print(prompt([cell_text(*every[n]) for n in a[1:]]))
    elif len(a) > 1:
        print(" ".join(slug(c[0]) if c[0] else "_" for c in S[int(a[0]) - 1]))
    else:
        print(prompt(S[int(a[0]) - 1]))
