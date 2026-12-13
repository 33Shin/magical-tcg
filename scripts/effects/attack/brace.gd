extends Effect
## During the opponent's next turn, attacks do `n` less damage to the attacker (taken
## off after Weakness and Resistance; "after": true says so and changes nothing).
## With "from": "defender" it is only the damage the present Defender's attacks do
## that is reduced, and before Weakness and Resistance; moving either creature to the
## Bench ends it (marks "plea" on the attacker and "pleaded" on the Defender).


func after(g: Game, x: Dictionary, op: Dictionary) -> void:
	var a: Card = x.a
	if op.get("from", "") == "defender":
		var d: Card = x.d
		if a.hp <= 0 or d == null or d.hp <= 0 or g.P[d.owner_id].active != d:
			return
		var ends: int = 1 - g.turn_p
		a.marks["plea"] = {"n": int(op.n), "ends": ends, "skip": 0, "from": d.net_id}
		d.marks["pleaded"] = {"n": 1, "ends": ends, "skip": 0}
		Sfx.play("mark_brace")
		g.status.update_status(a)
		g.status.update_status(d)
		g.journal.note(I18n.t("%s pleads with %s") % [a.data.name, d.data.name], a, d)
	else:
		g.status.mark(a, "brace", int(op.n))
	g.fx.shockwave(a.position, Color(0.7, 0.9, 1.0), 1.5, 0.5)
	await g.wait(0.3)


func ai_score(_g: Game, _x: Dictionary, op: Dictionary) -> float:
	return 0.4 * float(op.n)
