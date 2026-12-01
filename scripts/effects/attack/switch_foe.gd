extends Effect
## The opponent switches their Active with a Benched creature: one they choose, or one
## picked at random with "random": true.


func after(g: Game, x: Dictionary, op: Dictionary) -> void:
	var d: Card = x.d
	var foe: int = 1 - int(x.p)
	if d.hp <= 0 or d.marks.has("veil"):
		return
	if not op.get("random", false):
		await g.combat.force_switch(foe)
	elif g.P[foe].active != null and not g.P[foe].bench.is_empty():
		await g.combat.swap_active(foe, g.rules.any_of(g.P[foe].bench))
