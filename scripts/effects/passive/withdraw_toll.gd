extends Effect
## Whenever the opposing Active withdraws, the opponent flips a coin: on tails the
## creature that withdrew takes `n` damage (20 if not given; no Weakness or Resistance).


func withdrew(g: Game, src: Dictionary, x: Dictionary) -> void:
	var host: Card = src.host
	var u: Card = x.c
	if int(x.p) == host.owner_id or u == null or u.hp <= 0:
		return
	var n := int(src.def.get("n", 20))
	if await g.choices.flip(u, {"effect": str(src.def.get("name", "")), "purpose": I18n.t("Effect Check")}):
		return
	g.journal.note(I18n.t("%s takes %d as it withdraws") % [u.data.name, n], u)
	g.fx.impact(u.position, DB.col(host.data.elem), 0.8)
	Sfx.play("bench_hit")
	g.status.deal(u, n)
	await g.wait(0.3)
