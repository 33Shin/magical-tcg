extends Effect
## The attacker does `n` damage to itself.


func after(g: Game, x: Dictionary, op: Dictionary) -> void:
	var a: Card = x.a
	g.journal.note(I18n.t("%s takes %d recoil") % [a.data.name, int(op.n)])
	Sfx.play("recoil")
	g.status.deal(a, int(op.n))
	await g.wait(0.3)


func ai_score(_g: Game, _x: Dictionary, op: Dictionary) -> float:
	return -float(op.n) * 0.5
