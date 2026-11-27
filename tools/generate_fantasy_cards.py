#!/usr/bin/env python3
"""Regenerate the fantasy card pool from fantasy-cards.md and fantasy-decks.md.

  python tools/generate_fantasy_cards.py

What it does
  1. fantasy-cards.md (228 cards)  ->  data/cards/fantasy_*.json (7 files)
  2. fantasy-decks.md  (50 decks)  ->  data/decklists.json
  3. rebuilds the auto-deck config  ->  data/decks.json
  4. deletes the old guild card files (data/cards/guild_*.json)

Effect mapping
  Attack / ability / support text is mapped to engine primitives by the
  MAPPING tables below (keyed on the printed effect text, with the card's
  own name normalised to {self}). Text that needs a not-yet-written
  primitive is mapped to the PROPOSED op name from docs/missing_primitives.txt
  and listed in the run report; Effects.check() will flag those cards at
  start-up. The `NEW_OPS` set below is what the verifier treats as
  "known-but-missing" rather than a typo.

Element mapping (book -> engine, see db.gd ELEM):
  Grove -> grove   Ember -> ember   Tide -> tide   Storm -> storm
  Veil  -> void    Stone -> neutral (Stone is the colourless element)
  Prism -> "any" in costs, neutral on card `elem`
"""
import json
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
CARDS_MD = ROOT / "fantasy-cards.md"
DECKS_MD = ROOT / "fantasy-decks.md"
CARDS_DIR = ROOT / "data" / "cards"
EFFECTS_DIR = ROOT / "scripts" / "effects"

# ---------------------------------------------------------------- elements --

ELEM = {
    "Grove": "grove", "Ember": "ember", "Tide": "tide", "Storm": "storm",
    "Veil": "void", "Stone": "neutral", "Prism": "neutral",
}
# costs: a "Prism" cost crystal is a crystal of any element -> engine "any"
COST_ELEM = dict(ELEM)
COST_ELEM["Prism"] = "any"

WEAK_WORD = {"Ember": "ember", "Grove": "grove", "Tide": "tide",
             "Storm": "storm", "Veil": "void", "Stone": "neutral"}
RES_WORD = {"Ember": "ember", "Grove": "grove", "Tide": "tide",
            "Storm": "storm", "Veil": "void", "Stone": "neutral"}
STATUS_WORD = {"Poisoned": "poison", "Burned": "burn", "Asleep": "asleep",
               "Paralyzed": "paralyzed", "Confused": "confused"}


def canon(s):
    """Apostrophe-normalise a lookup string (the book mixes ' and ')."""
    return (s or "").replace("\u2019", "'")

# engine element -> book crystal card name
BASIC_ENERGY_BY_ENGINE = {v: k + " Crystal" for k, v in
                          {"Grove": "grove", "Ember": "ember", "Tide": "tide",
                           "Storm": "storm", "Veil": "void", "Stone": "neutral"}.items()}

# ---------------------------------------------------------------- parsing ---

def parse_cards(path):
    lines = path.read_text(encoding="utf-8").splitlines()
    blocks, cur = [], None
    for l in lines:
        m = re.match(r"^## (.+)$", l)
        if m:
            if cur:
                blocks.append(cur)
            cur = {"title": m.group(1).strip(), "lines": []}
        elif cur is not None:
            cur["lines"].append(l)
    if cur:
        blocks.append(cur)

    cards = []
    for b in blocks:
        d = {"name": b["title"], "props": {}, "sections": []}
        sec = None
        for l in b["lines"]:
            s = l.strip()
            if not s or s.startswith("<a id") or s.startswith("|---"):
                continue
            if s.startswith("|"):
                parts = [p.strip() for p in s.strip("|").split("|")]
                if len(parts) >= 2 and parts[0] not in ("Property",) and parts[1]:
                    d["props"][parts[0]] = parts[1]
                continue
            if s.startswith("> "):
                d["flavor"] = s[2:].strip()
                continue
            if s.startswith("### "):
                sec = {"name": s[4:].strip(), "head": "", "text": ""}
                d["sections"].append(sec)
                continue
            m = re.match(r"^\*\*(Crystal|Summon|Support)\*\* · (.+?) · ([^·]+)$", s)
            if m:
                d["kind"] = m.group(1)
                d["sets"] = m.group(2).strip()
                d["rarity"] = m.group(3).strip()
                continue
            if sec is not None:
                if s.startswith("**Attack") or s.startswith("**Ability"):
                    sec["head"] = s
                elif sec["head"]:
                    sec["text"] = (sec["text"] + " " + s).strip()
                elif not s.startswith("**"):
                    sec["text"] = s
        if d["kind"] in ("Support", "Crystal"):
            prose = " ".join(
                l.strip() for l in b["lines"]
                if l.strip() and not l.strip().startswith(("|", "##", "###", "<a id", "**", ">"))
            )
            d["prose"] = prose
        cards.append(d)
    return cards

# ------------------------------------------------------------- mapping -----

# Proposed op names from docs/missing_primitives.txt (NOT yet implemented).
NEW_OPS = {
    # B. still-missing attack steps / systems
    "plus",             # B2  flat +n damage step
    "per_foe_bench_flip",  # B3
    "reattach_random",  # B5
    "attach_from_deck", # B6
    "fill_bench",       # B7
    "scoop_foe_cond",   # B8
    "replace_self",     # B9
    "foe_unit_shuffle", # B10
    "ban_tactics",      # B11
    "unwritten",        # B12
    "halve_turn",       # B13
    # C. still-missing passive / ability ops
    "dodge_any",        # C1
    "attune",           # active attune (Kiln Consecration); passive attune exists
    "shift_elem",       # C3
    "spent_permanent",  # C5
    "enter_draw_energy",# C6
    "peek",             # C7
    "face_up",          # C8
    # D. support-card concepts
    "token_summon",     # D1
    "expiring_gear",    # D2
    "broker",           # D5
    # A. attack extra-cost system: carried as the attack key "extra_cost"
}

def S(op, **kw):  # one fx step
    d = {"op": op}
    d.update(kw)
    return d

# (attack name, normalised printed text) -> list of fx steps.
# {self} is replaced by the card's name when the card is built.
ATTACK_MAP = {
    # --- healing the attacker ------------------------------------------------
    ("Taproot Tithe",
     "Unless all damage from this attack is prevented, you may remove 1 damage counter from {self}."):
        [S("heal_self", n=10, if_dealt=True)],
    ("Empty the Wellspring",
     "Remove a number of damage counters from {self} equal to half the damage done to the "
     "Defending summon (after applying Weakness and Resistance) (rounded up to the nearest 10). "
     "If {self} has fewer damage counters than that, remove all of them."):
        [S("drain", half=True)],
    ("Drink the Wellspring",
     "Remove a number of damage counters from {self} equal to half the damage done to the "
     "Defending summon (after applying Weakness and Resistance) (rounded up to the nearest 10). "
     "If {self} has fewer damage counters than that, remove all of them."):
        [S("drain", half=True)],
    ("Crimson Tithe",
     "Remove a number of damage counters from {self} equal to the damage done to the Defending "
     "summon (after applying Weakness and Resistance). If {self} has fewer damage counters than "
     "that, remove all of them."):
        [S("drain")],
    ("Reckon the Scars",
     "Does 10 damage plus 10 more damage for each damage counter on {self}."):
        [S("per_damage", n=10)],
    ("Curtain of Mica",
     "Whenever an attack does damage to {self} (after applying Weakness and Resistance) during "
     "your opponent's next turn, that attack only does half the damage to {self} (rounded down "
     "to the nearest 10). (Any other effects of attacks still happen.)"):
        [S("halve_turn")],
    ("Lamplighter’s Salve",
     "Remove 1 damage counter from {self}."):
        [S("heal_self", n=10)],
    ("Reverie at Low Tide",
     "Flip a coin. If heads, remove a damage counter from {self}. This attack can't be used if "
     "{self} has no damage counters on it."):
        [S("heal_self", n=10, flip=True, only_if_damaged=True)],  # B14

    # --- statuses on the defender ---------------------------------------------
    ("Widow’s Pollen", "The Defending summon is now Poisoned."):
        [S("status", s="poison")],
    ("Widow’s Pollen", "Flip a coin. If heads, the Defending summon is now Poisoned."):
        [S("status", s="poison", flip="heads")],
    ("Belladonna Thorn", "Flip a coin. If heads, the Defending summon is now Poisoned."):
        [S("status", s="poison", flip="heads")],
    ("Distillate of Nightshade", "Flip a coin. If heads, the Defending summon is now Poisoned."):
        [S("status", s="poison", flip="heads")],
    ("Adder’s Seal", "The Defending summon is now Poisoned."):
        [S("status", s="poison")],
    ("Nightshade Lash", "The Defending summon is now Poisoned."):
        [S("status", s="poison")],
    ("Veilthread Prick", "The Defending summon is now Poisoned."):
        [S("status", s="poison")],
    ("Venom of the Thorn Throne",
     "The Defending summon is now Poisoned. It now takes 20 Poison damage instead of 10 after "
     "each player's turn (even if it was already Poisoned)."):
        [S("status", s="poison", n=20)],
    ("Sootfall", "Flip a coin. If heads, the Defending summon is now Poisoned."):
        [S("status", s="poison", flip="heads")],
    ("Black Chalice", "Flip a coin. If heads, the Defending summon is now Poisoned."):
        [S("status", s="poison", flip="heads")],
    ("Gossamer Binding", "Flip a coin. If heads, the Defending summon is now Paralyzed."):
        [S("status", s="paralyzed", flip="heads")],
    ("Stilling Pollen", "Flip a coin. If heads, the Defending summon is now Paralyzed."):
        [S("status", s="paralyzed", flip="heads")],
    ("Coil of Silk", "Flip a coin. If heads, the Defending summon is now Paralyzed."):
        [S("status", s="paralyzed", flip="heads")],
    ("Gilded Fetters", "Flip a coin. If heads, the Defending summon is now Paralyzed."):
        [S("status", s="paralyzed", flip="heads")],
    ("Blacksmith’s Clasp", "Flip a coin. If heads, the Defending summon is now Paralyzed."):
        [S("status", s="paralyzed", flip="heads")],
    ("Pearl Snare", "Flip a coin. If heads, the Defending summon is now Paralyzed."):
        [S("status", s="paralyzed", flip="heads")],
    ("Violet Interdict", "Flip a coin. If heads, the Defending summon is now Paralyzed."):
        [S("status", s="paralyzed", flip="heads")],
    ("Glacier Needle", "Flip a coin. If heads, the Defending summon is now Paralyzed."):
        [S("status", s="paralyzed", flip="heads")],
    ("Seal the Gate", "Flip a coin. If heads, the Defending summon is now Paralyzed. If tails, "
     "this attack does nothing (not even damage)."):
        [S("either",
           heads=[S("status", s="paralyzed")],
           tails=[S("flip_fail")])],
    ("Rimebound Breath", "Flip a coin. If heads, the Defending summon is now Paralyzed."):
        [S("status", s="paralyzed", flip="heads")],
    ("Blue Arc Binding", "Flip a coin. If heads, the Defending summon is now Paralyzed."):
        [S("status", s="paralyzed", flip="heads")],
    ("Lanternbolt", "Flip a coin. If heads, the Defending summon is now Paralyzed."):
        [S("status", s="paralyzed", flip="heads")],
    ("Numbing Quill", "Flip a coin. If heads, the Defending summon is now Paralyzed."):
        [S("status", s="paralyzed", flip="heads")],
    ("Rampart Fall", "Flip a coin. If heads, the Defending summon is now Paralyzed."):
        [S("status", s="paralyzed", flip="heads")],
    ("Ribbonjaw Snare", "Flip a coin. If heads, the Defending summon is now Paralyzed."):
        [S("status", s="paralyzed", flip="heads")],
    ("Belfry Dissonance", "Flip a coin. If heads, the Defending summon is now Confused."):
        [S("status", s="confused", flip="heads")],
    ("Prismatic Discord", "Flip a coin. If heads, the Defending summon is now Confused."):
        [S("status", s="confused", flip="heads")],
    ("Dust of Deep Sleep", "The Defending summon is now Asleep."):
        [S("status", s="asleep")],
    ("Evensong", "The Defending summon is now Asleep."):
        [S("status", s="asleep")],
    ("Swing the Dreamweight", "The Defending summon is now Asleep."):
        [S("status", s="asleep")],
    ("The Unlit Stair", "The Defending summon is now Asleep."):
        [S("status", s="asleep")],
    ("Chapel Refrain", "Flip a coin. If heads, the Defending summon is now Asleep."):
        [S("status", s="asleep", flip="heads")],
    ("Somnolent Incense", "Flip a coin. If heads, the Defending summon is now Asleep."):
        [S("status", s="asleep", flip="heads")],
    ("Censer Miasma",
     "Flip a coin. If heads, the Defending summon is now Poisoned; if tails, it is now Confused."):
        [S("status_either", heads="poison", tails="confused")],
    ("Poisoner’s Pigment",
     "Flip a coin. If heads, the Defending summon is now Confused and Poisoned."):
        [S("either",
           heads=[S("status", s="confused"), S("status", s="poison")],
           tails=[])],
    ("Reek of the Black Chapel",
     "Both the Defending summon and {self} are now Confused (after doing damage)."):
        [S("status", s="confused"), S("status", s="confused", who="self")],
    ("Shatter the Clapper",
     "Flip a coin. If tails, {self} is now Confused (after doing damage)."):
        [S("either", heads=[], tails=[S("status", s="confused", who="self")])],
    ("Ruinous Procession",
     "Does 20 damage plus 10 more damage for each damage counter on {self}. Flip a coin. If "
     "tails, {self} is now Confused (after doing damage)."):
        [S("per_damage", n=10),
         S("either", heads=[], tails=[S("status", s="confused", who="self")])],

    # --- coin-multiplied damage -------------------------------------------------
    ("Silverclaw Flurry", "Flip 3 coins. This attack does 10 damage times the number of heads."):
        [S("flip_times", n=3, each=10)],
    ("Silverclaw Flurry", "Flip 3 coins. This attack does 20 damage times the number of heads."):
        [S("flip_times", n=3, each=20)],
    ("Paired Thorn Lances", "Flip 2 coins. This attack does 30 damage times the number of heads."):
        [S("flip_times", n=2, each=30)],
    ("Twin Heel Sigil", "Flip 2 coins. This attack does 30 damage times the number of heads."):
        [S("flip_times", n=2, each=30)],
    ("Thorn Battery", "Flip 2 coins. This attack does 30 damage times the number of heads."):
        [S("flip_times", n=2, each=30)],
    ("Twofold Rebuke", "Flip 2 coins. This attack does 30 damage times the number of heads."):
        [S("flip_times", n=2, each=30)],
    ("Twofold Rebuke", "Flip 2 coins. This attack does 10 damage times the number of heads."):
        [S("flip_times", n=2, each=10)],
    ("Twinquill Runner", "Briar Onslaught",):  # placeholder, replaced below
        None,
    ("Briar Onslaught", "Flip 2 coins. This attack does 10 damage times the number of heads."):
        [S("flip_times", n=2, each=10)],
    ("Great Bell Stroke", "Flip 2 coins. This attack does 30 damage times the number of heads."):
        [S("flip_times", n=2, each=30)],
    ("Great Bell Stroke", "Flip 2 coins. This attack does 40 damage times the number of heads."):
        [S("flip_times", n=2, each=40)],
    ("Barbed Constellation", "Flip 4 coins. This attack does 20 damage times the number of heads."):
        [S("flip_times", n=4, each=20)],
    ("Cinder Sarabande", "Flip 8 coins. This attack does 10 damage times the number of heads."):
        [S("flip_times", n=8, each=10)],
    ("Meteor Knuckles", "Flip 4 coins. This attack does 20 damage times the number of heads."):
        [S("flip_times", n=4, each=20)],
    ("Returning Tusk", "Flip 2 coins. This attack does 30 damage times the number of heads."):
        [S("flip_times", n=2, each=30)],
    ("Burst of the Acorn Council",
     "Flip a number of coins equal to the number of crystals attached to {self}. This attack "
     "does 20 damage times the number of heads."):
        [S("flip_times", n="attached", each=20)],
    ("Cairnfall", "Flip a coin until you get tails. This attack does 10 damage times the number "
     "of heads."):
        [S("flip_until", each=10)],
    ("Pulse of the Veil",
     "Does 10 damage times the number of crystal cards attached to the Defending summon."):
        [S("per_foe_energy", n=10)],
    ("Weight of the Unseen",
     "Does 10 damage plus 10 more damage for each crystal card attached to the Defending summon."):
        [S("per_foe_energy", n=10)],
    ("Count the Silent Bells",
     "Does 10 damage plus 10 more damage for each damage counter on the Defending summon."):
        [S("per_foe_damage", n=10)],
    ("Count the Silent Bells",
     "Does 20 damage plus 10 more damage for each damage counter on the Defending summon."):
        [S("per_foe_damage", n=10)],
    ("Oath of the Thorn King",
     "Does 20 damage plus 20 more damage for each King of the Thorn March you have in play."):
        [S("per_named", name="King of the Thorn March", n=20)],
    ("Choir of the Benches",
     "Does 10 damage plus 10 more damage for each of your Benched summons."):
        [S("per_bench", n=10)],

    # --- "plus" coin branches (heads: +n; tails: nothing or self-damage) ----------
    ("Lanternflash Lunge",
     "Flip a coin. If heads, this attack does 10 damage plus 20 more damage; if tails, this "
     "attack does 10 damage."):
        [S("either", heads=[S("plus", n=20)], tails=[])],
    ("Ring the Flagstones",
     "Flip a coin. If heads, this attack does 20 damage plus 10 more damage; if tails, this "
     "attack does 20 damage."):
        [S("either", heads=[S("plus", n=10)], tails=[])],
    ("Rattle the Chains",
     "Flip a coin. If heads, this attack does 30 damage plus 10 more damage; if tails, this "
     "attack does 30 damage and {self} does 10 damage to itself."):
        [S("either", heads=[S("plus", n=10)], tails=[S("recoil", n=10)])],
    ("Cloudsmith’s Fist",
     "Flip a coin. If heads, this attack does 30 damage plus 10 more damage; if tails, this "
     "attack does 30 damage and {self} does 10 damage to itself."):
        [S("either", heads=[S("plus", n=10)], tails=[S("recoil", n=10)])],

    # --- energy counting (crystals attached but not spent) ------------------------
    ("Sluice Bolt", "Does 10 damage plus 10 more damage for each Tide crystal attached "
     "to {self} but not used to pay for this attack's crystal cost. You can't add more than "
     "20 damage in this way."):
        [S("extra_energy", n=10, elem="tide", max=2)],
    ("Sluice Bolt", "Does 30 damage plus 10 more damage for each Tide crystal attached to {self} "
     "but not used to pay for this attack's crystal cost. You can't add more than 20 damage in "
     "this way."):
        [S("extra_energy", n=10, elem="tide", max=2)],
    ("Sluice Bolt", "Does 20 damage plus 10 more damage for each Tide crystal attached to {self} "
     "but not used to pay for this attack's crystal cost. You can't add more than 20 damage in "
     "this way."):
        [S("extra_energy", n=10, elem="tide", max=2)],

    # --- self damage ------------------------------------------------------------
    ("Topple the Standard", "{self} does 30 damage to itself."):
        [S("recoil", n=30)],
    ("Oathbreaker’s Hold", "{self} does 20 damage to itself."):
        [S("recoil", n=20)],
    ("Breach the Battlement", "{self} does 20 damage to itself."):
        [S("recoil", n=20)],
    ("Breach the Battlement", "{self} does 80 damage to itself."):
        [S("recoil", n=80)],
    ("Distill the Shards",
     "Put up to 2 crystal cards from your discard pile into your hand. {self} does 10 damage to "
     "itself."):
        [S("salvage", n=2, what="anyenergy"), S("recoil", n=10)],

    # --- bench sweeps -----------------------------------------------------------
    ("Shatter the Vessel",
     "Does 10 damage to each summon on each player's Bench. (Don't apply Weakness and "
     "Resistance for Benched summons.) {self} does 60 damage to itself."):
        [S("bench", n=10, who="all"), S("recoil", n=60)],
    ("Shatter the Vessel",
     "Does 10 damage to each summon on each player's Bench. (Don't apply Weakness and "
     "Resistance for Benched summons.) {self} does 40 damage to itself."):
        [S("bench", n=10, who="all"), S("recoil", n=40)],
    ("Shatter the Vessel",
     "Does 20 damage to each summon on each player's Bench. (Don't apply Weakness and "
     "Resistance for Benched summons.) {self} does 80 damage to itself."):
        [S("bench", n=20, who="all"), S("recoil", n=80)],
    ("Shatter the Vessel",
     "Does 20 damage to each summon on each player's Bench. (Don't apply Weakness and "
     "Resistance for Benched summons.) {self} does 100 damage to itself."):
        [S("bench", n=20, who="all"), S("recoil", n=100)],
    ("Break the Keystone",
     "Does 10 damage to each of your own Benched summons. (Don't apply Weakness and Resistance "
     "for Benched summons.)"):
        [S("bench", n=10, who="own")],
    ("Ribbon Across the Hall",
     "If your opponent has any Benched summons, choose 1 of them and this attack does 20 damage "
     "to it. (Don't apply Weakness and Resistance for Benched summons.)"):
        [S("snipe", n=20)],
    ("Wicklight Arc",
     "If your opponent has any Benched summons, choose 1 of them and this attack does 10 damage "
     "to it. (Don't apply Weakness and Resistance for Benched summons.)"):
        [S("snipe", n=10)],
    ("Echo in the Crypt",
     "If your opponent has any Benched summons, choose 1 of them and this attack does 10 damage "
     "to it. (Don't apply Weakness and Resistance for Benched summons.)"):
        [S("snipe", n=10)],
    ("Ringing Cataclysm",
     "Choose 3 of your opponent's Benched summons and this attack does 10 damage to each of "
     "them. (Don't apply Weakness and Resistance for Benched summons.) If your opponent has "
     "fewer than 3 Benched summons, do the damage to each of them."):
        [S("snipe", n=10, count=3)],
    ("Whiteout Canticle",
     "Flip a coin. If heads, this attack does 10 damage to each of your opponent's Benched "
     "summons. If tails, this attack does 10 damage to each of your own Benched summons. "
     "(Don't apply Weakness and Resistance for Benched summons.)"):
        [S("either",
           heads=[S("bench", n=10)],
           tails=[S("bench", n=10, who="own")])],
    ("Arc of Seven Bells",
     "If the Defending summon isn't Prism, this attack does 10 damage to each Benched summon of "
     "the same type as the Defending summon (including your own)."):
        [S("bench", n=10, elem="defender")],
    ("Storm over the Aerie",
     "For each of your opponent's Benched summons, flip a coin. If heads, this attack does 20 "
     "damage to that summon. (Don't apply Weakness and Resistance for Benched summons.) Then, "
     "{self} does 10 damage times the number of tails to itself."):
        [S("per_foe_bench_flip", n=20, recoil=10)],  # B3

    # --- random strikes ------------------------------------------------------------
    ("Chapel Frost",
     "Does 40 damage to 1 of your opponent's summons chosen at random. Don't apply Weakness and "
     "Resistance for this attack. (Any other effects that would happen after applying Weakness "
     "and Resistance still happen.)"):
        [S("zap", n=40)],
    ("Glasswind",
     "Does 30 damage to 1 of your opponent's summons chosen at random. Don't apply Weakness and "
     "Resistance for this attack. (Any other effects that would happen after applying Weakness "
     "and Resistance still happen.)"):
        [S("zap", n=30)],
    ("Hammer of the Cloudsmith",
     "Choose a summon other than {self} at random. This attack does 70 damage to that summon. "
     "Don't apply Weakness and Resistance for this attack. (Any other effects that would happen "
     "after applying Weakness and Resistance still happen.)"):
        [S("zap", n=70)],
    ("Silverpaw Feint",
     "Does 20 damage to 1 of your opponent's summons chosen at random. Don't apply Weakness and "
     "Resistance for this attack. (Any other effects that would happen after applying Weakness "
     "and Resistance still happen.)"):
        [S("zap", n=20)],
    ("Unseat the Court",
     "Switch {self} with 1 of your Benched summons chosen at random. If your opponent has any "
     "Benched summons, switch the Defending summon with 1 of them chosen at random. (Do the "
     "damage before switching the summon.)"):
        [S("switch_self", random=True), S("switch_foe", random=True)],

    # --- protection on the attacker --------------------------------------------------
    ("Temper the Husk",
     "Flip a coin. If heads, prevent all damage done to {self} during your opponent's next turn. "
     "(Any other effects of attacks still happen.)"):
        [S("shield", flip="heads")],
    ("Close the Brass Shutters",
     "Flip a coin. If heads, prevent all damage done to {self} during your opponent's next turn. "
     "(Any other effects of attacks still happen.)"):
        [S("shield", flip="heads")],
    ("Bar the Pearl Gate",
     "Flip a coin. If heads, prevent all damage done to {self} during your opponent's next turn. "
     "(Any other effects of attacks still happen.)"):
        [S("shield", flip="heads")],
    ("Cradle Ward",
     "Flip a coin. If heads, prevent all damage done to {self} during your opponent's next turn. "
     "(Any other effects of attacks still happen.)"):
        [S("shield", flip="heads")],
    ("Quicksilver Step",
     "Flip a coin. If heads, during your opponent's next turn, prevent all effects of attacks, "
     "including damage, done to {self}."):
        [S("veil", flip="heads")],
    ("Ride the High Draft",
     "Flip a coin. If heads, during your opponent's next turn, prevent all effects of attacks, "
     "including damage, done to {self}. If tails, this attack does nothing (not even damage)."):
        [S("either",
           heads=[S("veil")],
           tails=[S("flip_fail")])],
    ("Violet Aegis",
     "Discard 1 Veil crystal card attached to {self} in order to use this attack. During your "
     "opponent's next turn, prevent all effects of attacks, including damage, done to {self}."):
        [S("veil")],
    ("Fold into a Facet",
     "All damage done by attacks to {self} during your opponent's next turn is reduced by 20 "
     "(after applying Weakness and Resistance)."):
        [S("brace", n=20)],
    ("Brocade Mantle",
     "All damage done to {self} during your opponent's next turn is reduced by 10 (after "
     "applying Weakness and Resistance)."):
        [S("brace", n=10)],
    ("Set the Enamel",
     "During your opponent's next turn, whenever 30 or less damage is done to {self} (after "
     "applying Weakness and Resistance), prevent that damage. (Any other effects of attacks "
     "still happen.)"):
        [S("harden", n=30)],
    ("Wardhound’s Warning",
     "If the Defending summon attacks {self} during your opponent's next turn, any damage done "
     "by the attack is reduced by 10 (after applying Weakness and Resistance). (Benching or "
     "ascending either summon ends this effect.)"):
        [S("brace", n=10)],
    ("Petitioner’s Plea",
     "If the Defending summon attacks {self} during your opponent's next turn, any damage done "
     "by the attack is reduced by 20 (after applying Weakness and Resistance). (Benching or "
     "ascending either summon ends this effect.)"):
        [S("brace", n=20)],
    ("Velvet Ambush",
     "If the Defending summon attacks {self} during your opponent's next turn, any damage done "
     "by the attack is reduced by 10 (after applying Weakness and Resistance). (Benching or "
     "ascending either summon ends this effect.)"):
        [S("brace", n=10)],

    # --- next-turn control on the defender ------------------------------------------
    ("Draw the Ash Curtain",
     "If the Defending summon tries to attack during your opponent's next turn, your opponent "
     "flips a coin. If tails, that attack does nothing."):
        [S("blind")],
    ("Seal of Forgetting",
     "Choose 1 of the Defending summon's attacks. That summon can't use that attack during your "
     "opponent's next turn."):
        [S("seal", choose=True)],
    ("Ivory Cudgel",
     "Flip a coin. If heads, the Defending summon can't attack during your opponent's next turn."):
        [S("disarm", flip="heads")],
    ("Sway the Tassel",
     "Flip a coin. If heads, the Defending summon can't attack {self} during your opponent's "
     "next turn. (Benching or ascending either summon ends this effect.)"):
        [S("disarm", flip="heads")],
    ("Basilisk Glance",
     "Flip a coin. If heads, the Defending summon can't attack {self} during your opponent's "
     "next turn. (Benching or ascending either summon ends this effect.)"):
        [S("disarm", flip="heads")],
    ("Vitriol Drop",
     "Flip a coin. If heads, the Defending summon can't retreat during your opponent's next "
     "turn."):
        [S("root", flip="heads")],
    ("Feast of Sleep",
     "You can't use this attack unless the Defending summon is Asleep."):
        [S("only_if", s="asleep")],
    ("Resonant Fracture",
     "Don't apply Weakness and Resistance for this attack. (Any other effects that would happen "
     "after applying Weakness and Resistance still happen.)"):
        [S("pierce")],
    ("Risk the Thorn", "Flip a coin. If tails, this attack does nothing."):
        [S("flip_fail")],
    ("Pinnacle Plunge", "Flip a coin. If tails, this attack does nothing."):
        [S("flip_fail")],
    ("Pilgrim’s Reed",
     "Flip a coin. If tails, this attack does nothing. Either way, you can't use this attack "
     "again as long as {self} stays in play (even putting {self} on the Bench won't let you use "
     "it again)."):
        [S("flip_fail"), S("spent_permanent")],  # C5

    # --- switches --------------------------------------------------------------------
    ("Pennant Squall",
     "If your opponent has any Benched summons, he or she chooses 1 of them and switches it "
     "with the Defending summon. (Do the damage before switching the summon.)"):
        [S("switch_foe")],
    ("Midnight Toll",
     "Flip a coin. If heads and if your opponent has any Benched summons, he or she chooses 1 "
     "of them and switches it with the Defending summon. (Do the damage before switching the "
     "summon.)"):
        [S("switch_foe", flip="heads")],
    ("Light the False Beacon",
     "If your opponent has any Benched summons, choose 1 of them and switch it with his or her "
     "Active summon."):
        [S("pull")],
    ("Through the Keyhole", "Switch {self} with 1 of your Benched summons."):
        [S("switch_self")],
    ("Break the Gate",
     "{self} does 20 damage to itself. If your opponent has any Benched summons, he or she "
     "chooses 1 of them and switches it with the Defending summon. (Do the damage before "
     "switching the summon. Switch the summon even if {self} is Knocked Out.)"):
        [S("recoil", n=20), S("switch_foe")],

    # --- energy / crystal manipulation ----------------------------------------------
    ("Renew the Ward",
     "Discard 1 Tide crystal card attached to {self} in order to use this attack. Remove all "
     "damage counters from {self}."):
        [S("heal_self", all=True)],  # heal_self extension: all counters
    ("Renew the Ward",
     "Discard 1 Veil crystal card attached to {self} in order to use this attack. Remove all "
     "damage counters from {self}."):
        [S("heal_self", all=True)],
    ("Orrery Unbound",
     "Remove all crystal cards attached to all of your summons, then randomly reattach each of "
     "them."):
        [S("reattach_random")],  # B5
    ("Lodestone Conduit",
     "Search your deck for a basic crystal card and attach it to 1 of your summons. Shuffle "
     "your deck afterward."):
        [S("attach_from_deck", what="energy")],  # B6
    ("Gather Lost Facets",
     "Choose up to 2 crystal cards from your discard pile and attach them to {self}."):
        [S("recharge", n=2)],
    ("Salvage the Vault",
     "Discard 1 Veil crystal card attached to {self} in order to use this attack. Put a support "
     "card from your discard pile into your hand."):
        [S("salvage", n=1, what="tactic")],
    # (Cast a Coal / Furnace Torrent / Crucible Flare / Crownfire Vortex / Empty the
    #  Stormvault are cost-only attacks: no fx, the cost is carried by extra_cost.)
    ("Wrath of the Forge",
     "Discard 2 Ember crystal cards attached to {self} in order to use this attack. This attack "
     "does 40 damage plus 10 more damage for each damage counter on {self}."):
        [S("per_damage", n=10)],
    ("Last Votive Oath",
     "Discard 1 Veil crystal card attached to {self} in order to use this attack. If a summon "
     "Knocks Out {self} during your opponent's next turn, Knock Out that summon."):
        [S("bond")],
    ("Burn the Archive",
     "You may discard any number of Ember crystal cards attached to {self} when you use this "
     "attack. If you do, discard that many cards from the top of your opponent's deck."):
        [S("mill", n="discarded")],  # B4 (optional any-number extra cost)

    # --- deck searches ---------------------------------------------------------------
    # The search names the card's own family ("named {self}"): the op carries the
    # placeholder and build_card substitutes the real name at build time.
    ("Ring the Kin Bell",
     "Search your deck for a base summon named {self} or Blackthorn Briarling and put "
     "it onto your Bench. Shuffle your deck afterward. (You can't use this attack if your Bench "
     "is full.)"):
        [S("call", names=["{self}", "Blackthorn Briarling"])],
    ("",
     "Search your deck for a base summon named {self} and put it onto your Bench. "
     "Shuffle your deck afterward. (You can't use this attack if your Bench is full.)"):
        [S("call", names=["{self}"])],
    ("Ballad of Open Doors",
     "Flip a coin. If heads, put a base summon card chosen at random from your deck onto your "
     "Bench. (You can't use this attack if your Bench is full.)"):
        [S("call", random=True)],
    ("Light the Guest Lantern",
     "Search your deck for a Stone base summon card and put it onto your Bench. Shuffle your "
     "deck afterward. (You can't use this attack if your Bench is full.)"):
        [S("call", elem="neutral")],
    ("Courier’s Errand", "Draw a card."):
        [S("draw", n=1)],
    ("Toll of Silver", "Flip a coin. If heads, draw a card."):
        [S("draw", n=1, flip="heads")],
    ("Consult the Waterglass",
     "Look at up to 3 cards from the top of either player's deck and rearrange them as you "
     "like."):
        [S("scry", n=3, who="choose")],  # B17

    # --- copies / mirrors -------------------------------------------------------------
    ("Borrowed Refrain",
     "Choose 1 of the Defending summon's attacks. Borrowed Refrain copies that attack except "
     "for its crystal costs. (No matter what type the Defending summon is, {self}'s type is "
     "still Prism.)"):
        [S("mimic", choose=True)],
    ("Answer in Silver",
     "If {self} was attacked last turn, do the final result of that attack on {self} to the "
     "Defending summon."):
        [S("mirror")],
    ("Crescent Rend",
     "Does damage to the Defending summon equal to half the Defending summon's remaining HP "
     "(rounded up to the nearest 10)."):
        [S("halve")],
    ("Folded Vellum first", None): None,
    ("First Vellum Fold",
     "If the Defending summon has a Weakness, you may change it to a type of your choice other "
     "than Prism."):
        [S("reweak", elem="choose")],
    ("Second Vellum Fold",
     "Change {self}'s Resistance to a type of your choice other than Prism."):
        [S("reresist", elem="choose")],
    ("Wear the Wax Mask",
     "Remove all damage counters from {self}. For the rest of the game, replace {self} with a "
     "copy of a base summon card (other than {self}) chosen at random from your deck. {self} is "
     "no longer Asleep, Confused, Paralyzed, Poisoned, or anything else that might be the "
     "result of an attack (just as if you had ascended it)."):
        [S("replace_self")],  # B9
    ("Unravel the Crown",
     "Choose an ascended summon (Your own or your opponent's). Return the highest rank "
     "ascension card on that summon to its player's hand."):
        [S("devolve", who="any")],
    ("Masquerade of Fates",
     "If your opponent has any base summon or ascension cards in his or her hand, your opponent "
     "shuffles them into his or her deck. Then, your opponent puts an equal number of base "
     "summon or ascension cards chosen at random from his or her deck into his or her hand. "
     "Your opponent shuffles his or her deck afterward."):
        [S("foe_unit_shuffle")],  # B10
    ("Banshee’s Peal",
     "Each player fills his or her Bench with base summon chosen at random from his or her "
     "deck. If a player has fewer base summon than that in his or deck, he or she chooses all "
     "of them. Each player shuffles his or her deck afterward."):
        [S("fill_bench")],  # B7
    ("Tempest of Lost Pennants",
     "Unless this attack Knocks Out the Defending summon, return the Defending summon and all "
     "cards attached to it to your opponent's hand."):
        [S("scoop_foe_cond")],  # B8
    ("Unwritten Sigil",
     "Does a random amount of damage to the Defending summon and may cause a random effect to "
     "the Defending summon."):
        [S("unwritten")],  # B12

    # --- named-attack multiplier (B1: charge + name + mult) --------------------------
    ("Rite of Crossed Crescents",
     "During your next turn, {self}'s Crescent Cut attack's base damage is doubled."):
        [S("charge", name="Crescent Cut", mult=2)],
    ("Center the Facet",
     "During your next turn, {self}'s Bite attack's base damage is doubled."):
        # Book bug: Tide Prism Familiar • Lv. 29 has no "Bite" attack (it is the card's only
        # attack). Kept as printed; the target is presumably a lost printing's attack.
        [S("charge", name="Bite", mult=2)],
}
# Drop the placeholder keys that were only there to keep the table readable,
# and normalise the keys so curly/straight apostrophes never matter.
ATTACK_MAP = {k: v for k, v in ATTACK_MAP.items() if v is not None and isinstance(k, tuple) and len(k) == 2}
ATTACK_MAP = {(canon(k[0]), canon(k[1])): v for k, v in ATTACK_MAP.items()}

# Text-only keys ("", text): repeated generic effect texts that appear under
# many different attack names.
ATTACK_MAP.update({
    ("", "Flip a coin. If heads, the Defending summon is now Paralyzed."):
        [S("status", s="paralyzed", flip="heads")],
    ("", "Does 10 damage times the number of damage counters on {self}."):
        [S("per_damage", n=10)],
    ("", "If the Defending summon has any crystal cards attached to it, choose 1 of them and "
         "discard it."):
        [S("discard_foe", n=1)],
})

# Missed in the first pass:
ATTACK_MAP.update({
    ("Waltz of the Rose Court",
     "Flip 3 coins. This attack does 40 damage times the number of heads. {self} is now "
     "Confused (after doing damage)."):
        [S("flip_times", n=3, each=40), S("status", s="confused", who="self")],
    ("Chime of Dissonance",
     "Your opponent can't play support cards during his or her next turn."):
        [S("ban_tactics")],
    ("Light the False Beacon",
     "If your opponent has any Benched summons, choose 1 of them and switch it with the "
     "Defending summon."):
        [S("switch_foe")],
    ("Stormglass Recoil",
     "Flip a coin. If tails, {self} does 10 damage to itself."):
        [S("flip_recoil", n=10)],
    ("Anvilcloud Judgment",
     "Flip a coin. If tails, {self} does 30 damage to itself."):
        [S("flip_recoil", n=30)],
    ("Split the Keystone",
     "Does 50 damage minus 10 damage for each damage counter on {self}."):
        [S("minus_damage", n=10)],
    ("Open the Sluice",
     "Does 40 damage plus 10 more damage for each Tide crystal attached to {self} but not "
     "used to pay for this attack's crystal cost. You can't add more than 20 damage in this "
     "way."):
        [S("extra_energy", n=10, elem="tide", max=2)],
    ("Twin Heel Sigil",
     "Flip 2 coins. This attack does 20 damage times the number of heads."):
        [S("flip_times", n=2, each=20)],
    ("",
     "If the Defending summon tries to attack during your opponent's next turn, your "
     "opponent flips a coin. If tails, that attack does nothing."):
        [S("blind")],
})

# Coin-gated flat damage bonuses: the existing `flip_bonus` step is a single-coin
# "if heads, +n", which is exactly the printed semantics (one coin, two outcomes).
ATTACK_MAP[("Lanternflash Lunge",
            "Flip a coin. If heads, this attack does 10 damage plus 20 more damage; if tails, "
            "this attack does 10 damage.")] = [S("flip_bonus", n=20)]
ATTACK_MAP[("Ring the Flagstones",
            "Flip a coin. If heads, this attack does 20 damage plus 10 more damage; if tails, "
            "this attack does 20 damage.")] = [S("flip_bonus", n=10)]

# Attacks whose printed text carries an attack-side extra cost (system A in
# docs/missing_primitives.txt): "Discard N crystal cards attached ... in order
# to use this attack." Kept as the `extra_cost` key the engine will need.
# Detected per-attack from the printed text (the cost belongs to one attack of
# a card that also has a plain attack, e.g. Ninewick Vixen • Lv. 32).
EXTRA_COST_RE = re.compile(
    r"^(?:You may )?discard (all|any|\d+) (?:(\w+) )?crystal cards? attached", re.I)
EXTRA_COST_ELEM = {"Ember": "ember", "Tide": "tide", "Veil": "void"}


def extra_cost_of(text):
    m = EXTRA_COST_RE.match(text)
    if not m:
        return None
    g1 = m.group(1)
    n = "all" if g1 == "all" else ("any" if g1 == "any" else int(g1))
    elem = EXTRA_COST_ELEM.get(m.group(2))
    d = {"energy": n}
    if elem:
        d["elem"] = elem
    if g1 == "any":
        d["optional"] = True
    return d

# (ability name, normalised printed text) -> ability dict (kind, op, params).
ABILITY_MAP = {
    ("Noon Benediction",
     "Once during your turn (before your attack), you may use this ability. Your Active summon "
     "and the Defending summon are no longer Asleep, Confused, Paralyzed, or Poisoned. This "
     "ability can't be used if {self} is Asleep, Confused, or Paralyzed."):
        {"kind": "active", "op": "cure_all", "who": "active"},
    ("Walk the Rootways",
     "As often as you like during your turn (before your attack), you may take 1 Grove crystal "
     "card attached to 1 of your summons and attach it to a different one. This ability can't "
     "be used if {self} is Asleep, Confused, or Paralyzed."):
        {"kind": "active", "op": "move_energy", "elem": "grove", "repeat": True},
    ("Stitch of Mercy",
     "Once during your turn (before your attack), you may flip a coin. If heads, remove 1 "
     "damage counter from 1 of your summons. This ability can't be used if {self} is Asleep, "
     "Confused, or Paralyzed."):
        {"kind": "active", "op": "heal", "n": 10, "flip": True},  # B15
    ("Turn the Prism",
     "Once during your turn (before your attack), you may change the type of {self} to the type "
     "of any other summon in play other than Prism. This ability can't be used if {self} is "
     "Asleep, Confused, or Paralyzed."):
        {"kind": "active", "op": "shift_elem"},  # C3
    ("Incense of Silence",
     "Ignore all arcane abilities other than Incense of Silence. This ability stops working "
     "while {self} is Asleep, Confused, or Paralyzed."):
        {"kind": "passive", "op": "silence"},
    ("Kiln Consecration",
     "As often as you like during your turn (before your attack), you may turn all crystals "
     "attached to {self} into Ember crystal for the rest of the turn. This ability can't be "
     "used if {self} is Asleep, Confused, or Paralyzed."):
        {"kind": "active", "op": "attune", "elem": "ember", "repeat": True},  # active attune (gap)
    ("Bequest of Ash",
     "When you put {self} into play during your turn (not during set-up), put from 1 to 4 "
     "(chosen at random) Ember crystal cards from your deck into your hand. Shuffle your deck "
     "afterward."):
        {"kind": "enter", "op": "enter_draw_energy", "elem": "ember", "max": 4},  # C6
    ("Admiral’s Raincall",
     "As often as you like during your turn (before your attack), you may attach 1 Tide crystal "
     "card to 1 of your Tide summons. (This doesn't use up your 1 crystal card attachment for "
     "the turn.) This ability can't be used if {self} is Asleep, Confused, or Paralyzed."):
        {"kind": "active", "op": "fuel", "elem": "tide", "repeat": True},
    ("Slip the Lantern Ring",
     "At any time during your turn (before your attack), you may return {self} to your hand. "
     "(Discard all cards attached to {self}.) This ability can't be used the turn you put {self} "
     "into play or if {self} is Asleep, Confused, or Paralyzed."):
        {"kind": "active", "op": "recall", "not_fresh": True},
    ("Read the Spiral",
     "Your opponent plays with his or her hand face up. This ability stops working while {self} "
     "is Asleep, Confused, or Paralyzed."):
        {"kind": "passive", "op": "face_up"},  # C8
    ("First Frost Edict",
     "When you put {self} into play during your turn (not during set-up), flip a coin. If "
     "heads, the Defending summon is now Paralyzed."):
        {"kind": "enter", "op": "status", "s": "paralyzed", "flip": True},
    ("Roc’s Arrival",
     "When you put {self} into play during your turn (not during set-up), do 30 damage to a "
     "summon other than {self} chosen at random. (Don't apply Weakness and Resistance.)"):
        {"kind": "enter", "op": "zap", "n": 30},
    ("Lift the Veil",
     "Once during your turn (before your attack), you may look at one of the following: the top "
     "card of either player's deck, a random card from your opponent's hand, or one of either "
     "player's Prizes. This ability can't be used if {self} is Asleep, Confused, or Paralyzed."):
        {"kind": "active", "op": "peek"},  # C7
    ("Answer the Blow",
     "Whenever your opponent's attack damages {self} (even if {self} is Knocked Out), this "
     "ability does 10 damage to the attacking summon. (Don't apply Weakness and Resistance.) "
     "This ability can't be used if {self} is already Asleep, Confused, or Paralyzed when your "
     "opponent attacks."):
        {"kind": "passive", "op": "thorns", "n": 10, "even_if_ko": True},  # C4
    ("Amber Buckler",
     "Whenever an attack (even your own) does damage to {self} (after applying Weakness and "
     "Resistance), that attack only does half the damage to {self} (rounded down to the nearest "
     "10). (Any other effects of attacks still happen.) This ability stops working while {self} "
     "is Asleep, Confused, or Paralyzed."):
        {"kind": "passive", "op": "halve"},
    ("Edict of the Amber Age",
     "No more ascension cards can be played. This ability stops working while {self} is Asleep, "
     "Confused, or Paralyzed."):
        {"kind": "passive", "op": "stasis"},
    ("Pass the Wound",
     "As often as you like during your turn (before your attack), you may move 1 damage counter "
     "from 1 of your summons to another as long as you don't Knock Out that summon. This "
     "ability can't be used if {self} is Asleep, Confused, or Paralyzed."):
        {"kind": "active", "op": "move_damage", "n": 10, "repeat": True},
    ("Shoulder the Burden",
     "As often as you like during your turn (before your attack), you may move 1 damage counter "
     "from 1 of your summons to {self} as long as you don't Knock Out {self}. This ability "
     "can't be used if {self} is Asleep, Confused, or Paralyzed."):
        {"kind": "active", "op": "move_damage", "n": 10, "repeat": True},
    ("Become the Glass",
     "Whenever an attack does anything to {self}, flip a coin. If heads, prevent all effects of "
     "that attack, including damage, done to {self}. This ability stops working while {self} is "
     "Asleep, Confused, or Paralyzed."):
        {"kind": "passive", "op": "dodge_any"},  # C1
    ("Tithe of Shadows",
     "Once during your turn (before your attack), you may move 1 damage counter from 1 of your "
     "opponent's summons to another (even if it would Knock Out the other summon). This "
     "ability can't be used if {self} is Asleep, Confused, or Paralyzed."):
        {"kind": "active", "op": "hex", "n": 10},
    ("Window Without Glass",
     "Whenever an attack (including your own) does 30 or more damage to {self} (after applying "
     "Weakness and Resistance), prevent that damage. (Any other effects of attacks still "
     "happen.) This ability can't be used if {self} is Asleep, Confused, or Paralyzed."):
        {"kind": "passive", "op": "wall", "n": 30},
    ("Ward of First Light",
     "Prevent all effects of attacks, including damage, done to {self} by ascended summons "
     "(excluding your own). This ability stops working while {self} is Asleep, Confused, or "
     "Paralyzed."):
        {"kind": "passive", "op": "aloof", "all": True},  # C2
    ("Light the Back Road",
     "As long as {self} is Benched, pay Prism less to retreat your Active summon."):
        {"kind": "passive", "op": "retreat_aid", "n": 1},
    ("Ironhide Blessing",
     "{self} can't become Asleep, Confused, Paralyzed, or Poisoned. This ability can't be used "
     "if {self} is already Asleep, Confused, or Paralyzed."):
        {"kind": "passive", "op": "immune"},
    ("Breeze from the Infirmary",
     "When you put {self} into play, remove 2 damage counters from each of your summons. If a "
     "summon has fewer damage counters than that, remove all of them from that summon."):
        {"kind": "enter", "op": "heal_all", "n": 20},
    ("Take the Watch",
     "Once during your turn (before your attack), if {self} is on your Bench, you may switch it "
     "with your Active summon."):
        {"kind": "active", "op": "step_in"},
}
ABILITY_MAP = {(canon(k[0]), canon(k[1])): v for k, v in ABILITY_MAP.items()}

# Support card (tactic) mapping: name -> tactic spec.
# Tactic cards a player may play only one of per turn (kind "divine"). All the other
# tactics are kind "normal": any number per turn.
ONCE_PER_TURN = {"High Archivist Oriel", "Familiar Broker", "Rite of Coronation", "Tollgate Witch"}

SUPPORT_MAP = {
    "High Archivist Oriel": {"fx": "discard_draw", "n": 7},
    "False Archivist": {"fx": "foe_reshuffle", "n": 7},
    "Mira the Copyist": {"fx": "draw", "n": 2},
    "Brother Sable": {"fx": "scoop", "to": "deck", "aim": "bench"},
    "Tollgate Witch": {"fx": "purge", "what": "tactic"},
    "Pell the Motley": {"fx": "afflict", "s": "confused", "who": "self"},
    "Familiar Broker": {"fx": "broker"},  # D5
    "Rite of Coronation": {"fx": "leap"},
    "Bellstar Effigy": {"fx": "token_summon"},  # D1
    "Sealed Amber Relic": {"fx": "token_summon"},  # D1
    "Crystal Dowsing": {"fx": "recover", "what": "energy", "n": 2, "cost": {"discard": 1}},
    "Deep-Vein Dowsing": {"fx": "recover", "what": "energy", "n": 4, "cost": {"discard": 2}},
    "Prospector’s Compass": {"fx": "search", "what": "energy"},
    "Sever the Facet": {"fx": "strip", "n": 1},
    "Shatter the Geode": {"fx": "strip", "n": 2, "cost": {"energy": 1}},
    "Exchange of Places": {"fx": "switch"},
    "Sanctuary of the Blue Lamp": {"fx": "center"},
    "Lantern of Calling": {"fx": "search", "what": "unit", "flip": True},  # B16
    "Recall Ribbon": {"fx": "scoop"},
    "Index of the Endless Library": {"fx": "search", "what": "any", "cost": {"discard": 2}},
    "The Gilded Bestiary": {"fx": "scry", "n": 5},
    "Ruby Spur": {"fx": "expiring_gear", "gear": "dmg", "n": 10,
                  "expire": "end_own"},  # D2 (+10 to Active-vs-Active)
    "Aegis Brooch": {"fx": "expiring_gear", "gear": "armor", "n": 20,
                     "expire": "end_foe"},  # D2 (-20 damage taken)
    "Relic Seeker’s Rod": {"fx": "recover", "what": "tactic", "n": 1, "cost": {"discard": 2}},
    "Summon the West Wind": {"fx": "gust"},
    "Rite of Unmaking": {"fx": "devolve", "rank": "choose"},  # D3
    "Dewglass Phial": {"fx": "heal", "n": 20},
    "Moonwell Elixir": {"fx": "heal", "n": 40, "cost": {"energy": 1}},
    "Panacea Bell": {"fx": "cure"},
    "Rekindling Rite": {"fx": "revive", "half": True},
    "The Mender’s Bargain": {"fx": "draw", "n": 1, "cost": {"return": 2}},
    "Reed of Returning": {"fx": "revive", "who": "foe"},
    "The Dice Witch": {"fx": "reshuffle", "n": 8, "flip": True},  # D4
    "Wheel of Return": {"fx": "topdeck", "what": "any", "flip": True},
}

# ----------------------------------------------------------- card building --

def parse_cost(raw):
    """'Grove × 2, Prism' -> ['grove', 'grove', 'any']."""
    out = []
    for part in raw.split(","):
        part = part.strip()
        m = re.match(r"^(\w+) × (\d+)$", part)
        if m:
            out += [COST_ELEM[m.group(1)]] * int(m.group(2))
        else:
            out.append(COST_ELEM[part])
    return out


def stage_of(rank):
    if rank.startswith("Base"):
        return 0
    if rank.startswith("Rank 1"):
        return 1
    return 2


def norm(text, self_name):
    """Replace this card's own name in the text with {self}.

    The book's prose refers to a card by its family name (without the
    `• Lv. N` / `• Alternate` printing suffix), so both the full printing
    name and the family name are replaced. The family replacement is
    word-guarded so a sibling card whose name is a prefix is not
    clobbered.
    """
    m = re.match(r"^(.*?) •", self_name)
    fam = m.group(1) if m else self_name
    out = text.replace(self_name, "{self}")
    if fam != self_name:
        out = re.sub(re.escape(fam) + r"(?!\w)", "{self}", out)
    return canon(out)


def build_card(c, family_index):
    p = c["props"]
    name = c["name"]
    elem_raw = p.get("Element / path", "").split(" /")[0].strip()
    card = {"name": name}

    if c["kind"] == "Crystal":
        if name == "Twin Prism Crystal":
            card.update(type="energy", elem="neutral", provides=["any", "any"],
                        text=c["prose"])
        else:
            # crystals carry a "Provides" property, e.g. "1 Grove"
            m = re.match(r"(\d+) (\w+)", p.get("Provides", ""))
            if not m:
                raise ValueError("bad Provides prop on %s: %r"
                                 % (name, p.get("Provides")))
            card.update(type="energy", elem=ELEM[m.group(2)], text=c["prose"])
        return card

    if c["kind"] == "Support":
        spec = SUPPORT_MAP.get(name)
        if spec is None:
            raise KeyError("no support mapping for " + name)
        elem_raw2 = elem_raw or "neutral"
        card["type"] = "tactic"
        # Once per turn for the four strongest; every other tactic is free to play.
        card["kind"] = "divine" if name in ONCE_PER_TURN else "normal"
        card["elem"] = ELEM.get(elem_raw, "neutral")
        card["fx"] = spec["fx"]
        for k, v in spec.items():
            if k not in ("fx",):
                card[k] = v
        card["text"] = c["prose"]
        return card

    # ---- Summon
    rank = p["Rank"]
    stage = stage_of(rank)
    card["type"] = "unit"
    card["elem"] = ELEM.get(elem_raw, "neutral")
    card["stage"] = stage
    card["hp"] = int(p["HP"])
    card["retreat"] = int(p.get("Retreat Cost", 1))
    if stage > 0:
        target = resolve_evolve(p["Ascends from"], int(p.get("Level", 0)),
                                family_index)
        card["evolves"] = target

    w = p.get("Weakness", "").split(" ")[0]
    r = p.get("Resistance", "").split(" ")[0]
    card["weak"] = "" if w in ("", "None") else WEAK_WORD[w]
    card["resist"] = "" if r in ("", "None") else RES_WORD[r]

    attacks = []
    for s in c["sections"]:
        if s["head"].startswith("**Ability"):
            ab = build_ability(s, name)
            if ab:
                card["ability"] = ab
        elif s["head"].startswith("**Attack"):
            m = re.match(r"^\*\*Attack\*\* · Cost: (.+?) · Damage: (\d+) · (\w+)$",
                         s["head"])
            if not m:
                raise ValueError("bad attack head: %s" % s["head"])
            atk = {
                "name": s["name"],
                "cost": [] if m.group(1) == "None" else parse_cost(m.group(1)),
                "dmg": int(m.group(2)),
            }
            kind = m.group(3)
            key = (canon(s["name"]), norm(s["text"] or "", name))
            ec = extra_cost_of(s["text"]) if s["text"] else None
            steps = ATTACK_MAP.get(key)
            if steps is None:
                steps = ATTACK_MAP.get(("", key[1]))  # generic text-only key
            if steps is None:
                if not s["text"]:
                    steps = []  # plain damage attack, nothing printed
                elif ec:
                    steps = []  # the effect is the damage; cost carried by extra_cost
                else:
                    raise KeyError("no mapping for %s / %s" % (name, s["name"]))
            # "x"-kind attacks: the header's Damage is the per-unit multiplier,
            # not a base -- the counting fx carries it (base 0).
            if kind == "x" and steps:
                atk["dmg"] = 0
            if steps:
                atk["fx"] = sub_steps(steps, name)
            if ec:
                atk["extra_cost"] = ec
            atk["text"] = s["text"] or ""
            attacks.append(atk)
    if attacks:
        card["attacks"] = attacks
    if p.get("Flavor") or c.get("flavor"):
        card["text"] = c.get("flavor", "")
    return card


def sub_steps(steps, name):
    """Replace {self} in an op's parameters with the card's own name.

    Only op *parameters* use the placeholder (e.g. a `call` whose `names`
    list points at the card's own family); the keywords (`who="self"`,
    `elem="self"`-free) are never `{self}` strings and are left alone.
    """
    def sub(v):
        if isinstance(v, str):
            return v.replace("{self}", name)
        if isinstance(v, list):
            return [sub(x) for x in v]
        return v

    return [{k: sub(v) for k, v in st.items()} for st in steps]


def build_ability(s, card_name):
    key = (canon(s["name"]), norm(s["text"], card_name))
    spec = ABILITY_MAP.get(key)
    if spec is None:
        raise KeyError("no ability mapping for %s / %s" % (card_name, s["name"]))
    ab = {"name": s["name"]}
    for k, v in spec.items():
        ab[k] = v
    ab["text"] = s["text"]
    return ab


def resolve_evolve(base_name, level, family_index):
    """'Ascends from' names a family, not a specific printing. Pick the family
    member with the highest Level at or below the evolver's level (ties: the
    non-Alternate printing). If none is at or below, take the highest level."""
    fam = family_index.get(base_name, [])
    if not fam:
        return base_name  # single printing family: the name itself
    if len(fam) == 1:
        return fam[0][0]
    ok = [(lv, nm) for nm, lv in fam if lv <= level]
    pool = ok if ok else fam
    pool.sort(key=lambda t: (t[0], t[1].startswith("• Alternate")))
    return pool[-1][1]


def family_index_of(cards):
    idx = {}
    for c in cards:
        m = re.match(r"^(.*?) • (Alternate • )?Lv\. (\d+)$", c["name"])
        if m:
            fam = m.group(1)
            idx.setdefault(fam, []).append((c["name"], int(m.group(3))))
    return idx

# --------------------------------------------------------------- output -----

def elem_group(name):
    c = name
    if "•" in c:
        c = c.split("•")[0].strip()
    return None  # filled in by caller via card elem


def neutral_words(js):
    """The source book calls colourless Energy "Prism"; the game calls it Neutral.
    Applied to the finished JSON text: the Twin crystal's name, and "Prism" wherever a
    rule text uses it as a type (creature and attack names keep the word)."""
    js = js.replace("Twin Prism Crystal", "Twin Neutral Crystal")
    js = js.replace("Provides 2 Prism crystal.", "Provides 2 Neutral Crystal.")

    def fix(m):
        return m.group(1) + re.sub(r"\bPrism\b(?! Kit| Familiar)", "Neutral", m.group(2))
    return re.sub(r'("text": )("(?:[^"\\]|\\.)*")', fix, js)


def write_cards(out_dir, cards_by_elem):
    for fname, cards in sorted(cards_by_elem.items()):
        path = out_dir / fname
        path.write_text(neutral_words(json.dumps(cards, indent=1, ensure_ascii=False)) + "\n",
                        encoding="utf-8")
        print("wrote %-28s %3d cards" % (fname, len(cards)))


def parse_decks(path):
    """The decks of fantasy-decks.md: {num, name, machine, cards, about}. A deck is a
    `### NN · Name` heading under its machine's `## ` heading, a table of
    `| [Card](fantasy-cards.md#..) | Qty | Type |` rows and a `**Total cards**` line."""
    lines = path.read_text(encoding="utf-8").splitlines()
    decks = []
    cur = None
    machine = ""
    for l in lines:
        l = l.strip()
        m = re.match(r"^## (.+)$", l)
        if m:
            machine = m.group(1).strip()
            continue
        m = re.match(r"^### (\d+) · (.+)$", l)
        if m:
            cur = {"num": int(m.group(1)), "name": m.group(2).strip(),
                   "machine": machine, "cards": {}, "about": ""}
            decks.append(cur)
            continue
        if cur is None:
            continue
        m = re.match(r"^\| \[(.+?)\]\(fantasy-cards\.md#[^)]+\) \| (\d+) \| (\w+) \|$", l)
        if m:
            cur["cards"][m.group(1)] = cur["cards"].get(m.group(1), 0) + int(m.group(2))
            continue
        m = re.match(r"^\*\*Total cards\*\*: (\d+) · \*\*Unique cards\*\*: (\d+) · "
                     r"\*\*Crystal / Summon / Support\*\*: (\d+) / (\d+) / (\d+)$", l)
        if m:
            cur["about"] = "%s · %s cards, %s different — %s Crystal / %s Summon / %s Support." % (
                (cur["machine"],) + m.groups())
    return decks


def slug(name):
    s = name.lower()
    for a, b in (("-", ""), ("’", ""), ("'", ""), ("·", "-"), (" ", "-")):
        s = s.replace(a, b)
    return re.sub(r"-{2,}", "-", s).strip("-")


def write_decklists(path, decks):
    out = []
    for d in decks:
        out.append({
            "id": "deck-%02d" % d["num"],
            "name": d["name"],
            "about": d["about"],
            "cards": d["cards"],
        })
    path.write_text(neutral_words(json.dumps(out, indent=1, ensure_ascii=False)) + "\n",
                    encoding="utf-8")
    print("wrote %-28s %2d decks" % (path.name, len(out)))


def build_decks_json(cards_by_elem):
    """The auto-deck builder config. Fantasy has no Field cards, so sets carry
    no `field` key (db.gd treats it as optional).

    Each element's set is a uniform shape (line3 x3, line2 x2, solo, prime) so
    db.gd's deck() needs no per-element special-casing. Elements without a
    Rank-2 (storm) fill the rank-2 slot with a second Rank-1 and use a Rank-1
    as their "prime". The colourless special Energy (Twin Prism Crystal) is
    carried in `twin`/`twin_n` in place of the old hard-coded lanterns.
    """
    names = {c["name"] for cs in cards_by_elem.values() for c in cs}
    has = lambda n: n in names

    def by_stage(elem, stage):
        return [c["name"] for c in cards_by_elem[elem]
                if c.get("type") == "unit" and c.get("stage") == stage]

    sets = {}
    for e in ("grove", "ember", "tide", "storm", "void", "neutral"):
        b = by_stage(e, 0)
        r1 = by_stage(e, 1)
        r2 = by_stage(e, 2)
        line3 = [b[0], r1[0], (r2[0] if r2 else r1[1])]
        line2 = [b[1], (r1[2] if len(r1) > 2 else r1[0])]
        solo = b[2] if len(b) > 2 else b[0]
        used = set(line3) | set(line2) | {solo}
        # prime: prefer a Rank-2 (a "Prime"-named printing first), fall back to
        # a Rank-1 ace. It must never duplicate a card already in the set, or
        # db.gd's dict-based deck() would silently drop a card.
        cands = [n for n in r2 if "Prime" in n]
        cands += [n for n in r2 if n not in cands]
        cands += [n for n in r1 if n not in cands]
        cands = [n for n in cands if n not in used]
        prime = cands[0] if cands else solo
        sets[e] = [{"set": "lantern_courts",
                    "line3": line3, "line2": line2, "solo": solo, "prime": prime}]

    staples = {
        "Mira the Copyist": 2,
        "Dewglass Phial": 2,
        "Exchange of Places": 1,
        "Rite of Coronation": 1,
        "Panacea Bell": 1,
        "Prospector’s Compass": 1,
    }  # sums to 8
    extras = [n for n in (
        "Crystal Dowsing", "Summon the West Wind", "The Gilded Bestiary",
        "The Dice Witch", "Wheel of Return", "High Archivist Oriel",
        "False Archivist", "Recall Ribbon", "Rite of Unmaking",
        "Moonwell Elixir",
    ) if has(n)]
    return {
        "sets": sets,
        "staples": staples,
        "extras": extras,
        "extra_n": 6,
        "twin": "Twin Prism Crystal",
        "twin_n": 4,
    }

# ------------------------------------------------------------- verification -

def all_effect_ops():
    ops = set()
    for f in EFFECTS_DIR.rglob("*.gd"):
        if f.parent.name in ("attack", "ability", "passive", "field", "tactic"):
            ops.add(f.stem)
    return ops


def verify(cards_by_elem, decks, ops):
    names = []
    for cs in cards_by_elem.values():
        names += [c["name"] for c in cs]
    dup = sorted({n for n in names if names.count(n) > 1})
    name_set = set(names)
    basic_energy = set(BASIC_ENERGY_BY_ENGINE.values())

    problems = []
    for cs in cards_by_elem.values():
        for c in cs:
            ev = c.get("evolves")
            if ev and ev not in name_set:
                problems.append("%s evolves from missing %s" % (c["name"], ev))
    for d in decks:
        did = "deck-%02d" % d["num"]
        total = sum(d["cards"].values())
        for n, k in d["cards"].items():
            if n not in name_set:
                problems.append("deck %s names missing card %s" % (did, n))
        for n, k in over_limit(d["cards"], basic_energy):
            problems.append("deck %s: %d× %s (max 4)" % (did, k, n))
        if total != 60:
            problems.append("deck %s has %d cards (need 60)" % (did, total))

    # every op a card names needs a script in the right folder (or be a known
    # proposed name from docs/missing_primitives.txt)
    unknown = set()

    def flag(op, folder):
        if not op or op in unknown:
            return
        if (EFFECTS_DIR / folder / (op + ".gd")).exists():
            return
        unknown.add(op)

    for cs in cards_by_elem.values():
        for c in cs:
            for atk in c.get("attacks", []):
                for step in atk.get("fx", []):
                    flag(step["op"], "attack")
                    for branch in ("heads", "tails"):
                        branch_val = step.get(branch)
                        if isinstance(branch_val, list):
                            for sub in branch_val:
                                if isinstance(sub, dict):
                                    flag(sub.get("op", ""), "attack")
            ab = c.get("ability")
            if ab:
                folder = "passive" if ab.get("kind") == "passive" else "ability"
                flag(ab.get("op", ""), folder)
            if c.get("type") == "tactic" and c.get("fx"):
                flag(c["fx"], "tactic")

    known_new = unknown & NEW_OPS
    typos = unknown - NEW_OPS
    return dup, problems, known_new, typos


def over_limit(cards, basic_energy):
    """[(name, count)] for every card name a deck holds more than 4 of. Levels
    and Alternate printings of a creature share its name (the part before the
    first " • "), as in decks.gd. Basic Energy is exempt."""
    by_name = {}
    for n, k in cards.items():
        if n not in basic_energy:
            sp = n.split(" • ")[0]
            by_name[sp] = by_name.get(sp, 0) + k
    return [(n, k) for n, k in by_name.items() if k > 4]


def deck_rules_ok(d):
    """The engine's deck validation (decks.gd): exactly 60 cards, at most 4
    cards of any one name, whatever their level (basic Energy is exempt). Book
    decks that break this are dropped from decklists.json."""
    if sum(d["cards"].values()) != 60:
        return False
    return not over_limit(d["cards"], set(BASIC_ENERGY_BY_ENGINE.values()))


def main():
    cards = parse_cards(CARDS_MD)
    print("parsed %d cards" % len(cards))
    fam_idx = family_index_of(cards)

    by_elem = {}
    for c in cards:
        built = build_card(c, fam_idx)
        if built["type"] == "energy":
            fname = "fantasy_crystals.json"
        elif built["type"] == "tactic":
            fname = "fantasy_supports.json"
        else:
            fname = "fantasy_%s.json" % built["elem"]
        by_elem.setdefault(fname, []).append(built)

    for f in CARDS_DIR.glob("guild_*.json"):
        f.unlink()
        print("deleted", f.name)

    write_cards(CARDS_DIR, by_elem)
    flat = [c for cs in by_elem.values() for c in cs]

    decks = parse_decks(DECKS_MD)
    kept = [d for d in decks if deck_rules_ok(d)]
    for d in decks:
        if d not in kept:
            print("dropping deck-%02d (fails the engine's 60/4 rule)" % d["num"])
    decks = kept
    write_decklists(ROOT / "data" / "decklists.json", decks)
    (ROOT / "data" / "decks.json").write_text(
        neutral_words(json.dumps(build_decks_json(group_by_elem(flat)), indent=2,
                   ensure_ascii=False)) + "\n", encoding="utf-8")
    print("wrote data/decks.json")

    ops = all_effect_ops()
    dup, problems, known_new, typos = verify(by_elem, decks, ops)
    print()
    print("=== report ===")
    print("cards: %d | decks: %d | effect ops on disk: %d"
          % (len(flat), len(decks), len(ops)))
    print("duplicate names:", dup or "none")
    print("deck problems (%d):" % len(problems))
    for p in problems:
        print("  -", p)
    print("ops flagged as known-missing (%d): %s"
          % (len(known_new), ", ".join(sorted(known_new)) or "none"))
    print("UNEXPECTED missing ops (typos?): %s" % (sorted(typos) or "none"))


def group_by_elem(flat):
    """build_decks_json wants cards grouped by engine element. Units drive the
    stage lines (by_stage filters type=="unit"); tactics and crystals are kept
    so the has() check can see them for staples/extras."""
    out = {e: [] for e in ("grove", "ember", "tide", "storm", "void", "neutral")}
    for c in flat:
        if c.get("elem") in out:
            out[c["elem"]].append(c)
    return out


if __name__ == "__main__":
    main()
