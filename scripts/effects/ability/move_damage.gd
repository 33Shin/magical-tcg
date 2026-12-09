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


## A person moves the counters by hand: as many as they like, dragged one at a time.
func picks_itself(_g: Game, _c: Card, ab: Dictionary) -> bool:
	return ab.get("repeat", false)


## Whether a counter can be taken from `u`: it has one, and it has somewhere to go.
func _can_take(g: Game, c: Card, ab: Dictionary, u: Card) -> bool:
	var n := int(ab.get("n", 10))
	if u.max_hp - u.hp < n:
		return false
	return g.rules.creatures(_side(c)).any(func(v: Card) -> bool: return _can_put(c, ab, u, v))


## Whether a counter taken from `from` can be put on `u` without knocking it out.
func _can_put(c: Card, ab: Dictionary, from: Card, u: Card) -> bool:
	return u != from and u.hp > int(ab.get("n", 10)) and (not _to_self(ab) or u == c)


func use(g: Game, c: Card, ab: Dictionary, target: Card) -> void:
	var n := int(ab.get("n", 10))
	if target == null:
		await _by_hand(g, c, ab)
		return
	var to := _to(g, c, ab, target)
	if not _to_self(ab) and g.human(c.owner_id):
		var others: Array = g.rules.creatures(_side(c)).filter(func(u: Card) -> bool: return u != target and u.hp > n)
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
	await _move(g, c, n, target, to)


## One counter moved where all can see it: it flies from one creature to the other.
func _move(g: Game, c: Card, n: int, from: Card, to: Card) -> void:
	g.journal.note(I18n.t("%s moves %d damage from %s to %s") % [c.data.name, n, from.data.name, to.data.name])
	g.status.heal(from, n)
	await g.wait(g.fx.projectile(from.position, to.position, DB.col(c.data.elem), 0.3, 1.4, 0.5))
	g.status.deal(to, n)
	Sfx.play("wound_move")
	await g.wait(0.3)


## The person moves counters by hand (GameChoices.drag_counters). Online each move goes
## over as ["w", from, to], numbered among that player's creatures, and the end as
## ["w", -1, -1]; the other game plays the moves out as they come.
func _by_hand(g: Game, c: Card, ab: Dictionary) -> void:
	var n := int(ab.get("n", 10))
	var side := _side(c)
	if g.online and g.asking == 1:
		while not g.over:
			var m: Array = await g.netplay.take("w")
			var all := g.rules.creatures(side)
			var i := int(m[1]) if m.size() == 3 else -2
			var j := int(m[2]) if m.size() == 3 else -2
			if i == -1:
				return
			if i < 0 or j < 0 or i >= all.size() or j >= all.size() or not _can_take(g, c, ab, all[i]) or not _can_put(c, ab, all[i], all[j]):
				g.netplay.broken("bad damage move %s" % [m])
				return
			await _move(g, c, n, all[i], all[j])
		return
	if g.online and g.bot:
		# The test bot moves one counter, as the AI would.
		var opts := targets(g, c, ab)
		var from: Card = ai_pick(g, c, ab, opts) if not opts.is_empty() else null
		var to: Card = _to(g, c, ab, from) if from != null else null
		if to != null:
			var all := g.rules.creatures(side)
			g.net.send(["w", all.find(from), all.find(to)])
			await _move(g, c, n, from, to)
		g.net.send(["w", -1, -1])
		return
	var moved := func(from: Card, to: Card) -> void:
		g.journal.note(I18n.t("%s moves %d damage from %s to %s") % [c.data.name, n, from.data.name, to.data.name])
		if g.online:
			var all := g.rules.creatures(side)
			g.net.send(["w", all.find(from), all.find(to)])
	await g.choices.drag_counters(c, n, func(u: Card) -> bool: return _can_take(g, c, ab, u),
		func(from: Card, u: Card) -> bool: return _can_put(c, ab, from, u), moved)
	if g.online:
		g.net.send(["w", -1, -1])
