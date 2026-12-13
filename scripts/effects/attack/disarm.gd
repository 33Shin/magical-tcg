extends Effect
## The Defender cannot attack during the opponent's next turn. With "who": "self" it is
## the attacker that cannot attack during its own next turn.


func after(g: Game, x: Dictionary, op: Dictionary) -> void:
	if op.get("who", "foe") == "self":
		var a: Card = x.a
		if a.hp > 0:
			g.status.mark(a, "disarm", 1, int(x.p), 1)
			a.flash(Color(0.6, 0.6, 0.7), 0.5)
			await g.wait(0.3)
		return
	var d: Card = x.d
	if d.hp > 0 and not d.marks.has("veil"):
		g.status.mark(d, "disarm", 1)
		d.flash(Color(0.6, 0.6, 0.7), 0.5)
		await g.wait(0.3)


func ai_score(_g: Game, _x: Dictionary, op: Dictionary) -> float:
	return -15.0 if op.get("who", "foe") == "self" else 25.0
