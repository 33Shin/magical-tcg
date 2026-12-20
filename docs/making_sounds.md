# Making sounds and music

The game's sound is two things: 224 short cues played by `Sfx.play(cue)` (`scripts/sfx.gd`,
one file each in `sfx/<cue>.wav`), and 6 music tracks played by `Music.play(set)`
(`scripts/music.gd`, `music/<track>.ogg`). Both were made with ElevenLabs
(elevenlabs.io/app) in December 2026, through its web pages in Chrome. This page is how, so
it can be done again.

Nobody can check a sound by reading about it. The tools choose by text and by measurement
(length, number of separate sounds, noise), and the choice is then made by ear on the
listening page (the "Game Sounds" artifact). Its picks are applied with
`tools/sfx_el.py install`, which also notes the take each cue now has in
`sfx_takes_el/installed.json` so the page can mark it.

## Sound cues

A cue's sound comes from one of two places:

- **The ElevenLabs library** (Sound Effects page, Explore): sounds other users made, free to
  download. Used for plain sounds: clicks, cards, coins, pages.
- **A new generation** (Sound Effects page, model v3): used for the game's own magic, for
  the big moments, and wherever the library has nothing close. The prompts are in
  `tools/sfx_el_prompts.py`.

The steps, all with `tools/sfx_el.py` (its header lists the commands):

1. **Search the library.** `tools/sfx_el_queries.py` holds three searches for every cue. The
   page's own search is run for each one, sorted by downloads and by trending, and the
   results saved as `library.json`.
2. **Rank and read.** `rank` scores every result against the cue's description and drops
   the wrong worlds (sci-fi, cartoon, voices, loops). `review` writes the best twelve per cue
   as text. They are then read, and the ones that would really fit are listed best first in
   `sfx_takes_el/order.json`, with a note of how well the best one fits in `fit.json`.
3. **Download the picked sounds** from the page, signed in. `need` lists them.
4. **Generate** the cues in `sfx_el_prompts.py`: one generation gives four takes.
5. **`build`** cuts every sound to its cue's length, fades it, matches its loudness to the
   shared sound the cue borrowed (so the volumes in `sfx.gd` still fit), and orders the takes.
6. **`install`**, then `Godot --headless --import`.
7. **`page`** writes the listening page's files; they are then put on the artifact.

Things that are easy to get wrong:

- **The library's preview files have a watermark sound over them.** They are useless for
  measuring and for the game. The real audio comes only from the signed-in download.
- **Library downloads are rationed.** About 200 files come through at once, and after that
  only a few every quarter of an hour, with "too many requests" in between. Do not hammer
  it. In December 2026 this is why only 33 cues got library audio: the
  rest were made new, and their library picks are still listed in `order.json` for later.
- **Generating is cheap**: 14 credits a second for four takes, so a one-second cue costs
  14. Set the length yourself (the page's automatic length costs more and runs long), and
  turn off the option that rewrites prompts.
- **Sharing must be off.** By default a free or Starter account shares every generation to
  the public library. The switch is under the Sound Effects prompt box.
- **A generated sound is kept whole**, from its start to the end of its tail. A library
  sound is cut to its loudest event, since the rest is often a second take or a noise.
- **Where music plays at the same moment, the cue is a sound and not a tune** (the title,
  VICTORY, DEFEAT): a melody of its own would clash with the music's key.

## Music

Seven pieces, two takes of each (14 tracks; the user then kept one track for each
place by ear, see `TRACKS`), made on the Music page (model Music v2.5, about 900
credits a minute for each take). The prompts are in `tools/music_el.py` (`PROMPTS`). They
all name the same small orchestra (harp, celesta, flute, clarinet, horns, strings, hand
percussion) and ban the same things (voices, drum kit, electric guitar, synthesizers), so
the pieces sound like one game. Each prompt gives a tempo and a key, and asks for a real
ending with no fade.

- In the prompt panel, switch lyrics off (Instrumental) before typing: the first box
  offered is the lyrics box, not the prompt.
- Download each take as WAV into `music_takes/`.
- `python tools/music_el.py` trims the silence, fades the last second, brings every track to
  one loudness (-18 LUFS) and writes `music/<track>.ogg`. `TRACKS` in the same file says
  which take is which track.
- `scripts/music.gd` lists the tracks by set: `title`, `menu`, `battle`, `tense`, `victory`,
  `defeat`. Each set holds one track now; a set with several plays them one after another,
  never the same one twice in a row. Nothing loops: every track ends by itself, and it (or
  the next) begins after a short silence.
- `Godot --path . --headless --audio-driver Dummy -s tools/music_check.gd` checks the player.

Where each set plays: `title` on the title screen; `menu` in the deck list, the deck editor
and the Online screen; `battle` through a duel; `tense` once either player is two Sigils or
fewer from winning, in offline duels only (an online duel keeps `battle` to its end);
`victory` or `defeat` once at the end.

## Licence

The sounds and music were made on a paid plan (Starter). As understood in December 2026,
ElevenLabs allows commercial use on its paid plans only; read its terms again before a
release. Library sounds are other users' generations that ElevenLabs offers for download.

## Attack hits by Aether type

An attack's hit sounds of the attacker's Aether type: `attack_hit_<type>`, and
`attack_hit_weak_<type>` when it lands on a Weakness (`scripts/game/combat.gd`, `strike`).
The types are ember, tide, grove, storm, void, stone and native. Stone is the element whose
id in the data is `neutral`. A Native creature has no Aether and hits with its body: its
pair is a martial-arts hit, and anything without a type falls back to it. A new type needs
both cues in `scripts/sfx.gd` and a prompt each in `tools/sfx_el_prompts.py`.

Several of these cues hold takes copied in by hand from the other cue of the pair (the user
picked by ear and moved sounds between normal and Weakness): takes 5 and 6 of the five
elements' normal hits, take 5 of their Weakness hits, of `attack_hit_stone` and of
`attack_hit_native`. Their source audio is in `sfx_takes_el/_own_round1/` and `_own_round2/`.
`sfx_el.py build` on one of those cues rebuilds its folder from the generations and drops
the copied takes, so copy them aside first. `sfx_takes_el/installed.json` says which take
each cue has in the game.
