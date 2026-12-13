extends Effect
## Flip coins and draw `each` cards (1 by default) for every heads. `n` is the number of
## coins: a number, "attached" (one for each Crystal bound to the attacker, of element
## `elem` only if given) or "until" (flip until tails).


func _coins(x: Dictionary, op: Dictionary) -> int:
	var a: Card = x.a
	if str(op.n) == "attached":
		var el: String = op.get("elem", "")
		return a.attached.filter(func(e: Card) -> bool: return el == "" or e.data.elem == el).size()
	return int(op.n) if str(op.n) != "until" else 0


func after(g: Game, x: Dictionary, op: Dictionary) -> void:
	var p: int = x.p
	var heads := 0
	var why := {"effect": x.atk.name, "purpose": I18n.t("Draw Check")}
	if str(op.n) == "until":
		while not g.over and await g.choices.flip(x.a, why):
			heads += 1
	else:
		heads = (await g.choices.flips(_coins(x, op), x.a, why)).count(true)
	var n: int = mini(heads * int(op.get("each", 1)), g.P[p].deck.size())
	if heads > 0:
		g.journal.note(I18n.t("P%d draws %d cards") % [p, n])
	for i in n:
		await g.moves.draw_card(p)


func flips_after(_op: Dictionary) -> bool:
	return true


func ai_score(g: Game, x: Dictionary, op: Dictionary) -> float:
	var coins: float = 1.0 if str(op.n) == "until" else float(_coins(x, op))
	var cards: float = coins * 0.5 * float(op.get("each", 1))
	# Not worth emptying its own deck for.
	if cards >= float(g.P[x.p].deck.size()):
		return -20.0
	return 5.0 * cards
