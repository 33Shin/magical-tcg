extends Effect
## Larder counters on the attacker, kept for as long as it stays in play (meta
## "counters" on the card; shown in its status text). "do": "add" puts one on it; the
## attack cannot be used while it already has `max` (2 by default). "do": "spend": its
## owner may remove any number of them before the blow, and the attack does `n` more
## damage for each one removed (the AI spends them all).


func _count(c: Card) -> int:
	return int((c.get_meta("counters", {}) as Dictionary).get("larder", 0))


func _store(g: Game, c: Card, k: int) -> void:
	var counts: Dictionary = (c.get_meta("counters", {}) as Dictionary).duplicate()
	counts["larder"] = maxi(k, 0)
	c.set_meta("counters", counts)
	g.status.update_status(c)


func usable(_g: Game, _p: int, a: Card, op: Dictionary) -> bool:
	return op.get("do", "add") != "add" or _count(a) < int(op.get("max", 2))


func power(g: Game, x: Dictionary, op: Dictionary) -> void:
	if op.get("do", "add") != "spend":
		return
	var a: Card = x.a
	var have := _count(a)
	if have <= 0:
		return
	var k := have
	if g.human(int(x.p)):
		var labels: Array = []
		var icons: Array = []
		for i in have + 1:
			labels.append(I18n.t("Remove %d (+%d damage)") % [i, i * int(op.n)] if i > 0 else I18n.t("Keep them"))
			icons.append("skip" if i == 0 else "attack")
		k = await g.choices.choose_option(I18n.t("Remove how many Larder counters?"), labels, icons)
	if k <= 0:
		return
	_store(g, a, have - k)
	g.journal.note(I18n.t("%s eats %d from its larder (%d left)") % [a.data.name, k, have - k], a)
	g.fx.number(a.position + Vector3(0, 0.9, 0), "+%d" % (k * int(op.n)), Color(1.0, 0.8, 0.45))
	x.base = int(x.base) + k * int(op.n)
	await g.wait(0.3)


func after(g: Game, x: Dictionary, op: Dictionary) -> void:
	if op.get("do", "add") != "add":
		return
	var a: Card = x.a
	if a.hp <= 0 or not g.rules.creatures(int(x.p)).has(a):
		return
	var k := mini(_count(a) + 1, int(op.get("max", 2)))
	_store(g, a, k)
	g.journal.note(I18n.t("%s stores a Larder counter (%d now)") % [a.data.name, k], a)
	g.fx.number(a.position + Vector3(0, 0.9, 0), I18n.t("Larder ×%d") % k, Color(1.0, 0.8, 0.45))
	Sfx.play("mark_charge")
	await g.wait(0.3)


func ai_power(_g: Game, x: Dictionary, op: Dictionary) -> void:
	if op.get("do", "add") == "spend":
		x.base = float(x.base) + float(_count(x.a)) * float(op.n)


func ai_score(_g: Game, x: Dictionary, op: Dictionary) -> float:
	if op.get("do", "add") == "spend":
		return 0.0
	# Stocking up pays off later, unless the creature will not live to use it.
	return 18.0 if _count(x.a) < int(op.get("max", 2)) else 0.0


func preview(_g: Game, x: Dictionary, op: Dictionary) -> void:
	if op.get("do", "add") == "spend":
		x.base = int(x.base) + _count(x.a) * int(op.n)
