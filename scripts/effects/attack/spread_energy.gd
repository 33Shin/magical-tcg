extends Effect
## Take every Crystal bound to the attacker and bind each one to one of its owner's
## Benched creatures, as they choose (a person picks a creature for each Crystal; the AI
## gives each to the creature that needs it most). With no Benched creature, every
## Crystal bound to the attacker is discarded instead.


func after(g: Game, x: Dictionary, _op: Dictionary) -> void:
	var a: Card = x.a
	var p: int = x.p
	if a.attached.is_empty() or g.over:
		return
	var bench: Array = g.P[p].bench.filter(func(u: Card) -> bool: return u.hp > 0)
	if bench.is_empty():
		await g.moves.discard_energy(a, a.attached.size(), "", p)
		await g.wait(0.3)
		return
	for e: Card in a.attached.duplicate():
		if g.over:
			return
		var to: Card = bench[0]
		var top := -INF
		for u: Card in bench:
			var s := g.ai._energy_score(p, e, u)
			if s > top:
				top = s
				to = u
		if g.human(p) and bench.size() > 1:
			e.flash(Color.WHITE, 0.4)
			var t := await g.choices.pick_target(a, bench)
			if t != null:
				to = t
		a.attached.erase(e)
		to.attached.append(e)
		e.host = to
		g.journal.note(I18n.t("%s moves %s from %s to %s") % [a.data.name, e.data.name, a.data.name, to.data.name])
		Sfx.play("energy_move")
		g.table.layout_field(p, 0.3)
		to.flash(DB.col(e.data.elem), 0.5)
		await g.wait(0.35)


func ai_score(g: Game, x: Dictionary, _op: Dictionary) -> float:
	var a: Card = x.a
	# Losing them all is bad; handing them to the Reserve is mostly fine.
	return -10.0 * float(a.attached.size()) if g.P[x.p].bench.is_empty() else -2.0 * float(a.attached.size())
