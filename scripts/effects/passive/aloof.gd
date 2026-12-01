extends Effect
## Attacks of evolved creatures do no damage to this creature. With "all": true they
## do nothing to it at all: no damage and no other effect.


func before_hit(g: Game, src: Dictionary, x: Dictionary) -> void:
	var host: Card = src.host
	var a: Card = x.a
	if src.def.get("all", false) and host == x.d and x.hit and not a.under.is_empty():
		x.hit = false
		g.journal.note(I18n.t("%s is warded against %s") % [host.data.name, a.data.name])
		g.fx.number(host.position + Vector3(0, 0.6, 0), I18n.t("Warded"), Color(0.8, 0.9, 1.0))


func damage_taken(_g: Game, src: Dictionary, x: Dictionary) -> void:
	var a: Card = x.a
	if src.host == x.d and not a.under.is_empty():
		x.n = 0
