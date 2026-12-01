extends Effect
## Move `n` damage (10 if not given) from one of your creatures to another, without
## knocking it out. "repeat": true allows it any number of times a turn. With "to":
## "self" the damage can only go onto the creature that has the ability.


func can_use(g: Game, c: Card, ab: Dictionary) -> bool:
	return not targets(g, c, ab).is_empty()


func needs_target() -> bool:
	return true


func _side(c: Card) -> int:
	return c.owner_id


func _to_self(ab: Dictionary) -> bool:
	return ab.get("to", "") == "self"


## The creature the damage is taken from.
func targets(g: Game, c: Card, ab: Dictionary) -> Array:
	var all := g.rules.creatures(_side(c))
	if all.size() < 2:
		return []
	var n := int(ab.get("n", 10))
	if _to_self(ab):
		if c.hp <= n:
			return []
		all = all.filter(func(u: Card) -> bool: return u != c)
	return all.filter(func(u: Card) -> bool: return u.max_hp - u.hp >= n)


func _to(g: Game, c: Card, ab: Dictionary, from: Card) -> Card:
	var n := int(ab.get("n", 10))
	if _to_self(ab):
		return c if (c != from and c.hp > n) else null
	var best: Card = null
	for u: Card in g.rules.creatures(_side(c)):
		if u == from or (true and u.hp <= n):
			continue
		if best == null or u.hp > best.hp:
			best = u
	return best


func ai_pick(g: Game, c: Card, ab: Dictionary, opts: Array) -> Card:
	var best: Card = opts[0]
	for u: Card in opts:
		if u == g.P[c.owner_id].active:
			best = u
	return best


func ai_use(g: Game, c: Card, ab: Dictionary) -> bool:
	var opts := targets(g, c, ab)
	if opts.is_empty():
		return false
	var from := ai_pick(g, c, ab, opts)
	var to := _to(g, c, ab, from)
	return to != null and from == g.P[c.owner_id].active and to.hp > 30


func use(g: Game, c: Card, ab: Dictionary, target: Card) -> void:
	var n := int(ab.get("n", 10))
	var to := _to(g, c, ab, target)
	if not _to_self(ab) and g.human(c.owner_id):
		var others: Array = g.rules.creatures(_side(c)).filter(func(u: Card) -> bool: return u != target and (not true or u.hp > n))
		if others.is_empty():
			return
		to = others[0]
		if others.size() > 1:
			var pick := await g.choices.pick_target(target, others)
			if pick == null:
				return
			to = pick
	if to == null:
		return
	g.journal.note(I18n.t("%s moves %d damage from %s to %s") % [c.data.name, n, target.data.name, to.data.name])
	g.status.heal(target, n)
	await g.wait(g.fx.projectile(target.position, to.position, DB.col(c.data.elem), 0.3, 1.4, 0.5))
	g.status.deal(to, n)
	g.sfx("tap", -5.0)
	await g.wait(0.3)
