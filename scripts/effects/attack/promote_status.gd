extends Effect
## If this attack defeats the Defender, the creature the opponent puts in its place gets
## status `s` (GameCombat.promote does the work).


func after(g: Game, x: Dictionary, op: Dictionary) -> void:
	var d: Card = x.d
	if d.hp <= 0 and not g.P[1 - int(x.p)].bench.is_empty():
		g.P[1 - int(x.p)]["promote_status"] = String(op.s)


func ai_score(_g: Game, x: Dictionary, _op: Dictionary) -> float:
	var d: Card = x.d
	return 10.0 if float(x.est) >= float(d.hp) else 0.0
