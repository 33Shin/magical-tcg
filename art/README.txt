art/
  cards/            one picture per card (file names: see docs/making_cards.md)
  avatars/          the player avatars, one square portrait each: <id>.jpg (512x512) and small/<id>.jpg
                    (192x192, for a grid of many); data/avatars.json lists them in order and names the
                    default; tools/make_avatars.py writes all three, scripts/avatars.gd reads them
  back/             the card backs, one picture each, 5:7 (512x716 or larger); golden_star.png is the
                    first (Card.BACK_DEFAULT); the player picks one on the deck screen, named after its file
  ui/               the menu screens' pictures (see scripts/ui_kit.gd): title/ (the title screens: scene_NN.jpg, a
                    painting with no words on it; logo_NN.png, the game's name on nothing;
                    piece_*.png, what a menu option is written on (piece_*_on.png: the same, chosen);
                    fx_*.png, what drifts through the scenes; ptr_NN.png, the pointers
                    that glide to the chosen option; scripts/title_screen.gd lays
                    them out, and the settings and online screens stand on the same painting),
                    settings/ (the settings page's painted pieces: the book and the card-framed
                    panel, the tabs and ribbons, buttons, drop-down, switches, slider) and
                    online/ (the Online screen: the guild quest board and its three guild cards,
                    the address field and frames); both were made in ChatGPT and cut from the
                    sheets in art/sheets/ui_settings and art/sheets/ui_online with tools/slice_ui.py,
                    decks_bg.png behind the deck screens, and
                    the icon_<name>.png shapes, white so the screens can tint them (drawn by
                    tools/make_ui.py). Buttons, panels and deck tiles are drawn by a shader
  grounds/
    stone/          table.png, the stone table (the default battleground)
    forest/         the Enchanted Forest: ground.png, its props, and ground_prompt.txt
                    (the prompt ground.png was made with)
  sheets/           generated 3x2 sheets (grid_NN.png) waiting to be sliced into cards/;
                    the game never reads this folder
  coin/             heads.png and tails.png, the two sides of the coin a flip tosses
  emblem/           divine.png, the emblem a Divine Tactic carries on its art; energy_<element>.png, the crystal icon of that element's Aether
  fonts/            NotoSerifJP-Sub-Regular.otf and -Bold.otf, the Japanese glyphs the game's fonts lack,
                    cut down to the characters data/locale/ja.json uses by tools/i18n_font.py (SIL Open
                    Font License, OFL.txt); src/ holds the full fonts it cuts them from (not in git)
  frame/            <element>.png, the painted material of that element's creature card body; tactic.png, of every Tactic's
