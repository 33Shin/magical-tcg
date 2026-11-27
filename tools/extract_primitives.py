#!/usr/bin/env python3
"""Extract all primitive effect data from the original Game Boy Pokémon TCG dataset.

Source : D:/Projects/poke-tcg/data/cards.json (pret/poketcg reference data)
Output : data/primitives.json — a faithful catalog of every effect primitive the
         original data uses, with usage notes.

Every distinct value is collected exhaustively: a value appears in the output
if and only if it occurs in the source data. Primitive categories:

  attackFlags          distinct values in attacks[].flags[] (3 slots per attack)
  attackCategories     distinct values in attacks[].category
  attackEffects        distinct attacks[].effects symbols (the "NONE" sentinel is
                       counted separately as noneEffects, like null flag slots)
  cardEffectCommands   top-level effectCommands on Trainer and Energy cards
  healParams           distinct attacks[].healParam values
  animations           distinct attacks[].animation values
"""
import json
from pathlib import Path

SRC = Path(r"D:/Projects/poke-tcg/data/cards.json")
OUT = Path(__file__).resolve().parent.parent / "data" / "primitives.json"


def main():
    src = json.loads(SRC.read_text(encoding="utf-8"))
    cards = src["cards"]

    flags, categories = {}, {}
    atk_fx, card_fx = {}, {}
    heal_params, anims = {}, {}
    null_flag_slots = 0
    none_effects = 0
    types = {}

    for c in cards:
        types[c["type"]] = types.get(c["type"], 0) + 1
        if c["type"] == "pokemon":
            for a in c.get("attacks", []):
                for i, f in enumerate(a.get("flags") or []):
                    if f is None:
                        null_flag_slots += 1
                        continue
                    e = flags.setdefault(f, {"count": 0, "slots": set(), "examples": []})
                    e["count"] += 1
                    e["slots"].add(i)
                    if f != "NONE" and a.get("name") and len(e["examples"]) < 2:
                        e["examples"].append(f'{c["name"]} — {a["name"]}')
                if a.get("category"):
                    e = categories.setdefault(a["category"], {"count": 0, "examples": []})
                    e["count"] += 1
                    if len(e["examples"]) < 3:
                        e["examples"].append(f'{c["name"]} — {a.get("name") or "(power)"}')
                fx = a.get("effects")
                if fx == "NONE":
                    none_effects += 1
                elif fx:
                    e = atk_fx.setdefault(fx, {"count": 0, "usage": []})
                    e["count"] += 1
                    e["usage"].append({
                        "card": c["name"],
                        "attack": a.get("name"),
                        "damage": a.get("damage"),
                        "description": a.get("description") or "",
                        "flags": [f for f in (a.get("flags") or []) if f],
                        "category": a.get("category"),
                        "healParam": a.get("healParam"),
                    })
                if a.get("healParam"):
                    e = heal_params.setdefault(a["healParam"], {"count": 0, "examples": []})
                    e["count"] += 1
                    if len(e["examples"]) < 3:
                        e["examples"].append(f'{c["name"]} — {a.get("name") or "?"}')
                if a.get("animation"):
                    e = anims.setdefault(a["animation"], {"count": 0, "examples": []})
                    e["count"] += 1
                    if len(e["examples"]) < 3:
                        e["examples"].append(f'{c["name"]} — {a.get("name") or "?"}')
        elif c.get("effectCommands"):
            e = card_fx.setdefault(c["effectCommands"], {"count": 0, "cards": []})
            e["count"] += 1
            e["cards"].append({
                "card": c["name"],
                "type": c["type"],
                "description": c.get("description", ""),
            })

    out = {
        "source": {
            "file": str(SRC).replace("\\", "/"),
            "origin": src.get("source"),
            "cards": len(cards),
            "byType": types,
        },
        "notes": (
            "Faithful catalog of every effect primitive appearing in the original data. "
            "A primitive is any distinct value the game uses to describe card effects: "
            "attack flags (3 slots per attack), attack categories, per-attack effect-command "
            "symbols, card-level effect commands (Trainer/Energy), heal parameters, and "
            "attack animations. An entry exists here if and only if its value occurs in "
            "the source; `count` is occurrences across all cards. Two sentinel values are "
            "tracked as counters instead of keys: `nullFlagSlots` counts flag slots that "
            "are null in the source, and `noneEffects` counts attacks whose effects field "
            "is the literal sentinel \"NONE\" (meaning no special effect). Effect-command "
            "symbols ending in EffectCommands name a block of effect commands in the "
            "original binary."
        ),
        "nullFlagSlots": null_flag_slots,
        "noneEffects": none_effects,
        "attackFlags": {k: {"count": v["count"], "slots": sorted(v["slots"]), "examples": v["examples"]}
                        for k, v in sorted(flags.items())},
        "attackCategories": {k: {"count": v["count"], "examples": v["examples"]}
                             for k, v in sorted(categories.items())},
        "attackEffects": {k: v for k, v in sorted(atk_fx.items())},
        "cardEffectCommands": {k: v for k, v in sorted(card_fx.items())},
        "healParams": {k: {"count": v["count"], "examples": v["examples"]}
                       for k, v in sorted(heal_params.items())},
        "animations": {k: {"count": v["count"], "examples": v["examples"]}
                       for k, v in sorted(anims.items())},
    }

    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(json.dumps(out, indent=1, ensure_ascii=False) + "\n", encoding="utf-8")

    print(f"wrote {OUT}")
    print(f"  cards:            {len(cards)} {types}")
    print(f"  attackFlags:      {len(flags)} distinct (+{null_flag_slots} null slots)")
    print(f"  noneEffects:      {none_effects} attacks use the 'NONE' effects sentinel")
    print(f"  attackCategories: {len(categories)} distinct")
    print(f"  attackEffects:    {len(atk_fx)} distinct symbols")
    print(f"  cardEffectCommands:{len(card_fx)} distinct symbols")
    print(f"  healParams:       {len(heal_params)} distinct")
    print(f"  animations:       {len(anims)} distinct")


main()
