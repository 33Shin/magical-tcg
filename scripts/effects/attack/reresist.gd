extends Effect
## The attacker's Resistance becomes element `elem` (the Defender's element if none is
## given) for as long as it stays in play. With "elem": "choose" the attacker picks
## the element (never Neutral).


func _elem(x: Dictionary, op: Dictionary) -> String:
	var d: Card = x.d
	var el: String = op.get("elem", d.data.elem)
	return d.data.elem if el == "choose" else el


func after(g: Game, x: Dictionary, op: Dictionary) -> void:
	var a: Card = x.a
	var el := _elem(x, op)
	if op.get("elem", "") == "choose":
		var all: Array = DB.ENERGY.keys().filter(func(k: String) -> bool: return k != "neutral")
		if g.human(x.p):
			el = all[await g.choices.choose_option(I18n.t("%s will resist") % a.data.name, all.map(func(k: String) -> String: return I18n.t(DB.elem_name(k))),
					all.map(func(k: String) -> String: return "elem:" + k))]
		elif not all.has(el):
			return
	a.resist_as = el
	g.table.reface(a)
	g.journal.note(I18n.t("%s now resists %s") % [a.data.name, I18n.t(DB.elem_name(a.resist_as))])
	Sfx.play("resistance_change")
	g.fx.number(a.position + Vector3(0, 0.6, 0), I18n.t("Resists %s") % I18n.t(DB.elem_name(a.resist_as)), DB.col(a.resist_as))
	await g.wait(0.4)


func ai_score(g: Game, x: Dictionary, op: Dictionary) -> float:
	return 0.0 if g.status.resist_of(x.a) == _elem(x, op) else 8.0
