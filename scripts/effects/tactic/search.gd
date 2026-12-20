extends Effect
## Search the deck for a card of kind `what`, put it into the hand, shuffle. The card
## found is held up for both players on its way; with "may": true a person is asked
## whether to search at all. It can be played while the deck holds no such card, as
## the player cannot know that: the search then finds nothing (see Moves.search_deck).
## Narrower searches: `of_elem` only cards of that element, "dark": true only Dark
## cards (those named "Dark ..."), `find_name` only cards of that name. With "or_ashes": true
## such a card may be taken from the discard pile instead (the deck is shuffled either
## way). With `look` only the top that many cards are looked at: one the search allows
## may be taken, and the rest are shuffled back.


## Whether card data `d` is what card `c` searches for.
func _wants(c: Card, d: Dictionary) -> bool:
	if not DB.matches(d, c.data.get("what", "any")):
		return false
	if c.data.has("of_elem") and d.get("elem", "") != c.data.of_elem:
		return false
	if c.data.get("dark", false) and not DB.species_of(d).begins_with("Dark "):
		return false
	if c.data.has("find_name") and d.name != c.data.find_name and DB.species_of(d) != c.data.find_name:
		return false
	return true


## Whether the search is narrower than its kind alone.
func _narrow(c: Card) -> bool:
	return c.data.has("of_elem") or c.data.get("dark", false) or c.data.has("find_name") or c.data.has("look")


## What the search asks for, as a window's title says it.
func _label(c: Card) -> String:
	if c.data.has("find_name"):
		return String(c.data.find_name)
	var what: String = c.data.get("what", "any")
	if c.data.get("dark", false):
		return I18n.t("a Dark Ascension card") if what == "evolve" else I18n.t("a Dark card")
	if c.data.has("of_elem"):
		return I18n.t("a %s Ascension card") % DB.elem_name(c.data.of_elem) if what == "evolve" else I18n.t("a %s card") % DB.elem_name(c.data.of_elem)
	if what == "unit" and c.data.has("look"):
		return I18n.t("a Base creature or Ascension card")
	return I18n.t(GameMoves.WHAT_NAME.get(what, "a card"))


func can_play(g: Game, p: int, c: Card) -> bool:
	if c.data.get("or_ashes", false) and g.P[p].grave.any(func(u: Card) -> bool: return _wants(c, u.data)):
		return true
	return not g.P[p].deck.is_empty()


func run(g: Game, p: int, c: Card, _target: Card) -> void:
	var from_ashes: Array = []
	if c.data.get("or_ashes", false):
		from_ashes = g.P[p].grave.filter(func(u: Card) -> bool: return _wants(c, u.data))
	# "You may search": a person can leave the deck alone.
	if g.human(p):
		var labels: Array = []
		var ids: Array = []
		if not g.P[p].deck.is_empty():
			labels.append(I18n.t("Search the deck"))
			ids.append("search")
		if not from_ashes.is_empty():
			labels.append(I18n.t("Take it from the Ashes"))
			ids.append("ashes")
		if c.data.get("may", false):
			labels.append(I18n.t("Do not search"))
			ids.append("skip")
		var how: String = ids[0] if not ids.is_empty() else "skip"
		if labels.size() > 1:
			how = ids[clampi(await g.choices.choose_option(I18n.t("Search your deck?"), labels, ids), 0, ids.size() - 1)]
		if how == "skip":
			if c.data.get("or_ashes", false):
				g.rules.mix(g.P[p].deck)
				await g.table.shuffle_anim(p)
			return
		if how == "ashes":
			await _from_ashes(g, p, c, from_ashes)
			return
	elif not from_ashes.is_empty():
		# The AI keeps its deck whole and takes the card from the Ashes.
		await _from_ashes(g, p, c, from_ashes)
		return
	if c.data.has("look"):
		await _look(g, p, c)
	elif _narrow(c):
		await _search_narrow(g, p, c)
	else:
		await g.moves.search_deck(p, c.data.what)


## Take one of `opts` from the discard pile into the hand, then shuffle the deck.
func _from_ashes(g: Game, p: int, c: Card, opts: Array) -> void:
	var pick: Card = opts[-1]
	if opts.size() > 1 and g.human(p):
		var i: int = await g.choices.choose_card(I18n.t("Your Ashes  ·  choose %s") % _label(c), opts.map(func(u: Card) -> Dictionary: return g.table.tile(u)))
		pick = opts[clampi(i, 0, opts.size() - 1)]
	g.P[p].grave.erase(pick)
	g.moves.restack_grave(p)
	g.journal.note(I18n.t("P%d takes %s from the Ashes") % [p, pick.data.name], pick)
	await g.choices.reveal_to_hand(p, [pick])
	g.rules.mix(g.P[p].deck)
	await g.table.shuffle_anim(p)


## The whole deck is searched for a card the narrower search allows.
func _search_narrow(g: Game, p: int, c: Card) -> void:
	var deck: Array = g.P[p].deck
	var ok := func(d: Dictionary) -> bool: return _wants(c, d)
	var pick := -1
	if g.human(p):
		Sfx.play("deck_search")
		pick = await g.moves.pick_from_deck(p, I18n.t("Your deck  ·  choose %s") % _label(c), ok)
	else:
		pick = _ai_pick(g, p, deck, range(deck.size()), ok)
	if pick < 0:
		g.journal.note(I18n.t("P%d searches the deck and finds nothing") % p)
		g.rules.mix(deck)
		await g.table.shuffle_anim(p)
		return
	var got := g.moves.take_from_deck(p, pick)
	g.rules.mix(deck)
	g.journal.note(I18n.t("P%d searches the deck for %s") % [p, got.data.name], got.data)
	await g.choices.reveal_to_hand(p, [got])
	await g.table.shuffle_anim(p)


## Look at the top `look` cards: one the search allows may be taken, the rest are
## shuffled back.
func _look(g: Game, p: int, c: Card) -> void:
	var deck: Array = g.P[p].deck
	var n := mini(int(c.data.look), deck.size())
	var ok := func(d: Dictionary) -> bool: return _wants(c, d)
	# The top card is the end of the array: places from the top down.
	var top: Array = []
	for k in n:
		top.append(deck.size() - 1 - k)
	g.journal.note(I18n.t("P%d looks at the top %d cards of the deck") % [p, n])
	var pick := -1
	var from_window: Array = []
	if g.human(p):
		Sfx.play("deck_search")
		# The cards come off the deck while the window is open: they are seen lifting
		# off it into the window, and the ones not taken drop back as they were.
		var off: Array = []
		for i in n:
			off.append(deck.pop_back())
		g.choices.arrange_deck = [p, off]
		var items: Array = off.map(func(d: Dictionary) -> Dictionary: return g.table.tile(d, ok.call(d)))
		var ks: Array = await g.choices.choose_cards(I18n.t("The top %d cards of your deck  ·  you may choose %s") % [n, _label(c)], items, 1, 0, false, true)
		var k := int(ks[0]) if not ks.is_empty() else -1
		if k < 0 or k >= off.size() or not ok.call(off[k]):
			k = -1
		from_window = g.choices.lifted_at.get(k, [])
		g.choices.lifted_at = {}
		for i in range(off.size() - 1, -1, -1):
			deck.append(off[i])
		# The top card is the end of the array: window place k is k down from the top.
		if k >= 0:
			pick = deck.size() - 1 - k
		g.table.update_deck(p)
	else:
		pick = _ai_pick(g, p, deck, top, ok)
	if pick >= 0:
		var got := g.moves.take_from_deck(p, pick)
		# A card picked in the window carries on to the hand from its place there.
		if not from_window.is_empty():
			got.snap(from_window[0], from_window[1], from_window[2])
		g.journal.note(I18n.t("P%d takes %s from the top of the deck") % [p, got.data.name], got.data)
		g.rules.mix(deck)
		# The cards not taken drop back onto the deck while this one is shown.
		await g.choices.reveal_to_hand(p, [got])
		await g.choices.drops_done()
	else:
		g.journal.note(I18n.t("P%d takes nothing") % p)
		g.rules.mix(deck)
	await g.table.shuffle_anim(p)


## AI: the best of the deck places `places` that `ok` allows: an Ascension card for a
## creature in play, then a Base creature while the Bench has room, then the first.
func _ai_pick(g: Game, p: int, deck: Array, places: Array, ok: Callable) -> int:
	var names: Array = g.rules.creatures(p).map(func(u: Card) -> String: return DB.species_of(u.data))
	var best := -1
	var top := -1
	for i: int in places:
		var d: Dictionary = deck[i]
		if not ok.call(d):
			continue
		var s := 1
		if d.type == "unit" and int(d.stage) > 0 and names.has(DB.evolves_species(d)):
			s = 3
		elif d.type == "unit" and int(d.stage) == 0 and g.P[p].bench.size() < Game.BENCH_MAX:
			s = 2
		if s > top:
			top = s
			best = i
	return best


func ai_wants(g: Game, p: int, c: Card) -> bool:
	if g.P[p].hand.size() > 8:
		return false
	if c.data.get("or_ashes", false) and g.P[p].grave.any(func(u: Card) -> bool: return _wants(c, u.data)):
		return true
	if c.data.has("look"):
		return g.P[p].deck.size() > 6
	if _narrow(c):
		return g.P[p].deck.any(func(d: Dictionary) -> bool: return _wants(c, d))
	return g.rules.deck_has(p, c.data.what)
