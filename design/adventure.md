# Adventure mode

A single-player journey through the six realms of [world.md](world.md). The player
walks a map, duels the people who live there, earns cards, and builds a deck as they
go. First draft: every name and number is a proposal.

This file is the overview. The detail is in [lore.md](lore.md) (history and the
story's truths), [npcs.md](npcs.md) (the full cast) and
[progression.md](progression.md) (order, difficulty, rewards, save data).

## The pitch

> The crystals are going grey. You are a new duelist from Waymeet with a clear-furred
> Prism Kit and a borrowed deck. Walk to each realm, win the trust of its people, and
> relight its Great Seal before the colour goes out of the world.

Why it suits this game: the card pool is already six colours with strong identities,
there are 50 ready-made decks to hand to opponents, seven duelling grounds already
exist as scenes, and the AI can already play any deck.

## The story in five beats

1. **Waymeet.** Colour is draining from the Crownlands' crystals; they turn to plain
   stone. The High Archivist sends you out with a Prism Kit that has not chosen its
   colour — the one creature the greying cannot touch.
2. **Five realms.** Each realm's Great Seal is dimming for its own reason, and each
   reason is a local quarrel you settle by duelling: a guild election in Cinderhold, a
   salvage dispute in the Pearl Reach, the wedding of Rose and Thorn, a storm that
   will not break, a ball that will not end.
3. **The pattern.** In every realm someone has been buying grey crystals: the
   **Collector**, a duelist whose deck has no colour at all.
4. **The Archive.** Back in the Crownlands, the trail leads under the Endless Archive
   to the place where the first shard fell.
5. **The Unwritten.** The Collector is trying to put the Aether back together, which
   would end the six colours. The last duel is against a deck built from all of them.
   Afterwards the Opal Wishling, the shard that never chose, is yours.

## How it plays

### The map

A node map, one screen per realm, plus the world map that joins them.

| Node | What happens there |
|---|---|
| **Town** | Safe. Shop, deck editor, card trader, healer of nothing (duels do not carry damage over), 3–5 townsfolk to duel for small rewards, one side quest. |
| **Road** | 2–4 duels in a row against wanderers; pick one of three reward cards after each. |
| **Academy** | A teaching place. 3 lessons (puzzle duels: fixed hands, "win this turn"), then the exam against the Dean. Teaches the realm's mechanic. Rewards its signature Grimoire cards. |
| **Kingdom seat** | The realm's court. A story duel whose winner settles the local quarrel. Unlocks the dungeon. |
| **Dungeon** | 4–5 duels without visiting town, under the realm's **Terraform** (a standing rule for both sides). Your deck is fixed on entry. Ends at the boss. |
| **Boss** | The realm's Prime. Wins the **Great Seal** of that colour. |

Realms can be done in any order after the first; opponents scale with the number of
Great Seals held.

### Duels

Standard rules as they are today. Three sizes, so a road is not as long as a boss:

| Size | Deck | Seals to break | Used for |
|---|---|---|---|
| Skirmish | 30 cards | 3 | townsfolk, roads |
| Duel | 60 cards | 4 | academies, courts, dungeon rooms |
| Grand duel | 60 cards | 6 | bosses |

(Seals are today's Prize cards. A smaller Seal count is a game-rule option, not a
card change.)

### Your deck

- Start with a 30-card starter and a Prism Kit.
- Win cards from duels (choose 1 of 3), buy them in towns with **shards** (the
  currency), and trade duplicates.
- Each Great Seal raises what you may play: after two Seals, Exalted creatures; a
  realm's Prime only after you beat it.
- The **Prism Kit** is the companion. It is in every deck you build, and after the
  first realm it may ascend into that realm's Prism. (Today only Ember, Tide and
  Storm Prisms exist. Grove and Veil Prisms would be new cards: listed under "What
  needs building".)

### Realm rules — Terraforms

Each dungeon has one standing rule, built from effects the game already has. They are
also the natural first **Terraform** (Field) cards.

| Realm | Terraform | Rule for both duelists |
|---|---|---|
| Cinderhold | **The Great Kiln** | Ember attacks do 10 more. At the end of each turn the Vanguard with the most crystals discards one. |
| Pearl Reach | **The Ninth Wave** | Every ninth turn, both Vanguards return to the Circle and a new one is chosen. Withdrawing costs 1 less. |
| Thornwood | **The Hedge Between** | Poison does 10 more. A creature that withdraws takes 10. |
| Skyreach | **The Anvil Overhead** | At the start of each turn, flip: heads, 10 to a random creature in play. |
| Noctis | **The Endless Ball** | Asleep creatures stay asleep on a failed flip **and** their owner draws a card. No creature can be healed. |
| Crownlands | **The Reading Room** | Each duelist may play a second Divine in a turn by discarding 2 cards. |

## The realms

Each has the five places the brief asks for — **town, academy, kingdom, dungeon,
boss** — and uses decks that already exist in `data/decklists.json` (named in
*italics*).

### 0. The Crownlands — Stone — start and finale

| Place | Name | Who you duel | Deck today |
|---|---|---|---|
| Town | **Waymeet** | Market folk; your rival **Tamsin**, a young marten (Mira the Copyist's sister) who started the same day | *The Little Menagerie*, *The Dune Squeak* |
| Academy | **The Endless Archive** | Three reading-room puzzles; exam against **High Archivist Oriel** | *The Seven-Facet Window* |
| Kingdom | **The High Aerie** | The Crown's tourney: **Sir Bastion** the Lancer, then the **Herald** | *The Red-Hot Lists*, *Wings Above the Spires* |
| Dungeon | **The Greywall Deeps** (first visit), **Under the Archive** (finale) | Masons, moles, a walking wall; later the Amber Age | *Wardens of the Stone*, *The Shaking Vault*, *Diggers of the Amber Vault* |
| Boss | **Grandmaster of the Living Arch** (first visit); **the Collector** (finale) | | *The Grandmaster's Reckoning*; *The Unwritten Crown* |

The first visit is the tutorial: town → Archive lessons → Greywall. Ground: stone hall.

### 1. Cinderhold — Ember

*The quarrel:* the smith guilds are choosing a guildmaster, the Great Kiln is
cooling, and nobody will stoke it until the vote is done.

| Place | Name | Who you duel | Deck today |
|---|---|---|---|
| Town | **Kilnhaven** | Apprentice smiths, a glassblower, the festival's Vixen (a trickster side quest: find the real one among nine) | *Friends of the Kiln*, *The Endless Relay* |
| Academy | **The Crucible** | Lessons in spending: win with the last crystal. Dean: **Forgemistress Brann**, a soot-grey hound | *Stoke the Crucible* |
| Kingdom | **The Guild Hall** | The election, fought as a three-duel bracket | *The Open Furnace*, *The Kiln and the Grove* |
| Dungeon | **The Throat of Ashmother** | Descent through lava tubes, under The Great Kiln | *The Three Lanterns* (rename: *The Three Prisms*) |
| Boss | **Ash Phoenix Prime**, on the caldera floor | | *Coronation of the Ash Phoenix* |

Ground: forge. Reward: Ember Great Seal; Kiln Newt line; Cinder Spur.

### 2. The Pearl Reach — Tide

*The quarrel:* the Divers' Guild and the Lockbreaker crabs both claim a wreck, and
whatever lives under it has stopped the tides.

| Place | Name | Who you duel | Deck today |
|---|---|---|---|
| Town | **Brinemouth** | Dock hands, a net-mender, the ferry turtle's passengers | *The Diver's Companions*, *The Stilled Tide* |
| Academy | **The Lighthouse College** | Lessons in patience: survive five turns, then win. Dean: **Keeper Halcyon**, a grey heron | *The Gate Wardens* |
| Kingdom | **The Admiral's Deck** (a raised flagship used as court) and, in the north, **the Frost Chapel** | The Admiral; the Lockbreaker captain; optional: the Hoarfrost Swan | *Open the Floodgates*, *The Lockbreaker Fleet*, *Lake of the Hoarfrost Swan* |
| Dungeon | **The Drowned Palace** | Sunken halls, under The Ninth Wave | *The Deep Procession*, *The Severed Facets* |
| Boss | **Ninth Wave Kraken Prime**, in the throne room | | *The Deep Procession* (boss tuning) |

Grounds: reef, frost. Reward: Tide Great Seal; Brinemouth Page line; Shellguard Brooch.

### 3. The Thornwood — Grove

*The quarrel:* the once-a-generation wedding of the Rose Court and the Thorn March
is off, the Gate is shut, and the forest is taking sides.

| Place | Name | Who you duel | Deck today |
|---|---|---|---|
| Town | **Sporehollow** | Mushroom folk, the squirrel Council (which adjourns mid-duel if it is losing: a comic forfeit) | *The Winged Vitrines*, *The Wildwood Procession* |
| Academy | **The Night Garden** | Lessons in slow wins: poison, sleep, roots. Dean: **the Quillwing Enchanter** | *The Belladonna Chalice* |
| Kingdom | **The Rose Gate** and **the Thorn Throne** | Duel **both** the Queen and the King; the order you choose changes the wedding scene. **Sylvara** is the go-between | *The Rose Court in Bloom*, *Courtship at the Briar Gate*, *Garden of the Thornweaver* |
| Dungeon | **The Hungry Garden** then **the Black Chapel** | Plants that invite you to dinner; living wax, under The Hedge Between | *The Laboratory March*, *The Alchemist's Cabinet* |
| Boss | **Thousand-Ring Stag Prime**, in the Deepwood | | *Court of the Acorn Fawn* |

Ground: forest. Reward: Grove Great Seal; a Briarling of each court; Dewglass Phial.

### 4. Skyreach — Storm

*The quarrel:* the Anvil has stopped giving lightning. The farms are dark, the kites
are grounded, and the Roc has not been seen.

| Place | Name | Who you duel | Deck today |
|---|---|---|---|
| Town | **Kite Town** | Kite makers, lightning farmers, a bottle seller; every house has a Spark Kit | *The Calling Reed*, *The Vellum Shock* |
| Academy | **Stormwatch** | Lessons in nerve: puzzles with a known coin. Dean: **the Dice Witch** | *Shattering Stormglass* |
| Kingdom | **The Sky Harbour** | The Harbourmaster's court aboard a cloud ship; a race up the kite lines told as three quick skirmishes | *Flash of the Orrery*, *Siege of the Seven Bells* |
| Dungeon | **The Climb** | The cable-car line into the cloud, under The Anvil Overhead | *Flash of the Orrery* (harder list) |
| Boss | **Anvilcloud Roc Prime**, on top of the Anvil | | *Eyrie of the Anvilcloud Roc* |

Ground: spire. Reward: Storm Great Seal; a Spark Kit; Calling Horn.

### 5. Noctis — Veil

*The quarrel:* the ball in Masque cannot end until its host arrives, and the host is
the King nobody can see.

| Place | Name | Who you duel | Deck today |
|---|---|---|---|
| Town | **Masque** | Masked dancers; you must duel to learn who is under each mask. The mime frog. The dream-eater's stall | *The Unwritten Sigil*, *The Vault Salvage* |
| Academy | **The Moon Abbey** | Lessons in moving wounds. Dean: **the Grandmaster of the Silent Choir** (the whole duel is in silence: no sound but the cards) | *Dissonance at Vespers*, *The Grand Veil Invocation* |
| Kingdom | **The House of Mirrors** | The **Mirror Scion**, exiled heir; you fight beside or against them (a branching choice) | *The Alchemist's Cabinet* |
| Dungeon | **The Crypt Road** | Ushers who bow you onward, under The Endless Ball | *The Feast of Sleep* |
| Boss | **King Behind the Veil** | Not a Prime: the one boss you never see. His card art is the curtain | *The Grand Veil Invocation* (boss tuning) |

Ground: sanctum. Reward: Veil Great Seal; Votive Wisp line; Moonwell Elixir.

## The cast

**Duelists who recur**

| Who | What they are | Role |
|---|---|---|
| **You** | Player-chosen animal folk and name | |
| **The Prism Kit** | Companion | Comments on places; takes a colour after the first Seal |
| **Tamsin** | Rival, a pine marten | Meets you in every realm with a deck of that realm's colour, one step ahead |
| **High Archivist Oriel** | Mentor, a barn owl | Sends you out; knows more than she says |
| **Pell the Motley** | Jester | Turns up in every town with a nonsense deck and a real prize |
| **The Tollgate Witch** | Border toad | Guards each realm's gate: a toll duel to enter |
| **The Collector** | Antagonist; species hidden under a grey cloak until the end | Buys greyed crystals; deck of Mimics, Folded Vellum, Mirror Scion |

**Town duelists** come from the cards themselves: every Ally card (Mira, Brother
Sable, the Creature Broker…) is someone you can meet, duel and then own as a card.

## Rewards and progress

- **Great Seals** (6): story progress, and they tint the main menu's crystal.
- **Cards**: every creature line has one place where it is won first.
- **Shards**: currency for shops.
- **Bestiary**: The Gilded Bestiary becomes the collection screen: each creature's
  lore from the card files unlocks when you first own it.
- **After the story**: rematches at boss tuning, the Aerie's endless tourney, and
  the Stair Monastery's 700 steps (a ladder of duels with a fixed deck).

## What exists and what needs building

| Have today | Needs building |
|---|---|
| Rules, AI opponent, 228 cards, 50 decks | World map and node map scenes |
| 7 grounds (forest, forge, frost, reef, sanctum, spire, hall) | Dialogue boxes and NPC portraits (the Ally cards' art can double as portraits) |
| Deck editor and saved decks | Save file: owned cards, shards, Seals, quest flags |
| Per-deck AI play | Skirmish size (deck size and Seal count as options) |
| Field and Gear rules in the engine | Six Terraform cards and a few Relics (new cards) |
| | Puzzle duels (start from a set board) |
| | Reward picker, shop, trader |
| | Optional new cards: Grove Prism, Veil Prism |

**A sensible first slice:** Waymeet + the Archive's lessons + Greywall Deeps + the
Grandmaster. One town, one academy, one dungeon, one boss, all Stone, using only
decks and a ground that already exist. It proves the loop before any new art.
