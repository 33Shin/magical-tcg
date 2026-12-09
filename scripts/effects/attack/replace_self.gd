extends Effect
## Remove all damage, Special Conditions and marks from the attacker, then turn it into
## a copy of a Basic creature picked at random from its owner's deck (never the same
## card). It stays that copy until it leaves play; the card copied stays in the deck.


func _opts(g: Game, a: Card) -> Array:
	var own: String = a.data.get("was", a.data.name)
	return g.P[a.owner_id].deck.filter(func(d: Dictionary) -> bool: return DB.matches(d, "basic") and d.name != own)


func after(g: Game, x: Dictionary, _op: Dictionary) -> void:
	var a: Card = x.a
	if a.hp <= 0 or g.over:
		return
	var opts := _opts(g, a)
	g.status.cure(a)
	a.marks = {}
	a.locked = []
	if opts.is_empty():
		a.hp = a.max_hp
		a.refresh_stats()
		g.status.update_status(a)
		return
	var d: Dictionary = (g.rules.any_of(opts) as Dictionary).duplicate()
	d.was = a.data.get("was", a.data.name)
	g.journal.note(I18n.t("%s becomes a copy of %s") % [a.data.name, d.name])
	var col: Color = DB.col(d.elem)
	Sfx.play("transform")
	a.flash(Color.WHITE, 0.7)
	g.fx.shockwave(a.position, col, 1.8, 0.55)
	a.become(d, g.faces[d.name])
	a.max_hp = int(d.hp)
	if a.tool != null:
		Effects.of("passive", a.tool.data.op).equipped(g, a, int(a.tool.data.n), false)
	a.hp = a.max_hp
	a.refresh_stats()
	g.status.update_status(a)
	g.table.reface(a)
	await g.wait(0.5)


func ai_score(g: Game, x: Dictionary, _op: Dictionary) -> float:
	var a: Card = x.a
	return (10.0 + 0.2 * float(a.max_hp - a.hp)) if not _opts(g, a).is_empty() else -5.0
