extends Effect
## Flip a coin for each of the opponent's Benched creatures: heads does `n` damage to
## that creature (no Weakness or Resistance). Then the attacker does `recoil` damage to
## itself for each tails.


func after(g: Game, x: Dictionary, op: Dictionary) -> void:
	var a: Card = x.a
	var tails := 0
	# One coin for each of them, all flipped at the same time.
	var bench: Array = g.P[1 - int(x.p)].bench.duplicate()
	var res: Array = await g.choices.flips(bench.size(), a, {"effect": x.atk.name, "purpose": I18n.t("Reserve Damage Check")}, bench.map(func(u: Card) -> String: return u.data.name))
	for i in bench.size():
		var u: Card = bench[i]
		if g.over:
			return
		if res[i]:
			g.journal.note(I18n.t("%s takes %d in the Reserve") % [u.data.name, int(op.n)])
			Sfx.play("bench_hit")
			g.status.bench_hit(u, int(op.n))
			await g.wait(0.3)
		else:
			tails += 1
	var back := int(op.get("recoil", 0)) * tails
	if back > 0 and a.hp > 0:
		g.journal.note(I18n.t("%s does %d damage to itself") % [a.data.name, back])
		Sfx.play("recoil")
		g.status.deal(a, back)
		await g.wait(0.4)


func ai_score(g: Game, x: Dictionary, op: Dictionary) -> float:
	var n: int = g.P[1 - int(x.p)].bench.size()
	return 0.5 * float(n) * (0.5 * float(op.n) - 0.5 * float(op.get("recoil", 0)))


func flips_after(_op: Dictionary) -> bool:
	return true
