extends Effect
## When this creature withdraws (not Asleep, Confused or Paralyzed as it does), the
## opponent switches their Active with one of their Benched creatures, chosen by them.


func withdrew(g: Game, src: Dictionary, x: Dictionary) -> void:
	var host: Card = src.host
	var q := 1 - host.owner_id
	if x.c != host or str(x.get("cond", "")) != "" or g.P[q].bench.is_empty() or g.P[q].active == null:
		return
	g.journal.note(I18n.t("%s drags the opposing Vanguard back as it withdraws") % host.data.name, host)
	g.fx.shockwave(g.P[q].active.position, DB.col(host.data.elem), 1.6, 0.5)
	await g.wait(0.3)
	await g.combat.force_switch(q)
