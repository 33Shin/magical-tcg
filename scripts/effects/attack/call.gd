extends Effect
## Search the deck for a Basic creature and put it onto the attacker's Bench. `elem`
## limits it to Basics of that element and `names` to the creatures (species, any Level)
## in that list; with
## "random": true the Basic is picked at random instead of chosen. The attack cannot be
## used while the Bench is full.


func _ok(d: Dictionary, op: Dictionary) -> bool:
	if not DB.matches(d, "basic"):
		return false
	if op.has("elem") and d.elem != op.elem:
		return false
	return not op.has("names") or (op.names as Array).has(DB.species_of(d))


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
	if g.over or pl.bench.size() >= Game.BENCH_MAX:
		return
	if opts.is_empty():
		# Nothing to find: the deck is still searched, seen by a person, and shuffled.
		if g.human(p):
			await g.choices.look_through(I18n.t("Your deck  ·  choose a Base creature for your Reserve"), deck.map(func(d: Dictionary) -> Dictionary: return g.table.tile(d, false)), I18n.t("No card in your deck can be put into your Reserve. Look through it, then press Done."))
		g.journal.note(I18n.t("P%d searches the deck and finds nothing") % p)
		g.rules.mix(deck)
		await g.table.shuffle_anim(p)
		return
	var pick := _ai_pick(g, p, opts)
	if op.get("random", false):
		pick = g.rules.any_of(opts)
	elif g.human(p):
		# The whole deck is shown, also when a single card fits.
		var k: int = await g.moves.pick_from_deck(p, I18n.t("Your deck  ·  choose a Base creature for your Reserve"), func(d: Dictionary) -> bool: return _ok(d, op))
		if k >= 0:
			pick = k
	var d: Dictionary = deck[pick]
	deck.remove_at(pick)
	g.rules.mix(deck)
	g.journal.note(I18n.t("P%d calls %s from the deck") % [p, d.name])
	var c := g.rules.make_card(d, p)
	c.snap(g.rules.deck_top(p), Card.FLAT_DOWN, Game.PILE_S)
	g.table.update_deck(p)
	Sfx.play("deck_call")
	await g.moves.place_basic(p, c)
	await g.table.shuffle_anim(p)


## A Basic the player has none of in play, if there is one: it opens a new line.
func _ai_pick(g: Game, p: int, opts: Array) -> int:
	var deck: Array = g.P[p].deck
	var names: Array = g.rules.creatures(p).map(func(u: Card) -> String: return DB.species_of(u.data))
	var pick := -1
	for i: int in opts:
		if pick < 0 or not names.has(DB.species_of(deck[i])):
			pick = i
	return pick


func ai_score(g: Game, x: Dictionary, op: Dictionary) -> float:
	var pl: Dictionary = g.P[x.p]
	if pl.bench.size() >= Game.BENCH_MAX or _opts(g, x.p, op).is_empty():
		return -5.0
	return 30.0 - 8.0 * pl.bench.size()
