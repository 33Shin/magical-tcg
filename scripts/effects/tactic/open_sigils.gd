extends Effect
## Both players play with their Prize cards (Sigils) face up for the rest of the game:
## they turn over on the table, can be looked at there, and stay face up in the Prize
## window. (A player's "sigils_open"; GameCombat and GameControls honour it.)


func can_play(g: Game, _p: int, _c: Card) -> bool:
	return not (g.P[0].get("sigils_open", false) and g.P[1].get("sigils_open", false))


func run(g: Game, _p: int, c: Card, _target: Card) -> void:
	g.journal.note(I18n.t("Every Sigil is face up for the rest of the game"), c)
	var gold := Color(1.0, 0.85, 0.4)
	for q in 2:
		g.P[q]["sigils_open"] = true
		for s: Card in g.P[q].prizes:
			s.home[1] = Card.FLAT_UP
			s.flying = true
			s.move(s.home[0], Card.FLAT_UP, s.home[2], 0.42, Vector3(0, 1.2, 0), Tween.TRANS_SINE, Tween.EASE_IN_OUT)
			Sfx.play("setup_flip")
			await g.wait(0.08)
	await g.wait(0.45)
	for q in 2:
		for s: Card in g.P[q].prizes:
			s.flying = false
			s.flash(gold, 0.45)
	Sfx.play("sigil_gleam")
	await g.wait(0.4)
	g.refresh()


## Knowing what the Sigils hold helps neither side much; the AI plays it when its hand
## has nothing better to do.
func ai_wants(g: Game, p: int, _c: Card) -> bool:
	return g.P[p].hand.size() <= 4
