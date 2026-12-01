# Terms

The final vocabulary: every word a player reads, on cards, in the UI, in the log and in
the rules. Decided 2026-12-01. The code's own names (`unit`, `tactic`, `void`,
`neutral`, `marks` …) stay as they are; only what the player reads changes.

**Final** is the word to use. **Was** is what the game or older docs said before.

## 1. Card kinds

| Final | Was | Notes |
|---|---|---|
| **Creature** | summon, unit, creature | Never "a summon": "summon" is only a verb (see 3). |
| **Base** creature | Basic, base summon | The first stage. |
| **Ascended** | Stage 1 | |
| **Exalted** | Stage 2 | |
| **Ascension** card | Evolution card | An Ascended or Exalted creature card. |
| **Prime** | Prime | One per legend; worth 2 Sigils. |
| **Crystal** | Energy card, Lantern | The card. You bind it, discard it, search for it. |
| **Aether** | Energy | What a bound crystal gives. Costs are paid in Aether. A crystal gives 1, a Twin Geode gives 2. |
| **basic Crystal** | basic Energy | Ember Crystal, Tide Crystal … |
| **Twin Geode** | Twin Neutral Crystal | |
| **Tactic** | tactic, support card | Every card that is not a creature or a crystal. Summon creatures, use tactics to strategize. |
| **Cantrip** | normal tactic, Item | Any number a turn. A rules tier, not "a spell": people and objects can be Cantrips too. |
| **Divine** | Divine Tactic, Supporter | One a turn. |
| **Relic** | Gear | Worn by a creature. (*Sealed Amber Relic* becomes *Sealed Amber Fossil*.) |
| **Domain** | Field, Terraform | Reshapes the Battleground for both sides. |

Write costs and counts in Aether, and things that move in crystals:
"Needs 2 more Aether", but "Discard an Ember Crystal from this creature".

## 2. The table

| Final | Was | Notes |
|---|---|---|
| **Vanguard** | Active | The one creature in the fight. ("Active deck" in the deck menu is unrelated and stays.) |
| **Reserve** | Bench | "a creature in your Reserve", "your Reserve creatures". |
| **Hand** | | |
| **Deck** | | |
| **the Ashes** | discard pile | "Put it in the Ashes", "recover a crystal from your Ashes". |
| **Sigils** | Prize cards | Six guard each Duelist; break them all to win. "Break a Sigil", "You broke your last Sigil." |
| **Battleground** | | Where a duel is fought (forest, forge, reef …). |
| **Duelist** | player, P1/P2 | In the lore a duelist is a summoner; the rules text says Duelist so "summoner" never sits beside "summon". |
| **Bound cards** | Attached cards | The crystals and Relic on a creature. |

## 3. Actions

| Final | Was |
|---|---|
| **summon** (verb only) | play a Basic creature |
| **ascend** | evolve |
| **descend** ("It descends one stage", "Cindercrest Drake descends to Kiln Newt"; the creature is always the subject) | devolve |
| **bind** | attach |
| **withdraw**, **withdraw cost** | retreat, retreat cost |
| **defeat**, "is defeated" | Knock Out, Knocked Out |
| **promote** | promote, Make Active |
| **attack** | |
| **Ability** | ability |
| **damage counter** | damage counter (keep; each is 10 damage) |
| **switch, search, recover, shuffle, mulligan, coin flip, Heads / Tails, Set up, End Turn, Surrender** | keep |

The game-end banner keeps VICTORY / DEFEAT; creatures are "defeated".

## 4. Ability timing

| Final | Code kind |
|---|---|
| **Once a turn** | `active` |
| **Always on** | `passive` |
| **On summon** | `enter` |

Attack timing: "Coin before the attack" / "Coin after the attack" (keep).

## 5. Combat

Keep all: **HP, damage, Weakness, Resistance** (WEAK / RESIST tags), **recoil, Immune,
Blocked, Missed, Resisted**.

## 6. Afflictions

| Final | Was |
|---|---|
| **Affliction** | Special Condition |
| **Poisoned, Burned, Asleep, Paralyzed, Confused** | keep all five |

Also keep: Cured, Woke up, Burn healed.

## 7. Marks (short-lived effects)

| Code | Final badge | Was | What it does |
|---|---|---|---|
| `brace` | **Braced** | | Attacks do n less damage to it |
| `harden` | **Hardened** | | Damage of n or less is prevented |
| `halve` | **Half damage** | | Attacks do half damage to it |
| `veil` | **Untouchable** | | No damage or effects of attacks reach it |
| shield | **Shielded** | | |
| aloof | **Warded** | | Attacks of ascended creatures don't affect it |
| guards_bench | **Guarded** | | Reserve protected from damage |
| `charge` | **Empowered** | Charged | Its attacks do n more (before Weakness / Resistance) |
| `spur` | **Bonus damage** | Spurred | Its attacks do n more (added at the end) |
| `weaken` | **Weakened** | | Its attacks do n less |
| `focus` | **Focused** | | One named attack does n× its base damage |
| `blind` | **Blinded** | | Must flip a coin to attack |
| `disarm` | **Cannot attack** | | |
| `seal` | **Attack locked** | Attack sealed | One named attack can't be used. "Lock which attack?" |
| `spent` | **Recovering** | | The same, put on itself |
| `root` | **Cannot withdraw** | Cannot retreat | |
| `bond` | **Bond** | | If an attack defeats it, the attacker goes too |
| `attune` | **Attuned** | | All its Aether counts as one element |

Show the number where there is one: "Braced 20", "Empowered +20", "Weakened −20".

## 8. Elements

| Code | Final | Realm (see world.md) |
|---|---|---|
| `ember` | **Ember** | Cinderhold |
| `tide` | **Tide** | The Pearl Reach |
| `grove` | **Grove** | The Thornwood |
| `storm` | **Storm** | Skyreach |
| `void` | **Void** (was Veil on the crystal) | Noctis |
| `neutral` | **Stone** | The Crownlands |
| `native` | **Native**: a creature with no element and no magic (was mixed in with Stone). Most pay every attack with Raw Aether; one Stone cost makes a creature Stone. Not an Aether: no basic Crystal, no Weakness to it. Twin Geode, which gives Raw Aether, is a Native Crystal. Tactics have no element at all. | — |
| colourless cost | **Raw Aether** (was Prism Aether; before that colourless, "of any kind") | — |

"Veil" stays only as lore (the King Behind the Veil), not as an element name.

## 9. World and meta

Keep: **Aetherfall, Adventurers' Guild, Guild Hall, Lanterns** (Guild Hall counter),
**shards** (adventure currency), **RANK**, the six realm names, **Classic** (card style).

**Great Seal**: the realm reward you relight in the adventure (see lore.md). Each has
its own name: the Keystone (Stone), the Heartcoal (Ember), the Ninth Pearl (Tide), the
Heartwood (Grove), the Anvilstone (Storm), the Last Candle (Void). In duels the prizes
are Sigils, so "Seal" belongs to the adventure only.

Avoid "Heartstone" and anything close to another card game's name (Hearthstone).

## One sentence in the final words

> Bind an Ember Crystal to your Vanguard, ascend the Kiln Newt in your Reserve into a
> Cindercrest Drake, play a Cantrip, then attack for 2 Ember and 1 Raw Aether: if
> the opposing Vanguard is defeated, break one of your opponent's Sigils.
