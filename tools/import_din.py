"""Import the Darkness Invasion cards (docs/darkness-invasion.cards.json) into the game.

    python tools/import_din.py

Writes data/cards/din/*.json (one file per element, plus tactics and crystals), adds the
set to data/expansions.json, and reports any attack, ability or tactic whose rules are
still not wired up.

Where each card's rules come from, first match wins:
  1. tools/din_fx/*.json: hand-written rules, keyed "NNN|<attack or ability name>" (an fx
     list for an attack, the ability's fields for an ability) or "NNN|tactic" (the tactic's
     fields besides id, name, type and text).
  2. FIX below: corrections of the source's effect notation.
  3. The Core card attack with the very same rules text (its fx and extra_cost).
  4. The source's effect notation, parsed ("`op` k=v, k=v; `op2` ...").
"""
import glob
import json
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
os.chdir(ROOT)
SRC = "docs/darkness-invasion.cards.json"
OUT = "data/cards/din"
FX_DIR = "tools/din_fx"

STAGE = {"base": 0, "ascended": 1, "exalted": 2}
CURLY = {"The Lantern Master's Way", "False Archivist's Revenge", "The Sexton's Spade",
         "Mira's Wayward Door", "Mira's Ledger"}
# Tactics that count as the turn's one Divine Tactic.
DIVINE = {192, 193, 196, 197, 200, 203, 204, 205, 207}

# Corrections of the source notation (the reading check of 2026-12-13; its to-do list is in git history).
FIX = {
    "001|Cast a Coal": {"extra_cost": {"energy": 1, "elem": "ember"}, "fx": []},
    "006|Festival Sparks": [{"op": "discard_self", "n": 1, "flip": "tails"}],
    "010|Kiln Shot": [{"op": "only_if_energy", "elem": "ember"}, {"op": "either", "heads": [{"op": "discard_self", "n": 1, "elem": "ember"}], "tails": [{"op": "fail"}]}],
    "014|Toy with the Flame": [{"op": "only_if_energy", "elem": "ember"}, {"op": "either", "heads": [{"op": "plus", "n": 20}, {"op": "discard_self", "n": 1, "elem": "ember"}]}],
    "043|Open the Inner Lantern": {"extra_cost": {"energy": 1}, "fx": [{"op": "draw", "n": 3, "may": True}]},
    "047|Brine of Unmaking": [{"op": "either", "heads": [{"op": "status", "s": "paralyzed"}], "tails": [{"op": "cooldown"}]}],
    "054|Mantid's Reaping": [{"op": "cooldown"}],
    "073|Tallow Grip": [{"op": "either", "heads": [{"op": "plus", "n": 20}, {"op": "status", "s": "paralyzed"}]}],
    "097|Ambush of Thunder": [{"op": "either", "heads": [{"op": "either", "heads": [{"op": "bench", "n": 20}], "tails": [{"op": "bench", "n": 10}]}]}],
    "125|Set the Enamel": [{"op": "harden", "n": 20}],
    "126|Cast the Knucklebone": [{"op": "either", "heads": [{"op": "plus", "n": 30}], "tails": [{"op": "snipe", "n": 10}]}],
    "138|Topple the Vault": [{"op": "either", "tails": [{"op": "plus", "n": 20}], "foe": True}],
    "154|Stamp the Flagstones": [{"op": "either", "heads": [{"op": "plus", "n": 10}], "tails": [{"op": "switch_foe"}]}],
    "162|Brocade Mantle": [{"op": "brace", "n": 10, "after": True}],
    "173|Fling the Toll Coin": [{"op": "snipe", "n": 20, "who": "any", "flip": "heads"}],
    "184|Rewrite the Vellum": [{"op": "reresist", "elem": "choose", "may": True}, {"op": "reweak", "elem": "choose"}],
    # "Damage done by attacks from the opposing Vanguard ... (before Weakness and Resistance)".
    "004|Wardhound’s Warning": [{"op": "brace", "n": 10, "from": "defender"}],
    "030|Wardhound’s Warning": [{"op": "brace", "n": 10, "from": "defender"}],
    "163|Wardhound’s Warning": [{"op": "brace", "n": 10, "from": "defender"}],
    "012|Cast a Coal": {"extra_cost": {"energy": 1, "elem": "ember"}, "fx": []},
    "016|Cast a Coal": {"extra_cost": {"energy": 1, "elem": "ember"}, "fx": []},
    "099|Empty the Stormvault": {"extra_cost": {"energy": "all"}, "fx": []},
    "028|Gathered Tide": [{"op": "charge", "mult": 3, "name": "Bell Mallet"}],
    "063|Center the Facet": [{"op": "charge", "mult": 2, "name": "Blackthorn Charge"}],
    "171|Climb the Spire": [{"op": "charge", "mult": 2, "name": "Impaler's Plunge"}],
    "091|Bead-String Spark": [{"op": "per_named", "n": 10, "name": "Sparkglass Bead", "who": "all"}],
    "085|Empty the Stormvault": [{"op": "discard_self", "n": 99}],
    "048|Sluice Bolt": [{"op": "extra_energy", "n": 10, "max": 2}],
    "016|Fetch from the Market": [{"op": "fetch", "what": "tactic", "flip": "heads"}],
    "188|Undertow Gale": [{"op": "flip_times", "n": 2, "each": 20}],
    "131|Unerring Dune Star": [{"op": "pierce"}],
}
SNIPE_ANY = {"078|Gloaming Flutter", "090|Lodestone Lance", "106|Vesper Ray", "123|Hand of the Unseen",
             "128|Rune-Charged Blow", "137|Tunnel Beneath the Court"}


def slug(n):
    s = n.lower().replace(" • ", "_").replace(" ", "_")
    for ch in "'’.!,":
        s = s.replace(ch, "")
    return s


def species(n):
    return n.split(" • ")[0]


def load(p):
    with open(p, encoding="utf-8") as f:
        return json.load(f)


def split_top(s, sep):
    out, depth, cur, q = [], 0, "", False
    for ch in s:
        if ch == '"':
            q = not q
        if not q:
            if ch in "[{":
                depth += 1
            elif ch in "]}":
                depth -= 1
        if ch == sep and depth == 0 and not q:
            out.append(cur)
            cur = ""
        else:
            cur += ch
    out.append(cur)
    return [x.strip() for x in out if x.strip()]


def value(v):
    v = v.strip()
    try:
        return json.loads(v)
    except ValueError:
        return v


def parse(notation):
    """`op` k=v, k=v; `op2` -> [{"op": .., k: v}, ...] (None if there is nothing to parse)."""
    notation = notation.replace("*new*:", "").strip()
    if not notation or "*new*" in notation:
        return None
    steps = []
    for part in split_top(notation, ";"):
        m = re.match(r"`(\w+)`\s*(.*)$", part)
        if not m:
            return None
        step = {"op": m.group(1)}
        for kv in split_top(m.group(2), ","):
            if "=" not in kv:
                return None
            k, v = kv.split("=", 1)
            step[k.strip()] = value(v)
        steps.append(step)
    return steps


def cost(c):
    out = []
    for k, n in c.items():
        out += ["any" if k == "raw" else k] * n
    return out


def main():
    src = load(SRC)
    core = [c for f in sorted(glob.glob("data/cards/core/*.json")) for c in load(f)]
    core_by_text = {}
    for c in core:
        for a in c.get("attacks", []):
            if a.get("text"):
                core_by_text.setdefault(a["text"].strip(), a)
    hand = {}
    for f in sorted(glob.glob(os.path.join(FX_DIR, "*.json"))):
        hand.update(load(f))
    names = {}
    for c in src:
        n = c["name"].replace("'", "’") if c["name"] in CURLY else c["name"]
        names[n] = "din-%s" % c["number"][:3]
    core_names = {c["name"]: c["id"] for c in core}
    todo, used = [], set()
    out = {}

    def rules(key, text, notation):
        if key in hand:
            used.add(key)
            return hand[key], "hand"
        if key in FIX:
            return FIX[key], "fix"
        if text and text.strip() in core_by_text and "*new*" in (notation or "*new*"):
            a = core_by_text[text.strip()]
            r = {"fx": a.get("fx", [])}
            if "extra_cost" in a:
                r["extra_cost"] = a["extra_cost"]
            return r, "core"
        p = parse(notation or "")
        if p is not None:
            for st in p:
                if key in SNIPE_ANY and st["op"] == "snipe":
                    st.pop("aim", None)
                    st["who"] = "any"
            return p, "parsed"
        if text and text.strip() in core_by_text:
            a = core_by_text[text.strip()]
            r = {"fx": a.get("fx", [])}
            if "extra_cost" in a:
                r["extra_cost"] = a["extra_cost"]
            return r, "core"
        m = re.search(r"Discard (an|1|all) (\w+ )?[Cc]rystals? bound to .+? (in order to use this attack|or this attack does nothing)", text or "")
        if m:
            ec = {"energy": "all" if m.group(1) == "all" else 1}
            if m.group(2) and m.group(2).strip().lower() in ("ember", "tide", "grove", "storm", "void", "stone"):
                e = m.group(2).strip().lower()
                ec["elem"] = "neutral" if e == "stone" else e
            return {"extra_cost": ec, "fx": []}, "text"
        return None, "todo"

    for c in src:
        num = c["number"][:3]
        n = c["name"].replace("'", "’") if c["name"] in CURLY else c["name"]
        card = {"id": "din-" + num, "name": n}
        kind = c["kind"]
        if kind == "creature":
            card.update({"type": "unit", "elem": c["element"] or "native", "stage": STAGE[c["stage"]], "hp": c["hp"],
                         "retreat": c.get("withdraw") or 0})
            if c.get("ascends_from"):
                frm = c["ascends_from"]
                ev = names.get(frm) or core_names.get(frm)
                if not ev:
                    pool = [(i, x) for x, i in names.items() if species(x) == frm] + \
                           [(i, x) for x, i in core_names.items() if species(x) == frm]
                    ev = sorted(pool)[0][0] if pool else None
                if not ev:
                    sys.exit("%s ascends from %s: no such card" % (n, frm))
                card["evolves"] = ev
            card["weak"] = c.get("weakness") or ""
            card["resist"] = c.get("resistance") or ""
            if "Prime" in n:
                card["prize"] = 2
            for ab in c.get("abilities", []):
                key = "%s|%s" % (num, ab["name"])
                r, how = rules(key, ab["text"], ab.get("effect", ""))
                if how == "hand":
                    card["ability"] = dict({"name": ab["name"]}, **r, text=ab["text"])
                elif r is not None and isinstance(r, list) and len(r) == 1:
                    st = dict(r[0])
                    op = st.pop("op")
                    card["ability"] = dict({"name": ab["name"], "kind": "active", "op": op}, **st, text=ab["text"])
                else:
                    todo.append(key)
                    card["ability"] = {"name": ab["name"], "kind": "passive", "op": "none", "text": ab["text"]}
            card["attacks"] = []
            for a in c.get("attacks", []):
                key = "%s|%s" % (num, a["name"])
                dmg = 0 if a["damage"] in ("—", "") else int(a["damage"])
                atk = {"name": a["name"], "cost": cost(a["cost"]), "dmg": dmg}
                r, how = rules(key, a["text"], a.get("effect", ""))
                if r is None:
                    if a["text"]:
                        todo.append(key)
                    r = []
                if isinstance(r, dict):
                    if r.get("extra_cost"):
                        atk["extra_cost"] = r["extra_cost"]
                    if r.get("fx"):
                        atk["fx"] = r["fx"]
                elif r:
                    atk["fx"] = r
                atk["text"] = a["text"]
                card["attacks"].append(atk)
            card["text"] = c.get("flavor") or ""
        elif kind == "tactic":
            card["type"] = "tactic"
            card["kind"] = "divine" if int(num) in DIVINE else "normal"
            key = num + "|tactic"
            if key in hand:
                used.add(key)
                card.update(hand[key])
            else:
                p = parse(c.get("effect", ""))
                if p and len(p) == 1:
                    st = p[0]
                    card["fx"] = st.pop("op")
                    if st.get("flip") == "heads":
                        st["flip"] = True
                    card.update(st)
                else:
                    todo.append(key)
                    card["fx"] = "none"
            card["text"] = c["text"]
        elif kind == "geode":
            card["type"] = "energy"
            card["elem"] = "native"
            card["provides"] = ["wild"] if num == "210" else ["any"]
            key = num + "|tactic"
            if key in hand:
                used.add(key)
                card.update(hand[key])
            elif num != "208" and num != "209":
                todo.append(key)
            card["text"] = c["text"]
        card["art"] = "din/" + slug(n)
        for ext in (".png", ".jpg"):
            if os.path.exists("art/cards/" + card["art"] + ext):
                break
        else:
            print("no art for", n, card["art"])
        group = card.get("elem", "") if card["type"] == "unit" else ("tactics" if card["type"] == "tactic" else "crystals")
        out.setdefault(group, []).append(card)

    os.makedirs(OUT, exist_ok=True)
    for f in glob.glob(OUT + "/*.json"):
        os.remove(f)
    for g, cards in out.items():
        with open("%s/din_%s.json" % (OUT, g), "w", encoding="utf-8", newline="\n") as f:
            json.dump(cards, f, ensure_ascii=False, indent=1)
            f.write("\n")
    exp = load("data/expansions.json")
    exp = [x for x in exp if x["id"] != "din"]
    exp.append({"id": "din", "name": "Darkness Invasion", "code": "DIN",
                "about": "The second release: the Umbra breaks into the Lantern Courts, and Dark creatures walk the bridges.",
                "cards": ["din-%s" % c["number"][:3] for c in src]})
    with open("data/expansions.json", "w", encoding="utf-8", newline="\n") as f:
        json.dump(exp, f, ensure_ascii=False, indent=1)
        f.write("\n")
    print("cards:", sum(len(v) for v in out.values()), "files:", len(out))
    print("not wired up yet (%d):" % len(todo))
    for k in todo:
        print("  " + k)
    for k in sorted(set(hand) - used):
        print("unused hand rule:", k)


main()
