extends Effect
## Discard this creature and every card on it (its earlier stages too), then put a card
## named `card`, picked at random from the deck, into play in its place (Active or
## Bench), and shuffle the deck. Not a Knock Out: no Prize card is taken. It can be used
## while the deck holds no card of that name, as the player cannot know that: it then
## does nothing (the card says so). Give the ability "repeat": true for "as often as you
## like".


func _opts(g: Game, p: int, ab: Dictionary) -> Array:
	var deck: Array = g.P[p].deck
	return range(deck.size()).filter(func(i: int) -> bool: return DB.species_of(deck[i]) == str(ab.get("card", "")))


func can_use(_g: Game, _c: Card, _ab: Dictionary) -> bool:
	return true


## Start again from a fresh card rather than give the opponent a Prize: when the
## opposing Active can knock this one out next turn and not the fresh card (judged by
## its HP).
func ai_use(g: Game, c: Card, ab: Dictionary) -> bool:
	var p := c.owner_id
	var opts := _opts(g, p, ab)
	if g.P[p].active != c or c.hp >= c.max_hp or opts.is_empty():
		return false
	var fresh := 0
	for i: int in opts:
		fresh = maxi(fresh, int(g.P[p].deck[i].hp))
	var hit := g.ai.reach(1 - p, c)
	return hit >= c.hp and hit < fresh


func use(g: Game, c: Card, ab: Dictionary, _target: Card) -> void:
	var p := c.owner_id
	var pl: Dictionary = g.P[p]
	var opts := _opts(g, p, ab)
	if pl.active != c and not pl.bench.has(c):
		return
	if opts.is_empty():
		# No such card in the deck: the creature stays, and nothing happens.
		g.journal.note(I18n.t("P%d searches the deck and finds nothing") % p)
		return
	var loose: Array = c.attached + c.under + c.charms
	if c.tool != null:
		loose.append(c.tool)
	c.attached = []
	c.under = []
	c.charms = []
	var k: int = g.rules.any_of(opts)
	var d: Dictionary = pl.deck[k]
	pl.deck.remove_at(k)
	var n := g.rules.make_card(d, p)
	n.snap(g.rules.deck_top(p), Card.FLAT_DOWN, Game.PILE_S)
	g.table.update_deck(p)
	# The new card takes the old one's place before anything waits.
	if pl.active == c:
		pl.active = n
		n.zone = "active"
	else:
		pl.bench[pl.bench.find(c)] = n
		n.zone = "bench"
	n.fresh = true
	g.journal.note(I18n.t("%s is discarded with everything on it") % c.data.name, c)
	Sfx.play("token_vanish")
	for e: Card in loose:
		e.host = null
		g.moves.to_grave(e)
	g.moves.to_grave(c)
	g.status.update_status(n)
	g.journal.note(I18n.t("P%d puts %s from the deck into play in its place") % [p, d.name], n)
	g.table.layout_field(p, 0.3, n)
	await g.moves.slam(n, false)
	g.rules.mix(pl.deck)
	await g.table.shuffle_anim(p)
	g.refresh()
