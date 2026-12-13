extends Effect
## The Defender's Weakness becomes element `elem` (the attacker's element if none is
## given) for as long as it stays in play. With "elem": "choose" the attacker picks
## the element (any Crystal's, Stone too: the texts say "other than Native") or leaves it as it is, and a Defender with no Weakness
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
		if g.status.weak_of(d) == "":
			return
		var all: Array = DB.ENERGY.keys()
		if g.human(x.p):
			var labels: Array = all.map(func(k: String) -> String: return I18n.t(DB.elem_name(k)))
			labels.append(I18n.t("Leave its Weakness"))
			var icons: Array = all.map(func(k: String) -> String: return "elem:" + k)
			icons.append("skip")
			var k: int = await g.choices.choose_option(I18n.t("%s becomes weak to") % d.data.name, labels, icons)
			if k >= all.size():
				return
			el = all[k]
		else:
			el = _ai_elem(g, x)
			if el == "" or g.status.weak_of(d) == el:
				return
	d.weak_as = el
	g.table.reface(d)
	g.journal.note(I18n.t("%s is now weak to %s") % [d.data.name, I18n.t(DB.elem_name(d.weak_as))])
	Sfx.play("weakness_change")
	g.fx.number(d.position + Vector3(0, 0.6, 0), I18n.t("Weak to %s") % I18n.t(DB.elem_name(d.weak_as)), DB.col(d.weak_as))
	await g.wait(0.4)


## The AI makes the Defender weak to the attacker's element, or, for an attacker of
## none (Native), to the element most of its own creatures share; "" if none fits.
func _ai_elem(g: Game, x: Dictionary) -> String:
	var a: Card = x.a
	if DB.ENERGY.has(String(a.data.elem)):
		return String(a.data.elem)
	var count := {}
	for u: Card in g.rules.creatures(x.p):
		var e := String(u.data.elem)
		if DB.ENERGY.has(e):
			count[e] = int(count.get(e, 0)) + 1
	var best := ""
	for e: String in count:
		if best == "" or int(count[e]) > int(count[best]):
			best = e
	return best


func ai_score(g: Game, x: Dictionary, op: Dictionary) -> float:
	var el := _ai_elem(g, x) if op.get("elem", "") == "choose" else _elem(x, op)
	if g.status.weak_of(x.d) == "" and op.get("elem", "") == "choose":
		return 0.0
	return 0.0 if el == "" or g.status.weak_of(x.d) == el else 18.0
