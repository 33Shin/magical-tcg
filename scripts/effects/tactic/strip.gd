extends Effect
## Discard `n` Energy from one of the opponent's creatures. With `n` above 1 it is
## "up to `n`": a person chooses which cards, and may choose fewer.


func aim() -> String:
	return "foe_energy"


func hostile() -> bool:
	return true


func run(g: Game, p: int, c: Card, target: Card) -> void:
	var col: Color = DB.col(c.data.elem)
	await g.wait(g.fx.projectile(c.position, target.position, col, 0.4, 2.2, 0.8, false))
	g.fx.impact(target.position, col, 1.0)
	var n := int(c.data.n)
	if n > 1 and g.human(p) and not target.attached.is_empty():
		var all: Array = target.attached.duplicate()
		var take := mini(n, all.size())
		var title := I18n.t("%s  ·  choose up to %d crystals to discard") % [target.data.name, take]
		var ks: Array = await g.choices.choose_cards(title, all.map(func(e: Card) -> Dictionary: return g.table.tile(e)), take, 0)
		for k: int in ks:
			var e: Card = all[clampi(k, 0, all.size() - 1)]
			if not target.attached.has(e):
				continue
			target.attached.erase(e)
			g.journal.note(I18n.t("%s is discarded from %s") % [e.data.name, target.data.name])
			g.moves.to_grave(e)
			Sfx.play("energy_discard")
		g.table.layout_field(target.owner_id, 0.25)
		return
	await g.moves.discard_energy(target, n, "", p)


func ai_target(g: Game, p: int, _c: Card, opts: Array) -> Card:
	var foe: Card = g.P[1 - p].active
	if opts.has(foe):
		return foe
	var best: Card = opts[0]
	for u: Card in opts:
		if u.attached.size() > best.attached.size():
			best = u
	return best
