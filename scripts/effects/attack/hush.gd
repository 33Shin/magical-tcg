extends Effect
## The Defender's ability stops working until the end of the opponent's next turn. With
## "target": true it is the creature an earlier step hit instead (x.target, set by
## `snipe`). (The mark "hush"; GameStatus.silenced() does the work.)


func _who(x: Dictionary, op: Dictionary) -> Card:
	var t: Variant = x.get("target", null) if op.get("target", false) else x.d
	if t == null or not is_instance_valid(t):
		return null
	return t as Card


func after(g: Game, x: Dictionary, op: Dictionary) -> void:
	var t := _who(x, op)
	if t == null or t.hp <= 0 or t.zone == "grave" or t.marks.has("veil"):
		return
	if t.data.get("ability", {}).is_empty():
		return
	g.status.mark(t, "hush")
	g.journal.note(I18n.t("%s's ability stops working") % t.data.name, t)
	g.fx.number(t.position + Vector3(0, 0.6, 0), I18n.t("Ability sealed"), Color(0.75, 0.7, 0.95))
	await g.wait(0.35)


func ai_score(g: Game, x: Dictionary, _op: Dictionary) -> float:
	# Worth more the more of the opponent's creatures have an ability to lose.
	var n := g.rules.creatures(1 - int(x.p)).filter(func(u: Card) -> bool: return not u.data.get("ability", {}).is_empty()).size()
	return 6.0 * float(mini(n, 1))
