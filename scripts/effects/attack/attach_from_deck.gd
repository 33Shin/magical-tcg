extends Effect
## Search the deck for a card of kind `what` (a basic Energy by default), attach it to
## one of your creatures, shuffle. With `elem` only Energy of that element is taken.
## With `n` it is up to that many cards (a person may take fewer). With "to": "self"
## they all go onto the attacker.


func _ok(d: Dictionary, op: Dictionary) -> bool:
	var el: String = op.get("elem", "")
	return DB.matches(d, op.get("what", "energy")) and (el == "" or d.get("elem", "") == el)


func after(g: Game, x: Dictionary, op: Dictionary) -> void:
	var p: int = x.p
	var pl: Dictionary = g.P[p]
	var deck: Array = pl.deck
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
	var looked := false
	while took < n and not g.over:
		var idx: Array = range(deck.size()).filter(func(k: int) -> bool: return _ok(deck[k], op))
		if idx.is_empty():
			break
		var at: int = idx[0]
		var onto: Card = us[0]
		if g.human(p):
			# The whole deck is shown, also when a single card fits. A person asked for
			# more than one may stop after any of them by taking none.
			var title := I18n.t("Your deck  ·  choose %s to bind") % I18n.t(GameMoves.WHAT_NAME[what])
			if n > 1:
				title += "  (%d/%d)" % [took + 1, n]
			var k: int = await g.moves.pick_from_deck(p, title, func(d: Dictionary) -> bool: return _ok(d, op))
			looked = true
			if k < 0:
				if n > 1:
					break
			else:
				at = k
			if us.size() > 1:
				var t := await g.choices.pick_target(x.a, us)
				if t != null:
					onto = t
		else:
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
		took += 1
	if took == 0 and not looked:
		# Nothing to find: a person still looks through the deck, told so.
		if g.human(p) and not deck.is_empty() and not g.over:
			var tiles: Array = []
			for i in range(deck.size() - 1, -1, -1):
				tiles.append(g.table.tile(deck[i], false))
			await g.choices.look_through(I18n.t("Your deck  ·  choose %s to bind") % I18n.t(GameMoves.WHAT_NAME[what]), tiles, I18n.t("No card in your deck fits. Look through it, then press Done."))
		g.journal.note(I18n.t("P%d searches the deck and finds nothing") % p)
	g.rules.mix(deck)
	await g.table.shuffle_anim(p)


func ai_score(g: Game, x: Dictionary, op: Dictionary) -> float:
	var have: int = g.P[x.p].deck.filter(func(d: Dictionary) -> bool: return _ok(d, op)).size()
	return 12.0 * minf(float(op.get("n", 1)), float(have)) if have > 0 else -5.0
