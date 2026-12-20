# Making a battleground

A battleground is the scenery the cards are played on: one JSON file in `data/grounds/`
plus a folder of pictures in `art/grounds/<id>/`. `scripts/ground.gd` draws it; its header
lists every field of the JSON file. This page is how to make one that looks like its design
and still works as a game board.

## The short version

1. **Design first.** Have ChatGPT paint concepts over the plain layout reference, then pick one.
2. **Plan the pieces.** List the floor, the table (play halves and border), the divider, the
   centre piece and every prop, light, water and lava in the design.
3. **Make each piece on its own**: the table and floor painted straight down, and the props
   at the camera's angle on magenta, cut out.
4. **Assemble** them in the JSON file: board, table, divider, centre piece, props, glows.
5. **Compare with the design at every step.** Put the design and the game side by side,
   zoom in, and measure the same spots in both.

## Rules

**Build from pieces, never from one picture of the design.** Do not lay the whole concept
painting on the floor as one big image (tried for Guild Hall 02 and 04, rejected). A baked
picture is static: nothing can be animated (fire, water, lava, light), the layout cannot
change, and the concept's mistakes are stuck in it. Every prop, light, water and lava area
is its own asset, so it can sway, pulse, glow or be moved.

**The design sets the look; positions may move.** Theme, materials and colours must match
the design. Positions and sizes may change to fit the game.

**The centre line is the middle.** The divider lies on the game's centre line (z = 0), where
the two players' sides meet, and both halves of the table are equally deep. Every round-3
concept has its divider above the board's middle (the near half is about 12% deeper on
the table), so this has to be fixed when building, not copied.

**One camera, one perspective.** The game camera sits at (0, 12.9, 5.7) and looks at
(0, 0, 1) with a 40° field of view. That is about 20° off straight down, and the whole view
is shifted 5 px (of 1080) down. Everything must be drawn for that view:
- Flat things (floor, table, mats, maps) are painted straight down and laid on the table plane.
- Standing things are painted "seen from high above, looking almost straight down, only
  about 20 degrees away from straight down, like a camera hanging above a table". A round
  base then shows as an almost perfect circle, and we see its top with a thin sliver of side.
  "Seen at 70 degrees" gives side views; never use it.
- No walls, sky, horizon or windows facing the viewer.

**A calm play surface.** The two halves stay quiet, with no busy texture under the cards.
Decoration goes beside the table, made of the same place and materials. Nothing stands on
the table.

**Card layout** (the same for every battleground):

| Piece | Position |
|---|---|
| Active spots | z ±1.45 |
| Benches | z ±3.45 |
| Decks | (−6.25, 2.65); the opponent's mirrored |
| Discard piles | 1.15 right of the decks |
| Prize cards | inner column at x 5.55 |

The screen shows roughly x −9..9 and z −5.2..5.7. The centre piece must fit in the gap
between the two Active cards, or be left out.

**The table** reaches the screen's sides at its near edge, and is at most 9.9 deep: the
screen's top is at z −5.2, so a deeper table runs off the top and loses its far rim. Scale a
table down evenly (`w` and `d` together, so the frame keeps its shape), never by squeezing
`d`. `art/sheets/grounds/tools/fit_table.py 9.9 GROUND...` does this. The divider and the
floor inlays shrink with the table, and the props move in by as much as the table's side did,
so the gaps stay the same. `install_flat.py` applies the same limit.

**The table is whole and clean on all four sides.** Never count on the screen's edge to hide
a cut: ChatGPT often paints the table running off its picture, with the frame cut straight at
the edges, and a table that fits the screen shows those cuts. Finish every frame:
1. `whole_src.py GROUND... [--green]` puts the table on a 3:2 key-coloured canvas with room
   all round (`assets/src_whole.png`). Use `--green` for silver, blue or purple frames:
   magenta reflects in them and its key eats pink and lilac paint. On gold, wood, white or
   coral frames use magenta: on green, ChatGPT adds green leaves and vines.
2. Send it with the `cg_table_whole` prompt (`cg_table_whole_g` for green), saved as
   `GROUND__cg_whole.png`.
3. `whole_install.py GROUND...` installs it:
   - ChatGPT's whole picture is used as it is. It repaints the table a little smaller or
     shifted, so pasting the cut original back would bring the cut corners back.
   - The original is found in it (edge cross-correlation over scales) for the seam row
     (`mid`) and the scale.
   - Only background joined to the border is keyed. The table is the one shape holding the
     centre. Key-coloured spill inside is repainted from around it, and green spill is
     removed when the original has no green.
   - The table, divider, inlays and props are scaled so the whole frame shows (top at
     z −4.95 or lower, bottom above 5.45).
   - It always starts from `assets/table_cut.png` and `whole_before.json`, so it can be rerun.
4. Check every corner zoomed on grey: no flat cuts, no fringe, no stray specks, no new colours.

**Basic layout** (table units; the centre line is z 0, x 0 is the middle; Molten Forge 5 is
the model):

| Piece | Where | Size |
|---|---|---|
| Screen | x −9..9, z −5.2 (top) .. 5.7 (bottom) | |
| Table (forge05) | centred on x 0, seam on z 0 (`mid` 0.5) | `w` 14.69, `d` 9.9: z −4.95..4.95; picture 1425 x 960 |
| Divider | on z 0 | `w` 14.3 (just inside the table's sides), `h` 0.2; picture 1536 x 51, repeats |
| Centre piece | x 0, z 0, between the Active cards | `s` 1.1 wide, at most 0.85 deep; picture 420 x 295 |
| Active cards | x 0, z ±1.5 | 1.51 x 2.11 (card 1.26 x 1.76 at 1.2) |
| Bench | z ±3.5, x 0, ±2, ±4 | 1.13 x 1.58 each (0.9): x −4.57..4.57, z 2.71..4.29 |
| Deck | x −6.25, z ±2.65 | 0.91 x 1.27 (0.72): reaches x −6.71 |
| Discard | x −5.1, z ±2.65 | same as the deck |
| Prizes | columns x 5.55 and 6.35; rows z 1.15, 2.1, 3.05 (far side −1.2, −2.15, −3.1) | 0.63 x 0.88 each (0.5): reaches x 6.67 |

**The open board:** x −6.95..6.95, z −4.4..4.4 (corners rounded at most 0.9) holds every card
place. Nothing of the table's frame (roots, ornaments, corner pieces) may reach into it, or
it lies under the deck and the Prize cards. The frame lives in the band between the open
board and z −4.95 at the top (0.55 thick), 5.45 at the bottom (1.05), and about x ±7.9 at the
sides. `art/sheets/grounds/tools/frame_guide.py` draws this as a guide picture.

**A frame with detail is its own picture**, apart from the board: the board is a plain
surface, the frame a closed ring painted on the guide's band, laid over the board as a decal
(`frame`). `frame_install.py GROUND` cuts both, fits the board under the ring, puts the seam
on the centre line and reports how much of each card place is on open board (all must be
100%).

**Shadows** are weak and fall straight down, all in one direction:
- `light` {dir [-80, 201], shadow 0.35}. The sun stands high so that a deck's shadow stays
  short: a full deck is 0.72 high, and its shadow is 0.13 long at 80° (0.39 at 62°). It is
  turned 21° off straight down the screen, so the shadow leans right: a full deck shows 5%
  of its width in shadow on its right side. The table
  and floor are lit by it, so their `gain` and `floor_gain` are 0.92 where they were 1 at 62°;
  `design_split.py` moves a ground set up for a lower sun by itself.
- `shadow_dir` [0, 0.12].
- Props: `shadow` about 0.5, `rim` 0 (the contact rim shows as a dark square on bright floors).
- Check the shadows of the card piles too.

## Steps in detail

### 1. Concepts

Render the game on a temporary plain ground (sky #5c5e64, white sun and ambient,
`board: {}`). Pick a frame where every card is whole and at rest, then paint out the turn
chevrons. ChatGPT paints concepts over that reference (prompts in
`art/preview/concepts/grounds/prompts_v3.js`), 10 per battleground, published in an
artifact for the user to pick from. The picked concept is the design:
`art/preview/concepts/grounds/raw3/gc3_<ground>_<n>.png`.

### 2. Table and floor

1. Rectify the concept onto the table plane with the game camera:
   `art/sheets/grounds/hall04/tools/rectify.py src.png out.png x0 x1 z0 z1 ppu`.
   The 5 px view shift must be in the projection.
2. Crop the table from it, with the near half squeezed to the far half's depth, and have
   ChatGPT repaint it as a clean asset on magenta: no cards, and no divider bar or emblem
   (those are separate pieces), the two halves meeting at a plain seam halfway down.
   Measure the seam after keying and stretch the halves so it sits exactly at the middle;
   with `mid` 0.5 it then lies on the game's centre line.
3. Key the magenta out. `art/sheets/grounds/tools/flat_pieces.py ASSETS PREFIX OUT` does
   steps 2-4 in one go: it keys `PREFIX_table.png` and `PREFIX_divider.png`, trims the table,
   finds its seam and stretches the halves equal, and cuts the bar and the emblem. It also
   straightens the bar's edges (each row gets its median alpha, so no notches show).
4. Keep the divider and the centre emblem as their own pieces (`board.divider`,
   `board.center`), so they can glow and pulse. One ChatGPT picture on magenta can hold
   both: a seamless bar across the full width, and the emblem below it. Give the divider
   `w` (the table's inner width) so it stops at the table's sides.
5. The floor beside the table is a plain tile (`tile`): ask for "a seamless, tileable square
   texture of just that floor, no props, no lines". Copy it in as it is (do not run the magenta
   key on it: pinkish marble gets keyed). Lines inlaid in the floor (gold inlay, runes) are
   their own decals on magenta, laid with `under`. Asking ChatGPT for a whole floor with
   things on it moves and doubles them; make those things props instead.
6. Lava, water and glowing cracks are their own layers (decals or props with `pulse`/`glow`),
   not painted into the floor. Paint glowing things on black, not magenta (the glow would
   mix with the key): alpha from the brightest channel, colour divided by it. Give floor
   decals `under` so they lie below the table top (cracks run under its edge instead of
   over it), and a warm `glow` so the ground around them is lit. Be generous with lava:
   cracks all along the visible floor, also by the top and bottom edges.

### 3. Props

Make them after the table is done, from the finished table:

1. Render the ground in game with no props and a magenta floor (temporary JSON: sky
   #ff00ff, no floor halves), at 21:9 (`--shot-size=2100x900`, a 1470 x 630 shot), so the
   props are painted whole past the 16:9 frame's sides.
2. Crop each side as a 2:3 piece (420 x 630 of the shot, from its edge), scaled to 1024 x 1536.
   Give the design's strip beside it, placed where it sits in that wide frame (grey past the
   design's edge).
3. Give ChatGPT a crop and the concept's strip of that side. It paints the props on the
   magenta beside the table.
4. Cut each prop where it was painted. Its screen spot and height become `at` / `px`.

   `art/sheets/grounds/tools/cut_props.py` does this: it finds the props top to bottom
   (outside the table and cards of the render) and prints each one's `at` / `px`. For a
   21:9 reference set `SHOTW=1470 CROPW=420`; `GROW=5` keeps feet near the table.
   Run it from the repo root with `PYTHONPATH=tools`.
5. ChatGPT paints the props out in the extra room of the wide frame, too far from the table:
   at 16:9 they are then off-screen. Move them to the design's spots with
   `art/sheets/grounds/tools/place_props.py GROUND WIDE_MAGENTA_SHOT PLACES.json`: it puts
   each left prop's foot where the design has it, pushes it left until it clears the table,
   and mirrors the `flip` copies on the right. Near the bottom the table reaches the screen's
   side, so props there end up half off a 16:9 screen (whole on wider ones); keep the
   design's bottom props high enough to show.
6. Split what should move into its own layer, the same size and spot as the prop and drawn
   over it (`sort` 1): the fire of a furnace (`gain` above 1, `pulse`), the water in a
   barrel (small `pulse`). Cut the layer from the prop's own picture by colour.
7. Lights: a prop's `glow` is a light in front of it and washes the prop out; for a light
   that falls on the floor around it (a furnace, a brazier) add `glow_floor`.
8. Match the props' colours with `art/sheets/grounds/tools/prop_light.py`: a prop placed by
   `at` / `px` shows its picture as a plain rectangle, so the render and the picture can be
   compared pixel by pixel; it fits the game's per-channel response and pre-corrects the
   pictures. Leave glowing layers and water out (their highlights clip).

Notes:
- Every prop is whole at the left and right. The camera keeps the screen's height, so a wider
  screen shows more at the sides: a prop cut by the 16:9 frame's side shows its cut there.
  Only the top and bottom edges of the screen never move, so a prop may run off those.
  When a prop comes out cut at a side, have ChatGPT complete it on magenta with room on that
  side, then paste the original back over its part:
  `art/sheets/grounds/tools/complete_prop.py` (it also gives the new `at` / `px`).
- Big pieces of the design stay big: a furnace that fills a corner is painted filling that
  corner, running off the screen's top (keep that edge solid when cutting, not padded).
- The render shows an FPS counter at the top left. ChatGPT paints over it, so don't exclude it
  from the cut-out as part of the table.
- Keep every prop whole (feet, posts): leave a gap between it and the table in the prompt and
  check the cut-out, since the cutter removes whatever overlaps the table.
- Symmetric designs: paint one side and mirror it (`flip`, x → 1920 − x).
- Each prop that should move or glow is its own picture.
- Pad prop pictures with a few transparent pixels. A picture that touches its own edge shows
  a thin line at the opposite edge in game.
- Glass and orbs let the magenta through and come out pink:
  `art/sheets/grounds/tools/despill_glass.py PICTURE...` turns it back to warm gold. Use it only
  on glass and lamps (it yellows white marble and greys navy).

### 4. Cut-out edges

`tools/key_magenta.py` repaints every edge pixel from the solid colour just inside it
(`defringe`), and fills fully transparent pixels with the object's colour. Without this, a
green or pink line shows round the object in game. Before installing any cut-out, check a
zoomed edge on grey.

### 5. Colours

The game's light changes colours: wood can come out 1.4–2x brighter, and the bluish fill
light shifts darks and brights differently. Fix it this way:

1. Render, then measure the same spots in the render and the design.
2. Correct per region: `art/sheets/grounds/tools/region_match.py SPEC.json render.png`
   scales each piece's texels, per channel and per brightness, so its region of the render
   matches the same region of the design (pick spots free of cards in both). Run, render,
   run again; two passes bring the medians within 1–2 of 255. For a picture made from
   the concept itself there is also the per-channel response
   (`art/sheets/grounds/hall02/tools/match_light.py render.png flat_dir out_dir [shown_dir]`),
   twice.
3. Use `gain` on the table, floor and props for small differences.

Don't lower everything at once with a single gain or curve: the scene turns red.

### 6. Render and compare

Re-import after new art:
```
../Godot_v4.7.2-stable_win64.exe --headless --path . --import
```

Render a shot of the game at rest:
```
mkdir -p OUT
../Godot_v4.7.2-stable_win64.exe --always-on-top --path . -- --auto --ground=<id> --seed=7 --shots=OUT --shot-start=60 --shot-dt=6 --shot-end=62
```

Check other screen shapes with `--shot-size=WxH` (the shot keeps that shape):
`--shot-size=2100x900` (21:9) and `--shot-size=1440x900` (16:10).

Notes on the render:
- Give the shots folder with forward slashes. A backslash before a letter such as `r` or `f`
  is read as an escape, and no shot is written.
- Run it in the foreground; a background run writes nothing.
- `--always-on-top` keeps it from crawling at 1 FPS behind other windows.
- The shot is 1120 x 630.

Put the design on top and the game below, then zoom in on each prop, the divider, the table
corners and the floor.

## Many grounds at once

The scripts in `art/sheets/grounds/tools/` run the steps above for a list of grounds. Run
them from the repo root. Each ground's design bounds are in `grounds.json`: the table's
left and right edge `L`/`R` and the divider's thickness `band`, in table units.

1. `prep_flat.py GROUND...` makes ChatGPT's sources from the rectified design (`rect.png`):
   - `src_table.jpg`: the table, halves squeezed equal, on magenta.
   - `src_divider.jpg` and `src_floor.jpg`.
   - `design.jpg`.
2. ChatGPT paints the table, the divider with its emblem, and the floor tile. Name each
   download `GROUND__cg_table.png` (and so on). `collect.sh` files them into
   `art/sheets/grounds/GROUND/assets/`.
3. `install_flat.py GROUND...` installs the pieces and writes the board into the JSON file.
   - The table is trimmed round its rim. Ornaments sticking out past the rim (lanterns, side
     medallions) are kept, and `w` is widened so the rim itself matches the design.
   - The bar is not keyed: its mostly-painted rows are kept whole. The key would eat purple
     and bluish-white paint and leave specks.
4. Check the pieces on grey next to the design:
   - **Missing frame:** redo the table with the frame prompt.
   - **Props on the frame, reflections on the surface, holes at the seam:** redo.
   - **Card back left at the top middle:** ChatGPT sometimes leaves the opponent's hand there.
     `patch_top.py GROUND FRAC` fills it from both sides with soft edges. Options for an
     ornamented rim, whose scrolls ghost when cross-faded:
     - `--left`: copy from one side only.
     - `--half=0.08`: the strip's half width.
     - `--rim=0.045`: fill the rim rows with each row's colour from beside the card.
   - **Divider:** the strip repeats `round(w / (h · aspect))` times. For a bar that must not
     repeat (a stream, a vine), set `h = w / aspect`.
5. `magenta_refs.sh GROUND...` (env `S`, `SCREEN`) renders a temporary magenta copy at 21:9.
   It writes `ref_wl/ref_wr.png` and the design strips `concept_wl/wr.jpg`.
6. ChatGPT paints the props of each side on its reference, given the design's strip of that
   side. Save them as `props_wl.png` and `props_wr.png`.
7. `props_stage.py GROUND...` cuts the props and writes them into the JSON file.
   - **Cutting:** props are found as connected parts. The FPS label and the painted Log/Menu
     and Auto-play buttons on the right are ignored.
   - **Slivers:** pieces that hug the table are dropped. They are its edge, repainted a little
     differently.
   - **Placing:** each prop is pulled in toward the table until it is 18 px clear of it. Some
     tables nearly fill the 16:9 width, and their props would then sit off-screen. Give those
     grounds a negative `gap` in `grounds.json` (e.g. −70): their props may then overlap the
     table's outer rim, as in the design.
   - **Check the cut:** `props_sheet.py OUT.png GROUND...` makes a contact sheet of the cut
     props with their names. Junk such as repainted UI buttons goes in the ground's `drop`
     list, then run `props_stage.py` again; it cuts the same way every time.
   - **Lights:** they are picked by eye and listed in `glow`. Snow, marble and coral
     highlights fool any colour test. Listed props get `glow_floor` in their own bright,
     saturated colour.
8. `match_grounds.sh GROUND...` (env `S`, `SCREEN`, `PASSES` default 3) runs the colour passes:
   - Each pass renders a prop-free copy and matches each table half and the floor tile to
     card-free spots of the design (`auto_match.py`).
   - Props are left out of the render because they pollute the floor's spots.
   - The floor gets one even gain per channel (percentiles 45–55): a per-brightness curve turns
     a textured floor into coloured speckles.
9. `shots.sh GROUND...` renders 16:9 and 21:9 shots and a sheet with the design on top.

Run one Godot at a time: two runs importing at once break each other. Temporary copies
(`GROUNDm`, `GROUNDc`) are deleted after each render. A copy left in `data/grounds/` would
show up as a random battleground.

## The new design (Native 01, the way to build a ground from now on)

The layout is the one on the "Battleground redesign" page. Native 01 (`native01`, Nature 17's
look rebuilt) is the first ground made this way; its tools are in
`art/sheets/grounds/native01/tools/` and are written to be copied for the next ground.
Native 01 itself was removed from the game on 2026-12-19, when the battlegrounds were cut
down to the 58 kept ones: its built files (`art/grounds/native01/`, `data/grounds/native01.json`)
are deleted, so the commands below that name `native01` are a pattern for the next ground, not
something to run as they stand. Its sources and tools are still in `art/sheets/grounds/native01/`.

**The layout, in table units.** These numbers are fixed; `cam.py` computes them.

| What | Where |
|---|---|
| Table | x -7.9 to 7.9, z -4.95 (far rim) to 4.8825 (near rim): your side is cropped |
| Open board, inside the rim | z -4.4 to 4.39 |
| On a 1080-row screen | far rim row 19, centre line row 446, near rim row 981, 98 free rows below |
| Rim | thin, about 0.44 deep, on the table's edge: no wide frame |
| Divider | on z 0, at most 0.4 deep |
| Centre piece | at most 1.10 by 0.85, between the two Vanguards |
| 16:9 sees | x to 10.3 at the far rim, 7.9 at the near one |
| 21:9 sees (keeps the height) | x to 13.9 |
| 4:3 sees (keeps the width) | z -7.7 to 7.0 |

The strip past each Reserve looks the same on screen for both players, and the free rows at
the bottom hold the hand. **No card zones are painted.** Nothing but the table's own divider
and centre piece lies on the table; scenery stays on the ground outside and may touch the rim.

**Every piece is its own clean picture.** A whole object with a crisp edge, never a feathered
or cut-off crop of a larger painting (the old `frame.png` pictures were). That is what lets a
piece be moved, swapped, repainted or animated alone.

| Piece | How it is made |
|---|---|
| Floor | one seamless tile from ChatGPT; `pieces.py floor` evens its light and closes the seam. The game lays it as far as any screen sees (`tile`), with `macro` so the repeat is not seen |
| Table | a flat texture from ChatGPT ("no rim, no objects, even light"); `pieces.py table` crops it to the table's shape and cuts a rounded rectangle with an anti-aliased edge |
| Rim | a kerb: straight RUNS of fitted stone blocks (a sheet of six upright runs, a sheet of three lying ones) and one sheet of the four corner pieces, each corner painted for its own place. `build.py` lays the runs between the corners at one depth (0.42). The table ends 0.13 inside the rim's outer line so the kerb overhangs its edge |
| Divider (water) | a sheet of three painted strips of channel, each with its two stone lips; `build.py` cuts the inner end walls away and melts the three into one piece. A mask of its water lets only the water move |
| Shore | whole painted islands of scenery, one picture each: boulders, pooled water, kelp, mussels, barnacles packed together, with one fairly straight side to lie against the kerb. Cut with `cut.py --solid`. Their water moves through a mask |
| Creatures and small things | sprite sheets from ChatGPT, six or so objects each, strictly from above, no cast shadow; `cut.py` gives one PNG an object. Creatures are placed ON the shore pieces (`at(piece, u, v)` in `build.py`) |
| Films | `animate.py`: MiniMax H3 in the local ComfyUI, 5 s, the picture as first and last frame so it loops |

**The key colour.** Paint green things (seaweed, moss) on magenta and pink, orange or purple
things on green. `cut.py` reads the key from the picture's border, takes alpha straight from
how much key a pixel holds (the true half-covered edge), un-mixes it, and recolours what the
key tinted. Where the painter mixed the key, shaded, into narrow gaps (between an anemone's
tentacles) it stays behind as olive: `despill.py CUT.png 0.8` takes that out of a warm object.
`cut.py` reports an object that touches the picture's border as CUT OFF: paint it again
(first check the solid outline's box: faint noise in the key at the border raises it too).
A whole painted island holds colours near the key (violet shadow on magenta): `--solid` keys
only its outline and leaves the inside as painted.

**Loose single objects on a plain floor look bad** (Native 01's first build: single dark rim
stones, single rocks and weeds, flat sheets of water, rejected as "bad and weird compared to
Nature 17"). A design is lush because its scenery is painted together, with its own contact
shadows, wet edges and overlaps. Keep that by asking for each cluster of scenery as ONE island
(still its own whole, crisp-edged picture that can be moved and animated), and keep single
sprites for the things that live on top: creatures, a few shells. The same for the rim: a
run of fitted blocks, never a row of unrelated stones.

**Turning a piece.** A piece mirrored on its diagonal (`Image.TRANSPOSE`) keeps light that
comes from the upper left, so an upright kerb run can lie down. A quarter turn or an
upside-down flip lights it from the wrong side: corners need one painting each.

**A sheet to match another sheet.** Attach the first sheet and say "exactly that same kerb,
the same colour". Without it the lying runs came back pink (the magenta key bled into grey
stone) and hair-thin.

**Match the measured colours.** The slab and kerb were toned (`gain`, `tint`) until the same
spots in the game's shot of the old ground and the new one measured within a few points.

**Check every cut-out.** `sheet.py` lays cut-outs on grey to look them over; `edgecheck.py`
enlarges three stretches of one outline four times on light and on dark, where a fringe, a
halo or a blur shows.

**ChatGPT wording that worked.** One style block repeated word for word in every prompt,
with a render of the old ground attached as the style reference; "seen from exactly straight
above, like a map"; a numbered list of cells for a sheet; "every object is complete, with a
crisp clean outline, clear background all round it, never touching another object or the edge
of the picture". A round pool still came back at a slant twice; adding "every stone shows only
its top face, never a front face or a side wall" fixed the emblem and the small pool. A tall
picture (887 px wide) was missed by the queue runner's size test until it measured the longer
side.

**Films (MiniMax H3).** `animate.py NAME "what moves"` sets the cut-out on flat green at 768
square, renders 124 frames (5 s, the shortest the model was trained on) with that picture as
first and last frame, the full model at 20 steps with no turbo LoRA (about 85 s a film), cuts
every frame out of the green with the cutter's own matte and packs every third frame into a
sheet of 7 columns (41 frames, played at 8 a second, each melting into the next). It writes
`anim/NAME.json` with the grid and how much wider a frame is than the thing in it, which
`build.py` reads to draw the film at the still picture's size. The prompt says what moves and
that the thing stays in place, the camera is locked, the green stays flat and it ends as it
began. The model files now sit in subfolders (`videos\MiniMax\...` for the UNet).

**What the game does with them** (`scripts/ground.gd`, decals):

- `layer` orders overlapping pieces for certain, and a piece's `shadow` (its own outline,
  blurred, a little the way the light falls) lands on everything below its layer. Native 01:
  0 the channel, 1 shore pieces and the emblem, 2 weed, 3 creatures and small things, 4 rocks,
  5 what sits on a rock, 6 the kerb's runs, 7 its corners.
- `pool` makes a piece water (`shaders/ground_pool.gdshader`): the bed wobbles as if seen
  through ripples, a net of sunlight drifts over it, glints flash; with a `mask` only the water
  inside a pool's rock lip moves; `lip` shades a channel cut into stone.
- `frames` plays a film sheet (`shaders/ground_anim.gdshader`).
- `wave` lets a frond ripple from where it is held (`anchor`).
- The table's `sheen` drifts soft patches of sky light over a wet surface.
- `scripts/game/table.gd` `fit_view` keeps the view's height on a wider screen and its width
  on a narrower one. The window only changes shape when the project's stretch aspect is
  `expand`; it is `keep` today, so the game still shows 16:9 between bars and the HUD has not
  been laid out for other shapes.

**Noise in a shader must hash whole numbers.** A hash built on `fract()` gave a different value
for the same lattice point from two neighbouring cells, and a faint line drifted over the slab.
`board_floor` and `ground_pool` hash with integer arithmetic.

**Putting it together.** `build.py` holds the layout as a list of `put(...)` lines, copies each
used piece at the size it is drawn (230 px a table unit at most), makes the pools' water masks
and writes `data/grounds/<id>.json`. Change a number, run it, look.

**Looking at it.** From the project folder (each run about 45 s, on the second screen):

    NOPLAY=1 sh art/sheets/grounds/native01/tools/shot.sh native01 OUT 1920x1080
    NOPLAY=1 sh art/sheets/grounds/native01/tools/shot.sh native01 OUT 2520x1080 --view-shape=21:9
    NOPLAY=1 sh art/sheets/grounds/native01/tools/shot.sh native01 OUT 1440x1080 --view-shape=4:3

Without `NOPLAY` it also takes a mid-game shot with cards. Each bare run saves two moments
eight seconds apart: compare them to see that what should move does and nothing else.

## Playmats and playboards (a mat painted over a layout template)

Nine grounds made on 2026-12-19 from the "Playmat battleground concepts" page: `playmat_r1`,
`_r2`, `_r4`, `_r6`, `_r8` (Playmat#R1 ...: zones with their names), `playboard_w11`
(Playboard#W11: zones, no names), and without zones `playboard_w3`, `_w9` and `playmat_10`
(they keep only the centre line and its circle). A tenth, `playboard_w10`, was built and
removed the same day at the user's word. Each is two pictures ChatGPT
painted, a mat seen from straight above and a tabletop texture, put together as a `board`:
the tabletop tiled as the endless floor, the mat as the `table` piece. Work files and tools:
`art/sheets/grounds/playmats/` (not committed).

**The zones are sized to the cards; the card layout is untouched.** `tools/layout.py` holds
them in table units:

| Zone | Where (your side; the opponent's mirrors it with its own numbers) | The card in it |
|---|---|---|
| Vanguard | x -0.88..0.88, z 0.33..2.632 | 1.512 by 2.112 at z 1.5 |
| Reserve, ONE zone | x -4.75..4.75, z 2.632..4.41 (shares its line with the Vanguard: the cards are 0.15 apart) | up to five, 1.134 by 1.584; fewer are centred, so single slots would be wrong |
| Ashes, Deck | x -6.38..-5.08, z 0.59..2.07 and 2.07..3.61 (opponent: -2.15..-0.64 and -3.82..-2.15) | piles 0.907 by 1.267; a full deck stands 0.37 tall and its top is seen further from the camera, so the zone reaches that way |
| Sigils | a grid of six cells sharing their lines: x 5.15, 5.95, 6.75; z 0.675 to 3.525 in steps of 0.95 (opponent -3.575 to -0.725) | 0.63 by 0.88, rows only 0.07 apart |
| Centre | a line on z 0 to x 7.2, broken by a circle of radius 0.25 | |

`layout.py test` writes the layout as a plain table picture: one game run on it showed every
line round its card before any picture was generated.

**How a mat is made.**

1. `layout.py template` draws the layout at 96 px a table unit in a 1536 by 1024 picture:
   the mat as a dark rounded rectangle on the key colour, white lines and words.
2. `prompts.py` writes one prompt a mat (the template and the concept attached: "picture 1 is
   a layout diagram, picture 2 a photograph of the real mat; paint the mat of picture 2 from
   exactly straight above, every line, box, circle and word of the diagram at exactly the same
   position and size ... do NOT copy the layout of picture 2") and one a tabletop (the concept
   attached: "paint ONLY the table's own surface ... seamless tileable").
3. `runner.js` (the DIN queue runner with a list of attachments per prompt) runs them in two
   chatgpt.com tabs: 21 pictures in about nine minutes, no rate limit.
4. `fit.py NAME` cuts the mat from the key, reads from the zone lines themselves where the
   table's centre and scale are (the outline may be painted larger than asked), moves each
   line the rest of the way with a smooth field, and writes `cut/NAME.png` and where it lies.
5. `build.py` writes `art/grounds/<id>/table.png`, `floor.png` and the json.
6. `pass.sh` = build, bare shots (`shots.sh bare`), `tune.py`: the colour match, below.

**What ChatGPT did with the template.** Lines described as printed or inlaid came back
within 3 painted pixels of the template (0.03 table units), words and all; after the fit the
worst line is 0.03 off and most are under 0.01. The debossed leather mat ignored the grey and
white diagram twice (smaller boxes, gaps between boxes that should touch, a Vanguard box the
card would overflow). It followed a diagram drawn in its own colours (tan mat, dark brown
lines) with "trace the diagram's lines one for one: every box is exactly as large as in the
diagram, never smaller, and boxes that touch in the diagram touch on the mat". `fit.py`
reports lines "found": 44 of 44 with small offsets is a pass; 30 of 44 was the bad leather.
Two boxes drawn touching come back as two lines a few pixels apart: left as they are.

**Colours, by measurement.** The concepts were painted through the duel camera, so a table
spot is the same screen spot in the concept and in a bare shot. `tune.py` compares plain
patches of the tabletop (a gain and a tint for the floor) and of the mat. A tint on the mat
was wrong twice over: it turned white stitching lilac and silver corner caps to brass. So the
mat's PICTURE is recoloured in `build.py` instead: for each channel a tone curve that carries
the game's dark, middle and light shares of the plain mat, and its centre line, to the
concept's. Three passes bring mat, spread and line within a few points of the concept
(`tune.py --dry` prints them). Things that went wrong on the way: a straight line through
two anchors (plain mat, centre line) crushed the printed sea to black and cyan; a curve that
kept climbing steeply past the lightest measured value blew out the leather's highlights (the
first shot had clipped at white); the centre line must be looked for in a tall strip (an
inlaid line is several rows thick, and in a thin strip the line itself is the median); the
light for one unit of picture must come from the mat's strongest channel (red in a teal sea
is noise).

**A board is thick: paint it as the camera sees it (`persp.py`, the way that works).** A mat
is flat and a painting from straight above suits it. A playboard is a thing with a front
edge, a rounded lip and corner caps that wrap round its corners, and those only look right
painted in perspective, together, in one picture. W9 was redone this way on 2026-12-20 after
the user called the hung band below "really bad ... wrong angle, bottom line blurry", then
W3 and W11 the same day ("apply this for other 2 playboards"). `board.sh NAME [TAKE]` runs
steps 3 to 5 in one go.

1. `persp.py template NAME`: the board as the duel camera sees it, at 0.8 of the 1920 by
   1080 screen in a 1536 by 1024 picture: its top as a dark four-sided shape, the front edge
   as a lighter band under the near edge (31 screen rows tall, each end turning in 11, as
   the concepts have it), the centre line and its circle, all on key green. A board with
   zones (`ZONED`, W11) has every zone line drawn on the top in the same perspective, and
   its prompt says to copy the diagram's lines exactly and not the concept's boxes.
2. The prompt (diagram, concept and a close-up of the concept's edge attached): "paint the
   board of picture 2 ... the same camera angle and perspective. Place it exactly as the
   diagram shows: its top fills the dark shape exactly ... its front edge fills the lighter
   band", no zones, no table, no shadow on the green. Two takes: both came back within a
   few pixels of the diagram; they differed in how bright the lip was and how large the caps.
3. `persp.py fit NAME [TAKE]`: where the painting put the board against the diagram (centre
   line and far edge for the far half's rows, centre line and the foot of the front edge
   for the near half's, the two sides at the centre line for the columns), then every texel
   of the table picture takes the painting's pixel that the camera's ray through it shows.
   The front edge comes to lie flat on the table in front of the board, and from the duel
   camera the board looks exactly as painted, on any screen shape (the camera stands in one
   place). A light unsharp mask (2.2 px, 0.7) makes up for the 0.8 scale.
   Then every line on the top (the centre line's halves, a zoned board's 44 zone lines) is
   measured against the fit and a smooth field moves each the rest of the way: W11's lines
   were painted up to 6 px off and lie within 0.013 table units after it. The board's own
   edges are held still in that field. Without that the lines nearest the front edge
   dragged its foot out of the picture and it was cut off. Last, the foot of the front
   edge is evened: found to a fraction of a row in every column, smoothed, and its alpha
   drawn again, since the game cuts at half alpha and a wavering foot showed as ticks.
4. `build.py` and `tune.py --mat` as for a mat (three passes); `persp.py check NAME` prints
   the top near the edge, the front edge and the table under it against the concept.
5. The caps have their own colour step where `tune.json` holds a `cap_gain` (W3, W11): the
   tone curves are made from wood and inlay, and W11's rose-gold caps came out orange with
   grey patches through them. `persp.py caps NAME` measures the near caps in the concept
   and in a bare shot and moves the gain by their ratio (twice is enough); `build.py` then
   lays the painting's own cap pixels in by that gain, in the corners only.
   A `shadow` pair in `tune.json` ([strength, blur]) replaces the table's 0.45 and 0.22:
   W11's concept has a darker shadow under its front edge (0.6, 0.26). The shadow is one
   rectangle all round, so 0.8, which matched the foot, made a heavy ring at the sides.

Take two paintings and choose by the corners beside the concept, not by the fit's numbers
alone: W11's first take fitted, but its caps stopped at the lip where the concept's wrap
down the front edge; W3's second take had the opposite fault.

Why not real geometry: the camera stands almost over the near edge (camera z 5.7, edge z
4.9), so an upright face 0.3 tall would be two pixels on the screen. The concepts show 27
rows of it: they are paintings, and the board has to be one too.

The table picture's edge is cut at half alpha by the game (`ALPHA_SCISSOR_THRESHOLD`), so a
slanted edge such as a cap's side shows one-pixel steps: the same on every ground.

**The hung band (`side.py`): rejected, no board uses it now** (its pictures are kept as
`cut/old_NAME_side.*`, the top-down tops as `cut/old_NAME_topdown.*`). A mat
is flat, a playboard is not: the
concepts show the narrow side nearest the camera as a band under the board's near edge, and
without it a board reads as a flat mat (the user, 2026-12-19). The duel camera stands almost
over that edge (camera z 5.7, edge z 4.95), so a true upright face 0.3 tall would be two
pixels on the screen. The band is therefore a picture of the face laid flat on the table in
front of the board, `DEPTH` 0.26 table units deep: the 27 rows the concepts give it.

1. `side.py template`: a 1440 by 64 bar on key green with a lighter block at each end, a
   close-up of the concept's near edge, and one prompt a board (the bar, the concept and the
   close-up attached: "paint the FRONT EDGE of the board ... seen from exactly straight in
   front, flat ... it is the bar of picture 1").
2. `side.py cut`: the bar cut from the key and made as long as the top's picture is wide:
   the wood between the caps three times over (there, back, there: no seam). ChatGPT paints
   the caps narrower than the template's blocks, so their ends are looked for in the picture.
3. `build.py` hangs the band under the top's near edge (`with_front`): it starts where the
   top ends, as a smooth line with fractions of a pixel (a band stepped a whole pixel here
   and there showed steps along its straight lines), and the table's `z` grows by the band.
4. `side.py tune` (three passes): the wood of the face against the concept's rows 862..880
   in the same screen columns, as tone curves like the mat's. Past the lightest wood all
   three channels keep ONE gain: a gain a channel turned the bright edge line and the caps
   olive. Caps that wrap onto the face get a plain gain of their own.

Look at the concept's corners before believing the painting: only W9's caps wrap round onto
the face. On W3 and W11 the cap lies on the top alone and the face under it is wood from end
to end, so the caps ChatGPT painted on those two bars are left off (`WRAP`), and W11's second
copper strip along the foot of the face too (`NO_FOOT`): its concept has one along the top
only. The first colour passes went wrong by looking for the face in the concept (the jump
from face to table): on grey stone the shadow's edge is the bigger jump. Fixed rows, read off
an enlarged corner, do not fail.

Two more things `build.py` does for boards only: within 16 pixels of the outline no pixel
stays greener than the mean of its red and blue (pewter caps had caught an olive rim from
the key), and in the four corners light, nearly grey pixels keep their own hue through the
mat's tone curves (`keep_metal`: curves made from brown wood and a bright inlay turn a mid
grey a little green).

**Other notes.** Half-covered edge pixels kept a hairline of the key's opposite colour round
the mat: `fit.py` gives them the colour of the nearest solid pixel two pixels inside. The
wave mat's centre line was painted 27 px above its middle: the mat is laid so the line is on
z 0, so its far edge is at z -4.74 and its near one at 5.31. The mats are saved at 144 px a
table unit (painted at 96): about 5 MB each.

    python art/sheets/grounds/playmats/tools/layout.py template
    python art/sheets/grounds/playmats/tools/prompts.py          (then the queue runner in chatgpt.com)
    python art/sheets/grounds/playmats/tools/fit.py r1 r2 ...
    sh art/sheets/grounds/playmats/tools/pass.sh                 (three times; from the project folder)
    sh art/sheets/grounds/playmats/tools/shots.sh play r1 r2 ... (mid-game shots, five at a time)
    python art/sheets/grounds/playmats/tools/side.py template|cut|tune   (a board's front face)

### Ten more mats in the manner of Playmat#10 (2026-12-20)

Ten bare mats were painted and built (m11 ... m20: centre line and circle only, each its
own theme, each on its own tabletop); the user then kept four, "use 14, 15, 17, 19":
`playmat_14`, `playmat_15`, `playmat_17`, `playmat_19` (Playmat#14 ...). The other six were
removed from the game the same day; their paintings are still in `raw/`, and `build.py`
`GROUNDS` lists only the four. Made without a concept round: the painting is the design.
`tools/prompts2.py` holds the ten themes and both prompts. The table lists all ten as
painted.

| id | theme | tabletop |
|---|---|---|
| (m11, not kept) | Ember stone: cooled basalt, a few ember cracks at the corners | black slate |
| (m12, not kept) | Mossy grove: moss carpet, ferns and mushrooms at the corners | light oak |
| (m13, not kept) | Thunderhead: slate-blue storm clouds, a faint thread of lightning | weathered grey wood |
| playmat_14 | Void spiral: indigo space, one dusky spiral of star dust | black marble |
| playmat_15 | Canyon stone: broad terracotta sandstone bands | grey concrete |
| (m16, not kept) | Frost lake: blue-grey ice, frost ferns at the corners | pale birch |
| playmat_17 | Blossom dusk: indigo water, cherry petals, one branch | dark cherry wood |
| (m18, not kept) | Koi pond: jade water, lily pads, two koi at the edges | bamboo |
| playmat_19 | Old sea chart: parchment, coasts only at the edges, no lettering | dark oak |
| (m20, not kept) | Cloud sea: dusty rose and lavender dusk clouds | whitewashed wood |

**The mat prompt.** Two attachments: the mat's layout diagram (`layout.py template mNN`) and
Playmat#10's own painting as an example of the product ("a new mat of the same series, with
a completely different painting"). The tabletop is a text-only prompt.

**A mat is the game's background: ask for quiet, in so many words.** The first prompts said
only "calm enough to lay playing cards on" and came back loud: lava glowing all over the
mat, leaves and ferns everywhere, saturated orange rock, a chart covered in coastlines. The
user, while they were being painted: "make sure all new playmat is easy to the eyes as it is
the background of the game, like #10". What worked, in the prompt and in each theme's own
description:

- one colour family, soft and slightly muted, mid-dark, low contrast;
- large calm areas, above all the whole middle; accents and fine detail only near the edges
  and corners (as the foam is on Playmat#10);
- no strong glow, no pure white or black, no neon colour, no dense detail all over;
- the theme itself described at rest (cooled rock with a few cracks, not flowing lava).

Checked on the bare shots (mean colour strength and the spread of brightness over the mat):
all ten are quieter than Playmat#10 on both. The loud first takes are in `raw/rejected/`.

**Brightness without a concept to match: `tools/tune2.py`.** Playmat#10 was matched to its
concept; what the game then shows of it, against the picture ChatGPT painted, is the target.
A bare shot of Playmat#10 gives two ratios (linear light): mat on screen / mat painted
(1.085) and floor on screen / tabletop picture (0.971). For each new mat the same two ratios
are measured and its table `gain` and `floor` gain (both in `tune.json`, read by `build.py`)
are scaled to reach them. Two passes (build, `shots.sh bare`, `tune2.py`) brought all ten
within 3%. The gains end near 0.47 for the mat and 0.38 to 0.52 for the floor: the defaults
(0.7 and 0.6) show a painting about half as bright again as painted.

One by hand: the sea chart's parchment, shown at its painted brightness, was far brighter
than every other mat (0.73 against 0.19 to 0.47, sRGB mean over the mat), so its gain is set
to 0.33 in `tune.json` (with a note there). Run `tune2.py` on it again and that is undone.

    python tools/prompts2.py            # up/prompts.json: matb_mNN (two attachments), tab_mNN
    python tools/layout.py template m11 # ... m20
    (runner.js in two chatgpt.com tabs; results to raw/pm_mat_mNN.png, raw/pm_tab_mNN.png)
    python tools/fit.py m11 ... m20     # "2 of 2 lines found" on each
    python tools/build.py m11 ... m20
    sh tools/shots.sh bare m11 m12 m13 m14 m15   # five at a time
    python tools/tune2.py m11 ... m20   # then build and shoot again; --dry only measures
    sh tools/shots.sh play m11 ...

### Round 3: artistic, few details (2026-12-20)

After keeping four of round 2 the user asked: "generate more, again, artistic but not too
many detail that would ruin a background concept". The four kept each had ONE artistic idea
in a named style (an airbrushed spiral, painterly rock bands, a watercolour branch, an old
chart); the six dropped were plain surfaces or had small things scattered on them. So every
theme of this round is one motif in a named art style, made of a few large shapes:
`tools/prompts3.py` (round 2's prompts, with "richly detailed" replaced by "a real piece of
art in a confident, recognisable style, but a simple one: a few large shapes and broad areas
of colour, with very little small detail"). All ten came back right on the first take.

The user kept five, "add 21, 24, 22, 28, 29": `playmat_21`, `_22`, `_24`, `_28`, `_29`. The
other five were removed from the game the same day (paintings still in `raw/`; `build.py`
`GROUNDS` lists only the five). The table lists all ten as painted.

| id | theme and style | tabletop |
|---|---|---|
| playmat_21 | Ink mountains: ink wash, misty ridges at the sides | dark walnut |
| playmat_22 | Aurora: airbrushed teal ribbons on navy | dark blue-grey stone |
| (m23, not kept) | Dune sea: flat minimalist dunes, ochre and rust | black-stained oak |
| playmat_24 | Moon tide: woodblock print, indigo sea, moon in a corner | grey driftwood |
| (m25, not kept) | Autumn maple: watercolour, green water, one maple branch | dark walnut |
| (m26, not kept) | Star chart: gold constellation lines on navy, at the edges | black-stained oak |
| (m27, not kept) | Marbled paper: large teal swirls | dark brown leather |
| playmat_28 | Ink bamboo: ink stalks at the sides on sage paper | woven straw |
| playmat_29 | Aether shards: low-poly crystal facets, teal and violet | dark grey stone |
| (m30, not kept) | Kintsugi: charcoal with thin gold seams from the corners | pale ash |

Brightness by `tune2.py` as in round 2, started from gain 0.47 / floor 0.44 (where round 2
ended) so one pass was nearly enough. Set by hand afterwards, each with a note in
`tune.json`:

- pale paper mats shown at their painted brightness are far brighter than the rest: ink
  mountains gain 0.305, ink bamboo gain 0.343;
- a pale tabletop glares beside its mat: straw under the bamboo floor 0.27, ash under the
  kintsugi floor 0.33;
- the aurora's ribbons had the highest contrast of the round: gain 0.40;
- **a tabletop must not be the mat's own colour.** The dune mat's terracotta tiles were, and
  the mat vanished into them: it uses the black-stained oak painted for the star chart
  (the tiles are in `raw/rejected/`). Ask for a tabletop that contrasts with the mat.

"error" lines in a play log that are only Godot's leak notices at exit (RID allocations,
resources still in use) come from the run being cut off mid-game, not from the ground:
count `SCRIPT ERROR` instead.

## Where things are

| What | Where |
|---|---|
| Battleground files | `data/grounds/<id>.json` |
| Battleground pictures | `art/grounds/<id>/` |
| Field reference | `scripts/ground.gd` (header) |
| Sources and work files (not committed) | `art/sheets/grounds/<id>/` |
| Concepts | `art/preview/concepts/grounds/` |
| Magenta key | `tools/key_magenta.py` |
| New-design tools (cut, pieces, animate, build) | `art/sheets/grounds/native01/tools/` |
| Playmat tools (layout, prompts, fit, tune, build) | `art/sheets/grounds/playmats/tools/` |

## A surround that fills the screen (forest08)

When the frame of the design is scenery (roots, vines, rock), paint it as one picture that
reaches every edge of the screen, and paint the board alone.

1. `python tools/frame_guide.py ASSETS/frame_guide_full.png --full` makes the guide: grey
   everywhere, the white opening where the open board must stay.
2. In ChatGPT attach the design and the guide. Ask for the surround alone, in the design's
   style and light, filling the picture to all four edges, with a transparent background in the
   opening. Ask for transparent PNGs, not pink. ChatGPT sometimes returns an opaque picture with a
   painted checkerboard in the opening; the installer cuts that out too. Save as
   `ASSETS/cg_frame.png`.
3. Ask for the board alone, filling its picture, grain as in the design, the far half and the
   near half as in the design. Save as `ASSETS/cg_board.png`.
4. `python tools/frame_install.py GROUND --open-w=14.6`
   - `--open-w` is the opening's width in table units (the open board needs 13.9; 14.6 leaves room).
   - `--sx=` and `--sb=` stretch a frame whose opening was painted too small or too round.
   - A surround that fills its picture gets no props, a 0.4 fade at its sides, and its far rows
     are stretched sideways so they cover the top corners of a 16:9 screen (the camera sees
     10.26 to each side at the top row and 7.84 at the bottom).
   - It prints how much of each card place lies on open board. All must be 100%.
5. Colour: `python tools/frame_match.py GROUND RENDER PASS`, three passes, a fresh 16:9 render
   before each. It matches the board's halves and the surround to card-free spots of the design.

Test renders on another monitor: `--screen 1` places the window, and `--shot-screen=1` keeps
shot mode from moving it back to the first monitor.

## A surround painted as the screen shows it (superseded: repainting drifts)

The rectangle guide above gives a stiff opening and cuts the design's ornaments. Better: let
ChatGPT take the table out of the design and keep everything else.

1. In a new chat attach only the design. Ask for the same picture with the table, centre line,
   cards and buttons removed, the middle left naturally empty and transparent, no gold border
   line along the roots, and the two pointer ornaments at the sides kept whole, at the same
   height. Save as `ASSETS/cg_natural.png`. (Prompt: `cg_f8_natural`.)
2. `python tools/surround_install.py GROUND --colour`
   - Finds the two pointer tips and slides the picture until they sit on the screen row of the
     table's centre line (z = 0). The gold line runs from tip to tip.
   - Lays the picture on the ground through the camera backwards, so the game shows it as
     painted, edge to edge at 16:9. Past that it is mirrored and fades out.
   - The wood is made the same way: in another new chat attach the design and ask for only
     the table's wood, cards and surround removed, wood to all four edges, the same spread of
     light and colour, the two halves meeting in a straight dark seam at the design's height.
     Save as `ASSETS/cg_tabletop.png` (prompt: `cg_f8_tabletop`). Its seam is brought to the
     centre line, and it is cut to the opening plus 0.45 under the roots. A separately painted
     plain board loses the design's spread of colour: do not use one.
   - The roots cast a shadow on the wood along their inner edge: a dark line right at the edge
     and a soft one further in. It is baked into `frame.png`. `--shadow=1.3` makes it stronger.
   - Prints how much of each card place is on open board and writes
     `ASSETS/surround_check.png`: board, roots, line and card places as the screen shows them.
     Look at this before any game render.
   - `--colour` matches each picture to the design at the same screen spots, then takes the
     game's light out again (tone curve from `tools/light_lut.npy`, light from the ground's sun,
     ambient and shade), without a render. The check picture has that light put back on.

## Pieces cut straight out of the design (forest08, the current way)

Every repaint in ChatGPT drifts: grainier bark and wood, a lost gold inner line, a different
centre line. So nothing is repainted. The card-free design (`GROUND/flat/concept_clean.png`:
the design's own pixels, ChatGPT's only where cards and buttons were) is cut into pieces.

`python tools/design_split.py GROUND --colour`

- `table.png`: the wood, found by its smoothness, carried on a little under the other pieces.
  It keeps the design's own light, colour spread and the roots' shadow.
- `frame.png`: everything round the wood: roots, plants, the gold inner line, the pointers.
- `line.png`: the centre line with its ornament, from pointer to pointer. It replaces
  `board.divider` and `board.center`.
- The design's centre line is brought to the table's centre line (z = 0); the parts above and
  below are stretched to fit (forest08: x0.966 and x1.025).
- The game shows its whole view 5 px (of 1080) lower than the camera aims (`VIEW_DOWN` in
  `scripts/game/table.gd`). The tool counts that in; without it a strip above the design's top
  edge shows at the top of the screen.
- All three lie on the ground through the camera backwards, each source pixel resampled once,
  so the game shows the design edge to edge at 16:9. Past that the frame goes on a little so no
  edge shows at other window shapes: below, it is mirrored for 7%; above and at the sides its
  last pixels are carried outward, blurred, and fade out (4% and 5%). A mirror there showed as a
  reflection.
- The opening's outline is made a smooth line: parts of the wood that leak out through a neck
  under 24 px go back to the frame, and small teeth are rounded off (`--smooth=5`).
- `--colour` takes the game's light out of each piece (see above). `--edge=` sets how hard an
  edge ends the wood (8).
- `--grow`, `--grow=far`, `--grow=near` (forest02: `--grow=far`): hard-edged patches of light that
  touch the frame or the line otherwise stay on the frame as flat chunks of table. The wood is
  grown into whatever beside it has the wood's own colour, lit or not. Gold of the wood's colour
  is taken too (forest02's near rim spike), so limit it to the half that has such patches.
- `--weave --edge=6` (forest07): a table with a texture of its own (a woven mat) has edges
  all over, so the search by smoothness stops at once. With `--weave` the edges are looked
  for on a softer copy (3 px), and whatever is much redder than green (a rope, bark, gold)
  counts as frame as well.
- `--center-bright=0.7` with `--center` (forest07): on a line that is itself gold-brown (a
  rope) the ornament's cut takes strands of the line along. This keeps only what is at
  least that bright against the ornament's own gold. At 0.8 a shaded petal is lost.
- The centre piece stays where the design has it, unless that brings it within 0.05 of an
  Active card; then it is moved towards the middle until it is clear (forest07's flower
  sat 0.11 above the rope and touched the far card).
- Near its two ends the line is only what lies between the two halves, so no sliver of a
  side rail comes along where the table's corners are round.
- `--prune` (forest09): smooth things lying on the table's edge (fallen leaves) have no
  hard edge against it and come along as table. What is much redder than the table near
  it and reaches the table's edge goes back to the frame.
- `--light-in=24` with `--light` (forest09): a lit bank or rim along the frame or the line
  is taken for a patch of light when it is wide. A patch must reach that many pixels into
  the table to count (10 unless given). The light also fades out over the last 8 px before
  the frame and the line, so no bright thread runs along a bank.
- `--center-peel=22` with `--center` (forest09 before its medallion was redrawn; not used now): a soft glow, or a table of the ornament's
  own colour, comes along with the ornament where no hard edge parts them. What can be
  reached from outside without crossing an edge that strong is peeled off. Too high and
  the ornament itself breaks up (forest09: wings lost at 26, the star at 32).
- `--glow` (forge05): what glows in the frame (lava, a furnace's fire, embers) breathes.
  40% of its light is taken off the frame and put in `glow.png`, a picture of light the
  game adds back (`add`) and lets swell and sink (`pulse` 0.45). At rest the two together
  are the design. Only with `--colour`. Orange far redder than green counts, and yellow
  as bright as the picture goes; lit copper and red wood are too dull to count.
- A leftover of the design's own buttons in `flat/concept_clean.png` (forge05 had the
  ghost of one in the top right corner) is painted over with floor from beside it before
  cutting; the picture as it was is kept next to it (`concept_clean_with_button.png`).
- `--bridge=9` with `--grow` (forest05): fine gold lines inlaid in the table (corner
  flourishes) fence off pockets of table against the frame, which then come out as ragged
  wedges on the frame. With `--bridge` the growth steps over lines up to that many pixels
  wide (odd number). It stays inside the hollows of the wood first found, plus 12 px, so it
  cannot step over a rail into bark of the table's colour.
- `--grow-deep` with `--grow` (frost05): a table that turns a deeper shade of its own colour
  in places (cracked, glowing ice in the corners of an ice sheet) loses those places to the
  frame. With this the table also grows into what has its hue but more of it. It does not
  grow between the two halves, so a centre line of that colour (a frozen stream) stays the
  line, and a grey rail wider than a crack stops it, so it cannot step over the rail into
  water or ice outside.
- `--center-silver` with `--center` (frost05): the ornament is silver, not gold: what is
  grey around the line's thickest place is taken, with whatever it encloses (a gem).
  `--center-r=1.3` lets it reach further from its middle than 0.75 of the line's
  thickness, for an ornament with long arms along the line.
- `--edge=14` (frost07): soft shapes painted on the table (frosted arcs on ice) end the
  search early, well short of the rail. A harder edge test lets the table pass them and
  stop at the rail. At 22 it leaked over the rail; check `assets/split_wood.png` (`--debug`).
- `--center-fade=0.45` with `--center` (frost07): an ornament that grows out of the line
  itself (a star on a rail) is cut with stubs of the line at its two ends, which show as
  a step once it is shown smaller or moved. That share of its half width is taken off
  each end, the last third of it fading, so only its body lies on the line under it.
- A design whose only clean copy is a full repaint (hall02: `h2_clean.png` differs from the
  design along every gold line) gets a true card-free picture first:
  `python tools/cards_out.py OUTDIR GROUND design_with_cards.png repaint.png "x0,y0,x1,y1;..."`
  keeps the design's own pixels and takes the repaint only inside the boxes drawn round the
  cards, its tone brought to the design's table around each box. Hand cards at the bottom
  edge were painted over with the marble just above them, turned over. The design as it
  was is kept as `flat/concept_with_cards.png`.
- `--table-gain=0.1` (hall02): a very dark table (navy felt) leaves the game's light at
  values of 5 of 255 or so, where one step is a fifth of the colour, and red and green
  can no longer differ. The picture is stored ten times brighter and the table's `gain`
  in the data turns it back down.
- Dark colours: the measured tone curve (`light_lut.npy`) has nothing below screen value
  33 or so, only a staircase, which made dark colours come out far too dark. The tool now
  carries the measured line on down to black (below 36). This is not yet checked in the
  game; grounds cut before hall02 used the staircase for their darkest shadows.
- `--prune-green` (reef02): like `--prune`, for what is much greener or yellower than a
  blue-green table (a seaweed frond lying over sea-green stone). `--prune` itself took a
  whole half there, because the ripples of light on the stone are "redder" than the stone.
  The frond is taken 10 px wider, so its shaded foot does not leave it an island.
- `--center-pearl --center-thin --center-r=1.15` with `--center` (reef02): a shell with a
  pearl in the middle of the line. The pearl (pale lilac) counts as part of the ornament;
  without it nothing is found, since the middle of the ornament is not gold. `--center-thin`
  keeps the ornament's own fine parts (gold twigs), which are otherwise taken for moss.
- `--fill-bays` with `--edge=11 --grow --bridge=9` (reef06): on planks under ripples of
  light, the bright lines and plank joints fence off bits of the table along its edge,
  which stay on the frame as ragged bays. Each half is closed over 121 px and what that
  adds is kept where it has the table's own hue; gold and stone do not. (At `--edge=14`
  the planks leaked over the thin gold rail in two places; at 8 the far half lost its
  rows next to the line.)
- `--water` (reef06; reef02 with `--water=81 --water-min=5 --water-white`): the ripples of
  light that water throws on the table are taken off it and saved as `light.png`, a picture
  of light the game adds back just over the table and under the frame, the line, the
  ornament and the cards (a decal with `add`, first in the list, no `over`). The decal
  gets `"water": 0.07`: the game draws it with `shaders/ground_water_light.gdshader`, two
  copies of the picture each pushed about by its own slow waves, so the ripples bend,
  part and meet again (that many table units; `water_len` 2.5 is the length of a wave,
  `water_speed` 1, `shimmer` 0.15). Without `water` it is still, and the two together are
  the design. The number is
  the widest ripple in pixels, `--water-min` the faintest ripple that counts (levels), and
  `--water-white` lets ripples with white cores through on a table with no pale chips or
  sand. The plank grain and the joints stay with the table. With `--fill-bays`, a bay
  under a near-white ripple is taken into the table too. Look at
  `assets/split_light.png`: the table without its ripples above, the light below.
- reef07 (`--edge=14 --prune-gold --center=0.8 --center-whole --center-fade=0.45
  --center-shadow --water=61 --water-min=6 --water-white --water-keep=...`):
  `--prune-gold` gives the lit top of a thin gold rail back to the frame (smooth against
  the table, it came along as a bright thread on the table's edge). `--center-whole`
  takes the whole thickened middle of the line as the ornament, for one whose gold is
  too thin to be told by colour (a star of gold wire round a gem; `--center-gem` adds
  only the gem to the colour search). `--water-keep=x0,y0,x1,y1;...` (design pixels)
  keeps things painted on the table that are as bright and thin as a ripple, here two
  schools of small fish, out of the light piece.
- The sanctums and spires (every one with `--colour --debug`):
  - sanctum03: no options. Its round medallion sat on the upper rail of a water channel,
    where the far Active card covers it, with a star on the lower rail and two small
    diamonds on the upper one. The design itself was changed first
    (`assets/edit_centre.py`): the medallion slid down onto the middle of the channel
    (its own pixels, 33 px lower), the star and the two diamonds taken away (rail,
    marble and water from beside them). The medallion ends on a circle fitted to its
    ring's outer edge, where the pale marble begins above it, so no marble and no arm
    of the rail comes along; its outermost pixel takes the ring's gold from just inside.
    It is taken from the design as it was: painting the diamonds out reaches over the
    ring's two sides. (A first try drew the ring again and sampled the dark groove
    inside it: a dull ring that "faded out" into the water.) The design as it was
    is `flat/concept_medallion_on_rail.png`. The channel with the medallion is all
    `line.png`.
  - sanctum04: `--center=0.8 --center-warm --center-mask --center-on-line --center-shadow`,
    after `star_mask.py sanctum04 835 76 --close=5`. Its medallion stands on the line,
    the line through its lower third, two arms lying just above the line. Cut by colour
    with `--center-noline` the arms lost their lower halves and "faded out"; traced, it
    is whole and stands on the line as designed, a little smaller (0.62 deep).
    The telescope in the top left corner stood with its foot under the table's rail. In
    the design it was moved 32 px to the left (`assets/edit_telescope.py`): cut out by
    colour inside a rough outline, its foot a slab drawn by hand; the floor it left
    filled softly from the floor around; the part of the foot the rail had hidden made
    from the foot's left edge, mirrored; the crystal in front of it kept in front. The
    design as it was is `flat/concept_telescope_on_rail.png`.
  - sanctum05: `--center=0.8 --center-silver --center-shadow --center-fade=0.3`
  - sanctum07: `--center=0.8 --center-silver --center-shadow --center-fade=0.45`
  - sanctum09: `--center=0.8 --center-silver --center-shadow --center-fade=0.35`
  - sanctum10: `--center=0.8 --center-silver --center-thin --center-r=0.95 --center-tips
    --center-fade=0.35 --center-shadow --grow --bridge=9 --fill-bays`
  - spire03: `--center=0.8 --center-whole --center-mask --center-on-line --center-shadow`,
    after `star_mask.py spire03 836 52`. Its ornament was redesigned (the star of rays,
    wire loops and a drop "looked weird"): a ChatGPT edit of the design, one take each of
    three ideas (`redesign/sp3_medal_a|b|c.png`: sapphire in a ring, lightning crest,
    diamond mount); b, the crest, was put into the design with `assets/edit_ornament.py`,
    which takes only what changed inside a circle round the ornament, lined up on the
    divider line. The design as it was is `flat/concept_star_ornament.png`.
  - spire05: `--center=0.8 --center-mask --center-on-line --center-shadow --grow
    --bridge=9`, after `star_mask.py spire05 834 46`. Its divider (a channel of blue
    lightning) and star were redesigned the same way (`redesign/sp5_redesign_a|b|c.png`:
    gold rail with a sapphire, lapis band with a winged bolt, marble scrolls with a
    compass); a was put into the design with `assets/edit_divider.py` (only what changed
    in the band of the divider). The design as it was is
    `flat/concept_lightning_line.png`.
  - spire08: `--center=0.8 --center-mask --center-on-line --center-shadow`, after
    `star_mask.py spire08 835 51 --thin=3`
  - spire09: `--center=0.8 --center-mask --center-on-line --center-shadow --fill-bays`,
    after `star_mask.py spire09 836 54`
- forest09: `--grow --prune --center=0.8 --center-mask --light --light-in=24`. Its star
  sat on a boss growing out of the far bank, two wings melting into the bank's rim: no
  outline of its own. Lifted off the bank its wings ended in rags ("fading out") and the
  bank kept two humps. The design was changed with `assets/edit_stream.py` from two
  ChatGPT edits, one take each (`redesign/`): one with the ornament removed and the
  brook running on level (the brook is taken from it, where it changed), one with a
  round medallion, gold ring, carved wood and the star (the medallion alone is taken, an
  ellipse on its ring, and set on the brook's middle; that edit also made the whole
  brook a straight gold channel, which is not taken). The script writes
  `assets/center_mask.png` as well. The design as it was is
  `flat/concept_star_on_bank.png`.
- spire10 (Stormspire Terrace 10; the concept is "terrace 8b", `raw3/gc3_spire_08_1.png`,
  `spire_08b` on the concept page; not the concept numbered 10):
  `--frame-warm --edge=40 --center=0.8 --center-mask --center-shadow`.
  - Card-free design: one ChatGPT clean-up of the concept (`redesign/spire10_repaint.png`),
    then `assets/cards_out_auto.py REPAINT OUT PREVIEW`: the design's own pixels, the
    repaint only where the two differ over an area (cards and buttons, found without
    boxes: a 9 px median and erosion drop the thin differences along gold lines), its
    tone brought to the design's from the pixels around that both agree on (float box
    blur, 70 px; an 8-bit blur bands the ratio). The concept is
    `flat/concept_with_cards.png`.
  - Centre: `assets/edit_centre.py` paints the two collars and four studs beside the
    medallion out of the rail (plain rail from 46 px further out) and writes the
    medallion's mask, an ellipse on its ring with the finial under it. Cut by colour the
    medallion took broken halves of the collars along. The design with collars is
    `flat/concept_clean_with_collars.png`.
  - `floor.png` is spire08's tile, toned with `margin_match.py`.
- `--frame-warm[=18]` with a high `--edge` (spire10: 40): a table carved or inlaid all
  over (a mandala and cloud scrolls in pale relief) has edges as hard as its frame's,
  and a pale gold rail against pale cloud has hardly any, so no `--edge` fits both: at 8
  the search stops at the carving, at 20 it runs out through the rail. With this the
  frame is what is warmer (red over blue) than its surroundings within 30 px by that
  much: gold, but not a wide warm glow on the table.
- `--center-warm` (sanctum04): gold in blue or violet light is bronze, hardly greener than
  it is blue, so the gold test finds nothing. With this, whatever is nearly as red as it
  is blue counts (a blue or violet table has half as much red as blue).
- `--center-noline` (not used now; sanctum04 is traced instead): an ornament that sits above the line, the line running
  through its foot, is cut with that stretch of line, which shows as a second line beside
  the real one once the ornament lies on the middle. The line's own rows go, except in
  the columns of the ornament's body.
- `--center-tips` (sanctum10): a long thin ray straight up or down reaches past the
  circle the ornament is looked for in, and a soft ray lying on the table is taken for
  table: its tip stays behind as a tick. A strip 13 px wide through the middle, 1.6 times
  as far, counts as well, and a ray one pixel wide stays in one piece.
- `--center-mask` with `tools/star_mask.py GROUND CX REACH [PREVIEW.png] [--thin=3]
  [--close=5]` (the four spires, sanctum04; `--close` where an arm lies just above the
  line with a dark groove between, which would stay behind as a slit): a star or compass whose side arms taper to points on the line. By
  colour the arms are the line, so every cut by colour brought stretches of line along
  (a box of line with `--center-whole`, stubs with `--center-fade`); shown smaller they
  no longer meet the real line, and the line repaired under a wide ornament took in the
  ends of whatever lies beside it (spire08: a step in the rail). `star_mask.py` writes
  the ornament's own shape to `assets/center_mask.png`: off the line whatever is warmer
  than the table and hangs together with the middle, across the line's rows the body and
  a wedge to each arm's tip. CX is the ornament's middle column and REACH its arms'
  tips, read off the design. The table must be cooler than gold. `--center-whole` goes
  with it where the gold test alone finds nothing (spire03).
- `--center-on-line` (the four spires, sanctum04): an ornament with arms on the line is not as deep
  above the line as below it; set on the middle by its box, its arms lie beside the
  line. With this it is set by the line's own row, and shown no deeper than half of
  `--center` on either side of the line.
- `--center-pad=8` with `--center-whole`: how far past the thick part the piece reaches
  along the line (not used now; `--center-mask` does it better).
- A stray hairline in a design, left by the card clean-up (spire08: a vertical gold line
  in the near half; spire09: a horizontal one right across it):
  `python tools/line_out.py GROUND v|h POS FROM TO [HALF] [SHIFT]` paints it out with the
  mean of the table SHIFT px to either side, so the marble's grain stays. The design as
  it was is kept as `flat/concept_clean_with_line.png`.
- A part of a design redrawn by ChatGPT (spire03's ornament, spire05's divider): attach
  the design alone, say what changes and that all else stays, one take per idea in its
  own chat. The edit redraws the whole picture a little, so only what changed
  (difference over 26, grown 13 px, soft edge) goes into the design, inside the part
  that was asked for; the rest keeps the design's own pixels.
- The floor at the sides on a wide screen. Past 16:9 the frame fades out and the tiled
  `floor.png` shows; with its first gain it can be far from the frame's own edge (the
  four spires: near white beside a dark blue edge). Take one 21:9 shot of each ground
  (`--shot-size=2100x900`, into `SHOTS/f_GROUND_21/`) and run
  `python tools/margin_match.py SHOTS GROUND...`: it measures the floor in the side bands
  and the frame's edge just inside the 16:9 picture, and sets `floor_tint` and
  `floor_gain` by their ratio in light. It writes them to the ground's data and to
  `assets/floor.json`, which `design_split.py` carries over at every later cut. Take the
  shot again and run it again until the ratios it prints are near 1 (a very bright floor
  needs two steps, as bright tones sit on the flat top of the game's tone curve). The
  tint is a screen colour that the game turns into light: a ratio goes onto it in light.
- `--center-shadow` with `--center` (reef06): an ornament shown smaller leaves the shadow
  it had in the design behind on the table, as a ring round it. This clears the table
  12 px round the old ornament as well.
- `--light-r=40` (forest02): how wide the wood is smoothed to find the patches (70). Smaller
  leaves a wide soft glow on the table and takes only the dapples.
- `--debug` writes `assets/split_wood.png`, the wood found, to lay over the design.
- `--medallion=med_a.png[:0.72]` (forest02): a newly painted centre medallion takes the place
  of the design's ornament, for a design whose ornament does not sit centred on its line. Paint
  it in ChatGPT on flat magenta, symmetric left-right and top-bottom, with the line running
  through its middle (prompt `cg_f2_medA`), and put it in the ground's `assets`. The tool takes
  the old ornament out of the line, carries the line and the wood on through, brings the new
  gold to the design's gold, gives it a soft shadow and lays its middle on the centre line,
  that many table units deep (0.72; the two Active cards lie 0.89 apart).
- `--center=0.8` (forest01): the ornament in the middle of the line becomes its own piece
  `center.png`, shown no deeper than 0.8 table units. The two Active cards lie 0.89 apart, so a
  bigger ornament sits under them. The line under it is carried on by mirroring its neighbours.
- `--light` (forest01): patches of light on the table, such as sun through leaves, become their
  own piece `light.png`, so they can move. The table keeps its fine grain where they were. The
  piece is an additive decal (`"add": true, "tint": "#ffffff"`); `"over": true` lets it fall on
  the cards lying on the table too. It reaches 0.08 above the table: a deck, a card picked up
  and the hand cover it. It stays off the two decks altogether, and it is drawn under the
  marks around a card you can choose, the numbers and the effects. `"drift": 0.06` lets it wander
  slowly, that many table units (0 keeps it still). `ASSETS/split_light.png` shows the design
  without its patches and the patches alone.
- It prints the card places' share of open board and writes `ASSETS/split_check.png` (with
  the card places) and `split_check_plain.png`. Compare these with the design before any render.


## Many grounds cut straight out of their designs (round 4)

The 77 picked round-4 concepts (`art/preview/concepts/grounds/r4_build.json`: id, name,
concept) were built with the pieces-from-the-design way above, in a batch. The scripts are in
`art/sheets/grounds/tools/`; run them from the repo root.

1. `r4_setup.py` makes each ground's folders, its design with cards
   (`flat/concept_with_cards.png`), `assets/whole_before.json` and a floor tile copied from a
   ground of the same element.
2. ChatGPT removes the cards and buttons from each design (one picture per chat). The
   downloads `cl_GROUND.png` are filed by `r4_collect.sh`, which runs `cards_out_auto.py`:
   - the repaint is lined up on the design (scale and shift) and taken only where the two
     differ strongly, so the rest stays the design's own pixels;
   - it is always taken on every card place of the layout picture (24 px round it) and on the
     Log, Menu and Auto-play buttons: a dark card on a dark board differs too little to be
     found, and its gold edge would stay behind as an empty slot.
3. What ChatGPT itself left (the opponent's hand peeking in at the top middle, a card edge
   just outside the layout's places, button text) is painted over with the design's own
   pixels from beside it: boxes in `assets/patch.txt`, applied by `r4_patch.py`. The
   clean-up's own result is kept as `flat/concept_clean_auto.png`. `r4_zoom.py` shows a part
   of a design with a labelled grid, to read the boxes off.
   - Some designs step their frame round the Auto-play button (tide02, guild12) or stand a
     big prop on the corner (ember10's urn). The user wants the board whole there: a line
     `x0 y0 x1 y1 m SHIFT` rebuilds the corner from the design's own bottom-left corner,
     mirrored and moved SHIFT px. Read SHIFT off where the frame runs on the two sides (gold
     at the same row), and check the join where the patch meets the frame above it.
4. `r4_split.sh GROUND...` runs `design_split.py`. With no `assets/split_opts.txt` it tries the
   default, then `--center-silver`, `--center-whole`, `--center-warm` and `--edge=6`, and
   writes what worked. Set by hand: `--frame-warm=18 --edge=40` for planks (nature18),
   `--weave --edge=6` for raked sand (nature16). The board finder's two seeds move to the
   smoothest spot near them, so a painted crack under a seed does not stop it.
5. `r4_floor.sh GROUND...` (env `S`) takes two quick 21:9 shots with `margin_match.py`, then
   the 21:9 and 16:9 shots at 60 s and `S/v_GROUND.png`. `r4_grid.py` and `r4_sheet.py` put
   designs and shots side by side for checking.

## The table's angle, leaf light and shadow, the centre line (checks of 2026-12-06)

Every ground cut out of its design goes through these before it is cut. `r4_split.sh` runs
them all; its options per ground are in `ASSETS/split_opts.txt` (every ground has one now, the
older ones written from the commands they were last cut with).

**The angle.** The designs are painted with the same narrowing as the game camera, but the eye
compares the table's edge with the deck, the discard pile and the prize cards beside it, which
lie nearer the middle and so slant less: the edges looked "very wide". `tools/angle_fix.py`
re-angles the design before the cut so the table's side edges run parallel to the outermost card
edges (the deck's at x −6.71 on the left, the prizes' at 6.67 on the right):

- The table's two side edges are fitted as straight lines to the wood found in the design as
  painted (`ASSETS/angle_wood.png`, kept from the first cut, so a re-cut never measures its own
  re-angled wood). `tools/angle_measure.py` prints the fit for any ground.
- The near edge stays as painted; the far corners move out (about 20 px of 1672 each side).
  The whole design is warped by that one homography, frame and props too, into
  `flat/concept_angled.png`, which `design_split.py` cuts instead of `concept_clean.png` when
  it is there. `assets/center_mask.png` is warped with it; `--water-keep` boxes are moved.
- Where the edges are not straight lines (roots, a lily pad, rocks: fit error over 3 px) the
  median outline of the 85 designs that fit is used.
- After `r4_patch.py` or any other change to `concept_clean.png`, cut again with
  `r4_split.sh` (it re-angles first). To measure the painted wood again, delete
  `angle_wood.png`.

**Leaf light and shadow.** Sun and shade through leaves on the table are taken off it and move
slowly, together:

- `--light` (as before): bright patches, `light.png`, added (`add`, `over`).
- `--shade[=90]`: the leaves' shadows, `shade.png`, multiplied over the table and the cards lying
  on it (`mul`, `over`; `shaders/ground_shade_over.gdshader`). A shadow is what is clearly
  darker than the wood smoothed that wide and wider than 11 px. The frame's own shadow along
  the wood's edge stays on the table: the average darkening at each distance from the edge is
  divided out first. Only greys count, so moss, stains and painted marks stay. Under a shadow
  the wood is lifted to the smooth wood with its fine grain.
- Both decals get `"drift": 0.06, "phase": 0.0`: the same slow wander, so light and shadow move
  as one canopy. (`phase` is new: decals otherwise each get their own.)
- Petals are brighter than the table and would be taken as light: grounds with petals on the
  table get `--shade` only (nature03, nature16, nature20, grove09).
- Light and shade painted outside the table (on the frame, the ground around) are not moved.
- The light falls over the cards too. Added as painted, its warm colour turned the navy prize
  cards brown, like stains. `ground_light_over.gdshader` now reads what lies below it: where that
  is the table's colour it adds the light as painted, and where it is another colour (a card) it
  brightens that colour by as much light. The table looks exactly as before.
- Check in game: `--ui=table` also saves `ui_table_8s.png` 8 s after the first bare shot. Their
  difference must show moved patches of light and shadow on the table and nothing else (checked on
  all 15 leaf grounds on 2026-12-06). Check the cards in play too (`--shot-start=70`): the navy
  prize cards must stay navy where the light falls on them.

**Props and the camera.** Standing props are painted too upright. With the game's camera
(camera at 0, 12.9, 5.7 looking at 0, 0, 1, 40° fov; `tools/prop_angle.py X,Y` gives both for any pixel of a 1920x1080 shot)
something upright should lean outward about 40° near the top corners of the screen and 70–80°
near the bottom, and a round thing lying down should look 0.77 as deep as wide at the top and
0.83 at the bottom. The designs paint lanterns, candles, standing stones and the like leaning
0–25° everywhere, top and bottom alike; round bowls are about right. Mending that means painting
the props again as separate pieces, each at the angle of its place.

Guild Hall 02 (the worst: four upright lanterns where the bottom ones should lie nearly flat)
was mended in its design, `flat/concept_clean.png`, before the cut. What worked:
1. A shape guide: the design with flat gold shapes drawn where each lantern should be (base disc,
   post, glass box, hex roof) at its lean and length, sent to ChatGPT ("paint a real lantern exactly
   on each shape"). Shearing the old painted lanterns into place instead came back as lanterns
   knocked over or bent.
2. A second ChatGPT take from the untouched design with the lanterns removed and the inlay lines
   carried through. Patch-copying marble from elsewhere in the picture brought stray gold bars.
3. The composite keeps the original design everywhere except the old lantern spots (clean floor,
   colour-matched) and the new lanterns, cut from their take by brass colour inside each guide
   shape, plus a soft warm glow. Then re-cut with `r4_split.sh` and check with `--ui=table`.

**The centre line.** Check every ground's line and ornament in the game itself, with nothing
over it: `--ui=table` hides every card, pile, window and button and saves `ui_table.png`
(`--auto --ground=ID --seed=7 --shot-screen=1 --shot-size=1920x1080 --shots=DIR --shot-start=3
--ui=table`, 16 s a ground). Ordinary shots are no use for this: at every shot time the coin toss
or a card covers the middle. Put each ground's middle beside the same part of its design
(`flat/concept_angled.png`): the line must meet the frame at both ends, and the ornament must be
whole, on the line, in the middle, and joined to the line as in the design.

- A cut-out ornament (`--center`) goes wrong more often than not: it takes a squared-off piece of
  the rail or stream with it that does not meet the mended line beside it (steps, stubs, boxes),
  or it loses its ring and keeps only what is inside (storm08, tide09). On 2026-12-06, 21 grounds
  were cut again without any `--center` option, so their ornament stays in `line.png` exactly as
  painted: tide08, ember07, ember15, glacier01, grove08, grove10, guild03, guild13, nature03,
  nature08, nature11, nature19, spire08, stone01, stone02, stone09, stone13, storm04, storm08,
  tide09, void02. An uncut ornament is shown at its painted size, and on most of these (and of
  the textured lines below) it reached under the Active cards, whose inner edges lie 0.44 from
  the centre line: ember15's star by 0.43, stone01's diamond by 0.26. (Ordinary shots did not
  show it: the coin toss, the turn banner or a card covers the middle.)
- **Shrinking a painted ornament** (2026-12-07): `art/sheets/grounds/tools/shrink_ornament.py
  GROUND...` finds the ornament in `line.png` (where it differs from the line mirrored in from
  both sides), mends its place with that line, and lays it back scaled about its own centre so
  that it reaches no further than 0.38 from z = 0. `--check` only measures. The picture before
  is kept in `art/sheets/grounds/GROUND/assets/line_before_shrink.png`; a second run starts
  from it. After cutting a ground again (`r4_split.sh`), delete that file and shrink again
  with the same options. Done on 26 grounds, with these options: `ember13:core=0.9` (the cut stops at the
  card's width, so the outer wing tips stay as painted), `glacier01:top=0.2` (the snow mound,
  not the bank below it), `guild03:pad=0.5` (the two diamonds shrink with the medallion). The
  others ran with no options: ember07, ember15, ember20, grove04, grove08, grove10, guild13,
  nature03, nature10, nature12, nature17, nature19, nature20, spire08, stone01, stone02, stone09,
  stone13, stone17, storm07, storm08, tide01, void02. nature16 (0.02 under a card) was left as
  painted: mirroring its stepping stones left a notched stone.
- ember05 and ember05b (2026-12-07) were still cut with `--center`: each `center.png` carried a
  squared-off piece of the rail on both sides, boxes in the shot, and on ember05 half-scrolls
  over the mended line's mirrored scrolls. Cut again with `--colour --debug` and shrunk:
  ember05b with no options, `ember05:pad=0.75`. With the default pad, the gap between
  ember05's shrunk medallion and its scrolls was filled from inside the scrolls, so it showed
  doubled, broken scroll ends. With the wider pad it is filled with plain rail, and the
  scrolls stay as painted.
- **Steps, stubs and boxes beside the medallion (2026-12-08).** In bare-table shots of 34
  grounds the ornament met the line badly, both where it was a cut-out `center.png` and where
  the first `shrink_ornament.py` had shrunk it: either way a piece of the rail, the channel or
  the lava beside the ornament was shrunk with it, and that thinner bit of line met the
  full-size line with a step, a stub or a box. Mended:
  - The 20 grounds still cut with `--center` were cut again without any `--center*` option
    (their `split_opts.txt` now lacks them; `center.png` deleted): ember08, ember12, grove09,
    guild07, guild11, guild12, nature15, reef02, sanctum04, stone03, stone05, stone08, stone10,
    stone14, stone16, storm03, storm05, storm10, tide02, void09. No ground uses `--center` now
    except those not on that list.
  - `shrink_ornament.py` was rewritten so that only the ornament's own body is scaled and laid
    on the full-size, mended line. Off the line's rows the body is what differs from the line
    and is not the table's own colour (line.png carries a margin of table); across the line's
    rows it is a disc as wide as the body is just above and below the line, measured 5 to 30
    degrees into its caps (at the line's very edge the rail's painted ends stand out too).
    The rail's ends, collars and the like beside the body are mended away with the line.
  - Stars and diamonds with points along the line: `arms=A`, a wedge narrowing to a tip A from
    the middle is part of the body, and the full-size arm is mended away even where it is gold
    on gold.
  - An ornament set into a textured line (lava, water, rock, rope), or one that flares into its
    rail, shows any cut as a box: `warp=L` cuts nothing and draws the whole line in towards the
    ornament instead, scaled as the ornament within its half-width and widening back to its
    own size over L. The line narrows smoothly into the ornament.
  - Ghosts on the table: where the design's ornament reached past the line picture's rows
    (ember20's diamond tip, stone13's corner, spire08's rays, nature15's petals), that part
    stayed painted on `table.png`, joined to the full-size ornament; shown smaller, it was left
    behind as a faint ghost. The tool now also fills, in each row from 0.45 above the line
    picture to 0.45 below it and within 1.1 of the middle, what differs from that row's table
    beside the middle, with table mirrored in from past that band (`ghost=0` skips it). The
    table before is kept in `ASSETS/table_before_shrink.png`; after a re-cut delete it with
    `line_before_shrink.png`.
  - The options used are in `art/sheets/grounds/tools/shrink_opts.txt` (one ground a line, as
    given to the tool). `warp=1.0`: ember13, ember15 (with `stand=20`: the smoke along the
    lava is not the ornament), ember20, grove09, nature15, reef02, sanctum04, stone03, stone05,
    stone13, storm05, storm07, storm10, tide02, void09. `arms`: spire08 0.7, void02 0.92.
    `ember07:grow=-0.02`, `storm04:pad=0.35`. No options: ember05b, ember08, ember12, grove08,
    guild03, guild07, guild11, guild12, guild13, stone08, stone10, stone14, stone16, storm03,
    storm08.
  - The grounds shrunk by the first version and not on that list (ember05, glacier01, grove04,
    grove10, nature03, nature10, nature12, nature17, nature19, nature20, stone01, stone02,
    stone09, stone17, tide01) were left as they are.
- **New medallions painted on their own (2026-12-08).** A bare-table check of all grounds still
  found 23 whose ornament met the line badly or was itself flawed: cut-outs that carried ragged
  pieces of table or rail (grove01, grove07, tide07, ember06, storm01, frost05), a ghost of the
  ornament's old size (tide01), stair-stepped edges (stone07, spire09), lost leaves or collars
  (nature18, guild07), a stone off the line (nature02) and the like. Each got a new ornament:
  - The design's centre, cropped and enlarged 4x (`GROUND/redesign/med_ref.png`), is sent to
    ChatGPT with one prompt (`art/sheets/grounds/_medgen/prompts.json`: a shared rule text plus
    a line describing that ground's ornament): the ornament alone, seen straight down (a circle
    stays a circle), centred, the design's materials and colours, on flat magenta, no rail, no
    table. Takes are `_medgen/med_GROUND_a.png`.
  - `python art/sheets/grounds/tools/med_install.py GROUND[:DEPTH]...` keys it (only the magenta
    joined to the border, plus nearly pure magenta pockets: a violet night-sky disc keyed by
    colour alone turned see-through), writes `ASSETS/med_new.png`, replaces the `--center*`
    options with `--medallion=med_new.png:DEPTH` (old options kept once in
    `split_opts_before_med.txt`), drops the ground from `shrink_opts.txt`, deletes its
    `*_before_shrink.png` and cuts it again. DEPTH is how deep it is shown in table units:
    0.72 for round medallions, 0.74-0.76 for stars with spikes, 0.6-0.66 for a stone, a lily, a
    flower. The line under the old ornament is carried through from both sides.
  - `GROUND:DEPTH:PAD` rebuilds the line further past the old ornament (40 for spire09, ember06,
    ember08: old star tips and fins tapering along the rail stayed on it as bumps and crossed
    seams). The tone match of the wood brought in now acts on the wood only: on the rail, a dark
    red table's faint green and blue turned the gold pink and zigzagged.
  - The game draws the `line` decal before every other see-through thing but the lights (priority
    -1; lights -2). Drawn after the centre ornament, it painted over its soft edge and left a hard,
    stair-stepped outline wherever the ornament lay on the line.
  - Grounds done this way: grove01, grove07, grove07b, tide01, tide02, tide07, storm01, ember06,
    ember08, ember09, frost05, nature02, nature18, stone07, stone09, spire09, forest07,
    sanctum07, sanctum09, void02, void05, guild07, glacier01, and ember05b and ember07 (their
    ornament had been shrunk inside the line: the rail's gold edges stopped short of the ring and
    left collar stubs beside it).
- Measure every ground with the cards' place, not by eye in a shot: for each `line` and
  `center` decal, the painted rows (alpha above 100) in the columns under an Active card
  (|x| < 0.76) must lie within 0.44 of z = 0. The shrunk ornaments keep to 0.38.
- For a new ground, cut without `--center` first. If the ornament as painted is too big for
  the gap between the two Active cards, shrink it with `shrink_ornament.py` (`warp=1.0` if it
  sits in a textured line), and look at it in a `--ui=table` shot beside the design.

- An ornament cut out of a textured line (lava, a stream, stones, a rope) leaves a box of
  repaired line round it. Such grounds are cut without `--center`: the ornament stays in
  `line.png` exactly as painted (ember13, ember20, nature10, nature12, nature16, nature17,
  nature20, stone17, storm07, guild16, tide01), and shrunk there where it is too big (above).
- `--center-on-line` also for a medallion that sits on a stream's bank instead of on the
  stream (forest09, nature02).
- An ornament painted off the middle is moved in the design itself (nature05:
  `assets/patch.txt`, a `raw` box copying it to the middle and a box filling its old place
  with rail from beside it). `--center-mid` lays a cut ornament on the middle instead, but a
  cut that misses part of the ornament leaves that part behind.
- tide01's planks stopped the near half's search at a seam, so a band of planks counted as
  line: `--edge=14`.
