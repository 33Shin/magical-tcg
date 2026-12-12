extends Effect
## Whenever an attack would do anything to this creature (damage or any other effect),
## flip a coin: on heads the attack does nothing at all.


func before_hit(g: Game, src: Dictionary, x: Dictionary) -> void:
	var host: Card = src.host
	if host == x.d and x.hit and await g.choices.flip(host, {"effect": String(src.def.get("name", "")), "purpose": I18n.t("Dodge Check")}):
		x.hit = false
		g.journal.note(I18n.t("%s turns to glass and the attack passes through") % host.data.name)
