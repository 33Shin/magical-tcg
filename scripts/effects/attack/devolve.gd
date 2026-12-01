extends Effect
## If the Defender is evolved, its top Evolution card returns to its owner's hand. With
## "who": "any" the attacker chooses any evolved creature in play, either player's.


func after(g: Game, x: Dictionary, op: Dictionary) -> void:
	var p: int = x.p
	var t: Card = x.d
	if op.get("who", "foe") == "any":
		var opts: Array = g.rules.aim_targets(p, "any_evolved").filter(func(u: Card) -> bool:
			return u.hp > 0 and (u.owner_id == p or not u.marks.has("veil")))
		t = null
		for u: Card in opts:
			if u.owner_id != p and (t == null or u == x.d):
				t = u
		if g.human(p) and not opts.is_empty():
			t = await g.choices.pick_target(x.a, opts)
		if t == null:
			return
	if t.hp > 0 and not t.under.is_empty() and (t.owner_id == p or not t.marks.has("veil")):
		var now: Card = await g.moves.devolve(t)
		if t == x.d:
			x.d = now
		elif t == x.a:
			x.a = now


func ai_score(g: Game, x: Dictionary, op: Dictionary) -> float:
	var d: Card = x.d
	if op.get("who", "foe") == "any":
		return 30.0 if not g.rules.aim_targets(x.p, "foe_evolved").is_empty() else 0.0
	return 30.0 if not d.under.is_empty() else 0.0
