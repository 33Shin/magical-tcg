extends Effect
## During the opponent's next turn, all damage attacks do to the attacker is doubled
## (after Weakness and Resistance; the mark "exposed").


func after(g: Game, x: Dictionary, _op: Dictionary) -> void:
	var a: Card = x.a
	if a.hp <= 0:
		return
	g.status.mark(a, "exposed")
	g.journal.note(I18n.t("%s takes double damage until the end of the next turn") % a.data.name, a)
	g.fx.number(a.position + Vector3(0, 0.6, 0), I18n.t("Exposed"), Color(1.0, 0.55, 0.45))
	await g.wait(0.3)


func ai_score(g: Game, x: Dictionary, _op: Dictionary) -> float:
	# A risk worth taking only when the opponent could not defeat it anyway.
	var a: Card = x.a
	var d: Card = x.d
	var hurt := g.ai.reach(1 - int(x.p), a) if d != null else 0.0
	return -40.0 if hurt * 2.0 >= float(a.hp) and hurt < float(a.hp) else -6.0
