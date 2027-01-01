# Aetherfall — card mechanics

A two-Duelist creature-battling card game. Each Duelist has a 60-card deck. You win by
defeating the opponent's creatures and breaking their Sigils.

The words used here are the game's final vocabulary: see `design/terms.md`.

## Winning

You win when any of these happens:

- You break your opponent's last Sigil (each Duelist starts with 6).
- Your opponent has no creatures left in play.
- Your opponent has to draw at the start of their turn and their deck is empty.

## The table

| Zone | What it holds |
|---|---|
| Vanguard | The one creature that attacks and is attacked. |
| Reserve | Up to 5 waiting creatures. |
| Hand | Cards you can play. You start with 7. With no Base creature among them it is a **mulligan**: the hand is shown, shuffled back into the deck and 7 new cards are drawn, as often as it takes. The Duelist who took fewer mulligans may then draw up to one extra card for each one the other took beyond their own. |
| Deck | Face down; you draw 1 card at the start of each turn. |
| the Ashes | Spent and defeated cards. Anyone may look through it. |
| Sigils | 6 face-down cards set aside at the start. |
| Domain | One shared slot for a Domain card. |

## A turn

1. Draw a card.
2. In any order, as often as the rules allow:
   - summon Base creatures into your Reserve
   - ascend creatures
   - bind **one** Crystal
   - play Cantrips (any number) and **one** Divine
   - bind a Relic, play a Domain
   - use Abilities
   - withdraw your Vanguard **once**
3. Attack with your Vanguard. Attacking ends your turn. You may also end the turn
   without attacking.

Before the game a coin decides who goes first: one Duelist, picked at random, calls heads
or tails, and whoever wins the toss chooses to go first or second (the AI always goes
first). The Duelist who goes first cannot attack on their first turn.

Each Duelist has 30 minutes for the whole game (`Game.PLAYER_TIME`;
`--player-time=<s>` for a test run, 0 for none). A Duelist's time runs during their own
turns, from the draw to the end of the turn, and shows on their corner panel. The
Duelist whose time runs out loses the game. Set-up, the time between turns and the
tutorial are not counted. Online, each game keeps its own player's time and tells the
other when it is gone.

Each Duelist has a small panel in a corner of the screen, the opponent's top left and
the player's own bottom left (`scripts/duelist_panel.gd`): avatar, name, the number of
cards in hand, deck and Ashes, and the time they have left. The panel of the Duelist whose turn
it is is rimmed in bright gold and glows, with two lights running round its frame. The piles
on the table carry no numbers: the mouse over a deck or an Ashes pile says how many cards
it holds, as it does over the opponent's hand.

Between turns, Afflictions and end-of-turn effects are resolved, then any creature at
0 HP is defeated.

## Elements

There are six elements: Ember, Tide, Grove, Storm, Void and Stone. Every creature
belongs to one, or is **Native**: a creature with no element and no magic of its own.
Most Native creatures pay all their attacks with Raw Aether, which any Crystal gives;
a creature with any Stone Aether in its costs is Stone. Creatures take more or less
damage from certain elements. Each card prints
its own Weakness and Resistance; most follow this table.

| Element | Weak to (×2 damage) | Resists (−20 damage) |
|---|---|---|
| Ember | Tide | Grove |
| Tide | Grove | Ember |
| Grove | Ember | Tide |
| Storm | Void | — |
| Void | Storm | — |
| Stone | — | — |
| Native | — | — (not settled yet; each card's own still applies) |

Native is not an element of Aether: there is no Native Crystal, and a Native attacker
does not set off a Weakness or Resistance to Stone. Effects that need a creature's
element ("other than Stone") pass over Native creatures too, since they have none.

Tactics are not creatures and have no element. Relics and Domains are mostly Stone.

A deck is built from two elements.

## Card types

### Creatures

- **HP** — how much damage it can take before it is defeated.
- **Stage** — Base, Ascended or Exalted. A Base creature is summoned straight to the
  table. An Ascended or Exalted creature (an **Ascension** card) is played on top of
  the creature it ascends from.
- **Attacks** — one or two. Each has an Aether cost, a damage number and sometimes an
  extra effect.
- **Ability** — some creatures have one (see below).
- **Withdraw cost** — the Aether to pay to move it to the Reserve.

Ascending: a creature cannot ascend on the turn it was summoned or ascended, and nobody
can ascend on their own first turn. The ascended creature keeps its damage, crystals
and Relic.

### Crystals and Aether

A **Crystal** is the card. It is bound to a creature and stays there, and gives
**Aether**, which pays for attacks and withdrawing. You may bind one Crystal per turn.

- **Basic Crystals** (Ember, Tide, Grove, Storm, Void, Stone) give 1 Aether of their
  element.
- **Twin Aetherite** gives 2 Raw Aether.

In an attack cost, an element symbol needs Aether of that element; a **Prism** symbol
can be paid with Aether of any kind. Effects that move or discard things name crystals
("discard an Ember Crystal"); costs and counts name Aether.

### Tactics

One-shot cards that go to the Ashes after use.

- **Cantrips** — play as many as you like in a turn.
- **Divine** — stronger; only one per turn, and none on a Duelist's own first turn
  (whoever goes first).

Typical effects: draw cards, search the deck, heal, cure Afflictions, switch creatures,
deal damage, take cards back from the Ashes, discard the opponent's crystals.

### Relics

Bound to one of your creatures and stays with it. A creature can hold one Relic.
Examples: more HP, more attack damage, cheaper withdrawing, healing each turn, damage
back to attackers.

### Domains

A Domain stays in play and affects **both** Duelists, for example by boosting one
element's attacks or lowering every withdraw cost. Playing a new Domain discards the
old one.

## Attacking

1. Pick an attack your Vanguard has enough Aether for.
2. Start from the attack's damage, plus any bonuses (Relic, Domain, coin flips,
   counting effects).
3. Apply Weakness (×2), then Resistance (−20), then the defender's armour.
4. The defender takes that damage. Then the attack's other effects happen.

Damage to Reserve creatures ignores Weakness and Resistance.

## Abilities

| Label | Code kind | When it works |
|---|---|---|
| Once a turn | `active` | You choose to use it, once per turn, from the creature's menu. |
| Always on | `passive` | Always on while the creature is in play. |
| On summon | `enter` | Happens once, when the card is played. |

An Asleep, Paralyzed or Confused creature loses its Ability until it recovers.

## Withdrawing

Once per turn you may swap your Vanguard with a Reserve creature by paying its withdraw
cost in Aether (discarding the crystals that give it). An Asleep or Paralyzed creature
cannot withdraw.

## Afflictions

Only the Vanguard can be given an Affliction. Asleep, Paralyzed and Confused replace one
another: a creature has only one of them at a time, the newest. Poisoned and Burned can
be combined with each other and with one of those three.

| Affliction | Effect |
|---|---|
| Poisoned | Takes 10 damage between turns. |
| Burned | Takes 20 damage between turns, then flips a coin: heads removes the burn. |
| Asleep | Cannot attack or withdraw. Flips a coin between turns: heads wakes it. |
| Paralyzed | Cannot attack or withdraw. Wears off after its owner's next turn. |
| Confused | Flips a coin when it attacks: on tails the attack fails and it takes 30 damage. |

Moving to the Reserve (by withdrawing or being switched), ascending or descending
removes all of a creature's Afflictions.

Each Affliction has its own look on the card (`shaders/ailment.gdshader`): bubbles in a
purple murk for Poisoned, flames for Burned, a darkened card with drifting Zs for
Asleep, arcs of electricity for Paralyzed, circling stars for Confused. Run the game
with `-- --status=poison,burn` (any of the five) to see them on both Vanguards.

A shield and the marks attacks and tactics leave are shown the same way
(`shaders/aura.gdshader`), not written on the card; the card preview names them
(Braced, Hardened, Half damage, Untouchable, Shielded, Empowered, Bonus damage,
Weakened, Focused, Blinded, Cannot attack, Attack locked, Recovering, Cannot withdraw,
Bond, Attuned). The looks, and the marks that share them (`Game.MARK_LOOK`, by code
name): `shield` hexagon barrier, `veil` silver mist, `armour` steel corner brackets
(brace, harden, halve), `power` rising gold streaks (charge, focus, spur), `weaken` grey
wash with sinking streaks, `blind` black smoke over the picture, `disarm` crossed red
chains, `seal` a chain and lock across the attacks, `spent` grey wash with a sweeping
dial, `root` vines, `bond` beating crimson rings, `attune` a rainbow edge. `--status=`
takes these names too.

## Defeat and Sigils

A creature at 0 HP is defeated: it and everything bound to it go to its owner's Ashes.
The Duelist who defeated it breaks 1 of the opponent's Sigils: they
choose which face-down card to take into their hand. If the defeated creature was the
Vanguard, its owner promotes a Reserve creature.

## Coin flips

Some attacks and tactics flip a coin: usually heads gives the bonus or makes the
effect happen.

## Decks

Every deck has exactly 60 cards. It may hold up to 4 cards of one name (any number of
basic Crystals): the levels and Echo printings of a creature share its name, so
"Spark Kit • Lv. 12" and "Spark Kit • Lv. 16" count together. It needs at least one Base creature, and every Ascension card in it needs an
earlier stage of its line: an Ascended creature its Base creature, an Exalted creature
its Ascended or its Base creature (Rite of Coronation puts it straight onto the Base).

### Deck lists

`data/decklists.json` holds the ready-made decks: one per guild, and a set of
two-guild decks each built around one idea (Afflictions, Reserve damage, armour,
crystal denial, coin flips and so on). Each has an `id`, a `name`, an `about` line and its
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
  familiar (a two-stage line), a lone Base creature and a Prime. `--set=guilds` also turns
  generated decks on.
- 20 Crystals — basic Crystals of both elements and Twin Aetherites (`data/decks.json`)
- 2 Domains — one per element
- 10 staple tactics, the same in every deck
- extras drawn at random from the remaining Tactics, Relics and Stone Domains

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
attacks, withdrawals and every choice an effect asks for. At the end of each turn they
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

- Cards: `data/cards/<expansion>/*.json`
- Deck lists: `data/decklists.json`, read and edited through `scripts/decks.gd`
- Recipe for generated decks: `data/decks.json`
- Effects: one script each in `scripts/effects/`
- Rules: `scripts/game.gd` (shared state and the order of a turn) and its parts in
  `scripts/game/`
- Online play: `scripts/net.gd` (the link), `scripts/net_lobby.gd` (the hosting and joining window)
