extends Effect
## During the opponent's next turn, the Defender cannot use one of its attacks: the one
## that does the most damage, or with "choose": true one the attacker chooses.


func after(g: Game, x: Dictionary, op: Dictionary) -> void:
	var d: Card = x.d
	var atks := g.rules.attacks_of(d)
	if d.hp <= 0 or atks.is_empty() or d.marks.has("veil"):
		return
	var top := 0
	for i in atks.size():
		if int(atks[i].dmg) > int(atks[top].dmg):
			top = i
	if op.get("choose", false) and g.human(x.p) and atks.size() > 1:
		top = await g.choices.choose_option(I18n.t("Lock which attack?"), atks.map(func(k: Dictionary) -> String: return "%s    %d" % [k.name, int(k.dmg)]),
				atks.map(func(_k: Dictionary) -> String: return "attack"))
	g.status.mark(d, "seal", top)
	g.journal.note(I18n.t("%s cannot use %s next turn") % [d.data.name, atks[top].name])
	g.fx.number(d.position + Vector3(0, 0.6, 0), I18n.t("%s locked") % atks[top].name, Color(0.8, 0.8, 0.9))
	await g.wait(0.4)


func ai_score(_g: Game, _x: Dictionary, _op: Dictionary) -> float:
	return 10.0
