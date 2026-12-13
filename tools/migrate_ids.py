"""One-off migration (2026-12-13): give every card an id and make every reference to a
card use it instead of the card's name.

    python tools/migrate_ids.py

- Core cards get "cor-NNN" (their collector number in data/expansions.json), lab cards
  "lab-<slug>". The id is the card's first field.
- `evolves` holds the id of the card it ascends from.
- `art` names the picture: "core/<file>" for art/cards/core/<file>.png (and its 16:10
  twin in art/cards_wide/core/). Cards that share a picture name the same file.
- The card files move to data/cards/core/, the art to art/cards/core/ and
  art/cards_wide/core/.
- data/decks.json, data/decklists.json, data/foils.json, data/expansions.json and the
  lab decks list ids.

Safe to run twice: a card that already has an id keeps it.
"""
import glob
import json
import os
import shutil
import subprocess

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
os.chdir(ROOT)


def slug(n):
    return n.lower().replace(" • ", "_").replace(" ", "_").replace("'", "").replace("’", "").replace(".", "")


def species(n):
    return n.split(" • ")[0]


def art_names(n):
    out = [n]
    parts = n.split(" • ")
    if len(parts) > 1 and parts[-1].startswith("Lv."):
        out.append(" • ".join(parts[:-1]))
    if species(n) not in out:
        out.append(species(n))
    return out


def load(p):
    with open(p, encoding="utf-8") as f:
        return json.load(f)


def save(p, data, indent=1):
    with open(p, "w", encoding="utf-8", newline="\n") as f:
        json.dump(data, f, ensure_ascii=False, indent=indent)
        f.write("\n")


def first(d, key, val):
    out = {key: val}
    out.update({k: v for k, v in d.items() if k != key})
    return out


def git_mv(a, b):
    os.makedirs(os.path.dirname(b), exist_ok=True)
    if subprocess.run(["git", "mv", "-k", a, b], capture_output=True).returncode != 0 or os.path.exists(a):
        shutil.move(a, b)


exp = load("data/expansions.json")
core = next(x for x in exp if x["id"] == "core")
files = sorted(glob.glob("data/cards/*.json"))
cards = {f: load(f) for f in files}
by_name = {c["name"]: c for lst in cards.values() for c in lst}
ids = {}
for i, n in enumerate(core["cards"]):
    ids[n] = by_name[n].get("id", "cor-%03d" % (i + 1)) if n in by_name else n
# Art: the file each card's picture is in today.
sq = {os.path.splitext(f)[0] for f in os.listdir("art/cards") if f.endswith((".png", ".jpg", ".webp"))}
for f, lst in cards.items():
    out = []
    for c in lst:
        if "id" not in c:
            c = first(c, "id", ids[c["name"]])
        if c.get("evolves") in ids:
            c["evolves"] = ids[c["evolves"]]
        if "art" not in c:
            stem = next((slug(n) for n in art_names(c["name"]) if slug(n) in sq), None)
            if stem:
                c["art"] = "core/" + stem
        out.append(c)
    cards[f] = out
os.makedirs("data/cards/core", exist_ok=True)
for f, lst in cards.items():
    dest = os.path.join("data/cards/core", os.path.basename(f))
    save(f, lst)
    git_mv(f, dest)
core["cards"] = [ids[n] for n in core["cards"]]
save("data/expansions.json", exp)

# Art into per-expansion folders. The .import files are Godot's and are made again.
for d in ("cards", "cards_wide"):
    for f in os.listdir("art/" + d):
        p = os.path.join("art", d, f)
        if os.path.isfile(p):
            if f.endswith(".import"):
                subprocess.run(["git", "rm", "-q", "--cached", p], capture_output=True)
                os.remove(p)
            else:
                git_mv(p, os.path.join("art", d, "core", f))


def to_id(n):
    if n not in ids and n not in ids.values():
        raise SystemExit("unknown card " + n)
    return ids.get(n, n)


def counts(d):
    return {to_id(k): v for k, v in d.items()}


decks = load("data/decks.json")
for e, sets in decks["sets"].items():
    for s in sets:
        for k in ("line3", "line2"):
            s[k] = [to_id(n) for n in s[k]]
        for k in ("solo", "prime", "field"):
            if k in s:
                s[k] = to_id(s[k])
decks["staples"] = counts(decks["staples"])
decks["extras"] = [to_id(n) for n in decks["extras"]]
decks["twin"] = to_id(decks["twin"])
save("data/decks.json", decks)

lists = load("data/decklists.json")
for d in lists:
    d["cards"] = counts(d["cards"])
    if "foils" in d:
        d["foils"] = counts(d["foils"])
save("data/decklists.json", lists)

foils = load("data/foils.json")
for r in foils:
    if "cards" in r:
        r["cards"] = [to_id(n) for n in r["cards"]]
with open("data/foils.json", "w", encoding="utf-8", newline="\n") as f:
    f.write("[\n" + ",\n".join("  " + json.dumps(r, ensure_ascii=False) for r in foils) + "\n]\n")

# The lab: plain test cards, ids "lab-<slug>".
lab_ids = {}
for p in sorted(glob.glob("data/lab/lab_*.json")):
    lst = load(p)
    out = []
    for c in lst:
        if "id" not in c:
            c = first(c, "id", "lab-" + slug(c["name"]).replace("lab_", "", 1))
        lab_ids[c["name"]] = c["id"]
        out.append(c)
    for c in out:
        if c.get("evolves") in lab_ids:
            c["evolves"] = lab_ids[c["evolves"]]
        elif c.get("evolves") in ids:
            c["evolves"] = ids[c["evolves"]]
    save(p, out)
ids.update(lab_ids)
labd = load("data/lab/decks.json")
for d in labd:
    d["cards"] = counts(d["cards"])
save("data/lab/decks.json", labd)
print("ids:", len(ids), "lab:", len(lab_ids))
