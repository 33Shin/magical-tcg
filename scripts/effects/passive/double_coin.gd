extends Effect
## Whenever an attack by one of its owner's creatures whose name contains `named` (any of
## them, if not given) is about to do damage, flip a coin. If heads, flip another: heads
## the attack does `hi` more damage (20 if not given), tails `lo` more (10 if not given).
## However many creatures have it in play, only one works for an attack.


func before_hit(g: Game, src: Dictionary, x: Dictionary) -> void:
	var host: Card = src.host
	var a: Card = x.a
	var def: Dictionary = src.def
	if a.owner_id != host.owner_id or not x.hit or int(x.base) <= 0 or x.get("double_coin", false):
		return
	if def.has("named") and not DB.species_of(a.data).contains(str(def.named)):
		return
	x["double_coin"] = true
	var why := {"effect": str(def.get("name", "")), "purpose": I18n.t("Damage Bonus"), "p": host.owner_id}
	if not await g.choices.flip(host, why):
		return
	var more := int(def.get("hi", 20)) if await g.choices.flip(host, why) else int(def.get("lo", 10))
	x.base = int(x.base) + more
	g.journal.note(I18n.t("%s adds %d damage to the attack") % [host.data.name, more], host)
	g.fx.number(a.position + Vector3(0, 0.6, 0), "+%d" % more, DB.col(host.data.elem).lightened(0.4))
