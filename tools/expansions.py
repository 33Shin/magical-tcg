"""The expansion list: which release every card belongs to, and its number in it.

data/expansions.json holds the releases in order, each with its id, name, code and its
cards (by card id) in collector-number order (number = place in the list, from 1). Every card in
data/cards must sit in exactly one expansion; the game reports a card that does not
at start-up (scripts/db.gd).

    python tools/expansions.py              check the list, rewrite docs/expansions.md
    python tools/expansions.py --seed       first run only: put every card in "core"
    python tools/expansions.py --add=ID     put cards that are in no expansion into
                                            expansion ID (made if missing), in
                                            catalogue order, then rewrite the doc

A new expansion: write its cards into data/cards (any file), then run --add with the
new id, and set its name and code in data/expansions.json.
"""
import glob
import json
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CARD_DIR = os.path.join(ROOT, "data", "cards")
EXP_FILE = os.path.join(ROOT, "data", "expansions.json")
DOC_FILE = os.path.join(ROOT, "docs", "expansions.md")

# Same order as DB.ELEM. Stone's id is "neutral".
ELEMS = ["ember", "tide", "grove", "storm", "void", "neutral", "native"]
ELEM_NAME = {"ember": "Ember", "tide": "Tide", "grove": "Grove", "storm": "Storm",
             "void": "Void", "neutral": "Stone", "native": "Native"}
STAGE_NAME = {0: "Base", 1: "Ascended", 2: "Exalted"}


def load_cards():
    cards = []
    for f in sorted(glob.glob(os.path.join(CARD_DIR, "*", "*.json"))):
        with open(f, encoding="utf-8") as fh:
            cards.extend(json.load(fh))
    return cards


def catalogue_order(cards):
    """Units by element, each Basic followed by what evolves from it; then Tactics
    (normal, then Divine); then Energy. Otherwise the order of the card files."""
    kids = {}
    for c in cards:
        if c.get("evolves"):
            kids.setdefault(c["evolves"], []).append(c)
    out = []

    def line(c):
        out.append(c)
        for k in kids.get(c["id"], []):
            line(k)

    units = [c for c in cards if c["type"] == "unit"]
    for e in ELEMS + sorted({c["elem"] for c in units} - set(ELEMS)):
        for c in units:
            if c["elem"] == e and not c.get("evolves"):
                line(c)
    # Evolutions whose Basic is in no file still get listed.
    seen = {id(c) for c in out}
    out += [c for c in units if id(c) not in seen]
    out += [c for c in cards if c["type"] == "tactic" and c.get("kind") != "divine"]
    out += [c for c in cards if c["type"] == "tactic" and c.get("kind") == "divine"]
    out += [c for c in cards if c["type"] == "energy"]
    seen = {id(c) for c in out}
    out += [c for c in cards if id(c) not in seen]
    return out


def read_exps():
    with open(EXP_FILE, encoding="utf-8") as fh:
        return json.load(fh)


def write_exps(exps):
    with open(EXP_FILE, "w", encoding="utf-8", newline="\n") as fh:
        json.dump(exps, fh, ensure_ascii=False, indent=1)
        fh.write("\n")


def check(exps, by_name):
    """Problems, as lines: cards listed twice or not existing, cards in no expansion."""
    bad, where = [], {}
    for x in exps:
        for n in x["cards"]:
            if n not in by_name:
                bad.append("%s lists %s, which is not a card" % (x["id"], n))
            if n in where:
                bad.append("%s is in both %s and %s" % (n, where[n], x["id"]))
            where[n] = x["id"]
    for n in by_name:
        if n not in where:
            bad.append("%s is in no expansion" % n)
    return bad


def kind(c):
    if c["type"] == "unit":
        return "Creature"
    if c["type"] == "tactic":
        return "Divine Tactic" if c.get("kind") == "divine" else "Tactic"
    return "Energy"


def write_doc(exps, by_name):
    L = ["# Expansions", "",
         "Every card by release, with its collector number. Generated from",
         "`data/expansions.json` by `python tools/expansions.py`: edit that file (or run",
         "the tool with `--add=ID`), not this one.", ""]
    for x in exps:
        cards = [by_name[n] for n in x["cards"] if n in by_name]
        units = [c for c in cards if c["type"] == "unit"]
        L.append("- **%s** (`%s`, %s): %d cards: %d creatures, %d tactics, %d energy"
                 % (x["name"], x["id"], x["code"], len(cards), len(units),
                    sum(c["type"] == "tactic" for c in cards),
                    sum(c["type"] == "energy" for c in cards)))
    for x in exps:
        total = len(x["cards"])
        L += ["", "## %s (%s)" % (x["name"], x["code"]), ""]
        if x.get("about"):
            L += [x["about"], ""]
        per = {}
        for n in x["cards"]:
            c = by_name.get(n)
            if c and c["type"] == "unit":
                per[c["elem"]] = per.get(c["elem"], 0) + 1
        if per:
            L += ["Creatures by element: " + ", ".join(
                "%s %d" % (ELEM_NAME.get(e, e), per[e]) for e in ELEMS + sorted(set(per) - set(ELEMS)) if e in per), ""]
        L += ["| No. | Card | Kind | Element | Stage | HP | Ascends from |",
              "|---|---|---|---|---|---|---|"]
        for i, n in enumerate(x["cards"], 1):
            c = by_name.get(n, {"type": "?", "name": n})
            unit = c["type"] == "unit"
            L.append("| %s %03d/%03d | %s | %s | %s | %s | %s | %s |" % (
                x["code"], i, total, c["name"].replace("|", "\\|"), kind(c),
                ELEM_NAME.get(c.get("elem", ""), c.get("elem", "")) if c["type"] != "tactic" else "",
                STAGE_NAME.get(c.get("stage", 0), "") if unit else "",
                c.get("hp", "") if unit else "", by_name.get(c.get("evolves", ""), {}).get("name", "")))
    with open(DOC_FILE, "w", encoding="utf-8", newline="\n") as fh:
        fh.write("\n".join(L) + "\n")


def main():
    cards = load_cards()
    by_name = {c["id"]: c for c in cards}
    args = sys.argv[1:]
    if "--seed" in args:
        if os.path.exists(EXP_FILE):
            sys.exit("%s already exists: use --add=ID for new cards" % EXP_FILE)
        write_exps([{"id": "core", "name": "Core Set", "code": "COR",
                     "about": "The first release: every card the game shipped with.",
                     "cards": [c["id"] for c in catalogue_order(cards)]}])
    exps = read_exps()
    add = [a.split("=", 1)[1] for a in args if a.startswith("--add=")]
    if add:
        listed = {n for x in exps for n in x["cards"]}
        new = [c["id"] for c in catalogue_order(cards) if c["id"] not in listed]
        x = next((x for x in exps if x["id"] == add[0]), None)
        if x is None:
            x = {"id": add[0], "name": add[0], "code": add[0][:3].upper(), "about": "", "cards": []}
            exps.append(x)
        x["cards"] += new
        write_exps(exps)
        print("Added %d cards to %s" % (len(new), add[0]))
    bad = check(exps, by_name)
    write_doc(exps, by_name)
    for b in bad:
        print("ERROR:", b)
    for x in exps:
        print("%s (%s): %d cards" % (x["name"], x["id"], len(x["cards"])))
    sys.exit(1 if bad else 0)


if __name__ == "__main__":
    main()
