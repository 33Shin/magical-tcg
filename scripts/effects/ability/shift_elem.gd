extends Effect
## Change this creature's element to that of another creature in play (never to
## Stone or Native). It keeps the new element until it leaves play; its face is redrawn in
## the new type.


func needs_target() -> bool:
	return true


func targets(g: Game, c: Card, _ab: Dictionary) -> Array:
	return g.everyone().filter(func(u: Card) -> bool:
		return u != c and DB.typed(u.data.elem) and u.data.elem != c.data.elem)


func can_use(g: Game, c: Card, ab: Dictionary) -> bool:
	return not targets(g, c, ab).is_empty()


func use(g: Game, c: Card, _ab: Dictionary, target: Card) -> void:
	if target == null:
		return
	var d: Dictionary = c.data.duplicate()
	# Only the type changes: its Weakness and Resistance stay what they were.
	d.weak = DB.weak_of(c.data)
	d.resist = DB.resist_of(c.data)
	d.elem = target.data.elem
	d.was = c.data.get("was", c.data.name)
	c.data = d
	g.table.reface(c)
	var col: Color = DB.col(d.elem)
	g.journal.note(I18n.t("%s is now %s") % [c.data.name, I18n.t(DB.elem_name(d.elem))])
	c.wave(col)
	Sfx.play("element_shift")
	g.fx.number(c.position + Vector3(0, 0.6, 0), I18n.t(DB.elem_name(d.elem)), col)
	await g.wait(0.4)


func _wanted(g: Game, c: Card, opts: Array) -> Card:
	var foe: Card = g.P[1 - c.owner_id].active
	if foe == null:
		return null
	for u: Card in opts:
		if u.data.elem == g.status.weak_of(foe):
			return u
	return null


## Only to hit the opposing Active's Weakness.
func ai_use(g: Game, c: Card, ab: Dictionary) -> bool:
	return c == g.P[c.owner_id].active and _wanted(g, c, targets(g, c, ab)) != null


func ai_pick(g: Game, c: Card, _ab: Dictionary, opts: Array) -> Card:
	var u := _wanted(g, c, opts)
	return u if u != null else opts[0]
