# Darkness Invasion · to-do

What the game still needs before the Darkness Invasion cards
([docs/darkness-invasion.md](docs/darkness-invasion.md),
[docs/darkness-invasion.cards.json](docs/darkness-invasion.cards.json)) can be played.
From a reading check of every effect against the engine on 2026-12-13; nothing has been
played yet. Numbers are DIN collector numbers.

**2026-12-13: sections 1-6 are done.** The cards are imported by `tools/import_din.py`
(hand rules in `tools/din_fx/*.json`); 206 Mira's Ledger draws 1 card in a duel. What is
left is section 7 and the unticked lines of section 8.

Suggested order: 1 → 2 → 3 → 4 → 5 → 6, then import and play-test.

## 1. Data fixes (no code)

### Marked `*new*` but already supported by the engine

- [x] 001 Coalback Pup Lv.12 · Cast a Coal: `extra_cost` {energy: 1, elem: ember} (as Core Kiln Newt)
- [x] 006 Candlehoof Foal Lv.8 · Festival Sparks: `discard_self` n=1, "flip": "tails"
- [x] 010 Dark Cindercrest Drake · Kiln Shot: `either` heads [`discard_self` n=1 elem=ember], tails [`fail`] (its cost always holds Ember)
- [x] 014 Dark Ember Prism Familiar · Toy with the Flame: `either` heads [`plus` 20, `discard_self` n=1 elem=ember]
- [x] 043 Dark Cistern Diviner · Open the Inner Lantern: `extra_cost` {energy: 1} + `draw` n=3
- [x] 047 First-Tide Oracle · Brine of Unmaking: `either` heads [`status` paralyzed], tails [`cooldown`]
- [x] 054 Crescent Mantid · Mantid's Reaping: `cooldown`
- [x] 073 Gutterwax Ooze · Tallow Grip: `either` heads [`plus` 20, `status` paralyzed]
- [x] 097 Dark Stormruff Sentinel · Ambush of Thunder: `either` heads [`either` heads [`bench` 20], tails [`bench` 10]]
- [x] 125 Cobblekin · Set the Enamel: `harden` n=20
- [x] 126 Ossuary Page · Cast the Knucklebone: `either` heads [`plus` 30], tails [`snipe` n=10]
- [x] 138 Dark Vaultbreaker Pack · Topple the Vault: `either` tails [`plus` 20]
- [x] 154 Gilded Aurochs · Stamp the Flagstones: `either` heads [`plus` 10], tails [`switch_foe`]
- [x] 162 Velvet Chorister · Brocade Mantle: `brace` n=10
- [x] 173 Silverglass Kitten Lv.10 · Fling the Toll Coin: `snipe` n=20 who=any, "flip": "heads"
- [x] 184 Dashing Folded Vellum Imp · Rewrite the Vellum: `reresist` elem=choose + `reweak` elem=choose

### Attacks with rules text but no effect at all

- [x] 012 Candlehoof Foal Lv.15 · Cast a Coal: `extra_cost` {energy: 1, elem: ember}
- [x] 016 Coalback Pup Lv.16 · Cast a Coal: `extra_cost` {energy: 1, elem: ember}
- [x] 099 Spark Kit Lv.13 · Empty the Stormvault: `extra_cost` {energy: "all"}

### Wrong parameter names

- [x] `snipe aim=any` → `who: "any"`: 078 Gloaming Flutter, 090 Lodestone Lance, 106 Vesper Ray, 123 Hand of the Unseen, 128 Rune-Charged Blow, 137 Tunnel Beneath the Court
- [x] `charge mult=` needs `name` of the attack, or it does nothing: 028 Brassbell Page Lv.15 (Bell Mallet), 063 Blackthorn Briarling (Blackthorn Charge), 171 Dark Spire Impaler (Impaler's Plunge)
- [x] `per_named` needs `name`: 091 Sparkglass Bead · Bead-String Spark (check: own side only, or both?)
- [x] 085 Stormruff Sentinel · Empty the Stormvault: `discard_self what=all` has no `n`; use n=99 (or add "all")
- [x] 048 Brook Kit · Sluice Bolt: drop `elem=any` from `extra_energy` (it would count nothing)
- [x] 016 Coalback Pup Lv.16 · Fetch from the Market: attacks use `fetch` what=tactic, not `search`
- [x] 179 Dark Chimescale Herald · Light of Ascension: `search what=ascension` → `evolve`
- [x] 191 Ascension from the Ashes: `topdeck what=ascension` → `evolve`
- [x] 197 False Archivist's Revenge: `cost=discard1` → `"cost": {"discard": 1}`
- [x] 198 Hush!, 201 Mira's Wayward Door, 195 Silver Recall Ribbon: tactics take `"flip": true`, not `flip=heads`
- [x] Harmless extras to drop: `flip_times base=true` (188), `pierce all=true` (131)

### Card file and deck list issues

- [x] Use `’` instead of `'` in five Tactic names (Core and the deck lists use `’`; about 40 deck entries miss their card): The Lantern Master's Way, False Archivist's Revenge, The Sexton's Spade, Mira's Wayward Door, Mira's Ledger
- [x] Give all 19 Tactics a `kind`: `normal` (Cantrip) or `divine`
- [x] Settle the 19 Tactics' proposed rarities
- [x] Map ids on import: `raw` → `any`, attack cost `{elem: n}` → list, `ascends_from` → `evolves`, `weakness`/`resistance` → `weak`/`resist`, `withdraw` → `retreat`, `kind` → `type` (`geode` → `energy` with `provides`)
- [x] Geodes: Dewglass, Panacea and Returning Geode `provides: ["any"]`; Sevenfold Geode `provides: ["wild"]`
- [x] Add finishes in `data/foils.json`
- [x] Add the set: `python tools/expansions.py --add=din`, then set name, code and about in `data/expansions.json`

## 2. Bug in the current game

- [x] Primes should give up 2 Sigils, but the code reads `prize` and no card has it, so every Core Prime gives only 1. Set `prize: 2` on the Primes, or derive it from "Prime" in the name in `DB._fill`. The DIN Primes need it too: 017, 039, 045, 076, 098, 188

## 3. Engine fixes the mapped effects need

- [x] Two-coin "if either is tails, nothing": `flip_fail` flips one coin and a second step overwrites the first. Add `n` (or AND the result): 046 Brinecurl Larva Lv.10, 176 Cradleback Guardian
- [x] A failed attack skips all its later steps, so "does nothing **and** takes 20 itself" loses the self-damage: 064 Blackthorn Cavalier · Cavalier's Lunge
- [x] "Only while Asleep": an Asleep creature can't attack, so allow this attack while Asleep; also add `only_if who=self`: 108 Dreamreef Anchorite · Thunderous Snore

## 4. Existing primitives need a new option

### Attacks
- [x] `snipe weakness=true` (apply Weakness and Resistance): 128 Glyphwright Champion
- [x] `attach_from_deck` with `elem`, count (up to n) and onto the attacker: 099 Spark Kit, 115 Drowsy Tide Imp, 026 Lockbreaker Crab · Briny Hoard
- [x] `switch_self may=true` (optional switch): 112 Dark Grandmaster of the Silent Choir
- [x] `pull` before damage, with "may" and "needs a Reserve": 005 Hearthwick Fox · Will-o'-Wick, 141 Dark Glyphwright Champion · Haul from the Ranks
- [x] `flip_times n="attached"` limited to one element, then discard one Crystal per heads: 011 Dark Crownfire Wyrm · Volley of the Black Kiln
- [x] `flip_times` coin count from the attacker's damage counters: 147 Grandmaster of the Living Arch · Seething Arch
- [x] `flip_times` coin count from the opponent's Reserve, counting tails, no W/R: 120 Dark Pendulum Mesmerist
- [x] Recoil per heads after `flip_times`: 132 Glassblade Burrower
- [x] `status` on the attacker only if 2+ heads: 081 Dark Sylvara · Whirl of Black Petals
- [x] `if_status s=poison`: 055 Brocade Basilisk · Deathcap Venom
- [x] `per_named` with a list of names and Reserve only: 062 Roseguard Duelist, 092 Lodestone Mote Lv.12
- [x] `heal_self all` + cure the attacker + Asleep itself: 031 Glacier Selkie · Long Floe Sleep
- [x] Discard all + heal all + clear marks + cure the attacker: 105 Exiled Mirror Scion Lv.67 · Mirror Made Whole
- [x] `devolve who=self`, every stage: 069 Goblet Creeper · Regrow the Goblet
- [x] `snipe` then discard one Crystal from the same target on heads: 087 Orrery Swarm · Orrery Pulse
- [x] `snipe` at one of your own creatures (on tails): 098 Anvilcloud Roc Prime · Wild Anvil Strike
- [x] `snipe` once per heads (2 coins, Reserve only): 129 Basalt Porter · Scatter the Cairn
- [x] Random 0/10/20 to a random Reserve creature, then `switch_foe random`: 144 Dark Ivory Oathkeeper
- [x] `seal` one of the attacker's own named attacks (on tails) + `charge mult name` (on heads): 133 Rune Mason's Apprentice · Measure the Strike
- [x] `disarm` + `root` on the attacker: 171 Dark Spire Impaler · Impaler's Plunge
- [x] `bench` skipping creatures with Dark in the name: 172 Dark Carillon Oracle · Dark Carol
- [x] `brace` before W/R, only against the Defender: 187 Eggshell Cherub · Petitioner's Plea
- [x] `mimic choose` behind a heads coin: 187 Eggshell Cherub · Borrowed Lullaby
- [x] `dodge` as a one-turn mark: 107 Hollow Cantor · Vanish Between Breaths
- [x] An attack version of `scoop` (shuffle self into deck, discard bound cards): 110 Violet Vesper Novice · Fade from the Vesper

### Abilities
- [x] `move_energy to=self`: 009 Kiln Newt Lv.9 · Gather the Coals
- [x] Ability `recover` by name, with a coin: 034 Spiral Reliquary Snail · Lead to the Amber
- [x] Ability `call` (named Base to the Reserve, with a coin): 090 Lodestone Mote · Draw the Lodestone
- [x] On-summon `call` up to 2 Bases: 180 Dark Wyrm of the Last Peal · Summon the Retinue
- [x] On-summon `recover` up to 3 Base/Ascension cards: 116 Dark Dreamreef Anchorite · Draw Up the Anchor
- [x] On-summon `ping` with W/R: 078 Dark Gloamwing Reaver · Ambush from the Belfry
- [x] On-summon scoop of any foe creature to its owner's hand, with a coin: 122 King Behind the Veil · Banish to the Hand
- [x] `cure` usable from the Reserve, with a coin: 162 Velvet Chorister · Chorister's Aid
- [x] Passive `guard` only while Vanguard, "not affected", off under any Affliction: 045 Hoarfrost Swan Prime
- [x] Passive: no attack damage to itself while on the Reserve: 146 Vaultbreaker Pack · Descent to the Vault
- [x] Passive `thorns` that poisons instead of damaging: 060 Thorn Reliquary · Reliquary Venom
- [x] Passive: the opponent's withdraw cost +1 while Vanguard: 074 Dark Blackwax Abbot · Clinging Wax
- [x] Passive: the opposing Vanguard can't withdraw: 165 Hearthsleep Giantling · Block the Hearth Door

### Tactics
- [x] `search` with filters: by name + `or_ashes` (189 Unearth the Amber), Native Ascension (190 Shard of the Pale Moon), Dark Ascension (194 The Lantern Master's Way)
- [x] `search look=7`, a Base or Ascension card: 192 Grand Lantern of Calling
- [x] Tactic cost "discard 2 Crystals from hand" (`what` on `discard`) + `revive`: 193 Grand Rekindling Rite
- [x] `recover` into the deck instead of the hand, up to 3: 202 Midnight Scavenging
- [x] Look at the hand + choose one Tactic to shuffle back: 203 Black Lantern Ambush
- [x] `scoop` keeping bound cards in the hand: 195 Silver Recall Ribbon

## 5. New primitives

### Attacks
- [x] Discard up to n Crystals of an element for damage per Crystal (from self or all your creatures; to the Defender or spread over chosen targets): 007 Pyrecrest Courser · Pyre Gallop, 008 Crucible Imp Lv.27 · Feed the Crucible, 148 Cathedral Colossus · Cathedral Barrage
- [x] May discard 1 Crystal → 10 to a Reserve creature: 013 Dark Pyrecrest Courser · Pillar of the Pyre
- [x] Flip until tails, discard one element's Crystal per heads from a chosen foe creature: 017 Crown of Ash Phoenix Prime · Parch the Wells
- [x] Damage taken next turn is doubled (mark): 026 Lockbreaker Crab · Two-Edged Claws
- [x] Your damaged Tide creatures have no Weakness next turn: 027 Compass Shard · Wayfinder's Beam
- [x] Spare Crystals beyond the cost → damage spread over the Reserve (max 20): 033 Reef Quillwyrm · Quill Depth Charge
- [x] Hit back for the same damage next turn, even when defeated: 036 Dark Fathom Diver · Mirrored Shell
- [x] Search the deck for a named Exalted card and put it on the attacker: 038 Brinecurl Larva Lv.6 · Leap to the Ninth Wave
- [x] Heads: 1–2 random foe creatures take 20 and lose a random Crystal: 044 Dark Astral Wayfinder · Star-Shower Spin
- [x] One coin per Tide Crystal, draw 2 per heads: 047 First-Tide Oracle · Oracle's Grasp
- [x] 10 to any foe creature + switch off that creature's Ability until the end of the next turn: 072 Dark Brocade Basilisk · Basilisk Stare
- [x] The opponent places 3 markers, 10 per marker, no W/R: 075 Dark Amberhart Guardian · Thorn Markers
- [x] Two-coin results table (HH / HT / TT): 076 Dark Thousand-Ring Stag Prime · Thousand-Ring Blight
- [x] Count named creatures in play (both sides), damage per count, then hit each of them: 083 Dark Twin Flue Fiend · Chorus of Flues
- [x] 10 × one element's Crystals on a chosen foe creature, no W/R: 089 Stormruff Sentinel · Broken Stormglass
- [x] Move a basic Crystal between the opponent's creatures: 093 Dark Orrery Swarm · Lines of the Orrery, 123 Exiled Mirror Scion Lv.30 · Rearrange the Facets
- [x] Move all your Crystals to your Reserve (or discard them): 095 Dark Thunder Censer · Scatter the Censer Sparks
- [x] 10 × one element's Crystals on every foe creature: 101 Exiled Mirror Scion Lv.54 · Crushing Veil
- [x] Look at the opponent's hand, 10 per Tactic: 103 Shroud Usher Lv.26 · Rattle the Hand
- [x] Base damage × n against one element (`elem_bonus`): 107 Hollow Cantor, 121 Grandmaster of the Silent Choir · Panic of the Choir
- [x] +10 per Sigil the opponent has taken: 109 Shroud Usher Lv.25 · Usher's Grudge
- [x] Heads: a random Tactic from the opponent's hand into their deck: 117 Dark Shroud Usher · Pester the Hand
- [x] Heads: a random foe creature + bound cards into their deck: 118 Dark King Behind the Veil · Sweep from the Board
- [x] Discard all, move all own damage to the Defender: 121 Grandmaster of the Silent Choir · Return the Wounds
- [x] One coin per Dark creature in your Reserve, +20 per heads: 124 Grey Reliquary Exiled Mirror Scion · Amplify the Dark Choir
- [x] Mill own top 5, Stone Crystals among them to the hand: 130 Bastion Lancer · Quarry the Mountain
- [x] The opposing Vanguard + bound cards into their deck (needs a Reserve): 142 Dark Grandmaster of the Living Arch · Hurl from the Arch
- [x] Unless defeated, heads: Relics and Crystals on the Defender back to the hand: 156 Pennant Falcon · Pennant Twister
- [x] Flip until tails, draw per heads: 181 Silverglass Kitten Lv.14 · Silver Windfall

### Abilities
- [x] Once a turn, coin: heads the opposing Vanguard gets status s, tails your own Vanguard does: 080 Dark Thornweaver (Confused), 119 Pillowshade Novice (Asleep)
- [x] When defeated, coin: 20 × Tide Crystals to the attacker: 039 Dark Ninth Wave Kraken Prime
- [x] Coin: +10 this turn for creatures from Sealed Amber Fossil: 041 Spiral Reliquary Snail Lv.20
- [x] Replace itself with a random Compass Shard from the deck: 044 Dark Astral Wayfinder · Star Reborn
- [x] Your Grove creatures ignore Weakness: 058 Lantern Chrysalis
- [x] Coin: Poison does 20 until the end of your next turn: 070 Twin Flue Fiend · Mist of the Twin Flue
- [x] No Tactics can be played (both players): 081 Dark Sylvara · Pollen Interdict
- [x] Discard 1 to draw 1: 111 Dark Hollow Cantor
- [x] While on the Reserve, no Weakness or Resistance anywhere: 113 Glasswall Apprentice
- [x] Shuffle the opponent's damage counters at random (no defeat): 118 Dark King Behind the Veil
- [x] Your Dark creatures' attacks: coin, coin → +20 / +10 (once even with two copies): 124 Grey Reliquary Exiled Mirror Scion
- [x] Coin: Ascension cards of a Fossil-line creature back to the hand: 167 Amber Buckler Beetle
- [x] A Dark Vanguard takes a random 0/10/20 less: 172 Dark Carillon Oracle
- [x] Draw 1, then put a hand card on top of the deck: 186 Wyrm of the Last Peal

### Tactics
- [x] All Abilities off until the end of the opponent's next turn: 200 Smother the Lanterns
- [x] Alternating coins, 10 to the loser's Vanguard: 199 The Sexton's Spade
- [x] Heads: up to 3 random cards from the opponent's hand into their deck: 204 The Black Lantern Snare

## 6. Engine work (new state or hooks)

- [x] Skip the opponent's next draw: 015 Dark Ninewick Vixen · Riddle of the Vixen
- [x] Hook after a new Vanguard is promoted (it gets Poisoned): 070 Twin Flue Fiend · Flue Detonation
- [x] Counters on a creature (Larder, max 2; spend for +30 each): 185 Ravenous Hearthsleep Giantling · Raid the Larder, Roll Through the Hall
- [x] Hook when a creature withdraws: 075 Dark Amberhart Guardian · Briar Snare, 138 Dark Vaultbreaker Pack · Open the Sinkhole
- [x] Confusion self-damage counts as the creature's damage (+30): 139 Dark Brazen Bell Ogre · Ogre's Madness
- [x] Bellstar Effigy uses Pendulum Mesmerist's attacks: 104 Pendulum Mesmerist · Strings of the Effigy
- [x] Sigils: swap one with the top deck card (168 Tallow Mouse · Swap the Oath); both players' Sigils face up for the game (207 The Black Lanterns Arrive!)
- [x] A Tactic that ends the turn, with the opponent drawing during your turn: 205 Misprint in the Index
- [x] The opponent decides (accept/decline), both search face down at once; AI and online: 196 Gauntlet at the Gate!
- [x] Crystal "when bound from hand" effects: 208 Dewglass Geode (heal 10), 209 Panacea Geode (cure), 210 Sevenfold Geode (10 damage)
- [x] Crystal that returns to the hand when it goes from play to the Ashes: 211 Returning Geode
- [x] Decide what 206 Mira's Ledger does in a duel (its text is a story trade item, no effect)

## 7. Story systems (not in the game at all)

- [ ] Bastion oaths as house rules for a duel (docs/darkness-invasion.md, "The bastion oaths")
- [ ] Abbess Vesper Hollin's three liturgies, one chosen per duel
- [ ] Castellan Osric Thane's deck rule (all Four Crowns)
- [ ] King Gildemar: best two of three, one of four decks at random
- [ ] Lantern Tokens, Archive Press unlocks, opponents' decks (docs/darkness-invasion-decks.md)

## 8. Then

- [x] Write all 211 cards into `data/cards/din/` and add the deck lists (167 decks: 164 lists and 3 practice opponents; `tools/import_din_decks.py`)
- [x] Lab card per new primitive in `data/lab/lab_din_*.json`; run `python tools/lab_run.py`
- [x] Regenerate `docs/primitives.md` (`tools/primitives_doc.py`) and `docs/card_details.md` (`tools/card_details.py`)
- [x] Art: 211 pictures in `art/cards/din/`
- [x] Wide twins in `art/cards_wide/din/` (all 211) and the 30 Core cards that had none (`art/preview/concepts/din/wide/seam.py`, which now takes Core art that is not quite square)
- [x] AI play-test (logged AI games with the lab and DIN decks)
- [x] Card check (2026-12-13): every DIN attack, ability, Tactic and Crystal played on a staged board, from
  your seat (windows answered by script) and by the AI, also with a deck holding nothing to find:
  `--card-check=din [--card-round=N] [--card-snap=<dir>] --card-out=<file>` (scripts/game/card_check.gd).
  Fixed from it: searches with nothing to find now show the deck (The Lantern Master's Way and every
  narrowed search); named Basic searches (`call` `names`) matched full names and never found anything;
  Resistance/Weakness choices left out Stone ("other than Native"), the AI's did nothing, Rewrite the
  Vellum's "may" had no skip; the AI's discard-for-damage ignored its `max`; Wardhound's Warning took
  its 10 off after Weakness instead of before.
- [ ] Play-test by hand: windows were answered by script (and two looked at), not by a person; online play
