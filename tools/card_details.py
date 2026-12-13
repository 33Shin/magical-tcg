"""The full card list: every card with all its details, in collector-number order.

docs/expansions.md is the short list (one row a card). This writes the long one,
docs/card_details.md: each card's number, kind, element, stage, HP, Weakness,
Resistance, withdraw cost, Ability, attacks (cost, damage, text, effect steps),
Tactic effect and extra cost, foil finishes, picture and flavour text.

    python tools/card_details.py            rewrite docs/card_details.md

Run it again after changing data/cards, data/expansions.json or data/foils.json.
"""
import json
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from expansions import ELEM_NAME, ELEMS, STAGE_NAME, kind, load_cards, read_exps  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DOC_FILE = os.path.join(ROOT, "docs", "card_details.md")
FOIL_FILE = os.path.join(ROOT, "data", "foils.json")
ART_DIR = os.path.join(ROOT, "art", "cards")

# Finishes from the plainest up (scripts/foils.gd: FINISHES). A card with none is Common.
FINISH_ORDER = ["uncommon", "rare", "relic", "starfall", "phantom", "gilt", "sigil"]
ABILITY_TIMING = {"active": "Once a turn", "passive": "Always on", "enter": "On summon"}
TACTIC_KIND = {"normal": "Tactic", "divine": "Divine Tactic"}
WEAK_X = "×2"
RESIST_MINUS = "−20"
# Card fields shown in their own lines; anything else is listed under "Other data".
BY_ID = {}
SHOWN = {"id", "art", "name", "type", "elem", "stage", "hp", "retreat", "weak", "resist", "attacks",
         "evolves", "ability", "text", "kind", "fx", "cost", "provides"}


def art_file(c):
    """A card's picture under art/cards, from its `art` field ("core/kiln_newt.png")."""
    a = c.get("art", "")
    for ext in ("png", "jpg"):
        if a and os.path.exists(os.path.join(ART_DIR, "%s.%s" % (a, ext))):
            return "%s.%s" % (a, ext)
    return ""


def finishes(c, foils):
    got = set()
    for f in foils:
        if c["id"] in f.get("cards", []):
            got.add(f["finish"])
        w = f.get("where")
        if w and all(c.get(k) == v for k, v in w.items()):
            got.add(f["finish"])
    return [x for x in FINISH_ORDER if x in got] + sorted(got - set(FINISH_ORDER))


def elem(e):
    return ELEM_NAME.get(e, e) if e else ""


def aether(cost):
    """["ember", "ember", "any"] -> "2 Ember + 1 Raw"; [] -> "Free"."""
    if not cost:
        return "Free"
    order, count = [], {}
    for x in cost:
        name = "Raw" if x == "any" else elem(x)
        if name not in count:
            order.append(name)
        count[name] = count.get(name, 0) + 1
    return " + ".join("%d %s" % (count[n], n) for n in order)


def extra_cost(x, whose="this creature"):
    """An attack's or Tactic's extra price, in words."""
    if not x:
        return ""
    if not isinstance(x, dict):
        return str(x)
    bits = []
    if x.get("energy") == "all":
        bits.append("discard all %scrystals bound to %s" % (
            (elem(x["elem"]) + " ") if x.get("elem") else "", whose))
    elif x.get("energy"):
        bits.append("discard %d %scrystal%s bound to %s" % (
            x["energy"], (elem(x["elem"]) + " ") if x.get("elem") else "",
            "" if x["energy"] == 1 else "s", whose))
    if x.get("discard"):
        bits.append("discard %d other card%s from your hand" % (x["discard"], "" if x["discard"] == 1 else "s"))
    if x.get("return"):
        bits.append("shuffle %d other card%s from your hand into your deck" % (x["return"], "" if x["return"] == 1 else "s"))
    for k, v in x.items():
        if k not in ("energy", "elem", "discard", "return", "what"):
            bits.append("%s %s" % (k, v))
    return "; ".join(bits)


def step(d, skip=()):
    """{"op": "status", "s": "confused", "flip": "heads"} -> `status` s=confused, flip=heads."""
    op = d.get("op") or d.get("fx") or ""
    rest = ", ".join("%s=%s" % (k, json.dumps(v, ensure_ascii=False) if not isinstance(v, str) else v)
                     for k, v in d.items() if k not in ("op", "fx", "text", "name", "kind", "type") and k not in skip)
    return "`%s`%s" % (op, (" " + rest) if rest else "")


def esc(s):
    return s.replace("|", "\\|")


def card_block(no, c, foils):
    L = []
    t = c["type"]
    head = "### %s · %s" % (no, c["name"])
    L += [head, ""]
    art = art_file(c)

    # One summary line.
    if t == "unit":
        summary = "**Creature** · %s · %s · **%s HP**" % (
            elem(c.get("elem")), STAGE_NAME.get(c.get("stage", 0), "?"), c.get("hp", "?"))
    elif t == "tactic":
        summary = "**%s**" % TACTIC_KIND.get(c.get("kind", "normal"), kind(c))
    else:
        summary = "**Energy** · %s Crystal" % (elem(c.get("elem")) or "?")
    L += [summary, ""]

    rows = []
    if t == "unit":
        if c.get("evolves"):
            rows.append(("Ascends from", BY_ID.get(c["evolves"], {}).get("name", c["evolves"])))
        w, r = c.get("weak", ""), c.get("resist", "")
        rows.append(("Weakness", "%s (%s damage)" % (elem(w), WEAK_X) if w else "None"))
        rows.append(("Resistance", "%s (%s damage)" % (elem(r), RESIST_MINUS) if r else "None"))
        n = c.get("retreat", 0)
        rows.append(("Withdraw cost", "%d Raw Aether" % n if n else "Free"))
    if t == "energy":
        rows.append(("Provides", aether(c.get("provides") or [c.get("elem")])))
    if t == "tactic":
        if c.get("cost"):
            rows.append(("Extra cost", extra_cost(c["cost"], "1 of your creatures")))
        rows.append(("Effect", step(c, skip=("cost",))))
    fin = finishes(c, foils)
    rows.append(("Finishes", "Common" + "".join(", " + f.capitalize() for f in fin)))
    rows.append(("Picture", "`art/cards/%s`" % art if art else "none yet"))
    other = {k: v for k, v in c.items() if k not in SHOWN}
    if other and t != "tactic":
        rows.append(("Other data", ", ".join("%s=%s" % (k, v) for k, v in other.items())))

    L += ["| | |", "|---|---|"]
    L += ["| %s | %s |" % (k, esc(str(v))) for k, v in rows]
    L.append("")

    if t == "unit":
        a = c.get("ability")
        if a:
            timing = ABILITY_TIMING.get(a.get("kind"), a.get("kind", "?"))
            if a.get("kind") == "active" and a.get("repeat"):
                timing = "As often as you like"
            L += ["**Ability: %s** (%s)" % (a.get("name", "?"), timing), ""]
            if a.get("text"):
                L += ["> %s" % a["text"], ""]
            L += ["Effect: %s" % step(a), ""]
        atks = c.get("attacks", [])
        if atks:
            L += ["**Attacks**", "",
                  "| Attack | Cost | Damage | Text | Effect |",
                  "|---|---|---|---|---|"]
            for k in atks:
                dmg = k.get("dmg", 0)
                txt = k.get("text", "")
                if k.get("extra_cost") and not txt:
                    txt = (txt + " " if txt else "") + "*(Extra cost: %s.)*" % extra_cost(k["extra_cost"])
                fx = "; ".join(step(s) for s in k.get("fx", []))
                L.append("| **%s** | %s | %s | %s | %s |" % (
                    esc(k.get("name", "?")), aether(k.get("cost", [])), dmg if dmg else "—",
                    esc(txt) or "—", esc(fx) or "—"))
            L.append("")
        if c.get("text"):
            L += ["*%s*" % c["text"], ""]
    else:
        if c.get("text"):
            L += ["> %s" % c["text"], ""]
    if art:
        L += ['<img src="../art/cards/%s" width="160" alt="%s">' % (art, esc(c["name"])), ""]
    return L


def group_key(c):
    """(sort place, title): creatures by element in DB.ELEM order, then Tactics,
    Divine Tactics, Energy."""
    if c["type"] == "unit":
        e = c.get("elem", "")
        place = ELEMS.index(e) if e in ELEMS else len(ELEMS)
        return ("%02d %s" % (place, e), "%s creatures" % elem(e))
    if c["type"] == "tactic":
        return ("90", "Divine Tactics") if c.get("kind") == "divine" else ("80", "Tactics")
    return ("95", "Energy")


def main():
    cards = load_cards()
    by_name = {c["id"]: c for c in cards}
    BY_ID.update(by_name)
    exps = read_exps()
    with open(FOIL_FILE, encoding="utf-8") as fh:
        foils = json.load(fh)

    L = ["# Card details", "",
         "Every card with all its details, in collector-number order. Generated from",
         "`data/cards`, `data/expansions.json` and `data/foils.json` by",
         "`python tools/card_details.py`: edit those, not this file. The short list, one",
         "row a card, is [expansions.md](expansions.md).", "",
         "Weakness doubles damage (%s); Resistance takes %s off it. Raw Aether can be paid"
         % (WEAK_X, RESIST_MINUS),
         "with any Crystal. Stone's id in the data is `neutral`. Effect lines name the",
         "engine primitive and its numbers ([primitives.md](primitives.md)).", ""]

    total = sum(len(x["cards"]) for x in exps)
    L += ["%d cards." % total, ""]
    L += ["## Contents", ""]
    sections = []
    for x in exps:
        n = len(x["cards"])
        groups = {}  # title -> [(no, card)], cards in collector order
        for i, name in enumerate(x["cards"], 1):
            c = by_name.get(name)
            if c:
                groups.setdefault(group_key(c), []).append(("%s %03d/%03d" % (x["code"], i, n), c))
        for key in sorted(groups):
            sections.append(("%s — %s" % (x["name"], key[1]), groups[key]))
    for title, items in sections:
        anchor = title.lower().replace(" — ", "--").replace(" ", "-")
        L.append("- [%s](#%s) (%d)" % (title, anchor, len(items)))
    L.append("")
    for title, items in sections:
        L += ["## %s" % title, ""]
        for no, c in items:
            L += card_block(no, c, foils)
    with open(DOC_FILE, "w", encoding="utf-8", newline="\n") as fh:
        fh.write("\n".join(L).rstrip() + "\n")
    print("Wrote %s: %d cards, %d sections" % (os.path.relpath(DOC_FILE, ROOT), total, len(sections)))


if __name__ == "__main__":
    main()
