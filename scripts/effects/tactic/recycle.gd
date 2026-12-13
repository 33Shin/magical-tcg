extends Effect
## Choose up to `n` cards from your discard pile of the kinds in `what` (one kind, or a
## list such as ["unit", "energy"]), show them, and shuffle them into your deck.


## Whether card data `d` is of one of the kinds card `c` takes.
func _takes(c: Card, d: Dictionary) -> bool:
	var what: Variant = c.data.get("what", "any")
	for k: String in (what if what is Array else [what]):
		if DB.matches(d, k):
			return true
	return false


func _opts(g: Game, p: int, c: Card) -> Array:
	return g.P[p].grave.filter(func(u: Card) -> bool: return _takes(c, u.data))


func can_play(g: Game, p: int, c: Card) -> bool:
	return not _opts(g, p, c).is_empty()


func run(g: Game, p: int, c: Card, _target: Card) -> void:
	var opts := _opts(g, p, c)
	var n := mini(int(c.data.get("n", 1)), opts.size())
	var picked: Array = []
	if g.human(p):
		var title := I18n.t("Your Ashes  ·  choose up to %d cards to shuffle into your deck") % n
		for i: int in await g.choices.choose_cards(title, opts.map(func(u: Card) -> Dictionary: return g.table.tile(u)), n, 0):
			if i >= 0 and i < opts.size() and not picked.has(opts[i]):
				picked.append(opts[i])
	else:
		picked = _ai_picks(g, p, opts, n)
	if picked.is_empty():
		g.journal.note(I18n.t("P%d shuffles nothing back") % p)
		return
	for u: Card in picked:
		g.journal.note(I18n.t("P%d shuffles %s from the Ashes into the deck") % [p, u.data.name], u)
	await g.moves.return_to_deck(p, picked)


## AI: creatures it can still use first (Ascension cards for what is in play, then Base
## creatures), then basic Crystals.
func _ai_picks(g: Game, p: int, opts: Array, n: int) -> Array:
	var names: Array = g.rules.creatures(p).map(func(u: Card) -> String: return DB.species_of(u.data))
	var worth := func(u: Card) -> int:
		if u.data.type == "unit":
			if int(u.data.stage) > 0:
				return 4 if names.has(DB.evolves_species(u.data)) else 2
			return 3
		return 1
	var sorted := opts.duplicate()
	sorted.sort_custom(func(a: Card, b: Card) -> bool: return worth.call(a) > worth.call(b))
	return sorted.slice(0, n)


func ai_wants(g: Game, p: int, c: Card) -> bool:
	var opts := _opts(g, p, c)
	return opts.size() >= mini(int(c.data.get("n", 1)), 3) or (not opts.is_empty() and g.P[p].deck.size() < 12)
