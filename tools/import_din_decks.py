"""Add the Darkness Invasion deck lists (docs/darkness-invasion-decks.md) to
data/decklists.json as ready-made decks "din-deck-NNN".

    python tools/import_din_decks.py

Each card row names its collector number ("COR 001", "DIN 150"), which is the card's id;
the name in the row is checked against that card. Running it again replaces the decks it
added before.
"""
import glob
import json
import os
import re

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
os.chdir(ROOT)


def load(p):
    with open(p, encoding="utf-8") as f:
        return json.load(f)


cards = {c["id"]: c for f in glob.glob("data/cards/*/*.json") for c in load(f)}
text = open("docs/darkness-invasion-decks.md", encoding="utf-8").read()
body = text[text.index("## Deck lists"):]
decks = []
problems = []
for block in re.split(r"\n(?=### \d{3} · )", body)[1:]:
    head = re.match(r"### (\d{3}) · (.+)", block)
    num, name = head.group(1), head.group(2).strip()
    info = dict(re.findall(r"^\| (From|Played by|Elements) \| (.+?) \|$", block, re.M))
    about = " · ".join(x for x in (info.get("From"), info.get("Played by"), info.get("Elements")) if x)
    # A lesson block holds a second list: the practice opponent's deck.
    parts = block.split("**Practice opponent’s deck**")
    for i, part in enumerate(parts):
        counts = {}
        for qty, cname, code, n in re.findall(r"^\| (\d+) \| \[(.+?)\]\([^)]*\) \| (COR|DIN) (\d{3}) \|", part, re.M):
            cid = "%s-%s" % (code.lower(), n)
            c = cards.get(cid)
            if c is None:
                problems.append("%s %s: %s is not a card" % (num, name, cid))
                continue
            if c["name"].replace("’", "'") != cname.replace("’", "'"):
                problems.append("%s %s: %s is %s, the list says %s" % (num, name, cid, c["name"], cname))
            counts[cid] = counts.get(cid, 0) + int(qty)
        did = "din-deck-" + num + ("" if i == 0 else "-practice")
        dname = name if i == 0 else name + " · Practice Opponent"
        decks.append({"id": did, "name": dname, "about": about, "cards": counts})
        if sum(counts.values()) != 60:
            problems.append("%s %s: %d cards" % (did, dname, sum(counts.values())))
lists = [d for d in load("data/decklists.json") if not d["id"].startswith("din-deck-")]
lists += decks
with open("data/decklists.json", "w", encoding="utf-8", newline="\n") as f:
    json.dump(lists, f, ensure_ascii=False, indent=1)
    f.write("\n")
print("decks:", len(decks))
for p in problems:
    print("  " + p)
