extends Effect
## Switch one of its owner's Prize cards with the top card of their deck. Face down the
## Prize cards look alike, so the one switched is picked at random. While that player's
## Sigils are played face up ("sigils_open", tactic/open_sigils) they choose it (the AI
## the card it would most like to draw next), and the new Sigil lies face up too.


func can_use(g: Game, c: Card, _ab: Dictionary) -> bool:
	var pl: Dictionary = g.P[c.owner_id]
	return not pl.prizes.is_empty() and not pl.deck.is_empty()


## A blind swap costs nothing: the AI makes it while the deck is not running low.
func ai_use(g: Game, c: Card, _ab: Dictionary) -> bool:
	return g.P[c.owner_id].deck.size() >= 10


func use(g: Game, c: Card, _ab: Dictionary, _target: Card) -> void:
	var p := c.owner_id
	var pl: Dictionary = g.P[p]
	if pl.prizes.is_empty() or pl.deck.is_empty():
		return
	var i: int = g.rules.any_of(range(pl.prizes.size()))
	if pl.get("sigils_open", false):
		if g.human(p):
			i = await g.choices.choose_card(I18n.t("Choose the Sigil to put on top of your deck"), pl.prizes.map(func(k: Card) -> Dictionary: return g.table.tile(k)))
		else:
			var worth := func(d: Dictionary) -> int:
				return 3 if d.type == "energy" else (2 if d.type == "unit" else 1)
			for k in pl.prizes.size():
				if worth.call(pl.prizes[k].data) > worth.call(pl.prizes[i].data):
					i = k
		i = clampi(i, 0, pl.prizes.size() - 1)
	var s: Card = pl.prizes[i]
	var n := g.rules.make_card(pl.deck.pop_back(), p)
	n.snap(g.rules.deck_top(p), Card.FLAT_DOWN, Game.PILE_S)
	n.zone = "prize"
	n.spot = s.spot
	n.home = s.home.duplicate()
	# Sigils played face up (tactic/open_sigils, "sigils_open") stay so: the new one lies
	# face up too.
	n.home[1] = Card.FLAT_UP if pl.get("sigils_open", false) else Card.FLAT_DOWN
	pl.prizes[i] = n
	pl.deck.append(Foils.tagged(s.data, s.finish))
	g.journal.note(I18n.t("P%d switches a Sigil with the top card of the deck") % p)
	Sfx.play("sigil_deal")
	# The Sigil goes onto the deck as the deck's top card goes to its spot.
	s.zone = "deck"
	s.flying = true
	s.move(g.rules.deck_top(p), Card.FLAT_DOWN, Game.PILE_S, 0.45, Vector3(0, 1.8, 0), Tween.TRANS_CUBIC, Tween.EASE_IN_OUT)
	g.get_tree().create_timer(0.5).timeout.connect(s.queue_free)
	n.flying = true
	n.move(n.home[0], n.home[1], n.home[2], 0.5, Vector3(0, 2.4, 0), Tween.TRANS_SINE, Tween.EASE_IN_OUT)
	await g.wait(0.55)
	n.flying = false
	g.table.update_deck(p)
	Sfx.play("sigil_set")
	n.punch(0.2)
	n.flash(Color(1.0, 0.85, 0.4), 0.35)
	g.refresh()
	await g.wait(0.3)
