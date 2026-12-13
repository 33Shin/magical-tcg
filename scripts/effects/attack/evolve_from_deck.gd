extends Effect
## Search the deck for an Evolution card called one of `names` and put it on the
## attacker, as though it ascended into it (it may skip a stage); then shuffle. The
## attacker keeps its damage and bound cards. Nothing happens if the deck has none.


func _ok(d: Dictionary, op: Dictionary) -> bool:
	var names: Array = op.names if op.names is Array else [op.names]
	return DB.matches(d, "evolve") and (names.has(d.name) or names.has(DB.species_of(d)))


func after(g: Game, x: Dictionary, op: Dictionary) -> void:
	var p: int = x.p
	var a: Card = x.a
	var deck: Array = g.P[p].deck
	if a.hp <= 0 or g.over:
		return
	var idx: Array = range(deck.size()).filter(func(k: int) -> bool: return _ok(deck[k], op))
	var at: int = idx[0] if not idx.is_empty() else -1
	if g.human(p):
		var title := I18n.t("Your deck  ·  choose a card to ascend %s into") % a.data.name
		if idx.is_empty():
			await g.choices.look_through(title, deck.map(func(d: Dictionary) -> Dictionary: return g.table.tile(d, false)), I18n.t("No card in your deck fits. Look through it, then press Done."))
		else:
			var k: int = await g.moves.pick_from_deck(p, title, func(d: Dictionary) -> bool: return _ok(d, op))
			if k >= 0:
				at = k
	if at < 0:
		g.journal.note(I18n.t("P%d searches the deck and finds nothing") % p)
		g.rules.mix(deck)
		await g.table.shuffle_anim(p)
		return
	var c := g.moves.take_from_deck(p, at)
	g.rules.mix(deck)
	g.journal.note(I18n.t("P%d searches the deck for %s") % [p, c.data.name], c)
	await g.moves.evolve(p, c, a)
	x.a = c
	await g.table.shuffle_anim(p)


func ai_score(g: Game, x: Dictionary, op: Dictionary) -> float:
	return 45.0 if g.P[x.p].deck.any(func(d: Dictionary) -> bool: return _ok(d, op)) else -20.0
