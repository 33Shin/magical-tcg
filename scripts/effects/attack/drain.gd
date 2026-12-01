extends Effect
## Heal the attacker by the damage it just did; by half of it, rounded up to the next
## 10, with "half": true.


func _n(dmg: float, op: Dictionary) -> int:
	return ceili(dmg / 20.0) * 10 if op.get("half", false) else int(dmg)


func after(g: Game, x: Dictionary, op: Dictionary) -> void:
	g.status.heal(x.a, _n(float(x.dmg), op))
	await g.wait(0.3)


func ai_score(_g: Game, x: Dictionary, op: Dictionary) -> float:
	var a: Card = x.a
	return minf(float(_n(float(x.est), op)), float(a.max_hp - a.hp)) * 0.6
