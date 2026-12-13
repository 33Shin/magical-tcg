extends Effect
## `n` damage to one of the opponent's Benched creatures (to any of their creatures
## with "who": "any"), chosen by the attacker. No Weakness or Resistance, or with
## "weakness": true they apply (x2 and -20 against the attacker's element). With
## `count` it hits up to that many different creatures. With `coins` that many coins
## are flipped first and it hits once for every heads; then, or with "repeat": true,
## the same creature may be chosen again. With "who": "own" it hits one of the
## attacker's own creatures instead (the AI picks the one it hurts least). With `per`
## (an element) the damage is `n` for each Crystal of that element bound to the target.
## The last creature hit is kept in x.target for later steps (`discard_foe`, `hush`).


func _opts(g: Game, x: Dictionary, op: Dictionary) -> Array:
	var foe: int = 1 - int(x.p)
	if op.get("who", "bench") == "own":
		return g.rules.creatures(int(x.p))
	return g.rules.creatures(foe) if op.get("who", "bench") == "any" else g.P[foe].bench.duplicate()


## The damage the shot does to `t`.
func _dmg(g: Game, x: Dictionary, op: Dictionary, t: Card) -> int:
	var n := int(op.n)
	if op.has("per"):
		var el: String = op.per
		n *= t.attached.filter(func(e: Card) -> bool: return e.data.elem == el).size()
	if not op.get("weakness", false):
		return n
	var a: Card = x.a
	if g.status.weak_of(t) == a.data.elem:
		n *= 2
	if g.status.resist_of(t) == a.data.elem:
		n -= 20
	return maxi(n, 0)


func after(g: Game, x: Dictionary, op: Dictionary) -> void:
	var done: Array = []
	var shots := int(op.get("count", 1))
	var again: bool = op.get("repeat", false)
	if op.has("coins"):
		if _opts(g, x, op).is_empty():
			return
		shots = (await g.choices.flips(int(op.coins), x.a, {"effect": x.atk.name, "purpose": I18n.t("Reserve Damage Check")})).count(true)
		again = true
	for k in shots:
		var opts := _opts(g, x, op).filter(func(u: Card) -> bool: return u.hp > 0 and (again or not done.has(u)) and not u.marks.has("veil"))
		if opts.is_empty():
			return
		var t: Card = opts[0]
		if op.get("who", "bench") == "own":
			t = _own_pick(g, x, op, opts)
		else:
			for u: Card in opts:
				if (u.hp <= _dmg(g, x, op, u)) != (t.hp <= _dmg(g, x, op, t)):
					if u.hp <= _dmg(g, x, op, u):
						t = u
				elif _dmg(g, x, op, u) > _dmg(g, x, op, t) or (_dmg(g, x, op, u) == _dmg(g, x, op, t) and u.hp < t.hp):
					t = u
		if g.human(x.p) and opts.size() > 1:
			var pick := await g.choices.pick_target(x.a, opts)
			if pick != null:
				t = pick
			elif k > 0 and not op.has("coins"):
				return
		done.append(t)
		x["target"] = t
		var n := _dmg(g, x, op, t)
		var a: Card = x.a
		await g.wait(g.fx.projectile(a.position, t.position, DB.col(a.data.elem), 0.35, 1.8, 0.6))
		if t == g.P[t.owner_id].active:
			g.fx.impact(t.position, DB.col(a.data.elem), 0.8)
			g.status.deal(t, n)
		else:
			g.status.bench_hit(t, n)
		Sfx.play("snipe_hit")
		await g.wait(0.3)


## The AI's pick among its own creatures: one that survives the hit, the sturdiest; if
## none does, the one worth least to lose.
func _own_pick(g: Game, x: Dictionary, op: Dictionary, opts: Array) -> Card:
	var t: Card = opts[0]
	var worth := func(u: Card) -> float:
		var lives: bool = u.hp > _dmg(g, x, op, u)
		return (1000.0 if lives else 0.0) + float(u.hp) - 100.0 * float(u.data.get("prize", 1)) - float(u.attached.size()) * (0.0 if lives else 20.0)
	for u: Card in opts:
		if worth.call(u) > worth.call(t):
			t = u
	return t


func ai_score(g: Game, x: Dictionary, op: Dictionary) -> float:
	var opts := _opts(g, x, op)
	if opts.is_empty():
		return 0.0
	if op.get("who", "bench") == "own":
		var t := _own_pick(g, x, op, opts)
		var cost := float(_dmg(g, x, op, t)) * 0.3 + (60.0 if t.hp <= _dmg(g, x, op, t) else 0.0)
		return -cost * (0.5 if op.has("flip") else 1.0)
	var shots: float = float(op.coins) * 0.5 if op.has("coins") else 1.0
	if opts.any(func(u: Card) -> bool: return u.hp <= _dmg(g, x, op, u)):
		return 40.0 * minf(shots, 1.0)
	var most := 0
	for u: Card in opts:
		most = maxi(most, _dmg(g, x, op, u))
	return 0.5 * float(most) * shots
