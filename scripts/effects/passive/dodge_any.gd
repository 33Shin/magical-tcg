extends Effect
## Whenever an attack would do anything to this creature (damage or any other effect),
## flip a coin: on heads the attack does nothing at all.


func before_hit(g: Game, src: Dictionary, x: Dictionary) -> void:
	var host: Card = src.host
	if host == x.d and x.hit and await g.flip(host):
		x.hit = false
		g.note(I18n.t("%s turns to glass and the attack passes through") % host.data.name)
