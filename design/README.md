# Aetherfall — design folder

This folder is the plan for redrawing every card and for the adventure mode. Nothing
here changes the game yet: it is the description we judge the visuals against before
any picture is made or any card is renamed.

**Status: first draft, for review.** Every name in it is a proposal.

## Why a redraw

Put side by side, the creatures of one crystal colour blur together:

- the creature's body, its costume and the backdrop all use the element's one palette;
- nearly every creature carries the same lantern, bell, gear and gem;
- different animals share one coat (every Tide animal is white and navy);
- same pose, same smile, same swirl behind.

The cure is in [art_direction.md](art_direction.md): the element keeps the frame, the
crystal and the magic; the creature gets its own body colours, its own single prop,
its own shape and its own place in the world.

## What is in here

| File | What it holds |
|---|---|
| [world.md](world.md) | The world: the Aetherfall, the six realms, who lives where. |
| [terms.md](terms.md) | The game's final vocabulary (Vanguard, Crystal, Aether, Sigils …). |
| [art_direction.md](art_direction.md) | The rules a picture must pass, and how to check a set of them. |
| [cards/ember.md](cards/ember.md) | Ember creatures, line by line. |
| [cards/tide.md](cards/tide.md) | Tide creatures. |
| [cards/grove.md](cards/grove.md) | Grove creatures. |
| [cards/storm.md](cards/storm.md) | Storm creatures. |
| [cards/void.md](cards/void.md) | Void creatures. |
| [cards/stone.md](cards/stone.md) | Stone (neutral) creatures. |
| [cards/grimoire.md](cards/grimoire.md) | The 34 tactic cards and the 7 crystals. |
| [adventure.md](adventure.md) | Adventure mode: the journey, the places, the duelists, the bosses. |
| [lore.md](lore.md) | History, the Great Seals, the antagonist, what the player finds out. |
| [npcs.md](npcs.md) | Everyone you can meet: look, voice, deck, reward. |
| [progression.md](progression.md) | Chapter order, rank, difficulty, rewards, save data, build order. |

## How a card entry reads

Creatures are designed by **line** (a Base creature and what it ascends into), because a line
shares one animal, one coat and one prop.

- **Was** — the names in the game today, so nothing gets lost.
- **Look** — animal, body colours, accent colour, the one signature prop, the outline.
- **Stages** — each card of the line: new name, what the picture shows.
- **Lore** — a line or two; it becomes the card's flavour text.
- **Attacks** — `old name → new name (what it does)`. The numbers and effects never change.

## What must not change

The redesign is skin only. For every card these stay exactly as they are in
`data/cards/*.json`: element, stage, what it grows from, HP, withdraw cost, Weakness
and Resistance, Sigil value, each attack's cost, damage and effect, each ability's
effect, and which decks hold it.

A few names are used by the rules themselves, so when names are changed in the data
these must be changed together:

| Where | Name it points at |
|---|---|
| every Ascension card's `evolves` | the card it grows from |
| `data/decklists.json`, `data/decks.json` | every card by name |
| `art/cards/<name>.png` | the card's name as a file name |
| Rite of Crossed Crescents (`charge`) | the attack **Crescent Cut** |
| Center the Facet (`charge`) | the attack **Runefang** |
| Ring the Kin Bell (`call`) | **Rose Briarling**, **Blackthorn Briarling** |
| Summon the Seedlings (`call`) | **Rose Ink Novice** |
| Oath of the Thorn King (`per_named`) | **King of the Thorn March** |
| saved player decks in `user://decks/` | every card by name |

Renaming is therefore a later, mechanical step with a rename table (old name → new
name) applied to all of those at once. This folder is where that table gets agreed.

## Open questions

1. **Terms.** Which words from [terms.md](terms.md) do we adopt?
2. **Species changes.** A few lines change animal to stop repeats (the Void choir
   becomes bats, the Tide novices become herons …). Each is marked *species change*.
   Keep or revert?
3. **Spark Kit.** Its seven printings are five pictures of one kitten (levels share
   a picture). The plan keeps it as the mascot and gives each picture its own scene.
   Enough, or cut printings?
4. **Stone is huge** (29 lines). The plan splits it into six guilds with their own
   colours. Should some of them move to another element later? (That would be a
   mechanics change, so it is not done here.)
5. **Relics and Domains.** The card pool has none today. The adventure plan uses Fields
   (Domains) as the rule of a place and Relics as rewards. Do we want those cards?
6. **Order of work.** Suggested: agree art direction → redraw one line per element as
   a test → judge with the checks in art_direction.md → then the rest.
