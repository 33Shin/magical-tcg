extends Effect
## Every creature in play called one of `names` (both players', the attacker's own too,
## and the attacker itself if it is one) takes `n` damage, with no Weakness or
## Resistance. With "who": "foe" only the opponent's.


func _hit(g: Game, x: Dictionary, op: Dictionary) -> Array:
	var names: Array = op.names if op.names is Array else [op.names]
	var pool: Array = g.rules.creatures(1 - int(x.p))
	if op.get("who", "all") == "all":
		pool = g.rules.creatures(int(x.p)) + pool
	return pool.filter(func(u: Card) -> bool: return u.hp > 0 and (names.has(u.data.name) or names.has(DB.species_of(u.data))))


func after(g: Game, x: Dictionary, op: Dictionary) -> void:
	var a: Card = x.a
	var n := int(op.n)
	var hit := _hit(g, x, op)
	for t: Card in hit:
		if t.owner_id != int(x.p) and t.marks.has("veil"):
			continue
		if t == g.P[t.owner_id].active:
			g.fx.impact(t.position, DB.col(a.data.elem), 0.8)
			g.status.deal(t, n)
		else:
			g.status.bench_hit(t, n)
		await g.wait(0.15)
	if not hit.is_empty():
		Sfx.play("bench_splash")
		await g.wait(0.35)


func ai_score(g: Game, x: Dictionary, op: Dictionary) -> float:
	var n := int(op.n)
	var s := 0.0
	for t: Card in _hit(g, x, op):
		var v := 0.5 * float(n) + (40.0 * float(t.data.get("prize", 1)) if t.hp <= n else 0.0)
		s += -v if t.owner_id == int(x.p) else v
	return s
