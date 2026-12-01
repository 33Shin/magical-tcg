extends Effect
## Switch your Active with one of your Benched creatures.


func aim() -> String:
	return "bench"


func run(g: Game, p: int, _c: Card, target: Card) -> void:
	await g.combat.swap_active(p, target)


func ai_wants(g: Game, p: int, _c: Card) -> bool:
	var a: Card = g.P[p].active
	var b := g.combat.best_bench(p)
	return a != null and (g.rules.blocked(a) or not g.rules.can_pay(a)) and b != null and g.rules.can_pay(b)


func ai_target(g: Game, p: int, _c: Card, _opts: Array) -> Card:
	return g.combat.best_bench(p)
