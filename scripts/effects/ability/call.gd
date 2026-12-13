extends Effect
## Search the deck for up to `n` (1 if not given) Basic creatures, named `card` if given,
## and put them onto the Bench; shuffle the deck. Cannot be used while the Bench is full.
## Fits an "enter" ability too.


func _ok(d: Dictionary, ab: Dictionary) -> bool:
	return DB.matches(d, "basic") and (not ab.has("card") or DB.species_of(d) == str(ab.card))


func _opts(g: Game, p: int, ab: Dictionary) -> Array:
	var deck: Array = g.P[p].deck
	return range(deck.size()).filter(func(i: int) -> bool: return _ok(deck[i], ab))


func can_use(g: Game, c: Card, _ab: Dictionary) -> bool:
	return g.P[c.owner_id].bench.size() < Game.BENCH_MAX


func ai_use(g: Game, c: Card, ab: Dictionary) -> bool:
	return g.P[c.owner_id].bench.size() < Game.BENCH_MAX and not _opts(g, c.owner_id, ab).is_empty()


func use(g: Game, c: Card, ab: Dictionary, _target: Card) -> void:
	var p := c.owner_id
	var pl: Dictionary = g.P[p]
	var deck: Array = pl.deck
	var room: int = Game.BENCH_MAX - pl.bench.size()
	var n := mini(int(ab.get("n", 1)), room)
	var opts := _opts(g, p, ab)
	if n <= 0:
		return
	if opts.is_empty():
		if g.human(p):
			await g.choices.look_through(I18n.t("Your deck  ·  choose a Base creature for your Reserve"), deck.map(func(d: Dictionary) -> Dictionary: return g.table.tile(d, _ok(d, ab))), I18n.t("No card in your deck can be put into your Reserve. Look through it, then press Done."))
		g.journal.note(I18n.t("P%d searches the deck and finds nothing") % p)
		g.rules.mix(deck)
		await g.table.shuffle_anim(p)
		return
	var picks: Array = []
	if g.human(p):
		# The whole deck, top card first, the ones that may be taken lit.
		var order: Array = range(deck.size())
		order.reverse()
		var items: Array = order.map(func(i: int) -> Dictionary: return g.table.tile(deck[i], _ok(deck[i], ab)))
		var title := I18n.t("Your deck  ·  choose a Base creature for your Reserve") if n == 1 else I18n.t("Your deck  ·  choose up to %d Base creatures for your Reserve") % n
		for k: int in await g.choices.choose_cards(title, items, n, 0 if n > 1 else -1, false, true):
			if k >= 0 and k < order.size() and _ok(deck[order[k]], ab) and not picks.has(order[k]):
				picks.append(order[k])
	else:
		# New lines first: a Basic the player has none of in play.
		var names: Array = g.rules.creatures(p).map(func(u: Card) -> String: return DB.species_of(u.data))
		opts.sort_custom(func(a: int, b: int) -> bool:
			var na := names.has(DB.species_of(deck[a]))
			var nb := names.has(DB.species_of(deck[b]))
			return (not na and nb) or (na == nb and int(deck[a].hp) > int(deck[b].hp)))
		picks = opts.slice(0, n)
	var datas: Array = picks.map(func(i: int) -> Dictionary: return deck[i])
	# Taken out highest place first, so the places of the rest stay right.
	picks.sort()
	picks.reverse()
	for i: int in picks:
		deck.remove_at(i)
	g.table.update_deck(p)
	for d: Dictionary in datas:
		if pl.bench.size() >= Game.BENCH_MAX:
			deck.append(d)
			continue
		g.journal.note(I18n.t("P%d calls %s from the deck") % [p, d.name], d)
		var u := g.rules.make_card(d, p)
		u.snap(g.rules.deck_top(p), Card.FLAT_DOWN, Game.PILE_S)
		Sfx.play("deck_call")
		await g.moves.place_basic(p, u)
	g.rules.mix(deck)
	await g.table.shuffle_anim(p)
