extends Effect
## Search the deck for a card of kind `what` (a basic Energy by default), attach it to
## one of your creatures, shuffle. With `elem` only Energy of that element is taken.
## With `n` it is up to that many cards (a person may take fewer), all picked in one
## window. With "to": "self" they all go onto the attacker.


func _ok(d: Dictionary, op: Dictionary) -> bool:
	var el: String = op.get("elem", "")
	return DB.matches(d, op.get("what", "energy")) and (el == "" or d.get("elem", "") == el)


func after(g: Game, x: Dictionary, op: Dictionary) -> void:
	var p: int = x.p
	var deck: Array = g.P[p].deck
	var n := int(op.get("n", 1))
	var what: String = op.get("what", "energy")
	var self_only: bool = op.get("to", "") == "self"
	var a: Card = x.a
	var us := g.rules.creatures(p).filter(func(u: Card) -> bool: return u.hp > 0)
	if self_only:
		us = [a] if a.hp > 0 and us.has(a) else []
	if us.is_empty() or g.over:
		return
	var took := 0
	if g.human(p):
		# Every card is picked in one window. The whole deck is shown, the cards that fit
		# lit, also when a single card fits (or none: the player still looks through it).
		# A person asked for more than one may take fewer, or none.
		var order: Array = range(deck.size())
		order.reverse()
		var fits := order.filter(func(i: int) -> bool: return _ok(deck[i], op)).size()
		var items: Array = order.map(func(i: int) -> Dictionary: return g.table.tile(deck[i], _ok(deck[i], op)))
		var title := I18n.t("Your deck  ·  choose %s to bind") % I18n.t(GameMoves.WHAT_NAME[what])
		if n > 1 and fits > 0:
			title += "  " + I18n.t("(up to %d cards)") % mini(n, fits)
		var at: Array = []
		for k: int in await g.choices.choose_cards(title, items, n, 0 if n > 1 else -1, false, true):
			if k >= 0 and k < order.size() and _ok(deck[order[k]], op) and not at.has(order[k]):
				at.append(order[k])
		var datas: Array = at.map(func(i: int) -> Dictionary: return deck[i])
		var gone: Array = at.duplicate()
		gone.sort()
		for i in range(gone.size() - 1, -1, -1):
			deck.remove_at(gone[i])
		# Then where each one goes, in the order picked.
		for d: Dictionary in datas:
			if g.over:
				break
			var onto: Card = us[0]
			if us.size() > 1:
				var t := await g.choices.pick_target(x.a, us)
				if t != null:
					onto = t
			await _bind(g, p, d, onto)
			took += 1
	else:
		while took < n and not g.over:
			var idx: Array = range(deck.size()).filter(func(k: int) -> bool: return _ok(deck[k], op))
			if idx.is_empty():
				break
			var at: int = idx[0]
			var onto: Card = us[0]
			# The first creature (the Active leads) that still lacks an Energy the deck has.
			var found := false
			for u: Card in us:
				var need := g.rules.missing(u)
				for i: int in idx:
					if need.has(deck[i].elem) or (need.has("any") and not found):
						at = i
						onto = u
						found = true
						if need.has(deck[i].elem):
							break
				if found:
					break
			var d: Dictionary = deck[at]
			deck.remove_at(at)
			await _bind(g, p, d, onto)
			took += 1
	if took == 0:
		g.journal.note(I18n.t("P%d searches the deck and finds nothing") % p)
	g.rules.mix(deck)
	await g.table.shuffle_anim(p)


## Card `d`, already out of player `p`'s deck, rises from the deck and binds to `onto`.
func _bind(g: Game, p: int, d: Dictionary, onto: Card) -> void:
	var pl: Dictionary = g.P[p]
	g.journal.note(I18n.t("P%d searches the deck for %s") % [p, d.name])
	var e := g.rules.make_card(d, p)
	e.snap(g.rules.deck_top(p), Card.FLAT_DOWN, Game.PILE_S)
	g.table.update_deck(p)
	Sfx.play("energy_fetch")
	# Not the Energy played from the hand this turn.
	var played: bool = pl.energy_played
	g.journal.note(I18n.t("P%d binds %s to %s") % [p, d.name, onto.data.name])
	await g.moves.attach_energy(p, e, onto)
	pl.energy_played = played


func ai_score(g: Game, x: Dictionary, op: Dictionary) -> float:
	var have: int = g.P[x.p].deck.filter(func(d: Dictionary) -> bool: return _ok(d, op)).size()
	return 12.0 * minf(float(op.get("n", 1)), float(have)) if have > 0 else -5.0
