extends Effect
## The attacker switches with one of its owner's Benched creatures: one its owner
## chooses, or one picked at random with "random": true. With "may": true its owner may
## leave it where it is (a person is asked; the AI switches out a creature that would
## be knocked out next turn, or one badly hurt, for a healthier one).


func after(g: Game, x: Dictionary, op: Dictionary) -> void:
	var a: Card = x.a
	var p: int = x.p
	if a.hp <= 0:
		return
	if op.get("may", false) and not g.P[p].bench.is_empty() and g.P[p].active == a:
		if g.human(p):
			var labels := [I18n.t("Switch with a Reserve creature"), I18n.t("Stay in the Vanguard")]
			if await g.choices.choose_option(I18n.t("Switch %s?") % a.data.name, labels, ["switch", "skip"]) != 0:
				return
		elif not _ai_wants(g, p, a):
			return
	if not op.get("random", false):
		await g.combat.force_switch(p)
	elif g.P[p].active != null and not g.P[p].bench.is_empty():
		await g.combat.swap_active(p, g.rules.any_of(g.P[p].bench))


func _ai_wants(g: Game, p: int, a: Card) -> bool:
	var b: Card = g.combat.best_bench(p)
	if b == null or b.hp <= a.hp:
		return false
	return g.ai.reach(1 - p, a) >= a.hp or a.hp * 2 < a.max_hp


func ai_score(g: Game, x: Dictionary, op: Dictionary) -> float:
	if not op.get("may", false):
		return 0.0
	var a: Card = x.a
	return 8.0 if _ai_wants(g, int(x.p), a) else 0.0
