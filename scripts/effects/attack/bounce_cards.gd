extends Effect
## Unless the attack knocked the Defender out, the cards bound to it (Energy, Gear and
## bound Tactics; not its earlier stages) go back to the opponent's hand. With "coin":
## true a coin is flipped first, only if the Defender is still standing: on tails
## nothing happens.


func after(g: Game, x: Dictionary, op: Dictionary) -> void:
	var d: Card = x.d
	var q := d.owner_id
	if g.over or d.hp <= 0 or not g.rules.creatures(q).has(d):
		return
	if op.get("coin", false) and not await g.choices.flip(x.a, {"effect": x.atk.name, "purpose": I18n.t("Effect Check")}):
		return
	if d.marks.has("veil"):
		g.fx.number(d.position + Vector3(0, 0.6, 0), I18n.t("Blocked"), Color(0.7, 0.9, 1.0))
		await g.wait(0.3)
		return
	var loose: Array = d.attached + d.charms
	var taken: int = d.max_hp - d.hp
	if d.tool != null:
		loose.append(d.tool)
		# Gear that gave HP takes it away again; the damage stays.
		if str(d.tool.data.get("op", "")) == "hp":
			d.max_hp -= int(d.tool.data.get("n", 0))
	if loose.is_empty():
		return
	d.attached = []
	d.charms = []
	d.tool = null
	g.fx.shockwave(d.position, Color(0.85, 0.9, 1.0), 1.8, 0.5)
	for e: Card in loose:
		e.host = null
		g.journal.note(I18n.t("%s returns from %s to P%d's hand") % [e.data.name, d.data.name, q], d, e)
		await g.moves.into_hand(q, e, false, -1.0)
	d.hp = d.max_hp - taken
	d.refresh_stats()
	g.table.layout_field(q, 0.3)
	g.status.update_status(d)
	g.refresh()
	await g.wait(0.3)


func ai_score(_g: Game, x: Dictionary, op: Dictionary) -> float:
	var d: Card = x.d
	if float(x.est) >= d.hp:
		return 0.0
	var n := float(d.attached.size() + d.charms.size() + (1 if d.tool != null else 0))
	return 7.0 * n * (0.5 if op.get("coin", false) else 1.0)
