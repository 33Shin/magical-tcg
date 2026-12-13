extends Effect
## Give status `s` to the opposing Active. With "either": true a coin decides: heads the
## opposing Active gets it, tails its owner's own Active does.


func can_use(g: Game, c: Card, _ab: Dictionary) -> bool:
	return g.P[1 - c.owner_id].active != null


## A coin that may land on its owner's own Active is worth tossing only when that Active
## loses little by it: it cannot attack this turn anyway, or already has a condition.
func ai_use(g: Game, c: Card, ab: Dictionary) -> bool:
	var foe: Card = g.P[1 - c.owner_id].active
	if foe == null or foe.cond != "" or foe.data.get("token", false):
		return false
	if not ab.get("either", false):
		return true
	var mine: Card = g.P[c.owner_id].active
	return mine == null or mine.cond != "" or mine.data.get("token", false) or not g.rules.can_attack(c.owner_id)


func use(g: Game, c: Card, ab: Dictionary, _target: Card) -> void:
	var t: Card = g.P[1 - c.owner_id].active
	if ab.get("either", false):
		var heads := await g.choices.flip(c, {"effect": str(ab.get("name", "")), "purpose": GameChoices.purpose_of({"op": "status", "s": ab.s})})
		if not heads:
			t = g.P[c.owner_id].active
	g.status.afflict(t, ab.s)
	await g.wait(0.4)
