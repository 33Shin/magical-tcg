extends Effect
## The attacker switches with one of its owner's Benched creatures: one its owner
## chooses, or one picked at random with "random": true.


func after(g: Game, x: Dictionary, op: Dictionary) -> void:
	var a: Card = x.a
	var p: int = x.p
	if a.hp <= 0:
		return
	if not op.get("random", false):
		await g.combat.force_switch(p)
	elif g.P[p].active != null and not g.P[p].bench.is_empty():
		await g.combat.swap_active(p, g.rules.any_of(g.P[p].bench))
