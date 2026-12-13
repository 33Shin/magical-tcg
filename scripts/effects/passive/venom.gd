extends Effect
## When an opponent's attack damages this creature (even if it knocks it out), the
## attacker gets status `s` (Poisoned if not given).


func after_hit(g: Game, src: Dictionary, x: Dictionary) -> void:
	var a: Card = x.a
	if src.host != x.d or a.owner_id == src.host.owner_id or a.hp <= 0:
		return
	var s := str(src.def.get("s", "poison"))
	if (s == "poison" and a.poison) or (s == "burn" and a.burn) or a.cond == s:
		return
	await g.wait(0.2)
	g.journal.note(I18n.t("%s strikes back at %s") % [src.host.data.name, a.data.name], src.host, a)
	g.status.afflict(a, s)
	await g.wait(0.3)
