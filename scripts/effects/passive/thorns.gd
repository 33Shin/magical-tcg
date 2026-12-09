extends Effect
## When an attack damages this creature, the attacker takes `n` damage.


func after_hit(g: Game, src: Dictionary, x: Dictionary) -> void:
	if src.host != x.d:
		return
	var a: Card = x.a
	var d: Card = x.d
	var n := int(src.def.n)
	await g.wait(0.2)
	g.journal.note(I18n.t("%s takes %d from %s") % [a.data.name, n, d.data.name])
	Sfx.play("thorns")
	g.fx.impact(a.position, DB.col(d.data.elem), 0.8)
	g.status.deal(a, n)
