extends Effect
## Look at the opponent's hand: `n` more damage for each card of kind `what` in it
## (Tactics by default).


func _count(g: Game, x: Dictionary, op: Dictionary) -> int:
	var what: String = op.get("what", "tactic")
	return g.P[1 - int(x.p)].hand.filter(func(h: Card) -> bool: return DB.matches(h.data, what)).size()


func power(g: Game, x: Dictionary, op: Dictionary) -> void:
	var q: int = 1 - int(x.p)
	var what: String = op.get("what", "tactic")
	# The person attacking sees the hand, the cards counted marked.
	if x.p == 0:
		await g.choices.show_hand(q, func(h: Card) -> bool: return DB.matches(h.data, what), I18n.t("Counted"))
	var k := _count(g, x, op)
	g.journal.note(I18n.t("%s finds %d in P%d's hand") % [(x.a as Card).data.name, k, q])
	x.base = int(x.base) + int(op.n) * k


func ai_power(g: Game, x: Dictionary, op: Dictionary) -> void:
	# The AI does not peek: about a third of a hand is Tactics.
	x.base = float(x.base) + float(op.n) * float(g.P[1 - int(x.p)].hand.size()) * 0.35


func preview(g: Game, x: Dictionary, op: Dictionary) -> void:
	# The hand is hidden until the attack looks at it: anything from none to all of it.
	x.vary = true
	if x.best:
		x.base = int(x.base) + int(op.n) * g.P[1 - int(x.p)].hand.size()
