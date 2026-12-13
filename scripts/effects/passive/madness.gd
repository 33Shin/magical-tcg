extends Effect
## While this creature is Confused, the damage it does is `n` more (30 if not given),
## also the damage it does to itself for being Confused. Give the ability
## "any_cond": true, or being Confused would switch it off.


func attack_bonus(_g: Game, src: Dictionary, x: Dictionary) -> void:
	var host: Card = src.host
	if x.a == host and host.cond == "confused":
		x.n += int(src.def.get("n", 30))


func confused_hit(g: Game, src: Dictionary, x: Dictionary) -> void:
	var host: Card = src.host
	if x.a == host and host.cond == "confused":
		x.n += int(src.def.get("n", 30))
		g.journal.note(I18n.t("%s rages in its confusion") % host.data.name, host)
