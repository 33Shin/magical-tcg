extends Effect
## Every creature's ability, on both sides, stops working until the end of the
## opponent's next turn. (GameStatus.silenced() does the work; the end of that turn,
## in GameStatus.expire_marks, lifts it.)


func run(g: Game, p: int, c: Card, _target: Card) -> void:
	g.P[1 - p]["smother"] = true
	g.journal.note(I18n.t("Every Ability stops working until the end of P%d's next turn") % (1 - p), c)
	Sfx.play("mark_seal")
	var col := Color(0.45, 0.35, 0.6)
	for q in 2:
		for u: Card in g.rules.creatures(q):
			if u.data.has("ability"):
				u.flash(col, 0.5)
				g.fx.shockwave(u.position, col, 1.2, 0.45)
	await g.wait(0.6)
	g.refresh()


## Worth it when the opponent's abilities matter more than the player's own.
func ai_wants(g: Game, p: int, _c: Card) -> bool:
	if g.P[1 - p].get("smother", false) or g.P[p].get("smother", false):
		return false
	var count := func(q: int) -> int:
		return g.rules.creatures(q).filter(func(u: Card) -> bool: return not u.data.get("ability", {}).is_empty() and u.cond == "").size()
	return count.call(1 - p) > count.call(p)
