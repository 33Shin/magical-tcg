extends Effect
## You may draw up to `n` cards, then the opponent may draw up to `n` cards (each
## chooses how many). With "end_turn": true the player's turn then ends at once, with no
## attack: nothing more can be played or used (GameRules checks the player's
## "turn_over", which GameStatus.expire_marks clears when the turn is over).


func run(g: Game, p: int, c: Card, _target: Card) -> void:
	var n := int(c.data.get("n", 1))
	for q: int in [p, 1 - p]:
		var k := await _how_many(g, q, n)
		g.journal.note(I18n.t("P%d draws %d cards") % [q, k])
		for i in k:
			g.moves.draw_card(q)
			await g.wait(0.3 / Game.DRAW_SPEED)
		await g.wait(0.5)
	if c.data.get("end_turn", false):
		g.P[p]["turn_over"] = true
		g.journal.note(I18n.t("P%d's turn is over") % p, c)
		# The person whose turn it is cannot press End Turn any more: it ends for them as
		# soon as this card has finished. (The AI's turn sees "turn_over" and stops.)
		if p == 0 and not g.auto and not (g.online and g.bot):
			_end_when_done(g)


## How many cards player `q` draws: their choice from 0 to `n` (no more than the deck
## holds). The AI keeps a few cards in its deck and does not overfill its hand.
func _how_many(g: Game, q: int, n: int) -> int:
	var most := mini(n, g.P[q].deck.size())
	if most <= 0:
		return 0
	if g.human(q):
		var labels: Array = []
		for k in range(most, -1, -1):
			labels.append(I18n.t("Draw %d cards") % k if k != 1 else I18n.t("Draw 1 card"))
		var title := I18n.t("You may draw up to %d cards") % most if q == g.turn_p else I18n.t("Your opponent let you draw up to %d cards") % most
		return most - clampi(await g.choices.choose_option(title, labels), 0, most)
	return clampi(mini(most, g.P[q].deck.size() - 6), 0, maxi(0, 10 - g.P[q].hand.size()))


## Once the card has finished resolving, end the turn of the person at this screen.
func _end_when_done(g: Game) -> void:
	while not g.over and (g.busy > 0 or g.phase != "main"):
		await g.get_tree().process_frame
	if g.over or g.turn_p != 0 or not g.P[0].get("turn_over", false):
		return
	g.controls.close_menu()
	g.hud.hide_cards()
	Sfx.play("end_turn")
	g.turn_done.emit()


## It costs the attack, and the opponent draws too: only for a turn that cannot attack
## anyway, with a thin hand.
func ai_wants(g: Game, p: int, _c: Card) -> bool:
	var a: Card = g.P[p].active
	if g.P[p].hand.size() > 3 or g.P[p].deck.size() < 10:
		return false
	return a == null or not g.rules.can_attack(p)
