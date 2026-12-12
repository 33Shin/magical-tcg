extends Effect
## A short-lived boost for one of your creatures. `gear` "dmg": its attacks do `n` more
## damage (added after Weakness and Resistance); "armor": attacks do `n` less damage to it. `expire` "end_own": it goes on
## your Active and lasts until the end of this turn; "end_foe": it goes on the creature
## you choose and lasts until the end of the opponent's next turn. The card stays bound
## to the creature (Card.charms) until then and is discarded on its own; several stack.


func aim() -> String:
	return "own"


## One that ends this turn always goes on the Active, so it is played without picking
## a creature; one that lasts into the opponent's turn is dropped on the creature.
func aim_for(c: Card) -> String:
	return "" if c.data.get("expire", "end_foe") == "end_own" else "own"


func run(g: Game, p: int, c: Card, target: Card) -> void:
	var own: bool = c.data.get("expire", "end_foe") == "end_own"
	var t: Card = g.P[p].active if own else target
	if t == null:
		return
	var n := int(c.data.n)
	var dmg: bool = c.data.get("gear", "armor") == "dmg"
	# Bound to the creature like a Crystal; GameStatus.expire_marks discards it.
	c.set_meta("ends", p if own else 1 - p)
	c.zone = "attached"
	c.host = t
	t.charms.append(c)
	var ts: float = t.home[2]
	c.flying = true
	c.move(t.position + Vector3(-0.5 * ts, 1.3, 0.2), Card.FLAT_UP, ts * 0.85, 0.3, Vector3(0, 0.8, 0), Tween.TRANS_CUBIC, Tween.EASE_OUT)
	await g.wait(0.36)
	c.flying = false
	g.table.layout_field(t.owner_id, 0.2)
	g.status.update_status(t)
	var line: String
	if dmg:
		line = I18n.t("%s: +%d damage until the end of this turn") if own else I18n.t("%s: +%d damage until the end of the opponent's next turn")
	else:
		line = I18n.t("%s: %d less damage taken until the end of this turn") if own else I18n.t("%s: %d less damage taken until the end of the opponent's next turn")
	g.journal.note(line % [t.data.name, n])
	var col: Color = DB.col(c.data.elem)
	Sfx.play("charm_bind")
	t.flash(col, 0.5)
	t.punch(0.12)
	g.fx.shockwave(t.position, col, 1.5, 0.5)
	await g.wait(0.35)


func ai_wants(g: Game, p: int, c: Card) -> bool:
	if g.P[p].active == null:
		return false
	return g.rules.can_attack(p) if c.data.get("expire", "end_foe") == "end_own" else true


func ai_target(g: Game, p: int, _c: Card, opts: Array) -> Card:
	var a: Card = g.P[p].active
	return a if opts.has(a) else opts[0]
