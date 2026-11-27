extends Effect
## Does the damage the last attack did to the attacker during the opponent's last
## turn. Fails if it took none.


func power(_g: Game, x: Dictionary, _op: Dictionary) -> void:
	var a: Card = x.a
	if a.last_hit <= 0:
		x.hit = false
	else:
		x.base = a.last_hit
		x.pierce = true


func ai_power(_g: Game, x: Dictionary, _op: Dictionary) -> void:
	var a: Card = x.a
	x.base = float(a.last_hit)
	x.pierce = true
