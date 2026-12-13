extends Effect
## Move a basic Crystal bound to one of the opponent's creatures onto another of their
## creatures, both chosen by the attacker. `from`: "active" (from the Defender onto one
## of their Benched creatures, the default) or "any" (from any of their creatures onto
## any other). The AI moves the Crystal the Defender needs most onto a creature that
## needs it least.


func _basic(u: Card) -> Array:
	return u.attached.filter(func(e: Card) -> bool: return DB.matches(e.data, "energy"))


func _sources(g: Game, x: Dictionary, op: Dictionary) -> Array:
	var foe: int = 1 - int(x.p)
	var pool: Array = [g.P[foe].active] if op.get("from", "active") == "active" else g.rules.creatures(foe)
	return pool.filter(func(u: Card) -> bool: return u != null and u.hp > 0 and not u.marks.has("veil") and not _basic(u).is_empty())


func _dests(g: Game, x: Dictionary, op: Dictionary, src: Card) -> Array:
	var foe: int = 1 - int(x.p)
	var pool: Array = g.P[foe].bench.duplicate() if op.get("from", "active") == "active" else g.rules.creatures(foe)
	return pool.filter(func(u: Card) -> bool: return u != src and u.hp > 0 and not u.marks.has("veil"))


## [from, crystal, to] the AI would move, or [] if there is no move.
func _plan(g: Game, x: Dictionary, op: Dictionary) -> Array:
	var foe: int = 1 - int(x.p)
	var best: Array = []
	var top := -INF
	for s: Card in _sources(g, x, op):
		var dests := _dests(g, x, op, s)
		if dests.is_empty():
			continue
		var need: Array = []
		for atk: Dictionary in g.rules.attacks_of(s):
			need.append_array(atk.cost)
		for e: Card in _basic(s):
			var worth := (3.0 if need.has(e.data.elem) else 1.0) + (2.0 if s == g.P[foe].active else 0.0)
			# Onto the creature that can use it least: not of its element, far from attacking.
			var to: Card = dests[0]
			var low := INF
			for u: Card in dests:
				var use := float(g.rules.missing(u).size() == 0) * 2.0 + (1.0 if u.data.elem == e.data.elem else 0.0)
				if use < low:
					low = use
					to = u
			if worth - low > top:
				top = worth - low
				best = [s, e, to]
	return best


func after(g: Game, x: Dictionary, op: Dictionary) -> void:
	var p: int = x.p
	var srcs := _sources(g, x, op).filter(func(u: Card) -> bool: return not _dests(g, x, op, u).is_empty())
	if srcs.is_empty() or g.over:
		return
	var plan := _plan(g, x, op)
	var from: Card = plan[0]
	var e: Card = plan[1]
	var to: Card = plan[2]
	if g.human(p):
		if srcs.size() > 1:
			var s := await g.choices.pick_target(x.a, srcs)
			if s != null:
				from = s
		var pool := _basic(from)
		e = pool[0]
		if pool.size() > 1:
			var i: int = await g.choices.choose_card(I18n.t("Choose the crystal to move"), pool.map(func(k: Card) -> Dictionary: return g.table.tile(k)))
			if i >= 0 and i < pool.size():
				e = pool[i]
		var dests := _dests(g, x, op, from)
		to = dests[0]
		if dests.size() > 1:
			var t := await g.choices.pick_target(from, dests)
			if t != null:
				to = t
	from.attached.erase(e)
	to.attached.append(e)
	e.host = to
	g.journal.note(I18n.t("%s moves %s from %s to %s") % [x.a.data.name, e.data.name, from.data.name, to.data.name])
	Sfx.play("energy_move")
	g.table.layout_field(from.owner_id, 0.3)
	to.flash(DB.col(e.data.elem), 0.5)
	await g.wait(0.4)


func ai_score(g: Game, x: Dictionary, op: Dictionary) -> float:
	return 10.0 if not _plan(g, x, op).is_empty() else 0.0
