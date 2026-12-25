# Aetherfall

A fantasy creature-battling card game for two Duelists, made with the
[Godot Engine](https://godotengine.org).

## Disclaimer

**This project was made entirely with the help of AI.** The code, the card designs and
rules text, the translations, the pictures, the sounds and the music were all produced
with AI tools and then picked, corrected and put together by a human: the code with
Claude Code, the art with ChatGPT's image generation, the sounds and music with
ElevenLabs and Stable Audio.

**Every card is original.** Each card's name, picture, rules text and flavour text was
generated for this game. The world, its lore and the game's own vocabulary (Duelists,
Aether, Crystals, Sigils, the Vanguard, the Ashes and the rest) are original too, for
Obvious Reasons.

The Obvious Reason: the cards, creatures, names, worlds and terms of existing card games
belong to their owners. A hobby project has no business borrowing them, and no wish for
a letter from anyone's lawyers. So the genre will feel familiar, and nothing in it is
taken from another game.

## What this is

Aetherfall is a hobby project, made for learning and for fun. It is not a product, it is
not for sale, and it is not finished.

What is in it today:

- **439 cards in two sets**: the Core Set (228) and the first expansion, Darkness
  Invasion (211). The full lists are in [docs/expansions.md](docs/expansions.md).
- **Duels against the computer**, with ready-made decks or your own.
- **Online duels** with a friend: one hosts, the other joins by address.
- **A deck editor** and a tutorial duel.
- **14 languages** for the interface and the card text.
- Mouse, keyboard and **controller** play.
- Painted battlegrounds, card backs and player avatars to choose from.

The rules are in [docs/mechanics.md](docs/mechanics.md). In short: each Duelist brings a
60-card deck, sends creatures to the Vanguard to fight, and wins by breaking the
opponent's six Sigils.

## Install

The scripts below are for Windows. You need:

1. **Git**, to get the project: <https://git-scm.com>
2. **Godot 4.7.2** (the standard build, not the .NET one):
   <https://godotengine.org/download/archive/4.7.2-stable/>

Get the project. It is large (a few GB), most of it pictures and sound:

```
git clone https://github.com/33Shin/magical-tcg.git
```

Then put the Godot program **next to** the project folder, under its original name
`Godot_v4.7.2-stable_win64.exe`:

```
some folder\
    Godot_v4.7.2-stable_win64.exe
    magical-tcg\
        run.bat
        ...
```

## Run

Double-click **`run.bat`**. The first start imports the project, which takes a while;
after that the game opens straight away.

- `run.bat -- --auto` lets the computer play both sides, to watch a duel.
- **`update.bat`** brings this copy up to the latest version from GitHub and imports it
  again. It changes nothing if files you edited are in the way.
- You can also open `project.godot` in the Godot editor and press F5.

On Linux or macOS there are no scripts and it has not been tested. The same two steps
should do it with that system's Godot 4.7.2:

```
godot --path . --headless --import
godot --path .
```

### Playing online

One player picks Multiplayer and hosts; the other joins with the host's address. The game
uses UDP port **24565**. To play across the internet, the host forwards that port on
their router.

## Build

Double-click **`build.bat`** to make a standalone Windows copy in `build\`:

- `Aetherfall.exe`: the program;
- `Aetherfall.pck`: everything it plays, the pictures included (about 1.4 GB).

The first build downloads Godot's export templates (about 1 GB, once). To pass the game
on, copy the whole `build` folder.

Double-click **`build_android.bat`** to make an Android copy, `build_android\Aetherfall.apk`
(about 1.4 GB). It needs the Android SDK and a JDK, which Android
Studio brings. `build_android.bat install` also puts the game on a phone plugged in over
USB and starts it. The APK is signed with the PC's debug key: fine for your own devices,
not for a store.

On a phone or a handheld the game is played with a finger (held still on the table for
a moment, it is a right click: a close look at the card under it), or with the device's
controller, which moves a gold arrow the game draws itself. If one of them misbehaves on
a device, the game can print all it is told by them (see `scripts/input_debug.gd`).

The picture is 16:9, with black bars on a screen of another shape. Settings → Display →
**Fill the screen** (offered on a phone or a handheld) gives it the screen's own shape
instead: a 4:3 screen sees more of the floor beyond the table, a wide phone more to the
sides, and the menus keep their middle.

There too, the card shown large (the one under a held finger, and the one being played)
is as large as the screen allows: it may lie over the players' corner panels, and leaves
the middle of the table, the main button and the corner buttons in view.

## Next milestones

1. **Attack visual effects.** Every attack gets an effect of its own kind on the table.
2. **A redesign of all the game's UI**: menus, windows and the duel screen.
3. **Adventure mode.** You travel through the six elemental realms (Ember, Tide, Grove,
   Storm, Void and Stone), duel the Duelists you meet there, and try to get your hands
   on the Ancient God Cards.
4. **A second adventure mode** for the expansion, Darkness Invasion.

The first plans for the world and the adventure are in [design/](design/README.md).

## Where things are

| Folder | What it holds |
| --- | --- |
| `scripts/`, `shaders/` | The game's code |
| `data/` | Cards, decks, battlegrounds and translations, as JSON |
| `art/`, `sfx/`, `music/` | Pictures, sounds and music |
| `docs/` | The rules, and how cards, battlegrounds and sounds are made |
| `design/` | The world, the lore and the plan for the adventure |
| `tools/` | Scripts that check and build the data and the art |

To add a card of your own, see [docs/making_cards.md](docs/making_cards.md).

## Licence

The code is under the MIT licence. The cards, art, docs and design notes are under
CC BY-NC-SA 4.0. The sounds and music are in the repository so the game can be played,
and are not licensed for reuse. The details are in [LICENSING.md](LICENSING.md).
