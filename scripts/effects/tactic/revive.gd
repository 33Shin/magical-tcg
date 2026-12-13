extends Effect
## Put a Basic creature from your discard pile onto your Bench, at half HP with
## "half": true. With "who": "foe" it is the opponent's Basic and the opponent's Bench.


func _side(p: int, c: Card) -> int:
	return 1 - p if c.data.get("who", "own") == "foe" else p


func can_play(g: Game, p: int, c: Card) -> bool:
	var q := _side(p, c)
	return g.P[q].bench.size() < Game.BENCH_MAX and g.P[q].active != null and not g.rules.grave_cards(q, "basic").is_empty()


func run(g: Game, p: int, c: Card, _target: Card) -> void:
	var q := _side(p, c)
	var opts := g.rules.grave_cards(q, "basic")
	if opts.is_empty():
		return
	var pick: Card = opts[0]
	for u: Card in opts:
		# For yourself the sturdiest, for the opponent the frailest.
		if (int(u.data.hp) > int(pick.data.hp)) == (q == p):
			pick = u
	if g.human(p) and opts.size() > 1:
		var i: int = await g.choices.choose_card(I18n.t("Your Ashes  ·  choose a Base creature") if q == 0 else I18n.t("The opponent's Ashes  ·  choose a Base creature"), opts.map(func(u: Card) -> Dictionary: return g.table.tile(u)))
		if i >= 0 and i < opts.size():
			pick = opts[i]
	await g.moves.revive(pick, c.data.get("half", false))


func ai_wants(g: Game, p: int, c: Card) -> bool:
	# A card that costs two hand cards is kept for a thin Bench.
	if int(c.data.get("cost", {}).get("discard", 0)) >= 2 and g.P[p].bench.size() > 3:
		return false
	return _side(p, c) == p or g.rules.grave_cards(1 - p, "basic").any(func(u: Card) -> bool: return int(u.data.hp) <= 50)
