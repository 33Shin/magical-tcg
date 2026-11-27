extends Effect
## This turn, your Active's attacks do `n` more damage.


func can_play(g: Game, p: int, _c: Card) -> bool:
	return g.P[p].active != null


func run(g: Game, p: int, c: Card, _target: Card) -> void:
	var a: Card = g.P[p].active
	g.mark(a, "charge", g.marked(a, "charge") + int(c.data.n), p)
	a.flash(DB.ELEM[c.data.elem], 0.5)
	g.fx.shockwave(a.position, DB.ELEM[c.data.elem], 1.6, 0.5)
	await g.wait(0.3)


func ai_wants(g: Game, p: int, _c: Card) -> bool:
	return g.can_attack(p)
