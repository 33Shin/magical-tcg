extends Effect
## Return one of your creatures to your hand: its Basic card comes back, every other
## card on it is discarded. With "to": "deck" the creature and everything on it are
## shuffled into the deck instead. `aim` "bench" limits it to Benched creatures.


func aim() -> String:
	return "own"


func can_play(g: Game, p: int, c: Card) -> bool:
	return g.rules.creatures(p).size() > 1 and not g.rules.targets_for(p, c).is_empty()


func run(g: Game, _p: int, c: Card, target: Card) -> void:
	await g.moves.scoop(target, c.data.get("to", "hand"))


func ai_wants(g: Game, p: int, _c: Card) -> bool:
	return g.rules.creatures(p).any(func(u: Card) -> bool: return u.hp <= 20 and u.hp < u.max_hp)


func ai_target(_g: Game, _p: int, _c: Card, opts: Array) -> Card:
	var best: Card = opts[0]
	for u: Card in opts:
		if u.hp < best.hp:
			best = u
	return best
