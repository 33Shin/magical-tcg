extends Effect
## When an attack damages an Active creature of the Field's element, the attacker
## takes `n` damage.


func after_hit(g: Game, src: Dictionary, x: Dictionary) -> void:
	var a: Card = x.a
	var d: Card = x.d
	if d.data.elem != src.def.elem:
		return
	var n := int(src.def.n)
	await g.wait(0.2)
	g.journal.note(I18n.t("%s takes %d from %s") % [a.data.name, n, src.def.name])
	Sfx.play("field_sparks")
	g.fx.impact(a.position, DB.col(src.def.elem), 0.8)
	g.status.deal(a, n)
