extends Effect
## Put a Stage 2 card from your hand straight onto the Basic creature it grows from,
## skipping Stage 1. The Basic must not have come into play this turn.


## Pairs of [Stage 2 card in hand, Basic in play] the card could join.
func _pairs(g: Game, p: int) -> Array:
	var out: Array = []
	if g.P[p].turns <= 1 or not g.rules.ask("can_evolve", {"ok": true}).ok:
		return out
	for h: Card in g.P[p].hand:
		if h.data.type != "unit" or int(h.data.stage) != 2:
			continue
		var mid: Dictionary = DB.by_name(h.data.evolves)
		for u: Card in g.rules.creatures(p):
			if not u.fresh and int(u.data.stage) == 0 and DB.species(mid.get("evolves", "")) == DB.species(u.data.name):
				out.append([h, u])
	return out


func can_play(g: Game, p: int, _c: Card) -> bool:
	return not _pairs(g, p).is_empty()


func run(g: Game, p: int, c: Card, _target: Card) -> void:
	var pairs := _pairs(g, p)
	if pairs.is_empty():
		return
	var pick: Array = pairs[0]
	for pr: Array in pairs:
		if pr[1] == g.P[p].active:
			pick = pr
	if g.human(p) and pairs.size() > 1:
		# The Basic is chosen on the table, where it stands. (Cancelling keeps the
		# default, as the card has been played already.)
		var bases: Array = []
		for pr: Array in pairs:
			if not bases.has(pr[1]):
				bases.append(pr[1])
		var base: Card = pick[1]
		if bases.size() > 1:
			var t := await g.choices.pick_target(c, bases)
			if t != null:
				base = t
		var fits: Array = pairs.filter(func(pr: Array) -> bool: return pr[1] == base)
		pick = fits[0]
		# Only when different cards in hand could go on it is there anything left to ask.
		var names := {}
		for pr: Array in fits:
			names[(pr[0] as Card).data.name] = true
		if names.size() > 1:
			var i: int = await g.choices.choose_card(I18n.t("Choose the Ascension for %s") % base.data.name, fits.map(func(pr: Array) -> Dictionary:
				return g.table.tile((pr[0] as Card).data)))
			if i >= 0 and i < fits.size():
				pick = fits[i]
	var h: Card = pick[0]
	g.P[p].hand.erase(h)
	g.table.layout_hand(p, 0.25)
	await g.moves.evolve(p, h, pick[1])
