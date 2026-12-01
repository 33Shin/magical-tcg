extends Effect
## Search the deck for a Basic creature and put it onto the attacker's Bench. `elem`
## limits it to Basics of that element and `names` to the ones in that list; with
## "random": true the Basic is picked at random instead of chosen. The attack cannot be
## used while the Bench is full.


func _ok(d: Dictionary, op: Dictionary) -> bool:
	if not DB.matches(d, "basic"):
		return false
	if op.has("elem") and d.elem != op.elem:
		return false
	return not op.has("names") or (op.names as Array).has(d.name)


func _opts(g: Game, p: int, op: Dictionary) -> Array:
	var deck: Array = g.P[p].deck
	return range(deck.size()).filter(func(i: int) -> bool: return _ok(deck[i], op))


func usable(g: Game, p: int, _a: Card, _op: Dictionary) -> bool:
	return g.P[p].bench.size() < Game.BENCH_MAX


func after(g: Game, x: Dictionary, op: Dictionary) -> void:
	var p: int = x.p
	var pl: Dictionary = g.P[p]
	var deck: Array = pl.deck
	var opts := _opts(g, p, op)
	if g.over or pl.bench.size() >= Game.BENCH_MAX or opts.is_empty():
		return
	var pick := _ai_pick(g, p, opts)
	if op.get("random", false):
		pick = g.rules.any_of(opts)
	elif g.human(p):
		opts.sort_custom(func(a: int, b: int) -> bool: return deck[a].name < deck[b].name)
		var k: int = await g.choices.choose_card(I18n.t("Your deck  ·  choose a Base creature for your Reserve"), opts.map(func(i: int) -> Dictionary: return g.table.tile(deck[i])))
		if k >= 0 and k < opts.size():
			pick = opts[k]
	var d: Dictionary = deck[pick]
	deck.remove_at(pick)
	g.rules.mix(deck)
	g.journal.note(I18n.t("P%d calls %s from the deck") % [p, d.name])
	var c := g.rules.make_card(d, p)
	c.snap(g.rules.deck_top(p), Card.FLAT_DOWN, Game.PILE_S)
	g.table.update_deck(p)
	g.sfx("draw", -4.0, 0.7)
	await g.moves.place_basic(p, c)
	await g.table.shuffle_anim(p)


## A Basic the player has none of in play, if there is one: it opens a new line.
func _ai_pick(g: Game, p: int, opts: Array) -> int:
	var deck: Array = g.P[p].deck
	var names: Array = g.rules.creatures(p).map(func(u: Card) -> String: return u.data.name)
	var pick := -1
	for i: int in opts:
		if pick < 0 or not names.has(deck[i].name):
			pick = i
	return pick


func ai_score(g: Game, x: Dictionary, op: Dictionary) -> float:
	var pl: Dictionary = g.P[x.p]
	if pl.bench.size() >= Game.BENCH_MAX or _opts(g, x.p, op).is_empty():
		return -5.0
	return 30.0 - 8.0 * pl.bench.size()
