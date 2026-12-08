extends Effect
## Take the top Evolution card off an evolved creature in play (either player's; give
## the card "aim": "evolved" for your own only) and put it into its owner's hand (the
## discard pile with "to": "grave"). With "rank": "choose" the player may take every
## Evolution card off a twice-evolved creature instead of only the top one.


func aim() -> String:
	return "any_evolved"


func hostile() -> bool:
	return true


func run(g: Game, p: int, c: Card, target: Card) -> void:
	await g.wait(g.fx.projectile(c.position, target.position, DB.col(c.data.elem), 0.4, 2.2, 0.8))
	var n := 1
	if c.data.get("rank", "") == "choose" and target.under.size() > 1 and g.human(p):
		var k: int = await g.choices.choose_option(I18n.t("Take off which cards?"), [I18n.t("The top Ascension card only"), I18n.t("Every Ascension card")], ["card", "cards"])
		n = target.under.size() if k == 1 else 1
	var to: String = c.data.get("to", "hand")
	for i in n:
		if target.under.is_empty():
			break
		target = await g.moves.devolve(target, to)


## The AI uses it against the opponent's evolved creatures, never on its own.
func ai_wants(g: Game, p: int, c: Card) -> bool:
	if c.data.get("aim", "") == "evolved":
		return false
	return not g.rules.aim_targets(p, "foe_evolved").is_empty()


func ai_target(g: Game, p: int, _c: Card, opts: Array) -> Card:
	var foe: Card = g.P[1 - p].active
	if opts.has(foe):
		return foe
	for u: Card in opts:
		if u.owner_id != p:
			return u
	return opts[0]
