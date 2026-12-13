extends Effect
## A random number (from `min` to `max`, 1 to 2 by default) of the opponent's creatures,
## picked at random, take `n` damage each, with no Weakness or Resistance. With `strip`
## each of them also loses that many of its bound Crystals, picked at random.


func after(g: Game, x: Dictionary, op: Dictionary) -> void:
	var a: Card = x.a
	var foe: int = 1 - int(x.p)
	var pool: Array = g.rules.creatures(foe).filter(func(u: Card) -> bool: return u.hp > 0 and not u.marks.has("veil"))
	if pool.is_empty() or a.hp <= 0:
		return
	var k: int = g.rng.randi_range(int(op.get("min", 1)), int(op.get("max", 2)))
	g.rules.mix(pool)
	var hit: Array = pool.slice(0, mini(k, pool.size()))
	g.journal.note(I18n.t("%d of P%d's creatures are picked at random") % [hit.size(), foe])
	var n := int(op.get("n", 20))
	for t: Card in hit:
		await g.wait(g.fx.projectile(a.position, t.position, DB.col(a.data.elem), 0.35, 1.8, 0.6))
		if t == g.P[foe].active:
			g.fx.impact(t.position, DB.col(a.data.elem), 0.8)
			g.status.deal(t, n)
		else:
			g.status.bench_hit(t, n)
		Sfx.play("snipe_hit")
		for i in int(op.get("strip", 0)):
			if t.attached.is_empty():
				break
			var e: Card = g.rules.any_of(t.attached)
			t.attached.erase(e)
			g.journal.note(I18n.t("%s is discarded from %s") % [e.data.name, t.data.name], t, e)
			g.moves.to_grave(e)
			Sfx.play("energy_discard")
		g.table.layout_field(foe, 0.25)
		await g.wait(0.3)


func ai_score(g: Game, x: Dictionary, op: Dictionary) -> float:
	var foe: int = 1 - int(x.p)
	var pool: Array = g.rules.creatures(foe)
	if pool.is_empty():
		return 0.0
	var n := int(op.get("n", 20))
	var avg := 0.5 * float(int(op.get("min", 1)) + int(op.get("max", 2)))
	var kos := pool.filter(func(u: Card) -> bool: return u.hp <= n).size()
	var s := avg * (0.5 * float(n) + 8.0 * float(op.get("strip", 0)))
	s += 40.0 * avg * float(kos) / float(pool.size())
	return s * (0.5 if op.has("flip") else 1.0)
