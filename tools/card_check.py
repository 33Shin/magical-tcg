# -*- coding: utf-8 -*-
"""
Validate every card in magical-tcg.

Mirrors the start-up checks the game itself makes (scripts/db.gd _load_cards /
_index / _load_decks and scripts/effects/effects.gd check()), and adds
per-type field validation that the game assumes:

  python tools/card_check.py        -> all of data/cards + data/lab + data/decks.json
  exit code 0 = pass, 1 = errors found (warnings do not fail the run)

Check groups
  load     every JSON file parses and holds a list of cards
  schema   each card has the fields its type needs, of the right kinds
  names    names are unique, evolves/evolve-targets exist
  effects  every effect a card names has a script in scripts/effects/
  decks    data/decks.json (and lab decks) only name cards that exist;
           each element set has its basic Energy; deck size is 60
  text     crystal extra-cost text names a creature that exists
  art      every card has a picture under art/cards (warning only)
"""
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
CARD_DIR = ROOT / "data" / "cards"
LAB_DIR = ROOT / "data" / "lab"
DECKS = ROOT / "data" / "decks.json"
ART_DIR = ROOT / "art" / "cards"
EFFECTS = ROOT / "scripts" / "effects"

ELEM = {"ember", "tide", "grove", "storm", "void", "neutral"}
# A creature may also be Native (no element: it pays Raw Aether), and so may Twin Geode, the
# Crystal that gives Raw Aether. Native is not an Aether, so it is never a cost, a provided
# Energy, a set or a Weakness.
UNIT_ELEM = ELEM | {"native"}
TYPES = {"unit", "energy", "tactic", "gear", "field"}
COST_SYM = ELEM | {"any"}
PROVIDES = ELEM | {"any", "wild"}
KINDS = {"normal", "divine"}
ABKINDS = {"active", "passive", "enter"}
STATUS = {"poison", "burn", "asleep", "paralyzed", "confused"}
# db.gd ENERGY map: the basic Energy name per element ("neutral" is Stone).
ENERGY = {"ember": "Ember Crystal", "tide": "Tide Crystal", "grove": "Grove Crystal",
          "storm": "Storm Crystal", "void": "Void Crystal", "neutral": "Stone Crystal"}

errors = []   # (group, message)
warnings = []


def err(group, msg):
    errors.append((group, msg))


def warn(group, msg):
    warnings.append((group, msg))


def num(v):
    """db.gd _ints(): a whole float counts as an int. Returns int or None."""
    if isinstance(v, int) and not isinstance(v, bool):
        return v
    if isinstance(v, float) and v.is_integer():
        return int(v)
    return None


def slug(n):
    """db.gd slug(): card name as a file name."""
    return (n.lower().replace(" \u2022 ", "_").replace(" ", "_")
            .replace("'", "").replace("\u2019", "").replace(".", ""))


def species(n):
    """db.gd species(): the name without its ' \u2022 Lv.' / ' \u2022 Echo' tag."""
    return n.split(" \u2022 ")[0]


def art_names(n):
    """db.gd art_names(): the file names a card's picture is looked for under."""
    out = [n]
    parts = n.split(" \u2022 ")
    if len(parts) > 1 and parts[-1].startswith("Lv."):
        out.append(" \u2022 ".join(parts[:-1]))
    if species(n) not in out:
        out.append(species(n))
    return out


def load_pool(files, label):
    cards = []
    for p in files:
        try:
            data = json.loads(p.read_text(encoding="utf-8"))
        except Exception as e:
            err("load", f"{label}/{p.name}: bad JSON ({e})")
            continue
        if not isinstance(data, list):
            err("load", f"{label}/{p.name}: must hold a list of cards")
            continue
        for c in data:
            if not isinstance(c, dict):
                err("load", f"{label}/{p.name}: a card must be an object: {c!r}")
                continue
            c["_file"] = f"{label}/{p.name}"
            cards.append(c)
    return cards


def check_common(c, pool_names):
    """Fields db.gd requires of every card, plus element/type validity."""
    f = c.get("_file")
    for k in ("name", "type"):
        if k not in c or not isinstance(c[k], str) or not c[k]:
            err("schema", f"{f}: card missing a usable {k!r}: {c!r}")
            return False
    if c["type"] not in TYPES:
        err("schema", f"{f}: {c['name']}: unknown type {c['type']!r}")
        return False
    # A Tactic is not a creature and has no element (db.gd gives it "").
    if c["type"] == "tactic":
        if "elem" in c:
            err("schema", f"{f}: {c['name']}: a Tactic has no element; drop elem {c['elem']!r}")
    # Twin Geode, the one Crystal that gives Raw Aether, is Native like the creatures
    # that pay with it; a basic Crystal is of an element.
    elif c.get("elem") not in (UNIT_ELEM if c["type"] == "unit" or "provides" in c else ELEM):
        err("schema", f"{f}: {c['name']}: unknown element {c.get('elem')!r}")
    if "text" not in c or not isinstance(c.get("text", ""), str):
        # Lab cards are bare mechanics tests and are expected to have no text
        # (db.gd defaults it to "").
        if not str(c.get("_file", "")).startswith("data/lab"):
            warn("schema", f"{f}: {c['name']}: missing/invalid text (game defaults it to \"\")")
    return True


def check_unit(c, pool_names, pool_species):
    f = c.get("_file")
    n = c["name"]
    stage = c.get("stage", 0)
    if num(stage) is None or not 0 <= num(stage) <= 2:
        err("schema", f"{f}: {n}: stage must be 0, 1 or 2 (got {stage!r})")
    evo = c.get("evolves")
    if num(stage) and num(stage) > 0:
        if not evo:
            err("names", f"{f}: {n}: stage {num(stage)} but no `evolves` (db.gd _index)")
        elif evo not in pool_names and evo not in pool_species:
            err("names", f"{f}: {n}: evolves from {evo!r}, which does not exist (db.gd _index)")
    hp = num(c.get("hp"))
    if hp is None or hp <= 0:
        err("schema", f"{f}: {n}: hp must be a positive whole number (got {c.get('hp')!r})")
    ret = num(c.get("retreat"))
    if ret is None or ret < 0:
        err("schema", f"{f}: {n}: retreat must be a non-negative whole number (got {c.get('retreat')!r})")
    for k in ("weak", "resist"):
        v = c.get(k, "")
        if v not in ELEM | {"", None}:
            err("schema", f"{f}: {n}: {k} {v!r} is not an element")
    attacks = c.get("attacks")
    if not isinstance(attacks, list) or not attacks:
        err("schema", f"{f}: {n}: a unit needs at least one attack")
        attacks = []
    seen_atk = set()
    for a in attacks:
        an = a.get("name")
        if not isinstance(an, str) or not an:
            err("schema", f"{f}: {n}: an attack without a name: {a!r}")
            continue
        if an in seen_atk:
            err("schema", f"{f}: {n}: two attacks are both named {an!r}")
        seen_atk.add(an)
        cost = a.get("cost")
        if not isinstance(cost, list) or not all(s in COST_SYM for s in cost):
            err("schema", f"{f}: {n} / {an}: cost must list elements or 'any' (got {cost!r})")
        dmg = num(a.get("dmg"))
        if dmg is None or dmg < 0:
            err("schema", f"{f}: {n} / {an}: dmg must be a whole number of 0 or more (got {a.get('dmg')!r})")
        ec = a.get("extra_cost")
        if ec is not None:
            # Shapes in the pool: {elem, energy:int} (discard N of that element),
            # {energy:int} (discard N of any crystal) or {energy:"all"} (discard all).
            ok = (isinstance(ec, dict)
                  and (num(ec.get("energy")) is not None or ec.get("energy") == "all")
                  and ec.get("elem") in ELEM | {None})
            if not ok:
                err("schema", f"{f}: {n} / {an}: extra_cost must be {{elem?, energy}} "
                              f"with energy a whole number or 'all' (got {ec!r})")
            else:
                text = a.get("text", "")
                # The discard-cost text names the creature the crystals come off of;
                # that creature has to exist (it is usually this card itself).
                m = re.search(r"bound to (.+?) in order to use this attack", text)
                if not m:
                    # lab cards are bare mechanics tests, no card-text contract
                    if not str(f).startswith("data/lab"):
                        warn("text", f"{f}: {n} / {an}: extra cost but text lacks the discard clause")
                else:
                    ref = m.group(1)
                    if ref not in pool_names and ref not in pool_species \
                            and species(ref) not in pool_species:
                        err("text", f"{f}: {n} / {an}: text discards crystals from {ref!r}, which is not a card")
                    # element in the cost must match the element named in the text;
                    # the display name is the first word of the element's Crystal name
                    # ("void" prints as "Void" Crystal, "neutral" as "Stone").
                    if ec.get("elem"):
                        disp = ENERGY[ec["elem"]].split(" ")[0]
                        if f"{disp} Crystal" not in text:
                            warn("text", f"{f}: {n} / {an}: extra_cost elem {ec['elem']} but text "
                                          f"names no {disp} Crystal")
        for op in a.get("fx", []) or []:
            if not isinstance(op, dict) or not isinstance(op.get("op"), str):
                err("schema", f"{f}: {n} / {an}: an fx op needs an `op` name (got {op!r})")
                continue
            need("attack", op["op"], f, n)
            for side in ("heads", "tails"):  # the steps of an `either` coin
                for sub in op.get(side, []) or []:
                    if isinstance(sub, dict) and isinstance(sub.get("op"), str):
                        need("attack", sub["op"], f, n)
    ab = c.get("ability")
    if isinstance(ab, dict):
        if ab.get("kind") not in ABKINDS:
            err("schema", f"{f}: {n}: ability kind {ab.get('kind')!r} must be active, passive or enter")
        if not isinstance(ab.get("op"), str):
            err("schema", f"{f}: {n}: ability needs an `op` effect name")
        else:
            folder = "passive" if ab.get("kind") == "passive" else "ability"
            need(folder, ab["op"], f, n)
        if ab.get("elem") is not None and ab["elem"] not in ELEM:
            err("schema", f"{f}: {n}: ability elem {ab['elem']!r} is not an element")
        if not isinstance(ab.get("name"), str) or not ab["name"]:
            err("schema", f"{f}: {n}: ability needs a name")
    pz = c.get("prize")
    if pz is not None and (num(pz) is None or num(pz) < 1):
        err("schema", f"{f}: {n}: prize must be a whole number of 1 or more (got {pz!r})")


def check_energy(c, pool_names):
    f = c.get("_file")
    prov = c.get("provides")
    if prov is not None and (not isinstance(prov, list) or not all(p in PROVIDES for p in prov)):
        err("schema", f"{f}: {c['name']}: provides must list elements or any/wild (got {prov!r})")


def check_tactic(c, pool_names):
    f = c.get("_file")
    n = c["name"]
    if c.get("kind") not in KINDS:
        err("schema", f"{f}: {n}: tactic kind {c.get('kind')!r} must be normal or divine")
    if not isinstance(c.get("fx"), str):
        err("schema", f"{f}: {n}: tactic needs an `fx` effect name")
    else:
        need("tactic", c["fx"], f, n)
    if "n" in c and num(c["n"]) is None:
        err("schema", f"{f}: {n}: n must be a whole number (got {c['n']!r})")


def check_gear(c):
    f = c.get("_file")
    n = c["name"]
    if not isinstance(c.get("op"), str):
        err("schema", f"{f}: {n}: gear needs an `op` passive effect name")
    else:
        need("passive", c["op"], f, n)


def check_field(c):
    f = c.get("_file")
    n = c["name"]
    if not isinstance(c.get("op"), str):
        err("schema", f"{f}: {n}: field needs an `op` field effect name")
    else:
        need("field", c["op"], f, n)


# effect-script existence, the same rule as Effects.check() in effects.gd
_eff_cache = {}


def need(folder, op, f, n):
    key = f"{folder}/{op}"
    if key not in _eff_cache:
        _eff_cache[key] = (EFFECTS / folder / f"{op}.gd").exists()
    if not _eff_cache[key]:
        err("effects", f"{f}: {n} uses effect {key}, which has no script (Effects.check)")


def check_cards(cards, pool_names, pool_species):
    for c in cards:
        if not check_common(c, pool_names):
            continue
        t = c["type"]
        if t == "unit":
            check_unit(c, pool_names, pool_species)
        elif t == "energy":
            check_energy(c, pool_names)
        elif t == "tactic":
            check_tactic(c, pool_names)
        elif t == "gear":
            check_gear(c)
        elif t == "field":
            check_field(c)


def check_lab_decks(deck_path, pool_names, label):
    """data/lab/decks.json: a list of {id, name, about, cards: {name: count}} used by
    tools/lab_run.py with --lab. Lab decks are small test decks, not 60-card decks."""
    try:
        d = json.loads(deck_path.read_text(encoding="utf-8"))
    except Exception as e:
        err("load", f"{label}: bad JSON ({e})")
        return
    if not isinstance(d, list):
        err("decks", f"{label}: must hold a list of lab decks")
        return
    ids = set()
    for deck in d:
        if not isinstance(deck, dict) or not isinstance(deck.get("id"), str):
            err("decks", f"{label}: every lab deck needs an id: {deck!r}")
            continue
        if deck["id"] in ids:
            err("decks", f"{label}: two lab decks have id {deck['id']!r}")
        ids.add(deck["id"])
        cards = deck.get("cards")
        if not isinstance(cards, dict) or not cards:
            err("decks", f"{label}: {deck['id']}: needs a non-empty cards map")
            continue
        for name, count in cards.items():
            if name not in pool_names:
                err("decks", f"{label}: {deck['id']}: names {name!r}, which is not a card")
            if num(count) is None or num(count) < 1:
                err("decks", f"{label}: {deck['id']}: {name!r} count must be a whole number >= 1 (got {count!r})")


def check_decks(deck_path, pool_names, label):
    """data/decks.json: sets/staples/extras/extra_n/twin, the shape db.gd _load_decks
    reads. Every card it names must exist; each element set needs its basic Energy."""
    try:
        d = json.loads(deck_path.read_text(encoding="utf-8"))
    except Exception as e:
        err("load", f"{label}: bad JSON ({e})")
        return
    if not isinstance(d, dict):
        err("decks", f"{label}: must hold sets, staples, extras and extra_n")
        return
    names = []
    fields = 0
    for e, sets in d.get("sets", {}).items():
        if e not in ELEM:
            err("decks", f"{label}: set element {e!r} is not an element")
            continue
        for s in sets:
            for k in ("line3", "line2"):
                v = s.get(k)
                if not isinstance(v, list) or not all(isinstance(x, str) for x in v):
                    err("decks", f"{label}: {e} set has a missing/bad {k}")
            for k in ("solo", "prime"):
                if not isinstance(s.get(k), str) or not s[k]:
                    err("decks", f"{label}: {e} set has a missing {k}")
            core = (list(s.get("line3", [])) + list(s.get("line2", []))
                    + [s.get("solo"), s.get("prime")])
            if s.get("field"):
                core.append(s["field"])
                fields += 1
            names.extend([x for x in core if x])
    names += list(d.get("staples", {}).keys())
    names += list(d.get("extras", []))
    if d.get("twin"):
        names.append(d["twin"])
    for n in names:
        if n not in pool_names:
            err("decks", f"{label}: names {n!r}, which is not a card (db.gd _load_decks)")
    for e in d.get("sets", {}):
        if e in ELEM and ENERGY[e] not in pool_names:
            err("decks", f"{label}: element {e} has no basic Energy card {ENERGY[e]!r}")
    # db.gd deck(): two element sets (21 cards each, +1 if the set has a Field),
    # the staples, extra_n of the extras and twin_n of the twin Energy = 60.
    size = 42 + 2 * fields + sum(d.get("staples", {}).values()) \
        + d.get("extra_n", 0) + d.get("twin_n", 0)
    if size != 60:
        warn("decks", f"{label}: deck size is {size}, not the documented 60")


def check_art(cards):
    have = {p.stem for p in ART_DIR.glob("*.png")}
    used = set()
    for c in cards:
        n = c.get("name", "")
        hits = [slug(x) for x in art_names(n) if slug(x) in have]
        used.update(hits)
        if not hits:
            warn("art", f"{c.get('_file')}: {n}: no picture in art/cards (looked for "
                        f"{[slug(x) for x in art_names(n)]})")
    for stem in sorted(have - used):
        warn("art", f"art/cards/{stem}.png is not used by any card")


def main():
    card_files = sorted(CARD_DIR.glob("*.json"))
    lab_files = sorted(p for p in LAB_DIR.glob("*.json") if p.name != "decks.json") \
        if LAB_DIR.exists() else []
    pool = load_pool(card_files, "data/cards")
    lab = load_pool(lab_files, "data/lab") if lab_files else []
    all_cards = pool + lab
    pool_names = {c["name"] for c in all_cards if isinstance(c.get("name"), str)}
    pool_species = {species(n) for n in pool_names}

    # unique names across the whole pool (db.gd _index reports the second one)
    seen = set()
    for c in all_cards:
        n = c.get("name")
        if isinstance(n, str):
            if n in seen:
                err("names", f"{c.get('_file')}: two cards are named {n!r} (db.gd _index)")
            seen.add(n)

    check_cards(pool, pool_names, pool_species)
    check_cards(lab, pool_names, pool_species)
    check_decks(DECKS, pool_names, "data/decks.json")
    lab_decks = LAB_DIR / "decks.json"
    if lab_decks.exists():
        check_lab_decks(lab_decks, pool_names, "data/lab/decks.json")
    check_art(pool)

    # report
    print(f"cards: {len(pool)} in data/cards, {len(lab)} in data/lab, "
          f"{len(card_files)} files + {len(lab_files)} lab files")
    for group in ("load", "schema", "names", "effects", "decks", "text", "art"):
        hits = [m for g, m in errors if g == group] + [m for g, m in warnings if g == group]
        if not hits:
            continue
        e = [m for g, m in errors if g == group]
        w = [m for g, m in warnings if g == group]
        print(f"\n== {group}: {len(e)} error(s), {len(w)} warning(s)")
        for m in e[:40]:
            print("  ERROR  " + m)
        if len(e) > 40:
            print(f"  ... and {len(e) - 40} more")
        for m in w[:12]:
            print("  warn   " + m)
        if len(w) > 12:
            print(f"  ... and {len(w) - 12} more")
    if not errors and not warnings:
        print("\nall checks passed")
    print(f"\n{len(errors)} error(s), {len(warnings)} warning(s)")
    sys.exit(1 if errors else 0)


if __name__ == "__main__":
    main()
