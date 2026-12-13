extends Effect
## Move a basic Energy of element `elem` (any Energy card if none is given) from one of
## your creatures to another. "repeat": true allows it any number of times a turn. With
## "to": "self" the Energy can only come from your other creatures onto the creature
## that has the ability.


func _has(c: Card, ab: Dictionary) -> Array:
	var el: String = ab.get("elem", "")
	return c.attached.filter(func(e: Card) -> bool: return el == "" or (DB.matches(e.data, "energy") and e.data.elem == el))


func _to_self(ab: Dictionary) -> bool:
	return str(ab.get("to", "")) == "self"


func can_use(g: Game, c: Card, ab: Dictionary) -> bool:
	return g.rules.creatures(c.owner_id).size() > 1 and not targets(g, c, ab).is_empty()


func needs_target() -> bool:
	return true


## The creature the Energy is taken from.
func targets(g: Game, c: Card, ab: Dictionary) -> Array:
	return g.rules.creatures(c.owner_id).filter(func(u: Card) -> bool: return not _has(u, ab).is_empty() and not (_to_self(ab) and u == c))


## A Benched creature holding Energy the Active still needs. With "to": "self", a creature
## holding Energy this creature still needs, the Active only if this one is the Active.
func _plan(g: Game, c: Card, ab: Dictionary) -> Array:
	var act: Card = g.P[c.owner_id].active
	if _to_self(ab):
		var atks := g.rules.attacks_of(c)
		if atks.is_empty():
			return []
		var lack := g.rules.missing_for(c, atks[-1].cost)
		if lack.is_empty():
			return []
		for u: Card in g.P[c.owner_id].bench:
			if u == c:
				continue
			# Never strip a Benched creature that is ready to fight in its place.
			if g.rules.can_pay(u) and c != act:
				continue
			for e: Card in _has(u, ab):
				if lack.has(e.data.elem) or lack.has("any"):
					return [u, e, c]
		return []
	if act == null:
		return []
	var need := g.rules.missing(act)
	if need.is_empty():
		return []
	for u: Card in g.P[c.owner_id].bench:
		for e: Card in _has(u, ab):
			if need.has(e.data.elem) or need.has("any"):
				return [u, e, act]
	return []


func ai_use(g: Game, c: Card, ab: Dictionary) -> bool:
	return not _plan(g, c, ab).is_empty()


func ai_pick(g: Game, c: Card, ab: Dictionary, opts: Array) -> Card:
	var plan := _plan(g, c, ab)
	return plan[0] if not plan.is_empty() else opts[0]


func use(g: Game, c: Card, ab: Dictionary, target: Card) -> void:
	var p := c.owner_id
	var pool := _has(target, ab)
	if pool.is_empty():
		return
	var e: Card = pool[-1]
	var others: Array = g.rules.creatures(p).filter(func(u: Card) -> bool: return u != target)
	if _to_self(ab):
		others = [c]
	var to: Card = others[0]
	var plan := _plan(g, c, ab)
	if not plan.is_empty() and plan[0] == target:
		e = plan[1]
		to = plan[2]
	if g.human(p):
		if others.size() > 1:
			var pick := await g.choices.pick_target(target, others)
			if pick == null:
				return
			to = pick
		var names := {}
		for k: Card in pool:
			names[k.data.name] = true
		if names.size() > 1:
			var i: int = await g.choices.choose_card(I18n.t("Choose the crystal to move"), pool.map(func(k: Card) -> Dictionary: return g.table.tile(k)))
			if i >= 0 and i < pool.size():
				e = pool[i]
	target.attached.erase(e)
	to.attached.append(e)
	e.host = to
	g.journal.note(I18n.t("%s moves %s from %s to %s") % [c.data.name, e.data.name, target.data.name, to.data.name])
	Sfx.play("energy_move")
	g.table.layout_field(p, 0.3)
	to.flash(DB.col(e.data.elem), 0.5)
	await g.wait(0.4)
