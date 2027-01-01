# Making a card

A card is one entry in a JSON file plus one picture. No code is needed as long as the
card uses mechanics that already exist; those are listed in
[primitives.md](primitives.md). The rules the cards play by are in
[mechanics.md](mechanics.md).

## The short version

1. Add the card to a `.json` file in `data/cards/<expansion>/`, with a new `id`.
2. Put it in an expansion: `python tools/expansions.py --add=<id>` (see below).
3. Save its picture as `art/cards/<expansion>/<file>.png` (and its 16:10 twin in
   `art/cards_wide/<expansion>/`), and name it in the card's `art`.
4. Put it in a deck.
5. Run the game with `run.bat` and look at it. (Godot has to import a new or changed
   picture before the game can show it; `run.bat` does that by itself.)

## 1. Write the card

Every `.json` file in `data/cards/<expansion>/` is loaded (one folder per release:
`core`, `din`); each holds a list of cards. Add yours to one of them or start a new file
(`[ {...}, {...} ]`). Every card has an **id**, its release's code and collector number
in lower case (`cor-007`, `din-150`): decks, `evolves`, foils, expansions and the code
all find a card by its id, never by its name. Names must still be unique, since rules
text names cards, and the copy limit and what may ascend onto what go by the name.

Every card also belongs to one **expansion** (release), listed in
`data/expansions.json` in collector-number order; the game reports a card that is in
none at start-up. The 228 cards the game launched with are the Core Set (`core`, COR); the 211 of
Darkness Invasion (`din`, DIN) come from `docs/darkness-invasion.cards.json` through
`python tools/import_din.py` (its hand-written rules are in `tools/din_fx/`), and its
decks through `python tools/import_din_decks.py`. For a new release, write its cards
into a new folder `data/cards/<id>/`, then run
`python tools/expansions.py --add=<id>`: it adds every card not yet in an expansion to
that one (making it if needed) and rewrites the readable list, `docs/expansions.md`.
Set the new expansion's `name`, `code` and `about` in `data/expansions.json` by hand.

Every card needs these fields:

| Field | Meaning |
|---|---|
| `id` | The card's id: release code and collector number, `cor-007`. Never changes. |
| `name` | What the card is called. |
| `art` | Its picture, without the extension: `core/kiln_newt` is `art/cards/core/kiln_newt.png`. |
| `type` | `unit` (a creature), `tactic`, `gear`, `field` or `energy`. |
| `elem` | `ember`, `tide`, `grove`, `storm`, `void` or `neutral` (Stone). A creature may instead be `native`: no element, its attacks paid with Raw Aether (`any`). A Tactic has **no** `elem`. |

`text` is what the player reads on the card. The game never writes it for you, so it
must say what the card's mechanics do.

### Creature (`unit`)

```json
{"name": "Mossback Tortoise", "type": "unit", "elem": "grove", "stage": 0, "hp": 80, "retreat": 2,
 "attacks": [
  {"name": "Shell Up", "cost": ["grove"], "dmg": 10,
   "fx": [{"op": "brace", "n": 20}],
   "text": "During your opponent's next turn, attacks do 20 less damage to this creature."},
  {"name": "Stone Roll", "cost": ["grove", "any", "any"], "dmg": 60}
 ],
 "text": "It has been asleep since before the hedge was planted."}
```

| Field | Meaning |
|---|---|
| `stage` | 0 = Base, 1 = Ascended, 2 = Exalted (1 and 2 are Ascension cards). |
| `evolves` | For stage 1 and 2: the name of the card it ascends from (is played onto). Only the name before the first ` • ` counts, so any level or Echo printing of that creature will do. |
| `hp` | Hit points, in tens. |
| `retreat` | Withdraw cost, in Aether. |
| `attacks` | One or two attacks (see below). |
| `ability` | Optional (see below). |
| `prize` | Sigils its defeat is worth. Leave out for 1. |
| `epic` | `true` gives the card gold trim. |
| `weak`, `resist` | Only to override the element's usual Weakness or Resistance. |

An **attack** has a `name`, a `cost` (a list of Aether: an element name, or `"any"` for
Raw Aether, which any kind pays), a `dmg` (0 for none) and optionally:

- `fx`: a list of steps, each `{"op": "<primitive>", ...its numbers}`. Steps run in
  order and combine freely.
- `"flip": "heads"` (or `"tails"`) on a step: that step only happens on that coin result.
  Each is its own coin; for one coin with two outcomes use the `either` step:
  `{"op": "either", "heads": [..steps..], "tails": [..steps..]}`.
- `text`: what the attack does, for the player.

```json
"fx": [{"op": "flip_bonus", "n": 30}, {"op": "status", "s": "poison"}, {"op": "recoil", "n": 10}]
```

An **ability** has a `name`, a `kind`, an `op` and a `text`:

| `kind` | When it works | Primitives from |
|---|---|---|
| `active` | Once a turn, from the creature's menu (`"repeat": true`: any number of times; `"flip": true`: only works on heads). | `ability` |
| `enter` | When the card is played from the hand. | `ability` |
| `passive` | Always, while the creature is in play. | `passive` |

```json
"ability": {"name": "Sapflow", "kind": "active", "op": "heal", "n": 20,
            "text": "Once per turn, heal 20 damage from one of your creatures."}
```

### Tactic

```json
{"name": "Runner's Satchel", "type": "tactic", "kind": "normal",
 "fx": "draw", "n": 2, "text": "Draw 2 cards."}
```

| Field | Meaning |
|---|---|
| `kind` | `normal` (a Cantrip: any number a turn) or `divine` (a Divine: one a turn, none on a player's first turn). The card shows it on its type line. |
| `fx` | The primitive, from the `tactic` list, with its numbers beside it. |
| `flip` | `true`: flip a coin, the card only works on heads. |
| `cost` | Something extra to pay: `{"discard": 2}` (other cards from the hand), `{"return": 2, "what": "energy"}` (hand cards shuffled into the deck), `{"energy": 1}` (a crystal discarded from one of your creatures). |

### Relic (`"type": "gear"`)

Bound to a creature, one each. `op` is a primitive from the `passive` list.

```json
{"name": "Guild Signet", "type": "gear", "elem": "neutral", "op": "armor", "n": 10,
 "text": "Attacks do 10 less damage to the creature this is bound to."}
```

### Domain (`"type": "field"`)

Stays in play for both Duelists until another Domain replaces it. `op` is a primitive
from the `field` list.

```json
{"name": "Market Square", "type": "field", "elem": "neutral", "op": "retreat", "n": 1,
 "text": "Every creature's withdraw cost is 1 less."}
```

### Crystal (`"type": "energy"`)

A basic Crystal is only a name, a type and an element; it gives 1 Aether of its
element. Any other Crystal says what it `provides`: `"any"` is one Raw Aether,
`"wild"` one Aether of any element.

```json
{"name": "Ember Crystal", "type": "energy", "elem": "ember", "text": "Provides 1 Ember Aether."}
{"name": "Twin Aetherite", "type": "energy", "elem": "native", "provides": ["any", "any"], "text": "Provides 2 Raw Aether."}
```

## 2. Choose the mechanics

[primitives.md](primitives.md) lists every primitive: its name, what it does, the
numbers it takes and a card that uses it. Use the list that matches where the
primitive goes:

| On the card | List in primitives.md |
|---|---|
| a step in an attack's `fx` | Attack steps |
| an `active` or `enter` ability | Abilities |
| a `passive` ability, or a Relic | Passive abilities and Relics |
| a tactic's `fx` | Tactic cards |
| a Domain's `op` | Domain cards |

Words used in the numbers: statuses (`s`) are `poison`, `burn`, `asleep`, `paralyzed`,
`confused`; kinds of card (`what`) are `basic`, `evolve`, `unit`, `energy`,
`anyenergy`, `tactic`, `normal`, `divine`, `any`.

If no primitive does what the card needs, that part does need code: one new script in
`scripts/effects/<attack|ability|passive|tactic|field>/<name>.gd`. The base class
`scripts/effects/effect.gd` documents the hooks, and any existing script is a template.
Afterwards run `python tools/primitives_doc.py` to add it to the catalogue.

## 3. Add the picture

Save a square picture under its release's folder, `art/cards/<expansion>/<file>.png`
(`.jpg` and `.webp` also work), and put `"art": "<expansion>/<file>"` on the card. By
habit the file is the card's name in lower case, spaces and ` • ` as underscores,
apostrophes and full stops dropped (`core/relic_seekers_rod`), but any name works since
the card says which. Cards may share a picture: the Core Spark Kit levels all name
`core/spark_kit`.

A card with a lot of rules text has a short, wide art window. For those the game looks
first in `art/cards_wide/` for a 16:10 version under the same `art` path: the same art
with more background at the left and right, so the whole figure still fits. Without one
it crops the square picture.

`python tools/art_prompts.py` lists every picture the card pool needs, six to a grid,
and which are still missing; `python tools/art_prompts.py <n>` prints the prompt for
grid n. What each picture shows is written from the card's name, element, stage and
flavour text; to describe one by hand, add it to `tools/art_subjects.json`.

The picture always fills the card's art window, which is as tall as the card's rules
leave room for: close to square on nearly every card. Where the window is wider than
the picture, the picture is drawn from its top edge and loses only its bottom (up to
a quarter of its height), so keep nothing that matters at the very bottom. If a crop
cuts the wrong part, give the card an `art_y` from 0 (keep the top of the picture) to
1 (keep the bottom); the default is 0.

A creature with an Ability and two attacks has a window of about 16:9, too wide for a
square picture. Give such a card a 16:9 picture instead, with the subject in the
middle: it fills the window, cropped at the sides if the window is narrower. The cards that have one are listed in `WIDE` in
`tools/art_prompts.py`.

The art is made with ChatGPT, six square pictures to a 3x2 grid, plus one sheet of
16:9 pictures for the `WIDE` cards. The style text and
the workflow (one new chat per image, check for grain before accepting) are at the top
of `tools/art_prompts.py`; `tools/art_check.py` scores a grid for grain and
`tools/slice_grid.py` cuts it into cards.

## 4. Put it in a deck

A deck is 60 cards, at most 4 of any card except basic Crystals.

- **In the game:** Deck editor on the deck selection screen. Decks made there are
  saved for you only.
- **Ready-made decks:** `data/decklists.json`, a list of decks, each with an `id`, a
  `name`, an `about` line and `cards` (card name -> how many).

```json
{"id": "slow-and-steady", "name": "Slow and Steady", "about": "Tortoises. They get there.",
 "cards": {"Mossback Tortoise": 4, "Grove Crystal": 14, "...": 0}}
```

## 5. Check it

```
run.bat -- --faces=out
```
saves every card face as a PNG into `out`, to see how the card looks.

```
run.bat -- --auto --log --deck=<deck id>
```
plays an AI game with that deck and prints what happens. A card that names a primitive
with no script is reported as an error when the game starts.

```
run.bat -- --deck=<deck id>
```
plays the deck yourself.

## Common mistakes

- **The card does nothing.** The `op` or `fx` name is misspelt, or it is from the wrong
  list (an attack step used as an ability, say). The start-up error names the card.
- **An Ascension card cannot be played.** `evolves` must name a card that exists; in play
  it matches on the name before the first ` • ` (the `Lv.` and `Echo` tags are ignored).
- **The deck is refused.** It is not exactly 60 cards, or has more than 4 of a card.
- **No picture on the card.** The file name does not match the card's name (see the
  table above).
- **The text and the effect disagree.** `text` is written by hand; change both together.
