extends Effect
## One of the opponent's creatures, and every card bound to it, is shuffled into their
## deck: their Active (the Defender), or with "which": "random" any of their creatures
## picked at random. If that was their Active they bring up a new one, as after a Knock
## Out, but no Sigil is taken. With "needs_bench": true the attack cannot be used while
## the opponent has no Benched creature. (Give the step "flip": "heads" to make it
## depend on a coin.)


func usable(g: Game, p: int, _a: Card, op: Dictionary) -> bool:
	return not op.get("needs_bench", false) or not g.P[1 - p].bench.is_empty()


func after(g: Game, x: Dictionary, op: Dictionary) -> void:
	var q: int = 1 - int(x.p)
	if g.over:
		return
	var t: Card = x.d
	if op.get("which", "active") == "random":
		var all: Array = g.rules.creatures(q).filter(func(u: Card) -> bool: return u.hp > 0)
		if all.is_empty():
			return
		t = g.rules.any_of(all)
	if t == null or t.hp <= 0 or not g.rules.creatures(q).has(t):
		return
	# Nothing an attack does reaches an untouchable creature.
	if t.marks.has("veil"):
		g.fx.number(t.position + Vector3(0, 0.6, 0), I18n.t("Blocked"), Color(0.7, 0.9, 1.0))
		await g.wait(0.3)
		return
	g.journal.note(I18n.t("%s is shuffled into P%d's deck") % [t.data.name, q], t)
	g.fx.shockwave(t.position, Color(0.55, 0.45, 0.8), 2.0, 0.5)
	var was_d: bool = t == x.d
	await g.moves.scoop(t, "deck")
	# The card is gone (freed): what the attack reads of the Defender afterwards is the
	# new one's.
	if was_d:
		x.d = g.P[q].active if g.P[q].active != null else x.a
	if g.rules.creatures(q).is_empty() and not g.over:
		g.end_game(1 - q, I18n.t("The opponent has no creatures left in play.") if q == 1 else I18n.t("You have no creatures left in play."))


func ai_score(g: Game, x: Dictionary, op: Dictionary) -> float:
	var q: int = 1 - int(x.p)
	var all: Array = g.rules.creatures(q)
	if all.is_empty():
		return 0.0
	var worth := func(u: Card) -> float: return 10.0 + 6.0 * float(u.attached.size() + u.under.size()) + 0.2 * float(u.hp)
	if op.get("which", "active") == "random":
		var sum := 0.0
		for u: Card in all:
			sum += worth.call(u)
		return sum / float(all.size()) * (0.5 if op.has("flip") else 1.0)
	var d: Card = x.d
	if float(x.est) >= d.hp:
		return 0.0
	return worth.call(d) * (0.5 if op.has("flip") else 1.0)
