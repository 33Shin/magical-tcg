extends Effect
## Look at the top `n` cards of your deck (the opponent's with "who": "foe"; whichever
## the attacker chooses with "who": "choose") and put them back in any order.


func after(g: Game, x: Dictionary, op: Dictionary) -> void:
	var p: int = x.p
	var who: String = op.get("who", "own")
	var q: int = 1 - p if who == "foe" else p
	if who == "choose" and g.human(p):
		var k: int = await g.choices.choose_option(I18n.t("Look at which deck?"), [I18n.t("Your deck"), I18n.t("The opponent's deck")], ["deck", "deck"])
		q = 1 - p if k == 1 else p
	await g.moves.scry(p, q, int(op.n))


func ai_score(_g: Game, _x: Dictionary, _op: Dictionary) -> float:
	return 5.0
