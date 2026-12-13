extends Effect
## During the opponent's next turn, whenever an attack would damage the attacker, a
## coin is flipped: on heads that damage is prevented (anything else the attack does
## still happens). A mark, "dodge"; GameCombat.attack() flips for it.


func after(g: Game, x: Dictionary, _op: Dictionary) -> void:
	var a: Card = x.a
	if a.hp <= 0:
		return
	a.marks["dodge"] = {"n": 1, "ends": 1 - g.turn_p, "skip": 0, "name": str(x.atk.name)}
	Sfx.play("mark_veil")
	g.status.update_status(a)
	g.fx.shockwave(a.position, Color(0.85, 0.95, 1.0), 1.6, 0.5)
	await g.wait(0.3)


func ai_score(_g: Game, _x: Dictionary, _op: Dictionary) -> float:
	return 8.0
