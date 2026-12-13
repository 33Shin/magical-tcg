extends Effect
## If the Defender is evolved, its top Evolution card returns to its owner's hand. With
## "who": "any" the attacker chooses any evolved creature in play, either player's;
## with "who": "self" it is the attacker. With "all": true every Evolution card comes
## off, down to the Basic; with "to": "grave" they are discarded instead.


func after(g: Game, x: Dictionary, op: Dictionary) -> void:
	var p: int = x.p
	var t: Card = x.d
	if op.get("who", "foe") == "self":
		var me: Card = x.a
		while me.hp > 0 and not me.under.is_empty():
			me = await g.moves.devolve(me, op.get("to", "hand"))
			x.a = me
			if not op.get("all", false):
				break
		return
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
	while t.hp > 0 and not t.under.is_empty() and (t.owner_id == p or not t.marks.has("veil")):
		var now: Card = await g.moves.devolve(t, op.get("to", "hand"))
		if t == x.d:
			x.d = now
		elif t == x.a:
			x.a = now
		t = now
		if not op.get("all", false):
			break


func ai_score(g: Game, x: Dictionary, op: Dictionary) -> float:
	var d: Card = x.d
	if op.get("who", "foe") == "self":
		var a: Card = x.a
		return -10.0 * float(a.under.size())
	if op.get("who", "foe") == "any":
		return 30.0 if not g.rules.aim_targets(x.p, "foe_evolved").is_empty() else 0.0
	return 30.0 if not d.under.is_empty() else 0.0
