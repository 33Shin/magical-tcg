extends Effect
## The Defender's Weakness becomes element `elem` (the attacker's element if none is
## given) for as long as it stays in play. With "elem": "choose" the attacker picks
## the element (never Neutral) or leaves it as it is, and a Defender with no Weakness
## is left alone.


func _elem(x: Dictionary, op: Dictionary) -> String:
	var a: Card = x.a
	var el: String = op.get("elem", a.data.elem)
	return a.data.elem if el == "choose" else el


func after(g: Game, x: Dictionary, op: Dictionary) -> void:
	var d: Card = x.d
	if d.hp <= 0 or d.marks.has("veil"):
		return
	var el := _elem(x, op)
	if op.get("elem", "") == "choose":
		if g.weak_of(d) == "":
			return
		var all: Array = DB.ENERGY.keys().filter(func(k: String) -> bool: return k != "neutral")
		if g.human(x.p):
			var labels: Array = all.map(func(k: String) -> String: return I18n.t(DB.elem_name(k)))
			labels.append(I18n.t("Leave its Weakness"))
			var k: int = await g.choose_option(I18n.t("%s becomes weak to") % d.data.name, labels)
			if k >= all.size():
				return
			el = all[k]
		elif not all.has(el):
			return
	d.weak_as = el
	g.reface(d)
	g.note(I18n.t("%s is now weak to %s") % [d.data.name, I18n.t(DB.elem_name(d.weak_as))])
	g.fx.number(d.position + Vector3(0, 0.6, 0), I18n.t("Weak to %s") % I18n.t(DB.elem_name(d.weak_as)), DB.ELEM[d.weak_as])
	await g.wait(0.4)


func ai_score(g: Game, x: Dictionary, op: Dictionary) -> float:
	return 0.0 if g.weak_of(x.d) == _elem(x, op) else 18.0
