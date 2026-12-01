extends Effect
## Does a random amount of damage (0 to `max`, 40 by default, in tens) and then, half
## the time, gives the Defender a Special Condition picked at random.


func power(g: Game, x: Dictionary, op: Dictionary) -> void:
	x.base = int(x.base) + 10 * g.rng.randi_range(0, int(op.get("max", 40)) / 10)


func after(g: Game, x: Dictionary, _op: Dictionary) -> void:
	var d: Card = x.d
	if d != null and d.hp > 0 and g.rng.randf() < 0.5:
		g.status.afflict(d, g.rules.any_of(["poison", "burn", "asleep", "paralyzed", "confused"]))
		await g.wait(0.3)


func ai_power(_g: Game, x: Dictionary, op: Dictionary) -> void:
	x.base = float(x.base) + 0.5 * float(op.get("max", 40))


func ai_score(_g: Game, _x: Dictionary, _op: Dictionary) -> float:
	return 5.0


func preview(_g: Game, x: Dictionary, op: Dictionary) -> void:
	# Rolled when the attack is used: anything from nothing to `max` more.
	x.vary = true
	if x.best:
		x.base = int(x.base) + int(op.get("max", 40))
