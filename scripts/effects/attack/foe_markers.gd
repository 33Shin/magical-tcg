extends Effect
## The opponent puts `count` markers (3 by default) on their own creatures, divided as
## they choose (several may go on one creature); then each creature takes `n` damage (10
## by default) for every marker on it, with no Weakness or Resistance. The AI spreads its
## markers so that nothing is defeated if it can, the sturdiest creatures first.


func after(g: Game, x: Dictionary, op: Dictionary) -> void:
	var foe: int = 1 - int(x.p)
	var n := int(op.get("n", 10))
	var total := int(op.get("count", 3))
	var placed := {}
	for k in total:
		if g.over:
			return
		var opts: Array = g.rules.creatures(foe).filter(func(u: Card) -> bool: return u.hp > 0)
		if opts.is_empty():
			return
		var t: Card = _ai_place(g, foe, opts, placed, n)
		if g.human(foe) and opts.size() > 1:
			g.hud.banner(I18n.t("Place a marker on one of your creatures (%d/%d)") % [k + 1, total], Color(0.9, 0.75, 0.4), 0.6)
			var pick := await g.choices.pick_target(x.a, opts)
			if pick != null:
				t = pick
		placed[t] = int(placed.get(t, 0)) + 1
		g.journal.note(I18n.t("P%d puts a marker on %s") % [foe, t.data.name], t)
		g.fx.number(t.position + Vector3(0, 0.8, 0), "×%d" % int(placed[t]), Color(0.9, 0.75, 0.4))
		Sfx.play("mark_brace")
		await g.wait(0.3)
	var a: Card = x.a
	for t: Card in placed:
		if t.hp <= 0 or t.marks.has("veil"):
			continue
		var dmg: int = n * int(placed[t])
		await g.wait(g.fx.projectile(a.position, t.position, DB.col(a.data.elem), 0.3, 1.8, 0.5))
		if t == g.P[foe].active:
			g.fx.impact(t.position, DB.col(a.data.elem), 0.8)
			g.status.deal(t, dmg)
		else:
			g.status.bench_hit(t, dmg)
		Sfx.play("snipe_hit")
		await g.wait(0.25)


## Where the opponent's AI puts its next marker: on the creature that keeps the most HP
## after it, never one it defeats if there is another way; a Benched creature that is
## guarded or untouchable takes them for free.
func _ai_place(g: Game, q: int, opts: Array, placed: Dictionary, n: int) -> Card:
	var best: Card = opts[0]
	var top := -INF
	for u: Card in opts:
		var free: bool = u.marks.has("veil") or (u != g.P[q].active and g.status.guarded(q))
		var left: int = u.hp - n * (int(placed.get(u, 0)) + 1)
		var s := float(left)
		if free:
			s = 10000.0
		elif left <= 0:
			# Defeated: the cheapest loss, in Sigils and in what is bound to it.
			s = -1000.0 - 500.0 * float(u.data.get("prize", 1)) - 10.0 * float(u.attached.size() + u.under.size())
		if s > top:
			top = s
			best = u
	return best


func ai_score(g: Game, x: Dictionary, op: Dictionary) -> float:
	var foe: int = 1 - int(x.p)
	var opts: Array = g.rules.creatures(foe)
	if opts.is_empty():
		return 0.0
	var placed := {}
	var n := int(op.get("n", 10))
	for k in int(op.get("count", 3)):
		var t := _ai_place(g, foe, opts, placed, n)
		placed[t] = int(placed.get(t, 0)) + 1
	var s := 0.0
	for t: Card in placed:
		var free: bool = t.marks.has("veil") or (t != g.P[foe].active and g.status.guarded(foe))
		if free:
			continue
		var dmg := n * int(placed[t])
		s += 0.5 * float(dmg) + (40.0 if dmg >= t.hp else 0.0)
	return s
