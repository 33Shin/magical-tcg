extends Effect
## Search the deck for a card of kind `what` (a basic Energy by default), attach it to
## one of your creatures, shuffle.


func after(g: Game, x: Dictionary, op: Dictionary) -> void:
	var p: int = x.p
	var pl: Dictionary = g.P[p]
	var deck: Array = pl.deck
	var what: String = op.get("what", "energy")
	var idx: Array = range(deck.size()).filter(func(k: int) -> bool: return DB.matches(deck[k], what))
	var us := g.rules.creatures(p).filter(func(u: Card) -> bool: return u.hp > 0)
	if idx.is_empty() or us.is_empty() or g.over:
		return
	var at: int = idx[0]
	var onto: Card = us[0]
	if g.human(p):
		# The whole deck is shown, also when a single card fits.
		var k: int = await g.moves.pick_from_deck(p, I18n.t("Your deck  ·  choose %s to bind") % I18n.t(GameMoves.WHAT_NAME[what]), func(d: Dictionary) -> bool: return DB.matches(d, what))
		if k >= 0:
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
	g.rules.mix(deck)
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
	await g.table.shuffle_anim(p)


func ai_score(g: Game, x: Dictionary, op: Dictionary) -> float:
	return 12.0 if g.rules.deck_has(x.p, op.get("what", "energy")) else -5.0
