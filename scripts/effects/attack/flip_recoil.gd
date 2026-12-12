extends Effect
## Flip a coin. If tails, the attacker does `n` damage to itself.


func after(g: Game, x: Dictionary, op: Dictionary) -> void:
	var a: Card = x.a
	if a.hp > 0 and not await g.choices.flip(a, {"effect": x.atk.name, "purpose": I18n.t("Recoil Check")}):
		g.journal.note(I18n.t("%s hurts itself for %d") % [a.data.name, int(op.n)])
		Sfx.play("recoil")
		g.status.deal(a, int(op.n))
		await g.wait(0.3)


func ai_score(_g: Game, _x: Dictionary, op: Dictionary) -> float:
	return -0.25 * float(op.n)


func flips_after(_op: Dictionary) -> bool:
	return true
