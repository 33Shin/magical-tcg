extends Effect
## Discard the top `n` cards of the opponent's deck (the attacker's own with "who":
## "self"). With "n": "discarded" the attacker may first discard any number of the
## Energy cards attached to it (only those of element `elem`, if given), and that many
## cards are discarded from the deck.


func _side(x: Dictionary, op: Dictionary) -> int:
	return int(x.p) if op.get("who", "foe") == "self" else 1 - int(x.p)


## The Energy cards the attacker could discard for "n": "discarded".
func _fuel(x: Dictionary, op: Dictionary) -> Array:
	var a: Card = x.a
	var el: String = op.get("elem", "")
	return a.attached.filter(func(e: Card) -> bool: return el == "" or e.data.elem == el)


func after(g: Game, x: Dictionary, op: Dictionary) -> void:
	var q := _side(x, op)
	if str(op.n) != "discarded":
		await g.moves.mill(q, int(op.n))
		return
	var a: Card = x.a
	var have: int = _fuel(x, op).size()
	if have == 0 or a.hp <= 0:
		return
	# The AI only pays when that empties the deck, which wins it the game.
	var n: int = have if g.P[q].deck.size() <= have else 0
	if g.human(x.p):
		var labels: Array = []
		var icons: Array = []
		for k in have + 1:
			labels.append(str(k))
			icons.append("skip" if k == 0 else "energy")
		n = await g.choices.choose_option(I18n.t("Discard how many crystals?"), labels, icons)
	if n <= 0:
		return
	await g.moves.discard_energy(a, n, op.get("elem", ""), x.p)
	await g.moves.mill(q, n)


func ai_score(g: Game, x: Dictionary, op: Dictionary) -> float:
	if str(op.n) == "discarded":
		var have: int = _fuel(x, op).size()
		return 100.0 if have > 0 and g.P[_side(x, op)].deck.size() <= have else -5.0
	return -3.0 * float(op.n) if op.get("who", "foe") == "self" else 3.0 * float(op.n)
