extends Effect
## The attacker starts afresh: with "discard": true every Energy card attached to it is
## discarded first; then all its damage is removed, all its marks go, and it is no
## longer under the Special Conditions listed in `cure` (all of them if not given).


func after(g: Game, x: Dictionary, op: Dictionary) -> void:
	var a: Card = x.a
	if a.hp <= 0 or not g.rules.creatures(int(x.p)).has(a):
		return
	if op.get("discard", false) and not a.attached.is_empty():
		await g.moves.discard_energy(a, a.attached.size(), "", int(x.p))
	g.status.heal(a, a.max_hp)
	a.marks = {}
	var cure: Array = op.get("cure", ["poison", "burn", "asleep", "paralyzed", "confused"])
	if cure.has("poison"):
		a.poison = false
		a.poison_n = 10
	if cure.has("burn"):
		a.burn = false
	if cure.has(a.cond):
		a.cond = ""
	g.status.update_status(a)
	g.table.reface(a)
	g.journal.note(I18n.t("%s is made whole") % a.data.name, a)
	g.fx.shockwave(a.position, Color(0.85, 0.95, 1.0), 1.8, 0.5)
	await g.wait(0.4)


func ai_score(_g: Game, x: Dictionary, op: Dictionary) -> float:
	var a: Card = x.a
	var hurt := float(a.max_hp - a.hp)
	var cost := 12.0 * float(a.attached.size()) if op.get("discard", false) else 0.0
	return hurt * 0.8 - cost - 10.0
