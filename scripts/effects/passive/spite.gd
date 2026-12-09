extends Effect
## When an attack knocks this creature out, the attacker takes `n` damage.


func after_hit(g: Game, src: Dictionary, x: Dictionary) -> void:
	var d: Card = x.d
	var a: Card = x.a
	if src.host != d or d.hp > 0 or a.hp <= 0:
		return
	await g.wait(0.2)
	g.journal.note(I18n.t("%s takes %d as %s falls") % [a.data.name, int(src.def.n), d.data.name])
	Sfx.play("spite")
	g.fx.impact(a.position, DB.col(d.data.elem), 0.9)
	g.status.deal(a, int(src.def.n))
