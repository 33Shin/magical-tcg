extends Effect
## The attacker chooses one of the opponent's Benched creatures; it becomes their
## Active.


func after(g: Game, x: Dictionary, _op: Dictionary) -> void:
	var foe: int = 1 - int(x.p)
	var bench: Array = g.P[foe].bench
	var d: Card = x.d
	if bench.is_empty() or d.hp <= 0 or g.P[foe].active != d or d.marks.has("veil"):
		return
	var t: Card = bench[0]
	for u: Card in bench:
		if u.hp < t.hp:
			t = u
	if g.human(x.p) and bench.size() > 1:
		var pick := await g.choices.pick_target(x.a, bench.duplicate())
		if pick != null:
			t = pick
	await g.combat.swap_active(foe, t)


func ai_score(g: Game, x: Dictionary, _op: Dictionary) -> float:
	return 6.0 if not g.P[1 - int(x.p)].bench.is_empty() else 0.0
