# Progression

How the player moves through adventure mode: the order of chapters, what gates
what, how opponents get harder, what is earned where, and what has to be saved.
People: [npcs.md](npcs.md). Story: [lore.md](lore.md). Places:
[adventure.md](adventure.md). First draft: every number is a starting point to tune.

## Shape of the journey

```
Prologue      Act I            Act II (any order)                 Act III
Waymeet  ->   Greywall    ->   Cinderhold   Pearl Reach      ->   The Archive
tutorial      Stone Seal       Thornwood    Skyreach              the crater
                               Noctis (needs 2 Seals)             Opal Wishling
              High Aerie opens the roads          High Aerie tourney
```

| Chapter | Where | Needs | Ends with | Player's Seals after |
|---|---|---|---|---|
| 0 Prologue | Waymeet, the Archive | — | Oriel's exam | 0 |
| 1 The Keystone | Greywall | Prologue | Grandmaster Aldous | 1 (Stone) |
| 2–5 The Colours | Cinderhold, Pearl Reach, Thornwood, Skyreach in any order | Stone Seal, and the Herald's leave | each realm's boss | 2–5 |
| (2–6) The Night | Noctis | any 2 colour Seals (the valley road is closed to newcomers) | King Behind the Veil | — |
| 7 The Tourney | High Aerie | 4 Seals | the Herald; Sir Bastion | — |
| 8 The Crater | Under the Archive | all 6 Seals | Hollin Greyshell | 6 + Opal Wishling |
| Post-game | everywhere | finale | — | — |

Inside a realm the order is fixed: **toll gate → town → road → academy → kingdom
seat → dungeon → boss**. Town side quests and the optional places (Frost Chapel,
Tollmere, the Stair Monastery) can be done at any time once reached.

Expected length: prologue 30 minutes; each realm 1.5–2 hours; finale 1 hour. About
12 hours for the story, 20 with everything.

## Duelist rank

Rank is the player's standing under the Compact. It rises with Great Seals and is
what loosens deck-building limits, so the early game is small and readable.

| Rank | Reached at | Deck size | Copies of a card | May play | Seals to break in your duels |
|---|---|---|---|---|---|
| **Novice** | start | 30 | 2 | Fledglings and Ascended; Cantrips | 3 |
| **Initiate** | Stone Seal | 40 | 3 | + Exalted; + Divines | 4 |
| **Adept** | 2 Seals | 50 | 4 | + Twin Geode | 4 |
| **Warden** | 3 Seals | 60 | 4 | + one Prime you have beaten | 5 |
| **Master** | 5 Seals | 60 | 4 | + any Primes you have beaten | 6 |
| **Grandmaster** | finale | 60 | 4 | everything, including Opal Wishling | 6 |

A realm's **Prime** can go in your deck only after you have beaten it. The Prism Kit
is always allowed and always one copy free of the copy limit.

## Difficulty

Three levers, all of which exist or are cheap.

**1. Opponent tier** (how the AI's deck and play are tuned)

| Tier | Deck | AI behaviour | Used for |
|---|---|---|---|
| 1 | 30-card cut, no Exalted, few Grimoire cards | plays a card, attacks if able; no withdrawing | prologue |
| 2 | 30–40 cards, one Exalted line | binds crystals sensibly | Greywall, first realm's town |
| 3 | full list | current AI | academies, courts |
| 4 | full list, opening hand guaranteed a Fledgling of its main line | current AI + looks one turn ahead for a banish | dungeons |
| 5 | full list, tuned copy counts | as 4, and draws one extra card on its first turn | bosses, post-game |

**2. Realm order.** Colour realms scale with the Seals the player holds when they
enter, so any order works:

| Seals held on entry | Town / road | Academy / court | Dungeon | Boss |
|---|---|---|---|---|
| 1 | 2 | 2 | 3 | 3 |
| 2 | 2 | 3 | 3 | 4 |
| 3 | 3 | 3 | 4 | 4 |
| 4 | 3 | 4 | 4 | 5 |
| 5 | 4 | 4 | 5 | 5 |

**3. Size.** Skirmish (3 Seals), duel (4), grand duel (6) — see adventure.md.

**Losing** costs nothing but the attempt: retry at once, or go back to town. A
dungeon run is lost as a whole (restart from its first room), which is the one
place failure bites.

**Suggested order** for a first-time player, by matchup (each realm's colour is
weak to the next one's cards): Cinderhold → Pearl Reach → Thornwood → Skyreach →
Noctis. The Prism Kit's choice of colour nudges this: a Tide Prism makes Cinderhold
easy.

## What you start with

**Starter deck (30 cards), "The Waymeet Satchel"** — all Stone, so it works with
any crystals and teaches the basics without colour costs:

| Cards | Why |
|---|---|
| Prism Kit ×1 | the companion |
| Pebble Mole ×2, Vaultbreaker Pack ×1 | a simple Ascension |
| Tallow Mouse ×2, Wicktooth Prowler ×1 | cheap attacker |
| Giltwing Fledgling ×2, Pennant Falcon ×1 | teaches switching |
| Silverglass Kitten ×2 | card draw on a coin |
| Cobblekin ×2 | coin flips |
| Mira the Copyist ×2, Dewglass Phial ×2, Change of Guard ×1 | first Cantrips |
| Stone Crystal ×11 | |

After the prologue the player picks **one colour bundle** (10 cards: one line, six
crystals, one Cantrip) from Ember, Tide or Storm — the three colours the Kit can
take — which sets its likely Ascension.

## Rewards

### What a duel pays

| Duel | Shards | Card reward |
|---|---|---|
| Skirmish, first win | 20 | the NPC's **Gives** card |
| Skirmish, rematch | 5 | — |
| Duel, first win | 50 | Gives card + pick 1 of 3 from the realm pool |
| Dungeon room | 30 | pick 1 of 3 |
| Boss | 200 | Great Seal, the boss's line, a Terraform |
| Puzzle lesson | 15 | a Grimoire card |
| Flawless (no Seal of yours broken) | +50% | — |

### What shards buy

| Item | Price |
|---|---|
| Fledgling or basic Cantrip | 30 |
| Ascended | 80 |
| Exalted | 200 |
| Divine | 150 |
| Basic crystals | free, unlimited, from any town |
| Twin Geode | 100 |
| Sell-back to Brother Sable | a quarter of price |

A realm should pay about 1,200 shards in total, enough for one Exalted line and a
handful of Cantrips beyond what is won.

### Where cards are first won

Every line has one home, so the collection fills as a map of the journey.

| Place | Creature lines won there | Grimoire cards |
|---|---|---|
| **Waymeet** | Tallow Mouse, Pebble Mole, Silverglass Kitten, Prism Kit | Mira the Copyist, Dewglass Phial, Change of Guard, Prospector's Compass |
| **The Archive** | Folded Vellum, Sealing-Wax Mimic | Oriel's Understudy, The Gilded Bestiary, Index of the Endless Archive |
| **Greywall** | Rune Mason's Apprentice, Cobblekin, Cairncoil Wyrmling, Dune Thimble | Sever the Bond, Crystal Dowsing |
| **High Aerie** | Giltwing Fledgling, Needle Rook, Twinquill Runner, Rampart Calf | Calling Horn, Call the West Wind |
| **Pilgrim Road** (between realms) | Wandrush Pilgrim, Ossuary Page, Salvebearer, Cradleback Guardian, Gilded Aurochs, Ribbonjaw, Hearthsleep Giantling | Brother Sable, Reed of Returning, Recall Ribbon |
| **Tollmere** (optional) | Clapper Imp, Bellcoil Wyrmling, Hushbell Dormouse, Bellstar Starling | Tollmere Cure-Bell, Starling Decoy |
| **Stair Monastery** (post-game) | Sigilfist Initiate, Ribbonstep Initiate | The Mender's Bargain |
| **Cinderhold** | all seven Ember lines | Cinder Spur, Rekindle, Shatter the Geode |
| **Pearl Reach** | all Tide lines (Rimewhisker and the Swan at the Frost Chapel) | Shellguard Brooch, Sanctuary of Still Water |
| **Thornwood** | all Grove lines | Rite of Unmaking |
| **Skyreach** | all Storm lines | The Dice Witch, Wheel of Return, Deep-Vein Dowsing |
| **Noctis** | all Veil lines except the Wishling | Moonwell Elixir, Ash-Sifter's Rod |
| **Any Tollgate** | — | The Tollgate Witch (beat all six) |
| **Any town** | — | Pell the Motley (beat him in all six); The Creature Broker (trade with him five times) |
| **Under the Archive** | Amber Buckler Beetle, Relicwing Predator, Spiral Fossil | Sealed Amber, Rite of Coronation, High Archivist Oriel |
| **The crater** | Opal Wishling | — |

### Other unlocks

| Unlock | When |
|---|---|
| Prism Kit ascends | after the first colour Seal (to that colour if Ember, Tide or Storm; otherwise the player's bundle colour) |
| Bestiary lore page | first time a creature is owned |
| Ground for free play | beat its realm's boss |
| Terraform card | beat its realm's boss |
| NPC rematch at tier 5 | finale |
| Aerie endless tourney | finale |
| Stair Monastery ladder | finale |

## Choices that carry

Small, few, and remembered: they change stock, one scene and one line of the ending.

| Realm | Choice | Carries as |
|---|---|---|
| Cinderhold | guildmaster: Orrin, Lumen or Maro | Kilnhaven shop: attackers, Grimoire cards, or cheaper everything |
| Pearl Reach | Divers, Lockbreakers, or a split | shop: Trinkets, creatures, or both at a markup |
| Thornwood | Queen first or King first | which monarch's card is given; the wedding scene |
| Noctis | ally with or duel the Mirror Scion | his card now or after the finale; whether he appears at the crater |
| All | Tamsin beaten in every realm | she lends one card for the last duel |

## What must be saved

One save file per adventure. The fields, as a starting schema:

| Field | Type | Notes |
|---|---|---|
| `player` | name, folk | chosen at the start |
| `rank` | 0–5 | derived from seals, stored for speed |
| `seals` | set of colours | Great Seals held |
| `shards` | number | |
| `collection` | card name → count | card names are keys, so the rename table (README) must be applied to saves too |
| `decks` | list of decks, one active | same format as today's saved decks |
| `kit` | none, ember, tide, storm | Prism Kit's colour |
| `chapter` | id | furthest story point |
| `nodes` | node id → locked, open, cleared | per realm map |
| `npcs` | npc id → wins, losses, reward taken | drives Gives and rematch pay |
| `flags` | name → value | the choices above; side quests |
| `dungeon` | realm, room, deck snapshot | only while inside one |
| `bestiary` | set of card names seen / owned | |
| `stats` | duels, flawless wins, turns | for the post-game board |

## Data to author

To make the plan buildable, three tables need to become data files (suggested:
`data/adventure/*.json`), each row already sketched in this folder:

| File | One row is | Source |
|---|---|---|
| `npcs.json` | id, name, realm, node, deck, tier or "scaled", size, gives, shards, lines of dialogue | npcs.md |
| `nodes.json` | id, realm, kind (town, road, academy, court, dungeon, boss), needs, npcs, terraform | adventure.md and the chapter table above |
| `ranks.json` | rank, seals needed, deck size, copy limit, allowed kinds, seal count | the rank table above |

Also needed: 30-card cuts of the decks marked *(30)* in npcs.md, and the starter
deck above.

## Build order

Each step is playable on its own.

| Step | What | Proves |
|---|---|---|
| 1 | Save file, collection, rank limits in the deck editor | owning cards works |
| 2 | Duel sizes (30 cards / 3 Seals) and an NPC table driving the AI's deck | a duel can be launched from data |
| 3 | Waymeet as a node map: four NPCs, shop, reward picker | the loop: duel → reward → rebuild |
| 4 | Archive lessons (set-board puzzles) and Oriel's exam | teaching |
| 5 | Greywall: dungeon run, boss, first Great Seal, rank up | a whole chapter |
| 6 | Tiers and scaling; toll gates; the world map | Act II's frame |
| 7 | One colour realm end to end (Cinderhold: fewest lines) with its Terraform | the template for the other four |
| 8 | Remaining realms, then the finale | content |
| 9 | Post-game ladders | replay |
