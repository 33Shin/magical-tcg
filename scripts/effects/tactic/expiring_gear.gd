extends Effect
## A short-lived boost for one of your creatures. `gear` "dmg": its attacks do `n` more
## damage (added after Weakness and Resistance); "armor": attacks do `n` less damage to it. `expire` "end_own": it goes on
## your Active and lasts until the end of this turn; "end_foe": it goes on the creature
## you choose and lasts until the end of the opponent's next turn. The card itself is
## discarded at once; the creature shows the boost as a mark.


func aim() -> String:
	return "own"


func run(g: Game, p: int, c: Card, target: Card) -> void:
	var own: bool = c.data.get("expire", "end_foe") == "end_own"
	var t: Card = g.P[p].active if own else target
	if t == null:
		return
	var n := int(c.data.n)
	var m := "spur" if c.data.get("gear", "armor") == "dmg" else "brace"
	g.mark(t, m, n, p if own else 1 - p)
	g.note("%s: %s until the end of %s turn" % [t.data.name, ("+%d damage" % n) if m == "spur" else ("%d less damage taken" % n), "this" if own else "the opponent's next"])
	var col: Color = DB.ELEM[c.data.elem]
	t.flash(col, 0.5)
	t.punch(0.12)
	g.fx.shockwave(t.position, col, 1.5, 0.5)
	await g.wait(0.35)


func ai_wants(g: Game, p: int, c: Card) -> bool:
	if g.P[p].active == null:
		return false
	return g.can_attack(p) if c.data.get("expire", "end_foe") == "end_own" else true


func ai_target(g: Game, p: int, _c: Card, opts: Array) -> Card:
	var a: Card = g.P[p].active
	return a if opts.has(a) else opts[0]
