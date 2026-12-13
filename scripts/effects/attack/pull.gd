extends Effect
## The attacker chooses one of the opponent's Benched creatures; it becomes their
## Active. With "before": true the switch happens before the damage, and the damage is
## done to the new Active. With "may": true the attacker may leave it (a person is
## asked; the AI pulls when that defeats something or brings out a weaker creature).
## With "needs_bench": true the attack cannot be used while the opponent has no Benched
## creature.


func usable(g: Game, p: int, _a: Card, op: Dictionary) -> bool:
	return not op.get("needs_bench", false) or not g.P[1 - p].bench.is_empty()


func power(g: Game, x: Dictionary, op: Dictionary) -> void:
	if op.get("before", false):
		await _pull(g, x, op)


func after(g: Game, x: Dictionary, op: Dictionary) -> void:
	if not op.get("before", false):
		await _pull(g, x, op)


func _pull(g: Game, x: Dictionary, op: Dictionary) -> void:
	var foe: int = 1 - int(x.p)
	var bench: Array = g.P[foe].bench
	var d: Card = x.d
	if bench.is_empty() or d.hp <= 0 or g.P[foe].active != d or d.marks.has("veil"):
		return
	var t: Card = _ai_pick(g, x, op)
	if g.human(x.p):
		if op.get("may", false):
			var labels := [I18n.t("Switch in a Reserve creature"), I18n.t("Leave the Vanguard")]
			if await g.choices.choose_option(I18n.t("Switch the opposing Vanguard?"), labels, ["switch", "skip"]) != 0:
				return
		t = bench[0]
		if bench.size() > 1:
			var pick := await g.choices.pick_target(x.a, bench.duplicate())
			if pick != null:
				t = pick
	elif t == null:
		return
	await g.combat.swap_active(foe, t)
	if op.get("before", false):
		x.d = t


## The Benched creature the AI pulls out, or null if it would rather not (only when
## the pull is a "may"): one the attack defeats there, otherwise the one with least HP.
func _ai_pick(g: Game, x: Dictionary, op: Dictionary) -> Card:
	var bench: Array = g.P[1 - int(x.p)].bench
	if bench.is_empty():
		return null
	var a: Card = x.a
	var d: Card = x.d
	var t: Card = bench[0]
	for u: Card in bench:
		if u.hp < t.hp:
			t = u
	if not op.get("before", false):
		return t
	var hit := func(u: Card) -> int: return int(g.combat.calc_damage(a, u, int(x.atk.dmg))[0])
	var kos := bench.filter(func(u: Card) -> bool: return hit.call(u) >= u.hp)
	if not kos.is_empty():
		t = kos[0]
		for u: Card in kos:
			if int(u.data.get("prize", 1)) > int(t.data.get("prize", 1)):
				t = u
		return t
	if not op.get("may", false):
		return t
	# Pull only when the Vanguard would not fall anyway and the new one is weaker.
	if hit.call(d) >= d.hp or t.hp >= d.hp:
		return null
	return t


func ai_power(g: Game, x: Dictionary, op: Dictionary) -> void:
	if not op.get("before", false):
		return
	var t: Card = _ai_pick(g, x, op)
	if t != null and int(g.combat.calc_damage(x.a, t, int(x.base))[0]) >= t.hp:
		# The damage is done to a creature it defeats: worth as much as a Knock Out.
		var d: Card = x.d
		x.base = maxf(float(x.base), float(d.hp + 20))


func ai_score(g: Game, x: Dictionary, _op: Dictionary) -> float:
	return 6.0 if not g.P[1 - int(x.p)].bench.is_empty() else 0.0
