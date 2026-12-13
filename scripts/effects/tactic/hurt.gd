extends Effect
## Do `n` damage to one of your own creatures (no Weakness or Resistance). Mostly a
## Crystal's price for binding it: "bind_fx": "hurt" on an Energy card does it to the
## creature the card is bound to from the hand (see GameMoves.play_card).


func aim() -> String:
	return "own"


func run(g: Game, _p: int, c: Card, target: Card) -> void:
	if target == null or target.hp <= 0:
		return
	var col: Color = DB.col(c.data.elem)
	g.fx.impact(target.position, col, 1.0)
	Sfx.play("spell_hit")
	g.journal.note(I18n.t("%s does %d damage to %s") % [c.data.name, int(c.data.n), target.data.name], target, c)
	g.status.deal(target, int(c.data.n))
	await g.wait(0.4)


func ai_wants(_g: Game, _p: int, _c: Card) -> bool:
	return false


## AI: the creature that minds the damage least.
func ai_target(_g: Game, _p: int, _c: Card, opts: Array) -> Card:
	var best: Card = opts[0]
	for u: Card in opts:
		if u.hp > best.hp:
			best = u
	return best


## AI: what binding Energy card `e` with this effect to `u` is worth: a creature it
## would knock out, never; otherwise a little less.
func ai_bind(_g: Game, e: Card, u: Card) -> float:
	return -100.0 if u.hp <= int(e.data.n) else -0.4
