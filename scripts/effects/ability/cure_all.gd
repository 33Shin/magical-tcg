extends Effect
## Remove every Special Condition from your creatures; from the opponent's as well with
## "who": "all", from the two Active creatures only with "who": "active".


## The creatures with a Special Condition that player `p` using it would clear.
func sick(g: Game, p: int, who: String) -> Array:
	var all: Array = []
	if who == "active":
		all = [g.P[0].active, g.P[1].active].filter(func(u: Card) -> bool: return u != null)
	else:
		all = g.rules.creatures(p)
		if who == "all":
			all.append_array(g.rules.creatures(1 - p))
	return all.filter(func(u: Card) -> bool: return not g.status.status_list(u).is_empty())


func can_use(g: Game, c: Card, ab: Dictionary) -> bool:
	return not sick(g, c.owner_id, ab.get("who", "own")).is_empty()


func ai_use(g: Game, c: Card, ab: Dictionary) -> bool:
	var list := sick(g, c.owner_id, ab.get("who", "own"))
	var mine: int = list.filter(func(u: Card) -> bool: return u.owner_id == c.owner_id).size()
	return mine > 0 and mine * 2 >= list.size()


func use(g: Game, c: Card, ab: Dictionary, _target: Card) -> void:
	await clear(g, c, ab.get("who", "own"))


## Do it, on behalf of creature `c`. The attack step of the same name uses it too.
func clear(g: Game, c: Card, who: String) -> void:
	for u: Card in sick(g, c.owner_id, who):
		g.status.cure(u)
		Sfx.play("cure")
		u.flash(Color(0.7, 1.0, 0.8), 0.5)
	g.journal.note(I18n.t("%s clears all Afflictions") % c.data.name)
	await g.wait(0.4)
