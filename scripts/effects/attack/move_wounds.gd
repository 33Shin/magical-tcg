extends Effect
## Every damage counter on the attacker is moved onto the Defender (no Weakness or
## Resistance: counters are moved, not damage done). With "discard": true every
## Energy card attached to the attacker is discarded first.


func after(g: Game, x: Dictionary, op: Dictionary) -> void:
	var a: Card = x.a
	var d: Card = x.d
	if a.hp <= 0:
		return
	if op.get("discard", false) and not a.attached.is_empty():
		await g.moves.discard_energy(a, a.attached.size(), "", int(x.p))
	var n: int = a.max_hp - a.hp
	if n <= 0 or d == null or d.hp <= 0 or not g.rules.creatures(d.owner_id).has(d):
		return
	if d.marks.has("veil"):
		g.fx.number(d.position + Vector3(0, 0.6, 0), I18n.t("Blocked"), Color(0.7, 0.9, 1.0))
		await g.wait(0.3)
		return
	g.journal.note(I18n.t("%s moves %d damage onto %s") % [a.data.name, n, d.data.name], a, d)
	a.hp = a.max_hp
	a.refresh_stats()
	g.journal.log_hurt(a)
	await g.wait(g.fx.projectile(a.position, d.position, DB.col(a.data.elem), 0.35, 1.8, 0.6))
	g.status.deal(d, n)
	await g.wait(0.4)


func ai_power(_g: Game, x: Dictionary, _op: Dictionary) -> void:
	# The counters land like damage, but untouched by Weakness or Resistance.
	var a: Card = x.a
	x.base = float(x.base) + float(a.max_hp - a.hp)
	x["no_wr"] = true


func ai_score(_g: Game, x: Dictionary, op: Dictionary) -> float:
	var a: Card = x.a
	return float(a.max_hp - a.hp) * 0.3 - (10.0 * float(a.attached.size()) if op.get("discard", false) else 0.0)
