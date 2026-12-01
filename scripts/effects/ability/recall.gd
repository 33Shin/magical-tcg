extends Effect
## Return this creature to its owner's hand; every other card on it is discarded.
## Cannot be used by the owner's last creature in play, nor, with "not_fresh": true, on
## the turn the creature came into play.


func can_use(g: Game, c: Card, ab: Dictionary) -> bool:
	if ab.get("not_fresh", false) and c.fresh:
		return false
	return g.rules.creatures(c.owner_id).size() > 1


func ai_use(_g: Game, c: Card, _ab: Dictionary) -> bool:
	return c.hp <= 20 and c.hp < c.max_hp


func use(g: Game, c: Card, _ab: Dictionary, _target: Card) -> void:
	await g.moves.scoop(c)
