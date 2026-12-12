extends Effect
## Whenever an attack would damage this creature, flip a coin: on heads the attack
## does nothing to it.


func before_hit(g: Game, src: Dictionary, x: Dictionary) -> void:
	var host: Card = src.host
	if host == x.d and x.hit and int(x.base) > 0 and await g.choices.flip(host, {"effect": String(src.def.get("name", "")), "purpose": I18n.t("Dodge Check")}):
		x.hit = false
		g.journal.note(I18n.t("%s slips out of the way") % host.data.name)
