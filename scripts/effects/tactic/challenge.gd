extends Effect
## The opponent accepts or declines a challenge. If they decline, or both Benches are
## full, the player draws `draw` cards (2 if not given). If they accept, each player
## searches their deck for any number of Basic creatures and puts them face down onto
## their Bench (as many as it has room for), the player first; then both decks are
## shuffled and the new creatures turn face up. The opponent's answer is their choice:
## made by the AI for the AI, and sent like any choice online.


func _room(g: Game, q: int) -> int:
	return Game.BENCH_MAX - g.P[q].bench.size() if g.P[q].active != null else 0


func run(g: Game, p: int, c: Card, _target: Card) -> void:
	var q := 1 - p
	var accept := false
	if _room(g, p) > 0 or _room(g, q) > 0:
		if g.human(q):
			var title := I18n.t("Your opponent challenges you. Do you accept?")
			accept = (await g.choices.choose_option(title, [I18n.t("Accept the challenge"), I18n.t("Decline")], ["creature", "back"])) == 0
		else:
			accept = _ai_accepts(g, q)
		g.journal.note((I18n.t("P%d accepts the challenge") if accept else I18n.t("P%d declines the challenge")) % q, c)
	if not accept:
		var n := mini(int(c.data.get("draw", 2)), g.P[p].deck.size())
		g.journal.note(I18n.t("P%d draws %d cards") % [p, n])
		for i in n:
			g.moves.draw_card(p)
			await g.wait(0.3 / Game.DRAW_SPEED)
		await g.wait(0.6)
		return
	var placed: Array = []
	for r: int in [p, q]:
		placed.append_array(await _call_basics(g, r))
	for r: int in [p, q]:
		g.rules.mix(g.P[r].deck)
		await g.table.shuffle_anim(r)
	# Every creature put down this way turns face up together.
	for u: Card in placed:
		u.hidden = false
		u.set_labels(true)
		u.refresh_stats()
		Sfx.play("setup_flip")
		u.flash(DB.col(u.data.elem).lerp(Color.WHITE, 0.5), 0.45)
	for r: int in [p, q]:
		g.table.layout_field(r, 0.42)
	await g.wait(0.6)
	g.refresh()


## Player `r` searches the deck for any number of Basic creatures, as many as the Bench
## has room for, and puts them face down onto it. Returns the cards put down.
func _call_basics(g: Game, r: int) -> Array:
	var room := _room(g, r)
	var deck: Array = g.P[r].deck
	var ok := func(d: Dictionary) -> bool: return DB.matches(d, "basic")
	if room <= 0:
		return []
	var picks: Array = []
	if g.human(r):
		var order: Array = range(deck.size())
		order.reverse()
		var items: Array = order.map(func(i: int) -> Dictionary: return g.table.tile(deck[i], ok.call(deck[i])))
		Sfx.play("deck_search")
		var title := I18n.t("Your deck  ·  choose Base creatures for your Reserve (up to %d)") % room
		for k: int in await g.choices.choose_cards(title, items, room, 0, false, true):
			if k >= 0 and k < order.size() and ok.call(deck[order[k]]) and not picks.has(order[k]):
				picks.append(order[k])
	else:
		# The AI calls its sturdiest Basics.
		var all: Array = range(deck.size()).filter(func(i: int) -> bool: return ok.call(deck[i]))
		all.sort_custom(func(a: int, b: int) -> bool: return int(deck[a].hp) > int(deck[b].hp))
		picks = all.slice(0, room)
	g.journal.note(I18n.t("P%d puts %d Base creatures face down onto the Reserve") % [r, picks.size()])
	# Taken from the back of the deck first, so the places still to take stay where they are.
	picks.sort()
	picks.reverse()
	var out: Array = []
	for i: int in picks:
		var u := g.moves.take_from_deck(r, i)
		u.hidden = true
		u.set_labels(false)
		u.zone = "bench"
		u.fresh = true
		g.P[r].bench.append(u)
		out.append(u)
		g.table.layout_field(r, 0.3, u)
		await g.moves.slam(u, false)
	return out


## AI: accept when it gains at least as many creatures as the challenger could.
func _ai_accepts(g: Game, q: int) -> bool:
	var p := 1 - q
	var mine := mini(_room(g, q), g.P[q].deck.filter(func(d: Dictionary) -> bool: return DB.matches(d, "basic")).size())
	var theirs := mini(_room(g, p), g.P[p].deck.filter(func(d: Dictionary) -> bool: return DB.matches(d, "basic")).size())
	return mine > 0 and mine >= theirs


func ai_wants(g: Game, p: int, _c: Card) -> bool:
	return g.P[p].hand.size() <= 6 and (g.P[p].deck.size() > 8 or _room(g, p) > 0)
