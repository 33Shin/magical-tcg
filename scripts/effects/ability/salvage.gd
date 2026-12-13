extends Effect
## Put up to `n` cards (1 if not given) of kind `what` (any card if not given) from the
## discard pile into the hand. With `card`, only cards of that name (a creature's name
## without its level, or a Tactic's). Fits an "enter" ability too.


func _ok(c: Card, ab: Dictionary) -> bool:
	if not DB.matches(c.data, str(ab.get("what", "any"))):
		return false
	return not ab.has("card") or DB.species_of(c.data) == str(ab.card)


func _pool(g: Game, p: int, ab: Dictionary) -> Array:
	return g.P[p].grave.filter(func(c: Card) -> bool: return _ok(c, ab))


func can_use(g: Game, c: Card, ab: Dictionary) -> bool:
	return not _pool(g, c.owner_id, ab).is_empty()


func use(g: Game, c: Card, ab: Dictionary, _target: Card) -> void:
	var p := c.owner_id
	var n := int(ab.get("n", 1))
	var pool := _pool(g, p, ab)
	if pool.is_empty():
		g.journal.note(I18n.t("%s finds nothing in the Ashes") % c.data.name)
		return
	var got: Array = []
	if g.human(p):
		var take := mini(n, pool.size())
		var title := I18n.t("Your Ashes  ·  choose the cards to take into your hand") if take > 1 else I18n.t("Your Ashes  ·  choose a card to take into your hand")
		for i: int in await g.choices.choose_cards(title, pool.map(func(x: Card) -> Dictionary: return g.table.tile(x)), take, 0 if n > 1 else -1):
			if i >= 0 and i < pool.size() and not got.has(pool[i]):
				got.append(pool[i])
	else:
		# The AI takes what helps most: creatures that grow its lines first, then the
		# biggest ones.
		var names: Array = g.rules.creatures(p).map(func(u: Card) -> String: return DB.species_of(u.data))
		var worth := func(x: Card) -> int:
			if x.data.type != "unit":
				return 1
			if int(x.data.stage) > 0 and names.has(DB.evolves_species(x.data)):
				return 300 + int(x.data.hp)
			return int(x.data.hp)
		pool.sort_custom(func(a: Card, b: Card) -> bool: return worth.call(a) > worth.call(b))
		got = pool.slice(0, n)
	for x: Card in got:
		g.journal.note(I18n.t("P%d recovers %s from the Ashes") % [p, x.data.name], x)
		g.P[p].grave.erase(x)
	g.moves.restack_grave(p)
	await g.choices.reveal_to_hand(p, got)
