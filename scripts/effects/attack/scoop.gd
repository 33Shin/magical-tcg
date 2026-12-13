extends Effect
## The attacker leaves play: with "to": "deck" it is shuffled into its owner's deck,
## otherwise it goes back to the hand (its Basic card; earlier stages are discarded).
## Every card bound to it is discarded, or with "keep": true goes along with it. Its
## owner then brings up a new Vanguard as after a Knock Out, but no Sigil is taken.


func after(g: Game, x: Dictionary, op: Dictionary) -> void:
	var a: Card = x.a
	var p: int = x.p
	if g.over or a.hp <= 0 or not g.rules.creatures(p).has(a):
		return
	if not op.get("keep", false):
		var loose: Array = a.attached + a.charms
		if a.tool != null:
			loose.append(a.tool)
		a.attached = []
		a.charms = []
		a.tool = null
		for e: Card in loose:
			e.host = null
			g.journal.note(I18n.t("%s is discarded from %s") % [e.data.name, a.data.name], a, e)
			g.moves.to_grave(e)
		if not loose.is_empty():
			Sfx.play("energy_discard")
			await g.wait(0.3)
	g.fx.shockwave(a.position, DB.col(a.data.elem), 1.8, 0.5)
	await g.moves.scoop(a, "deck" if op.get("to", "hand") == "deck" else ("hand_all" if op.get("keep", false) else "hand"))
	if g.rules.creatures(p).is_empty() and not g.over:
		g.end_game(1 - p, I18n.t("You have no creatures left in play.") if p == 0 else I18n.t("The opponent has no creatures left in play."))


func ai_score(g: Game, x: Dictionary, _op: Dictionary) -> float:
	var a: Card = x.a
	var p: int = x.p
	if g.P[p].bench.is_empty():
		return -1000.0
	# Worth it only to save a creature about to be knocked out (and its Sigil).
	var doomed: bool = g.ai.reach(1 - p, a) >= a.hp
	return (25.0 if doomed else -30.0) - 4.0 * float(a.attached.size())
