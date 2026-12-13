extends Effect
## Heal `n` damage from the attacker (all of it with "all": true). With "if_dealt": true
## only if the attack did damage to the Defender. With "may": true a person is asked
## whether to heal. With `cure` it also loses those Special Conditions (a list, e.g.
## ["poison", "confused", "paralyzed"]; true for all of them).


func after(g: Game, x: Dictionary, op: Dictionary) -> void:
	if op.get("if_dealt", false) and int(x.dmg) <= 0:
		return
	var a: Card = x.a
	if op.get("may", false) and g.human(x.p):
		if a.hp >= a.max_hp or a.hp <= 0:
			return
		if await g.choices.choose_option(I18n.t("Remove damage from %s?") % a.data.name, [I18n.t("Remove %d damage") % int(op.n), I18n.t("Leave it")], ["heal", "skip"]) != 0:
			return
	g.status.heal(a, a.max_hp if op.get("all", false) else int(op.n))
	if op.has("cure") and a.hp > 0:
		var gone: Array = op.cure if op.cure is Array else ["poison", "burn", "asleep", "paralyzed", "confused"]
		if gone.has("poison"):
			a.poison = false
			a.poison_n = 10
		if gone.has("burn"):
			a.burn = false
		if gone.has(a.cond):
			a.cond = ""
		g.status.update_status(a)
	await g.wait(0.3)


func ai_score(_g: Game, x: Dictionary, op: Dictionary) -> float:
	var a: Card = x.a
	if op.get("if_dealt", false) and float(x.est) <= 0.0:
		return 0.0
	var n: float = float(a.max_hp) if op.get("all", false) else float(op.n)
	return minf(n, float(a.max_hp - a.hp)) * 0.6
