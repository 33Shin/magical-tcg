# Aetherfall — card mechanics

A two-player creature-battling card game. Each player has a 60-card deck. You win by
knocking out the opponent's creatures and taking Prize cards.

## Winning

You win when any of these happens:

- You take your last Prize card (each player starts with 6).
- Your opponent has no creatures left in play.
- Your opponent has to draw at the start of their turn and their deck is empty.

## The table

| Zone | What it holds |
|---|---|
| Active | The one creature that attacks and is attacked. |
| Bench | Up to 5 waiting creatures. |
| Hand | Cards you can play. You start with 7. With no Basic creature among them it is a **mulligan**: the hand is shown, shuffled back into the deck and 7 new cards are drawn, as often as it takes. The player who took fewer mulligans may then draw up to one extra card for each one the other player took beyond their own. |
| Deck | Face down; you draw 1 card at the start of each turn. |
| Discard pile | Used and knocked-out cards. Anyone may look through it. |
| Prizes | 6 face-down cards set aside at the start. |
| Field | One shared slot for a Field card. |

## A turn

1. Draw a card.
2. In any order, as often as the rules allow:
   - put Basic creatures on your Bench
   - evolve creatures
   - attach **one** Energy card
   - play Item tactics (any number) and **one** Supporter tactic
   - attach Gear, play a Field
   - use abilities
   - retreat your Active **once**
3. Attack with your Active. Attacking ends your turn. You may also end the turn
   without attacking.

The player who goes first cannot attack on their first turn.

Between turns, Special Conditions and end-of-turn effects are resolved, then any
creature at 0 HP is knocked out.

## Elements

There are five elements. Every creature belongs to one, and takes more or less damage
from certain others.

| Element | Weak to (×2 damage) | Resists (−20 damage) |
|---|---|---|
| Ember | Tide | Grove |
| Tide | Grove | Ember |
| Grove | Ember | Tide |
| Storm | Void | — |
| Void | Storm | — |

Tactics, Gear, Fields and special Energy can also be **Neutral**.

A deck is built from two elements.

## Card types

### Creatures

- **HP** — how much damage it can take before it is knocked out.
- **Stage** — Basic, Stage 1 or Stage 2. A Basic is played straight to the table. A
  Stage 1 or 2 is played on top of the creature it evolves from.
- **Attacks** — one or two. Each has an Energy cost, a damage number and sometimes an
  extra effect.
- **Ability** — some creatures have one (see below).
- **Retreat cost** — the Energy to discard to move it to the Bench.
- **Prime** creatures are stronger, but give up 2 Prize cards when knocked out.

Evolving: a creature cannot evolve on the turn it was played or evolved, and nobody
can evolve on their own first turn. The evolved creature keeps its damage, Energy and
Gear.

### Energy

Energy is attached to a creature and stays there. It pays for attacks and retreating.
You may attach one per turn.

- **Lanterns** (Ember, Tide, Grove, Storm, Void) give one Energy of their element.
- **Twin Lantern** gives two colourless Energy.
- **Prism Lantern** gives one Energy of any element.

In an attack cost, an element symbol needs that element; a colourless symbol can be
paid with anything.

### Tactics

One-shot cards that go to the discard pile after use.

- **Items** — play as many as you like in a turn.
- **Supporters** — stronger; only one per turn.

Typical effects: draw cards, search the deck, heal, cure conditions, switch creatures,
deal damage, take cards back from the discard pile, discard the opponent's Energy.

### Gear

Attached to one of your creatures and stays with it. A creature can hold one Gear.
Examples: more HP, more attack damage, cheaper retreat, healing each turn, damage back
to attackers.

### Fields

A Field stays in play and affects **both** players, for example by boosting one
element's attacks or lowering every retreat cost. Playing a new Field discards the
old one.

## Attacking

1. Pick an attack your Active has enough Energy for.
2. Start from the attack's damage, plus any bonuses (Gear, Field, coin flips, counting
   effects).
3. Apply Weakness (×2), then Resistance (−20), then the Defender's armour.
4. The Defender takes that damage. Then the attack's other effects happen.

Damage to Benched creatures ignores Weakness and Resistance.

## Abilities

| Kind | When it works |
|---|---|
| Active | You choose to use it, once per turn, from the creature's menu. |
| Passive | Always on while the creature is in play. |
| Enter | Happens once, when the card is played. |

An Asleep, Paralyzed or Confused creature loses its ability until it recovers.

## Retreating

Once per turn you may swap your Active with a Benched creature by discarding Energy
equal to its retreat cost. An Asleep or Paralyzed creature cannot retreat.

## Special Conditions

Only the Active creature can be given a condition. Asleep, Paralyzed and Confused
replace one another: a creature has only one of them at a time, the newest. Poison and
Burn can be combined with each other and with one of those three.

| Condition | Effect |
|---|---|
| Poisoned | Takes 10 damage between turns. |
| Burned | Takes 20 damage between turns, then flips a coin: heads removes the burn. |
| Asleep | Cannot attack or retreat. Flips a coin between turns: heads wakes it. |
| Paralyzed | Cannot attack or retreat. Wears off after its owner's next turn. |
| Confused | Flips a coin when it attacks: on tails the attack fails and it takes 30 damage. |

Moving to the Bench (by retreating or being switched), evolving or being devolved
removes all of a creature's conditions.

Each condition has its own look on the card (`shaders/ailment.gdshader`): bubbles in a
purple murk for Poisoned, flames for Burned, a darkened card with drifting Zs for
Asleep, arcs of electricity for Paralyzed, circling stars for Confused. Run the game
with `-- --status=poison,burn` (any of the five) to see them on both Active creatures.

A shield and the marks attacks and tactics leave are shown the same way
(`shaders/aura.gdshader`), not written on the card; the card preview names them. The
looks, and the marks that share them (`Game.MARK_LOOK`): `shield` hexagon barrier,
`veil` silver mist, `armour` steel corner brackets (brace, harden, halve), `power`
rising gold streaks (charge, focus), `weaken` grey wash with sinking streaks, `blind`
black smoke over the picture, `disarm` crossed red chains, `seal` a chain and lock
across the attacks, `spent` grey wash with a sweeping dial, `root` vines, `bond`
beating crimson rings, `attune` a rainbow edge. `--status=` takes these names too.

## Knock-outs and Prizes

A creature at 0 HP is knocked out: it and everything attached to it go to its owner's
discard pile. The player who knocked it out takes 1 Prize card (2 for a Prime) into
their hand, choosing which face-down cards to take. If the knocked-out creature was
the Active, its owner promotes a Benched creature.

## Coin flips

Some attacks and tactics flip a coin: usually heads gives the bonus or makes the
effect happen.

## Decks

Every deck has exactly 60 cards. It may hold up to 4 cards of one name (any number of
basic Lanterns): the levels and Alternate printings of a creature share its name, so
"Spark Kit • Lv. 12" and "Spark Kit • Lv. 16" count together. It needs at least one Basic creature, and every Evolution in it needs the
creature it evolves from.

### Deck lists

`data/decklists.json` holds the ready-made decks: one per guild, and a set of
two-guild decks each built around one idea (conditions, Bench damage, armour, Energy
denial, coin flips and so on). Each has an `id`, a `name`, an `about` line and its
`cards` (card name -> how many). The player's own decks are stored the same way, one
file each, in `user://decks/`.

### Choosing decks

A game opens on the deck selection screen (`scripts/deck_select.gd`). Every deck is a
tile in its elements' colours; the panel beside them shows the chosen deck's key cards
and numbers. Pick your deck, pick what the opponent plays (a random deck by default)
and press **Battle**. A deck that is not legal cannot be taken into battle. The screen
opens on the deck you played last.

### The deck editor

**Deck editor** on the selection screen opens `scripts/deck_screen.gd`: every deck
card by card, with its numbers and anything that stops it being played. **Done** goes
back to deck selection.

Ready-made decks are read-only. **New** starts an empty deck and **Copy** makes your
own copy of the one shown; either can then be changed. Under **All cards**, a left
click puts a copy of a card into the deck and a right click takes one out (the − and +
buttons in the card list do the same). Cards can be narrowed by type, element and
words in their text. Your decks are saved as you change them, unfinished or not.

Both screens are skipped when a deck is named on the command line and in `--auto`
games, where each side gets a random legal deck list. `--test` runs a scripted walk
through both before its game.

| Option | What it does |
|---|---|
| `--deck=<id>` | The deck for the human seat. |
| `--deck2=<id>` | The deck for the opponent. |
| `--deck=generated` | A generated deck instead (see below). |
| `--decks` | Print every deck list, with anything wrong with it, and quit. |

### The deck model

`scripts/decks.gd` (`Decks`) is what a deck viewer and a deck editor are built on. It
has no interface of its own; the deck screen is drawn entirely from it.

| For | Calls |
|---|---|
| Listing decks | `all()`, `premade()`, `mine()`, `find(id)` |
| Showing one | `sections(deck)` (cards grouped and ordered), `stats(deck)`, `elems(deck)`, `text(deck)` |
| Checking one | `problems(deck)` (messages for the player), `legal(deck)` |
| Browsing cards | `pool(filter)` by type, element, stage and words in the text |
| Editing | `blank()`, `copy_of(deck)`, `add()`, `remove()`, `set_count()`, `rename()`, `why_not()`, `limit()` |
| Storing | `save(deck)`, `delete(deck)` |
| Playing | `build(deck)` |

Ready-made decks cannot be changed; an editor copies one first. `tools/deck_check.gd`
tests all of this: `Godot --path . --headless -s tools/deck_check.gd`.

### Generated decks

`--deck=generated` builds a deck from two random elements:

- 24 creatures — each element's guild: its people (a three-stage line), their
  familiar (a two-stage line), a lone Basic and a Prime. `--set=guilds` also turns
  generated decks on.
- 20 Energy — 9 of each element, a Twin Lantern and a Prism Lantern
- 2 Fields — one per element
- 10 staple tactics, the same in every deck
- 4 extras drawn at random from the remaining tactics, Gear and neutral Fields

## Playing online

Two people can play each other, each on their own computer. There is no server: one
player's game hosts and the other's joins it, over Godot's own networking
(`scripts/net.gd`).

1. Both pick a deck on the deck selection screen.
2. One presses **Host**. Their game opens UDP port 24565 and shows the addresses the
   other player can use. The battleground chosen by the host is the one played on.
3. The other types that address next to **Join** and presses it.

On the same home network the host's local address (such as `192.168.1.20`) is all
that is needed. Over the internet the joiner needs the host's public address, and the
host's router must forward UDP port 24565 to the host's computer. A host can use
another port by typing `:port` (for example `:30000`) in the address box before
pressing **Host**; the joiner then adds it to the address, `203.0.113.5:30000`.

Both games must be the same version with the same cards; the host turns away a game
that is not, and a deck that is not legal. Decks you built yourself can be played:
the list is sent to the other game.

How it works: each game shows its own player at the bottom, and both play the whole
match out from one seed chosen by the host, so the shuffles and coin flips come out
alike. All the two games send each other is what their player decides: cards played,
attacks, retreats and every choice an effect asks for. At the end of each turn they
compare a fingerprint of the table, and stop the game if they ever disagree. Leaving,
or **Surrender** in the menu, ends the game for both.

Because both games hold the whole match, a player who went looking in their own
game's memory could find the opponent's hand. This is meant for games between friends.

| Option | What it does |
|---|---|
| `--host` or `--host=<port>` | Host straight away with the deck from `--deck`. |
| `--join=<address>` | Join the game hosted there, with the deck from `--deck`. |
| `--net-bot` | The AI plays your seat in an online game: two games started with it play a whole match by themselves, to test that they stay in step. |

## Where this lives in the project

- Cards: `data/cards/*.json`
- Deck lists: `data/decklists.json`, read and edited through `scripts/decks.gd`
- Recipe for generated decks: `data/decks.json`
- Effects: one script each in `scripts/effects/`
- Rules: `scripts/game.gd`
- Online play: `scripts/net.gd` (the link), `scripts/net_lobby.gd` (the hosting and joining window)
