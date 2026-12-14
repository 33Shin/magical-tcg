extends Effect
## The players take turns flipping a coin, the one who played the card first, until one
## of them flips tails: that player's Active takes `n` damage (10 if not given; no
## Weakness or Resistance).


func can_play(g: Game, p: int, _c: Card) -> bool:
	return g.P[p].active != null and g.P[1 - p].active != null


func run(g: Game, p: int, c: Card, _target: Card) -> void:
	var n := int(c.data.get("n", 10))
	var who := p
	# A coin comes up tails within a few flips; the cap only guards against a broken coin.
	for i in 64:
		if await g.choices.flip(c, {"p": who, "purpose": I18n.t("Spade Check")}):
			who = 1 - who
			continue
		break
	var a: Card = g.P[who].active
	if a == null:
		return
	g.journal.note(I18n.t("P%d flips tails: %s takes %d damage") % [who, a.data.name, n], a, c)
	await g.wait(g.fx.projectile(c.position, a.position, Color(0.75, 0.62, 0.45), 0.4, 2.2, 0.8, false))
	g.fx.impact(a.position, Color(0.75, 0.62, 0.45), 1.2)
	Sfx.play("spell_hit")
	g.table.shake(0.4)
	g.status.deal(a, n)
	await g.wait(0.4)


## The player who starts takes the damage two times in three, so it is worth it only
## when the 10 can knock out the opposing Active, or bring it within reach of an attack
## this turn, and the own Active can spare it.
func ai_wants(g: Game, p: int, c: Card) -> bool:
	var mine: Card = g.P[p].active
	var foe: Card = g.P[1 - p].active
	if mine == null or foe == null:
		return false
	var n := int(c.data.get("n", 10))
	if mine.hp <= n:
		return false
	if foe.hp <= n:
		return true
	var reach := g.ai.reach(p, foe)
	return reach < foe.hp and reach >= foe.hp - n and mine.hp > 2 * n and g.rules.can_attack(p)
