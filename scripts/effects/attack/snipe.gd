extends Effect
## `n` damage to one of the opponent's Benched creatures (to any of their creatures
## with "who": "any"), chosen by the attacker. No Weakness or Resistance. With `count`
## it hits up to that many different creatures.


func _opts(g: Game, x: Dictionary, op: Dictionary) -> Array:
	var foe: int = 1 - int(x.p)
	return g.rules.creatures(foe) if op.get("who", "bench") == "any" else g.P[foe].bench.duplicate()


func after(g: Game, x: Dictionary, op: Dictionary) -> void:
	var done: Array = []
	for k in int(op.get("count", 1)):
		var opts := _opts(g, x, op).filter(func(u: Card) -> bool: return u.hp > 0 and not done.has(u) and not u.marks.has("veil"))
		if opts.is_empty():
			return
		var t: Card = opts[0]
		for u: Card in opts:
			if (u.hp <= int(op.n)) != (t.hp <= int(op.n)):
				if u.hp <= int(op.n):
					t = u
			elif u.hp < t.hp:
				t = u
		if g.human(x.p) and opts.size() > 1:
			var pick := await g.choices.pick_target(x.a, opts)
			if pick != null:
				t = pick
			elif k > 0:
				return
		done.append(t)
		var a: Card = x.a
		await g.wait(g.fx.projectile(a.position, t.position, DB.col(a.data.elem), 0.35, 1.8, 0.6))
		if t == g.P[t.owner_id].active:
			g.fx.impact(t.position, DB.col(a.data.elem), 0.8)
			g.status.deal(t, int(op.n))
		else:
			g.status.bench_hit(t, int(op.n))
		Sfx.play("snipe_hit")
		await g.wait(0.3)


func ai_score(g: Game, x: Dictionary, op: Dictionary) -> float:
	var opts := _opts(g, x, op)
	if opts.is_empty():
		return 0.0
	return 40.0 if opts.any(func(u: Card) -> bool: return u.hp <= int(op.n)) else 0.5 * float(op.n)
