extends Effect
## During the opponent's next turn, the Defender's attacks do `n` less damage.


func after(g: Game, x: Dictionary, op: Dictionary) -> void:
	var d: Card = x.d
	if d.hp > 0 and not d.marks.has("veil"):
		g.status.mark(d, "weaken", int(op.n))
		d.flash(Color(0.6, 0.6, 0.7), 0.5)
		await g.wait(0.3)


func ai_score(_g: Game, _x: Dictionary, op: Dictionary) -> float:
	return 0.4 * float(op.n)
