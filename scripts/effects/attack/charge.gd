extends Effect
## During the attacker's next turn, its attacks do `n` more damage. With `name` and
## `mult` instead, the base damage of its attack called `name` is multiplied by `mult`.


func after(g: Game, x: Dictionary, op: Dictionary) -> void:
	var a: Card = x.a
	if op.has("mult"):
		g.status.mark(a, "focus", int(op.mult), int(x.p), 1)
		# No mark is left on an attacker that has already been knocked out.
		if not a.marks.has("focus"):
			return
		a.marks.focus["name"] = op.get("name", "")
		g.table.reface(a)
	else:
		g.status.mark(a, "charge", int(op.n), int(x.p), 1)
	g.fx.shockwave(a.position, DB.col(a.data.elem), 1.6, 0.5)
	await g.wait(0.3)


func ai_score(_g: Game, x: Dictionary, op: Dictionary) -> float:
	var a: Card = x.a
	if op.has("mult"):
		return 0.0 if a.marks.has("focus") else 6.0
	return 0.0 if a.marks.has("charge") else 0.5 * float(op.n)
