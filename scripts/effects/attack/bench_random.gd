extends Effect
## A random amount of damage, 0 to `max` (20 by default) in steps of 10, to one of the
## opponent's Benched creatures picked at random. No Weakness or Resistance.


func after(g: Game, x: Dictionary, op: Dictionary) -> void:
	var foe: int = 1 - int(x.p)
	var pool: Array = g.P[foe].bench.filter(func(u: Card) -> bool: return u.hp > 0)
	if pool.is_empty():
		return
	var t: Card = g.rules.any_of(pool)
	var n: int = g.rng.randi_range(0, int(op.get("max", 20)) / 10) * 10
	var a: Card = x.a
	await g.wait(g.fx.projectile(a.position, t.position, DB.col(a.data.elem), 0.35, 1.8, 0.6))
	if t.marks.has("veil"):
		g.fx.number(t.position + Vector3(0, 0.6, 0), I18n.t("Blocked"), Color(0.7, 0.9, 1.0))
	elif n <= 0:
		g.journal.note(I18n.t("%s strikes %s for %d") % [a.data.name, t.data.name, 0])
		g.fx.number(t.position + Vector3(0, 0.6, 0), "0", Color(0.8, 0.8, 0.85))
	else:
		g.journal.note(I18n.t("%s strikes %s for %d") % [a.data.name, t.data.name, n])
		g.status.bench_hit(t, n)
		Sfx.play("snipe_hit")
	await g.wait(0.3)


func ai_score(g: Game, x: Dictionary, op: Dictionary) -> float:
	return 0.0 if g.P[1 - int(x.p)].bench.is_empty() else 0.25 * float(op.get("max", 20))
