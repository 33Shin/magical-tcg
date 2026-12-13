extends Effect
## When an attack knocks this creature out, the attacker takes `n` damage. With `per` (an
## element) it is `n` for each Energy card of that element attached to this creature;
## with "flip": true only on heads; with "weak": true Weakness and Resistance apply.


func after_hit(g: Game, src: Dictionary, x: Dictionary) -> void:
	var d: Card = x.d
	var a: Card = x.a
	var def: Dictionary = src.def
	if src.host != d or d.hp > 0 or a.hp <= 0:
		return
	var n := int(def.n)
	if def.has("per"):
		n *= d.attached.filter(func(e: Card) -> bool: return e.data.elem == str(def.per)).size()
	if n <= 0:
		return
	await g.wait(0.2)
	if def.get("flip", false) and not await g.choices.flip(d, {"effect": str(def.get("name", "")), "purpose": I18n.t("Effect Check")}):
		return
	if def.get("weak", false):
		if g.status.weak_of(a) == d.data.elem:
			n *= 2
		if g.status.resist_of(a) == d.data.elem:
			n = maxi(n - 20, 0)
	g.journal.note(I18n.t("%s takes %d as %s falls") % [a.data.name, n, d.data.name])
	Sfx.play("spite")
	g.fx.impact(a.position, DB.col(d.data.elem), 0.9)
	g.status.deal(a, n)
