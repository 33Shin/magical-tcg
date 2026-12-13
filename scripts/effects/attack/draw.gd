extends Effect
## The attacking player draws `n` cards. With "may": true it is "up to `n`": a person
## chooses how many (the AI draws them all unless that would empty its deck).


func after(g: Game, x: Dictionary, op: Dictionary) -> void:
	var p: int = x.p
	var n := mini(int(op.n), g.P[p].deck.size())
	if op.get("may", false) and n > 0:
		if g.human(p):
			var labels: Array = []
			var icons: Array = []
			for k in n + 1:
				labels.append(str(k))
				icons.append("skip" if k == 0 else "card")
			n = await g.choices.choose_option(I18n.t("Draw how many cards?"), labels, icons)
		elif n >= g.P[p].deck.size():
			# Never the last card: an empty deck loses at the next draw.
			n = g.P[p].deck.size() - 1
	for i in n:
		await g.moves.draw_card(p)


func ai_score(_g: Game, _x: Dictionary, _op: Dictionary) -> float:
	return 8.0
