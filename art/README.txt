art/
  cards/            one picture per card (file names: see docs/making_cards.md)
  back/             the card backs, one picture each, 5:7 (512x716 or larger); back.png is the
                    first; the player picks one on the deck screen, named after its file
  ui/               the menu screens' pieces (see scripts/ui_kit.gd): decks_bg.png behind them,
                    deck_box.png (its window is see-through), panel.png, button_gold.png,
                    button_dark.png, divider.png and the icon_<name>.png pictures
  grounds/
    stone/          table.png, the stone table (the default battleground)
    forest/         the Enchanted Forest: ground.png, its props, and ground_prompt.txt
                    (the prompt ground.png was made with)
  sheets/           generated 3x2 sheets (grid_NN.png) waiting to be sliced into cards/;
                    the game never reads this folder
  coin/             heads.png and tails.png, the two sides of the coin a flip tosses
  emblem/           divine.png, the emblem a Divine Tactic carries on its art; energy_<element>.png, the crystal icon of that Energy
  frame/            <element>.png, the painted material of that element's creature card body; tactic.png, of every Tactic's
