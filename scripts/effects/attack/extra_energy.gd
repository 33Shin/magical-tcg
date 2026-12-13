extends Effect
## `n` more damage for each Energy attached to the attacker beyond the attack's cost,
## for at most `max` extra Energy. With `elem` only Energy of that element counts.
## With "to": "bench" that damage is not added to the attack: it goes onto the
## opponent's Benched creatures instead, `n` at a time, spread as the attacker chooses
## (no Weakness or Resistance).


func power(g: Game, x: Dictionary, op: Dictionary) -> void:
	var k := _extra(g, x, op)
	if op.get("to", "") == "bench":
		x["extra"] = k
	else:
		x.base += int(op.n) * k


func after(g: Game, x: Dictionary, op: Dictionary) -> void:
	if op.get("to", "") == "bench":
		await Effects.of("attack", "discard_for_damage").call("spread", g, x, int(x.get("extra", 0)), int(op.n), "bench")


## How many extra Energy count, at most `max`.
func _extra(g: Game, x: Dictionary, op: Dictionary) -> int:
	var a: Card = x.a
	var cost: Array = x.atk.cost
	var pool := g.rules.energy_pool(a)
	var extra: int = pool.size() - cost.size()
	if op.has("elem"):
		# Energy of other elements pays the rest of the cost first.
		var mine: int = pool.count(op.elem)
		var owed: int = cost.count(op.elem)
		var rest: int = maxi((cost.size() - owed) - (pool.size() - mine), 0)
		extra = mine - owed - rest
	return clampi(extra, 0, int(op.get("max", 99)))


func ai_power(g: Game, x: Dictionary, op: Dictionary) -> void:
	if op.get("to", "") != "bench":
		x.base += int(op.n) * _extra(g, x, op)


func ai_score(g: Game, x: Dictionary, op: Dictionary) -> float:
	if op.get("to", "") != "bench" or g.P[1 - int(x.p)].bench.is_empty():
		return 0.0
	var hit: int = int(op.n) * _extra(g, x, op)
	var kos: bool = g.P[1 - int(x.p)].bench.any(func(u: Card) -> bool: return u.hp <= hit)
	return 0.5 * float(hit) + (40.0 if kos and hit > 0 else 0.0)


func preview(g: Game, x: Dictionary, op: Dictionary) -> void:
	if op.get("to", "") != "bench":
		x.base += int(op.n) * _extra(g, x, op)
