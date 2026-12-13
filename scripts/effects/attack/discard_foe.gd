extends Effect
## Discard `n` Energy from the Defender. With `elem` only Energy of that element (none
## if it has none). With "n": "until" a coin is flipped until tails, one card for every
## heads. "who": "choose" lets the attacker pick which of the opponent's creatures
## first (before any coin); "target": true takes the creature an earlier step hit
## (x.target, set by `snipe`). With "random": true the cards are picked at random.


func _pool(c: Card, op: Dictionary) -> Array:
	var el: String = op.get("elem", "")
	return c.attached.filter(func(e: Card) -> bool: return el == "" or e.data.elem == el)


func after(g: Game, x: Dictionary, op: Dictionary) -> void:
	var p: int = x.p
	var d: Card = x.d
	if op.get("target", false):
		d = x.get("target", null)
		if d == null or not is_instance_valid(d) or d.zone == "grave":
			return
	elif op.get("who", "") == "choose":
		var opts := g.rules.creatures(1 - p).filter(func(u: Card) -> bool: return u.hp > 0 and not u.marks.has("veil"))
		if opts.is_empty():
			return
		d = opts[0]
		for u: Card in opts:
			if _pool(u, op).size() > _pool(d, op).size():
				d = u
		if g.human(p) and opts.size() > 1:
			var t := await g.choices.pick_target(x.a, opts)
			if t != null:
				d = t
		x["target"] = d
	if d.hp <= 0 or d.marks.has("veil"):
		return
	var n := 0
	if str(op.n) == "until":
		while not g.over and await g.choices.flip(x.a, {"effect": x.atk.name, "purpose": I18n.t("Discard Check")}):
			n += 1
	else:
		n = int(op.n)
	if n <= 0:
		return
	if not op.has("elem") and not op.get("random", false):
		await g.moves.discard_energy(d, n, "", p)
		await g.wait(0.3)
		return
	for i in n:
		var pool := _pool(d, op)
		if pool.is_empty():
			break
		var e: Card = g.rules.any_of(pool) if op.get("random", false) else pool[-1]
		d.attached.erase(e)
		g.journal.note(I18n.t("%s is discarded from %s") % [e.data.name, d.data.name], d, e)
		g.moves.to_grave(e)
		Sfx.play("energy_discard")
		await g.wait(0.15)
	g.table.layout_field(d.owner_id, 0.25)
	await g.wait(0.3)


func ai_score(g: Game, x: Dictionary, op: Dictionary) -> float:
	if op.get("who", "") == "choose":
		var most := 0
		for u: Card in g.rules.creatures(1 - int(x.p)):
			most = maxi(most, _pool(u, op).size())
		return 8.0 * minf(float(most), 1.0 if str(op.n) == "until" else float(op.n)) if most > 0 else -5.0
	if op.get("target", false):
		return 4.0
	var d: Card = x.d
	return 8.0 if not _pool(d, op).is_empty() else 0.0
