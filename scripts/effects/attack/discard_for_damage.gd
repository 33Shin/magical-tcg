extends Effect
## The attacker may discard up to `max` Crystals of element `elem` (of any element if
## none is given) for `each` damage per Crystal discarded. `from`: "self" (bound to the
## attacker, the default) or "all" (bound to any of the attacking player's creatures).
## `to`: "defender" (the default: added to the attack's damage, before Weakness and
## Resistance), "bench" (for each Crystal the attacker chooses one of the opponent's
## Benched creatures and does `each` damage to it) or "any" (the same, choosing among all
## the opponent's creatures; the same one may be chosen again). "bench" and "any" damage
## takes no Weakness or Resistance. The Crystals go before the damage is worked out: a
## person picks which (or none); the AI discards what defeats something, otherwise only
## Crystals its creatures do not need (all it can when that damage is the whole attack).


## The Crystals that may be discarded.
func _fuel(g: Game, x: Dictionary, op: Dictionary) -> Array:
	var a: Card = x.a
	var el: String = op.get("elem", "")
	var hosts: Array = g.rules.creatures(x.p) if op.get("from", "self") == "all" else [a]
	var out: Array = []
	for u: Card in hosts:
		out.append_array(u.attached.filter(func(e: Card) -> bool: return el == "" or e.data.elem == el))
	return out


## The opponent's creatures "bench" / "any" damage can go to.
func _marks(g: Game, x: Dictionary, op: Dictionary) -> Array:
	var foe: int = 1 - int(x.p)
	var pool: Array = g.rules.creatures(foe) if op.get("to", "defender") == "any" else g.P[foe].bench.duplicate()
	return pool.filter(func(u: Card) -> bool: return u.hp > 0 and not u.marks.has("veil"))


## How many more Energy cards creature `u` holds than its dearest attack needs.
static func spare(g: Game, u: Card) -> int:
	var most := 0
	for atk: Dictionary in g.rules.attacks_of(u):
		most = maxi(most, (atk.cost as Array).size())
	return maxi(u.attached.size() - most, 0)


## The Crystals the AI would discard, the ones its creatures can best spare first.
func _ai_pick(g: Game, x: Dictionary, op: Dictionary) -> Array:
	var fuel := _fuel(g, x, op)
	var top := mini(int(op.get("max", 99)), fuel.size())
	if top <= 0:
		return []
	var left := {}
	fuel.sort_custom(func(e: Card, f: Card) -> bool: return spare(g, e.host) > spare(g, f.host))
	var spares: Array = []
	for e: Card in fuel:
		var h: Card = e.host
		var s: int = int(left.get(h, spare(g, h)))
		if s > 0:
			spares.append(e)
			left[h] = s - 1
	var each := int(op.get("each", 10))
	var a: Card = x.a
	var k := -1
	match String(op.get("to", "defender")):
		"defender":
			var d: Card = x.d
			for n in top + 1:
				if int(g.combat.calc_damage(a, d, int(x.get("base", x.atk.dmg)) + each * n)[0]) >= d.hp:
					k = n
					break
		_:
			var opts := _marks(g, x, op)
			if opts.is_empty():
				return []
			if int(x.atk.dmg) <= 0:
				k = top
			else:
				for u: Card in opts:
					var n := ceili(float(u.hp) / float(each))
					if n <= top and (k < 0 or n < k):
						k = n
	if k < 0:
		k = mini(spares.size(), top) if int(x.atk.dmg) > 0 or op.get("to", "defender") == "defender" else top
	var out: Array = spares.slice(0, mini(k, spares.size()))
	for e: Card in fuel:
		if out.size() >= k:
			break
		if not out.has(e):
			out.append(e)
	return out


func power(g: Game, x: Dictionary, op: Dictionary) -> void:
	var a: Card = x.a
	var p: int = x.p
	var fuel := _fuel(g, x, op)
	var top := mini(int(op.get("max", 99)), fuel.size())
	x["discarded"] = 0
	if top <= 0 or (op.get("to", "defender") != "defender" and _marks(g, x, op).is_empty()):
		return
	var gone: Array = []
	if g.human(p):
		var title := I18n.t("%s  ·  choose up to %d crystals to discard") % [a.data.name, top]
		for i: int in await g.choices.choose_cards(title, fuel.map(func(e: Card) -> Dictionary: return g.table.tile(e)), top, 0):
			if i >= 0 and i < fuel.size() and not gone.has(fuel[i]):
				gone.append(fuel[i])
	else:
		gone = _ai_pick(g, x, op)
	var hosts := {}
	for e: Card in gone:
		var h: Card = e.host
		if h == null or not h.attached.has(e):
			continue
		h.attached.erase(e)
		hosts[h.owner_id] = true
		g.journal.note(I18n.t("%s is discarded from %s") % [e.data.name, h.data.name], h, e)
		g.moves.to_grave(e)
		Sfx.play("energy_discard")
		x.discarded = int(x.discarded) + 1
		await g.wait(0.12)
	for q: int in hosts:
		g.table.layout_field(q, 0.25)
	if int(x.discarded) > 0:
		g.journal.note(I18n.t("%s discards %d crystals for %s") % [a.data.name, int(x.discarded), x.atk.name], a)
		await g.wait(0.3)
	if op.get("to", "defender") == "defender":
		x.base += int(op.get("each", 10)) * int(x.discarded)


func after(g: Game, x: Dictionary, op: Dictionary) -> void:
	if op.get("to", "defender") == "defender":
		return
	await spread(g, x, int(x.get("discarded", 0)), int(op.get("each", 10)), String(op.to))


## Do `n` damage `times` times to one of the opponent's creatures each time (Benched
## ones only with `who` "bench", any of them with "any"), chosen by the attacker; no
## Weakness or Resistance. The AI goes for what it can defeat, then the weakest. Other
## steps use it too (Effects.of("attack", "discard_for_damage").call("spread", ...)).
func spread(g: Game, x: Dictionary, times: int, n: int, who: String) -> void:
	var a: Card = x.a
	var foe: int = 1 - int(x.p)
	for k in times:
		if g.over:
			return
		var opts: Array = (g.rules.creatures(foe) if who == "any" else g.P[foe].bench.duplicate()).filter(func(u: Card) -> bool:
			return u.hp > 0 and not u.marks.has("veil"))
		if opts.is_empty():
			return
		var worth := func(u: Card) -> int: return (1000 + 100 * int(u.data.get("prize", 1)) if u.hp <= n else 0) - u.hp
		var t: Card = opts[0]
		for u: Card in opts:
			if worth.call(u) > worth.call(t):
				t = u
		if g.human(x.p) and opts.size() > 1:
			var pick := await g.choices.pick_target(a, opts)
			if pick != null:
				t = pick
		await g.wait(g.fx.projectile(a.position, t.position, DB.col(a.data.elem), 0.35, 1.8, 0.6))
		if t == g.P[foe].active:
			g.fx.impact(t.position, DB.col(a.data.elem), 0.8)
			g.status.deal(t, n)
		else:
			g.status.bench_hit(t, n)
		Sfx.play("snipe_hit")
		await g.wait(0.3)


func ai_power(g: Game, x: Dictionary, op: Dictionary) -> void:
	if op.get("to", "defender") == "defender":
		x.base += float(op.get("each", 10)) * float(_ai_pick(g, x, op).size())


func ai_score(g: Game, x: Dictionary, op: Dictionary) -> float:
	var n: int = _ai_pick(g, x, op).size()
	var s := -3.0 * float(n)
	if op.get("to", "defender") != "defender" and n > 0:
		var each := int(op.get("each", 10))
		s += 0.5 * float(each * n)
		if _marks(g, x, op).any(func(u: Card) -> bool: return u.hp <= each * n):
			s += 40.0
	return s


func preview(g: Game, x: Dictionary, op: Dictionary) -> void:
	if op.get("to", "defender") == "defender" and x.best:
		x.base += int(op.get("each", 10)) * mini(int(op.get("max", 99)), _fuel(g, x, op).size())
