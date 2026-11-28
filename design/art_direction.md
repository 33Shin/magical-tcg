# Art direction

The rules a card picture has to pass. They exist to cure one fault: creatures of the
same colour looking alike.

## The six rules

### 1. The element is the magic, not the coat

The element's colour appears in exactly three places: the **card frame and crystal**,
the **magic** (flame, water, lightning, aura), and **one accent** on the creature
(eyes, a marking, a gem). It may not cover more than about a third of the picture.

The creature's body is the colour of the real animal or thing it is: an otter is
brown, a crab is red, a swan is white, a bat is black. No two lines in one element
share a body colour (each card file opens with a table to check this).

### 2. The backdrop is a place, and it contrasts

Every line has a **home**: a named spot in its realm. The backdrop shows that place
in two or three flat shapes. Its value is the opposite of the figure's: a dark
creature stands against light, a pale creature against dark. A backdrop is never the
same hue as the body in front of it.

### 3. One signature prop per line

Each line owns **one** prop, and no other line in its element has it. Where two
elements each have a similar thing (a paper festival mask in Ember, a porcelain
half-mask in Veil), they differ in material and in how they are worn. It grows with the
creature (a kitten's toy kite becomes the adult's war-kite). Everything else it wears
is plain.

Banned as general decoration: **lanterns, bells, gears and gems**. They are allowed
only where they are a line's own signature (bells belong to the Bellfounders' guild
and nobody else).

### 4. A shape you can name

Filled in solid black, the figure must still be recognisable and unlike its
neighbours. Each entry names its outline ("long low S", "ball with huge ears", "tall
triangle of robes"). Poses vary by temperament:

| Temperament | Pose |
|---|---|
| Fledgling | low, curious, off balance, looking up |
| Ascended | mid-action: running, casting, working at its trade |
| Exalted | still and tall, seen slightly from below |
| Prime | filling the frame edge to edge, head high in the upper half (the bottom of a picture is cropped most) |

Not every face smiles. Tricksters smirk, guardians frown, sleepers sleep.

### 5. A line is one animal

Ascending keeps the species, the coat and the markings, and enlarges the prop. Change
only size, age, bearing and how much magic is in the air. (Different **printings** of
one creature — its levels — share one picture; an **Alternate** shows the same
creature in another scene.)

### 6. Same finish as now

Keep the current rendering: polished anime-style illustration, bold even outlines,
flat cel shading, clean surfaces, no text, no frame. The style is not the problem;
the sameness is.

### 6b. Majestic, not mundane

The first batch made under rules 1–6 passed every check for sameness and failed the
game: real animals doing everyday jobs, with no magic in the picture. The creatures of
this world are mythical beings, and the old pictures were right about that.

A description says **what** the creature is (animal, coat, prop, place). **How grand**
it is drawn is added by `tools/art_prompts.py` (`GRAND`, `MAGIC`), by rank:

| Rank | Added to the description |
|---|---|
| Young or small | glowing eyes, a little of its element's magic playing around it |
| Grown (Ascended, or a strong creature that does not ascend) | glowing eyes, magic swirling around it, a few pieces of regalia, heroic bearing |
| Last of its line, or a Prime | godlike: towering, layered ornate regalia, magic in great arcs, a radiant halo and rays behind its head |

This must not bring the sameness back, so: the regalia is a different material in
each element (never gold everywhere), the halo is the colour of the element's magic
and stays behind the figure with the named place still showing around it, and the
body keeps its own colours. Lanterns, bells, gears and gems stay banned.

A description must show **a creature**. A picture of a place or a thing with no being
in it (a whirlpool, a curtain with a shadow on it) is not a card picture.

### 6c. The style in use (supersedes rules 1, 3 and 6b where they differ)

After the trials in `art/preview`, every picture was redrawn from `tools/art_lines.json`
with `tools/art_v2.py`:

- **The element is part of the body**: manes, tails, antlers, fins and wings of flame,
  water, leaf, lightning or starlight, not clothes or props.
- **A three-part colour scheme per line**: base coat, bold markings, one contrasting
  accent, and a gradient through the flowing parts.
- **The backdrop tells the line's story**: wild home, then ancient ruins, then a divine
  state with a halo. Only magical places, never everyday buildings.
- **Anatomy is spelled out** per cell (how many legs, what feet, exactly one tail), in
  a simple pose that never crosses itself.
- **Every sheet is checked at full size** before it is sliced; a cell with wrong limbs,
  two tails, a tiny head or a washed-out figure goes on a repair sheet
  (`python tools/art_v2.py cells <card> ...`).

The pictures before this pass are in the git history of `art/cards`. `art/preview` is a
local working folder for sheets and reference images and is not committed.

### 7. Describe only what the generator can draw

Each picture is one cell of a six-cell sheet, cropped square, and shown at card
size. From the pre-generation review:

- **One picture per creature.** Every level of a creature shares a picture; only an
  Alternate printing gets its own. Design one scene per creature, not per level.
- **No writing.** The style forbids text and the model writes gibberish when
  invited. Books show blank pages or ink blots; letters, signs, labels, ledgers and
  maps are blank or left out.
- **No exact counts above three.** "Nine tails" is safe as a fan of tails; "seven
  moles" becomes "a gang of moles".
- **No wear.** The style asks for spotless flat colour, so no soot, cracks,
  barnacles, rust or stains in a description. Say it with shape and colour.
- **Nothing that depends on a small detail.** A reflection that differs from its
  owner, a tiny figure for scale, a half-and-half transformation: these are lost at
  card size. One figure, one idea.
- **Keep the head high and whole.** The crop takes a little off the top and more
  off the bottom; what matters sits in the upper two-thirds.
- **Dark on light, light on dark.** State the backdrop's value in the description;
  the model will otherwise match it to the subject.

## How to judge a batch

Run these on a contact sheet of one element (all its pictures at thumbnail size).

| Check | How | Pass when |
|---|---|---|
| **Squint** | Blur your eyes at the sheet. | You see a patchwork of different colours, not one wash. |
| **Black fill** | Turn each picture to a silhouette. | You can name each creature from its outline. |
| **Prop count** | Count lanterns, bells, gears. | Zero outside the lines that own them. |
| **Neighbour swap** | Cover the names; put two lines next to each other. | Nobody mistakes one for the other. |
| **Line read** | Lay a line out in order. | It is obviously one animal growing up. |
| **Realm read** | Mix cards from two elements. | You can sort them by backdrop and prop without the frame. |
| **Third rule** | Estimate how much of the picture is the element's colour. | About a third or less. |

## What changes in the prompt builder

`tools/art_prompts.py` writes the prompts. Three lines in it cause the sameness:

| Today | Change to |
|---|---|
| `LOOK`: "…prop design with brass gears, small lanterns, leaves and gems as accents" | Remove the list. Add: "No lanterns, bells, gears or gems unless the cell's own description names one." |
| `ELEM_LOOK`: one palette per element ("blues and teals") applied to everything | Keep it only for the magic: "its magic, aura and eyes glow <colour>". |
| Backdrop: "one or two colours that suit the subject" | "the place named in the cell's description, in two or three flat shapes, lighter or darker than the figure so it stands out, never the colour of the figure's body" |

| `LOOK`: "vibrant saturated colours" | "clear strong colours, with each subject's natural body colour kept" — otherwise coats drift toward the element hue. |
| `COOL`: every creature "proud and heroic … standing tall with head held high", the strongest "with a glowing aura of their element behind them" | Pose and mood come from the cell's description. Drop the aura: it repaints the backdrop in the element colour. |
| `STAGE_LOOK` / Prime wording added to every creature | Not needed once every creature has a hand-written description. |
| Evolution wording: "the grown-up form of X **in the cell before it**" | 17 evolutions today have their parent in another sheet, so this points at the wrong picture. Order the sheets **by line** (a line never split across two sheets; Prism Kit with its three Prisms; Sealed Amber with its three fossils), and repeat the coat colours in every stage's own description so a line survives being split. |
| `FOLK`: a tactic's animal is picked from a list by the letters of its name | Each Ally has a fixed animal in cards/grimoire.md. |
| `SPARE` fillers: lantern-lit street, harbour full of lanterns, bell tower | Replace with realm backdrops (they can double as adventure-mode scenery). |
| 44 existing entries in `tools/art_subjects.json` | They override everything and describe the old designs (cream-and-green rabbits and cats). Replace them with the new descriptions, not add beside them. |

Each creature's description then comes from this folder: `tools/art_subjects.json`
already lets a card's picture be described by hand, so the **Look** and **Stages**
text of each line becomes its entry there. Its keys are today's card names, and the
picture files are named after the card, so either the rename table is applied
first or the files are renamed with it afterwards.

**Size of the job:** 197 pictures (156 creatures, 34 Grimoire cards, 7 crystals) on
33 sheets of six.

## Card face

Not part of this plan, but worth deciding with it:

- The frame already carries the element colour; with quieter pictures it should carry
  more of it (a stronger border, the crystal mark in the corner).
- A small **guild or house mark** beside the name would let Stone's six guilds and
  Grove's two courts be told apart at a glance.
