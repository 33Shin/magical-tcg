extends Effect
## If an attack damages the attacker during the opponent's next turn (even one that
## defeats it), the attacker hits the creature that did it for the same damage, with no
## Weakness or Resistance (the mark "reflect"; GameCombat.attack does the work).


func after(g: Game, x: Dictionary, _op: Dictionary) -> void:
	var a: Card = x.a
	if a.hp <= 0:
		return
	g.status.mark(a, "reflect")
	g.journal.note(I18n.t("%s will strike back at any attack until the end of the next turn") % a.data.name, a)
	g.fx.number(a.position + Vector3(0, 0.6, 0), I18n.t("Mirrored"), Color(0.75, 0.9, 1.0))
	await g.wait(0.3)


func ai_score(g: Game, x: Dictionary, _op: Dictionary) -> float:
	var d: Card = x.d
	if d == null:
		return 0.0
	# The opponent's likely blow, sent back at their Vanguard.
	var back := g.ai.reach(1 - int(x.p), x.a)
	return 40.0 if back >= float(d.hp) else 0.3 * back
