extends Effect
## The attacker cannot use this attack during its next turn; with `name`, its attack
## of that name instead.


func after(g: Game, x: Dictionary, op: Dictionary) -> void:
	var a: Card = x.a
	var i: int = g.rules.attacks_of(a).find(x.atk)
	if op.has("name"):
		var atks := g.rules.attacks_of(a)
		i = -1
		for k in atks.size():
			if str(atks[k].name) == str(op.name):
				i = k
		if i < 0:
			return
		g.journal.note(I18n.t("%s cannot use %s next turn") % [a.data.name, op.name])
	g.status.mark(a, "spent", i, int(x.p), 1)


func ai_score(_g: Game, _x: Dictionary, _op: Dictionary) -> float:
	return -4.0
