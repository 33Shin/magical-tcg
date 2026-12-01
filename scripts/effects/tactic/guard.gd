extends Effect
## Until the end of the opponent's next turn, attacks do `n` less damage to one of your
## creatures (while it stays where it is).


func aim() -> String:
	return "own"


func run(g: Game, p: int, c: Card, target: Card) -> void:
	g.status.mark(target, "brace", g.status.marked(target, "brace") + int(c.data.n), 1 - p)
	target.flash(DB.col(c.data.elem), 0.5)
	g.fx.shockwave(target.position, Color(0.7, 0.9, 1.0), 1.6, 0.5)
	await g.wait(0.3)


func ai_target(g: Game, p: int, _c: Card, opts: Array) -> Card:
	var a: Card = g.P[p].active
	return a if opts.has(a) else opts[0]
