extends Effect
## During the opponent's next turn, the Defender must flip a coin to attack: on tails
## the attack does nothing.


func after(g: Game, x: Dictionary, _op: Dictionary) -> void:
	var d: Card = x.d
	if d.hp > 0 and not d.marks.has("veil"):
		g.status.mark(d, "blind", 1)
		d.flash(Color(0.6, 0.6, 0.7), 0.5)
		await g.wait(0.3)


func ai_score(_g: Game, _x: Dictionary, _op: Dictionary) -> float:
	return 12.0
