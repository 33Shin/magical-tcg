extends Effect
## The Defender's Weakness becomes element `elem` (the attacker's element if none is
## given) for as long as it stays in play. With "elem": "choose" the attacker picks
## the element (never Neutral), and a Defender with no Weakness is left alone.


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
			el = all[await g.choose_option("%s becomes weak to" % d.data.name, all.map(func(k: String) -> String: return k.capitalize()))]
		elif not all.has(el):
			return
	d.weak_as = el
	g.note("%s is now weak to %s" % [d.data.name, d.weak_as])
	g.fx.number(d.position + Vector3(0, 0.6, 0), "Weak to %s" % String(d.weak_as).capitalize(), DB.ELEM[d.weak_as])
	await g.wait(0.4)


func ai_score(g: Game, x: Dictionary, op: Dictionary) -> float:
	return 0.0 if g.weak_of(x.d) == _elem(x, op) else 18.0
