extends Effect
## Flip a coin until tails: `each` more damage for every heads. With `draw` the
## attacking player draws that many cards for every heads instead (after the blow).


func power(g: Game, x: Dictionary, op: Dictionary) -> void:
	var heads := 0
	var purpose: String = I18n.t("Draw Check") if op.has("draw") else I18n.t("Damage Multiplier ×%d") % int(op.get("each", 0))
	while heads < 20 and (await g.choices.flips(1, x.a, {"effect": x.atk.name, "purpose": purpose}, [I18n.t("Flip %d") % (heads + 1)]))[0]:
		heads += 1
	x.base += heads * int(op.get("each", 0))
	if op.has("draw"):
		x["draw_heads"] = heads


func after(g: Game, x: Dictionary, op: Dictionary) -> void:
	if not op.has("draw"):
		return
	var n: int = int(x.get("draw_heads", 0)) * int(op.draw)
	for i in n:
		if g.P[int(x.p)].deck.is_empty():
			break
		await g.moves.draw_card(x.p)


func ai_power(_g: Game, x: Dictionary, op: Dictionary) -> void:
	x.base += float(op.get("each", 0))


func ai_score(g: Game, x: Dictionary, op: Dictionary) -> float:
	if not op.has("draw"):
		return 0.0
	return 8.0 if g.P[int(x.p)].deck.size() > 6 else -10.0


func preview(_g: Game, x: Dictionary, op: Dictionary) -> void:
	x.coin = true
	# Heads after heads: there is no most it can do.
	if x.best and int(op.get("each", 0)) > 0:
		x.open = true
