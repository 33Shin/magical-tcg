class_name GameChoices
extends RefCounted
## The choices a player makes during an effect: picking cards, creatures and options,
## coin flips, and showing cards.

var g: Game
## How many options the open choose_option window offers (for the scripted checks).
var options_open := 0


func _init(game: Game) -> void:
	g = game


## Let the human pick one of `opts` with the targeting arrow. Returns null if cancelled.
## In an online game the pick is the opponent's when it is theirs to make, and a pick
## made here is passed on to them unless `share` is false.
func pick_target(src: Card, opts: Array, share := true) -> Card:
	if g.online and g.asking == 1:
		var k := int((await g.netplay.take("t"))[1])
		return opts[k] if k >= 0 and k < opts.size() else null
	var t: Variant = null
	if g.online and g.bot:
		t = opts[randi() % opts.size()] if not opts.is_empty() else null
	else:
		var prev := g.phase
		g.phase = "target"
		g.target_src = src
		g.target_opts = opts
		g.hud.set_hint(tr("Choose a creature for %s   ·   right-click to cancel") % src.data.name)
		g.refresh()
		t = await g.target_chosen
		g.phase = prev
		g.target_src = null
		g.target_opts = []
		# Picked: the arrow strikes the target (as Controls draws it, over the card).
		if t is Card and opts.has(t) and g.fx.arrow_shown():
			g.fx.arrow_strike(src.position, (t as Card).position + Vector3(0, 0.15, 0), g.fx.arrow_col)
		else:
			g.fx.arrow_hide()
		g.hud.set_hint("")
		g.refresh()
	if g.online and share:
		g.net.send(["t", opts.find(t)])
	return t as Card


## Let the human move damage counters between their creatures by hand (Pass the Wound):
## the counters grow big, and each one dragged off a creature takes `n` damage from it
## and puts `n` on the creature it is dropped on. As many as they like, until they end
## it with the main button or a right-click. `take(u)` says whether a counter can be
## taken from creature u, `put(from, u)` whether one from `from` can go onto u; after
## each move `moved(from, to)` is called.
func drag_counters(src: Card, n: int, take: Callable, put: Callable, moved: Callable) -> void:
	var prev := g.phase
	g.phase = "wound"
	g.wound = {"src": src, "n": n, "take": take, "put": put, "moved": moved}
	for u: Card in g.rules.creatures(0):
		u.big_counter(true)
	Sfx.play("counters_rise")
	g.hud.set_hint(tr("Drag damage counters between your creatures   ·   right-click or Done to finish"))
	g.refresh()
	await g.wound_done
	g.controls.wound_drop(true)
	for u: Card in g.rules.creatures(0):
		u.big_counter(false)
	g.wound = {}
	if g.over:
		return
	g.phase = prev
	g.hud.set_hint("")
	g.refresh()


## Show the human a window of cards and wait until one is picked. Returns its index.
## `always`: see choose_cards.
func choose_card(title: String, items: Array, always := false) -> int:
	var picks := await choose_cards(title, items, 1, -1, false, always)
	return picks[0] if not picks.is_empty() else 0


## Show the human a window of cards and wait until `need` of them are picked and
## confirmed (never more than can be picked). Returns their indices in the order picked.
## With `order`, the window asks for every card in an order (see Hud.show_cards).
## With `always`, the window opens even when there is nothing to choose between: a
## search of the deck is also the player's look at what the deck holds. A pick from the
## player's own hand always opens too: the hand is theirs alone to look at, so a card
## is never taken from it for them (public cards, as in play or the Ashes, are). Only a
## pick of the whole hand is public, and pick_hand() takes that without a window.
func choose_cards(title: String, items: Array, need: int, least := -1, order := false, always := false) -> Array:
	# Taken at once: a choice made elsewhere (online, the bot) leaves none for the next.
	var arrange: Array = arrange_deck
	arrange_deck = []
	var open: Array = range(items.size()).filter(func(i: int) -> bool: return items[i].get("on", true))
	need = mini(need, open.size())
	var picks: Array = []
	if need <= 0:
		# A search window (`always`) with nothing to take still opens: the player looks
		# through the deck, told so, instead of the card doing nothing they can see.
		if always and not items.is_empty():
			var note := tr("None of these cards fits. Look through them, then press Done.") if not arrange.is_empty() else tr("No card in your deck fits. Look through it, then press Done.")
			await look_through(title, items, note, arrange)
		return picks
	if g.online and g.asking == 1:
		# An "up to" pick comes padded with -1 for the cards not taken.
		for k in need:
			var got := int((await g.netplay.take("c"))[1])
			if got >= 0:
				picks.append(got)
		return picks
	if g.online and g.bot:
		open.shuffle()
		picks = open.slice(0, need)
		for i: int in picks:
			g.net.send(["c", i])
		return picks
	# Every card that can be picked must be: nothing to choose, so they are taken at once.
	# Not cards from the player's hand: only they know what it holds, so they pick
	# those themselves (the table shows the opponent no more than a card being played).
	var private := not hand_cards(items).is_empty()
	if not always and not private and open.size() == need and (least < 0 or least >= need) and not (order and need > 1):
		if g.online:
			for i: int in open:
				g.net.send(["c", i])
		return open
	var prev := g.phase
	g.phase = "choose"
	g.controls.close_menu()
	g.hud.show_cards(title, items, true, need, least, order)
	g.refresh()
	# A pick from the hand: the hand's own cards fly up into the window. The choice is
	# caught even if it is made while they are still on their way.
	var hand := [] if order else hand_cards(items)
	# Cards taken off the top of a deck (arrange_deck), to put in order or to look at:
	# they lift off the deck into the window.
	var lift: Array = []
	var deck_q := -1
	if not arrange.is_empty():
		deck_q = arrange[0]
		lift = _lift_deck(deck_q, arrange[1])
	var got: Array = []
	var done := [false]
	var catch := func(p: Array) -> void:
		got.assign(p)
		done[0] = true
	g.cards_chosen.connect(catch, CONNECT_ONE_SHOT)
	if not hand.is_empty():
		_lend_hand(hand)
	elif not lift.is_empty():
		_fly_up(lift, false)
	while not done[0]:
		await g.get_tree().process_frame
	picks = got
	if not hand.is_empty():
		var rects := g.hud.pick_slots()
		g.hud.hide_cards()
		_return_hand(rects)
	elif not lift.is_empty():
		var rects := g.hud.pick_slots()
		g.hud.hide_cards()
		if order or picks.is_empty():
			await _drop_deck(deck_q, lift, rects, picks, order)
		else:
			# Cards looked at, one taken: the rest drop back while the caller shows the
			# taken card (it waits for them with drops_done() before the deck moves again).
			_drop_deck(deck_q, lift, rects, picks, false, true)
	else:
		g.hud.hide_cards()
	g.phase = prev
	g.refresh()
	if g.online:
		for i: int in picks:
			g.net.send(["c", i])
		for k in need - picks.size():
			g.net.send(["c", -1])
	return picks


## The cards of a choice window when they are all cards in the player's own hand (the
## window is a pick from the hand), else [].
func hand_cards(items: Array) -> Array:
	var out: Array = []
	for it: Dictionary in items:
		var c: Variant = it.get("card")
		if not (c is Card) or not g.P[0].hand.has(c):
			return []
		out.append(c)
	return out


## Set just before a choose_cards() of the top of a deck: [the deck's player, the cards
## taken off its top (card data, the top card first)]. The cards are shown lifting off
## that deck into the window and dropping back onto it: in the new order for an ordering
## choice, otherwise as they were, less the cards picked (their places in the window are
## left in `lifted_at`, so the picked card can carry on from there).
var arrange_deck: Array = []
## The window places of the cards picked from the last arrange_deck choice: pick index ->
## [position, rotation, scale], as _pose_at gives them.
var lifted_at: Dictionary = {}
## How many drops back onto a deck (_drop_deck) are under way.
var _drops := 0


## Stand-ins for `datas` (the top card first) lying on player `q`'s deck, face down,
## where they were before being taken off it: cards to show, not cards in the game.
func _lift_deck(q: int, datas: Array) -> Array:
	g.table.update_deck(q)
	var base := g.rules.deck_top(q)
	var n := datas.size()
	var out: Array = []
	for i in n:
		var d: Dictionary = datas[i]
		var c := Card.new()
		if d.has("foil"):
			c.finish = String(d.foil)
			d = DB.card(d.id)
		g.add_child(c)
		c.setup(d, g.faces[d.id], g.back_mat(q))
		c.owner_id = q
		c.flying = true
		c.snap(base + Vector3(0, (n - 1 - i) * Game.CARD_STEP, 0), Card.FLAT_DOWN, Game.PILE_S)
		out.append(c)
	return out


## The arranged cards leave the window from their slots (`rects`, by item) and drop back
## onto player `q`'s deck one at a time: the last slot's first, slot 1's (the new top
## card) last, each turning face down on the way. Then the stand-ins go. With `arranged`
## false the cards were only looked at: the ones not picked drop back as they were, twice
## as quickly one after another, while the picked ones wait in their places (left in
## `lifted_at`) until the stand-ins go. With `aside` this is not waited for: the picked
## stand-ins go at once (the real card takes their place and is shown meanwhile), and the
## deck's pile stays as low as it is until the others have landed on it.
func _drop_deck(q: int, cards: Array, rects: Array[Rect2], picks: Array, arranged := true, aside := false) -> void:
	_drops += 1
	_lend_run += 1
	_land_all(cards)
	lifted_at = {}
	var order: Array = picks.duplicate() if arranged else []
	for i in cards.size():
		if not order.has(i) and (arranged or not picks.has(i)):
			order.append(i)
	for i in cards.size():
		var c: Card = cards[i]
		var pose: Array = []
		if i < rects.size() and rects[i].size != Vector2.ZERO:
			pose = _pose_at(rects[i])
			c.snap(pose[0], pose[1], pose[2])
		# A picked card waits in its place while the rest drop back.
		c.visible = not (aside and not order.has(i))
		if not order.has(i) and not pose.is_empty():
			lifted_at[i] = pose
	var base := g.rules.deck_top(q)
	if aside:
		g.table.deck_out[q] = order.size()
	var gap := 0.13 if arranged else 0.065
	var m := 0
	for k in range(order.size() - 1, -1, -1):
		var c: Card = cards[order[k]]
		var to := base + Vector3(0, m * Game.CARD_STEP, 0)
		c.move(to, Card.FLAT_DOWN, Game.PILE_S, 0.42, Vector3(0, 1.2, 0), Tween.TRANS_CUBIC, Tween.EASE_IN_OUT)
		Sfx.play("card_return", 1.0 + 0.04 * m)
		m += 1
		await g.wait(gap)
	await g.wait(0.36)
	for c: Card in cards:
		c.queue_free()
	if aside:
		g.table.deck_out[q] = 0
		g.table.update_deck(q)
	_drops -= 1


## Wait until every card dropping back onto a deck has landed (see _drop_deck's `aside`).
func drops_done() -> void:
	while _drops > 0:
		await g.get_tree().process_frame


## The hand cards lent to the open choice window, while it lasts; whether they are up
## in it now (not on their way, not back in the hand while it is put away); and a count
## of the flights, so one overtaken by the next gives up.
var _lent: Array = []
var _lent_up := false
var _lend_run := 0
## How long a card takes to fly between the hand and the window.
const LEND_FLY := 0.34
## Draws the cards flying into a window over it.
var _fly: FlyLayer


## The layer that draws cards over the hand and the HUD (made the first time it is asked for).
func fly_layer() -> FlyLayer:
	if _fly == null:
		_fly = FlyLayer.new(g)
		g.add_child(_fly)
	return _fly


## Fly `cards` from the hand up into the choice window's places for them; the window
## shows itself around them as they arrive.
func _lend_hand(cards: Array) -> void:
	_lent = cards
	if not g.hud.tuck_changed.is_connected(_on_tuck):
		g.hud.tuck_changed.connect(_on_tuck)
	g.hover_hand = -1
	g.hand_peek = false
	if await _fly_up(cards, true):
		_lent_up = true


## Fly `cards` up into the choice window's places for them (pick_slots, by item), then
## let the window show itself around them; its pictures then stand in for them. With
## `refly` the window gives them back when put away (a pick from the hand). False if a
## later flight or the end of the choice overtook this one.
func _fly_up(cards: Array, refly: bool) -> bool:
	g.hud.hold_for_hand(refly)
	_lend_run += 1
	var run := _lend_run
	# The window lays its cards out by the end of this frame.
	await g.get_tree().process_frame
	if run != _lend_run:
		return false
	var rects := g.hud.pick_slots()
	Sfx.play("cards_reveal")
	fly_layer()
	var lands: Array[float] = []
	for i in cards.size():
		var c: Card = cards[i]
		c.flying = true
		c.visible = true
		c.set_glow(Color.WHITE, 0.0)
		lands.append(LEND_FLY + 0.05 * i)
		if rects[i].size == Vector2.ZERO:
			c.visible = false
			continue
		# Drawn over the window, which is already coming up around their places.
		_fly.lift(c)
		var p := _pose_at(rects[i])
		c.move(p[0], p[1], p[2], lands[i], g.cam_xf.basis * Vector3(0, 0.35, 0.6), Tween.TRANS_CUBIC, Tween.EASE_OUT)
	g.table.layout_hand(0, 0.3)
	# Each card, as it lands, gives way to the window's picture of it.
	var t := 0.0
	for i in cards.size():
		await g.wait(lands[i] - t)
		t = lands[i]
		if run != _lend_run:
			return false
		_land(cards[i])
		g.hud.show_slot(i)
	return true


## A flying card has landed in the window: off the layer over the HUD, out of sight.
func _land(c: Card) -> void:
	if _fly != null:
		_fly.drop(c)
	if is_instance_valid(c):
		c.visible = false


## The cards are drawn on the table only again (a flight into the window is overtaken:
## the choice ended, or the window was put away).
func _land_all(cards: Array) -> void:
	if _fly == null:
		return
	for c: Card in cards:
		_fly.drop(c)


## The lent cards leave the window (at `rects`, where its pictures of them were) for the
## hand. A card picked lies there for whatever the effect does with it next; until then
## it heads for the hand with the rest.
func _return_hand(rects: Array[Rect2]) -> void:
	_lend_run += 1
	_land_all(_lent)
	for i in _lent.size():
		var c: Card = _lent[i]
		if not is_instance_valid(c):
			continue
		c.flying = false
		c.visible = true
		# Still on its way (or on a tab not shown): it turns back from where it is.
		if i < rects.size() and rects[i].size != Vector2.ZERO:
			var p := _pose_at(rects[i])
			c.snap(p[0], p[1], p[2])
	_lent = []
	_lent_up = false
	g.table.layout_hand(0, 0.38)


## The window put away: its cards go back to the hand. Brought back: they fly up again.
func _on_tuck(on: bool) -> void:
	if _lent.is_empty():
		return
	if on:
		var cards := _lent
		var rects: Array[Rect2] = []
		if _lent_up:
			rects = g.hud.pick_slots()
		_return_hand(rects)
		_lent = cards
	else:
		_lend_hand(_lent)


## The pose of a card held up facing the camera that covers `r` on screen exactly (as
## the window's picture of it there does): [position, rotation, scale].
func _pose_at(r: Rect2) -> Array:
	const DEPTH := 5.0
	var mid := r.get_center()
	var top := g.cam.project_position(mid - Vector2(0, r.size.y * 0.5), DEPTH)
	var bot := g.cam.project_position(mid + Vector2(0, r.size.y * 0.5), DEPTH)
	var per_px := top.distance_to(bot) / r.size.y
	var s := minf(r.size.x * per_px / CardMesh.W, r.size.y * per_px / CardMesh.H)
	return [g.cam.project_position(mid, DEPTH), g.cam_q, s]


## Show the human a window of cards none of which can be picked, with `note` standing out
## at its top, and wait for the main button (Done). Used when a search finds nothing:
## the player still sees the deck. Nothing is sent online, and only the person at this
## screen sees it.
func look_through(title: String, items: Array, note: String, arrange: Array = []) -> void:
	if g.auto or (g.online and (g.asking == 1 or g.bot)):
		return
	var prev := g.phase
	g.phase = "choose"
	g.controls.close_menu()
	g.hud.show_cards(title, items, true, 0, 0, false, note)
	g.refresh()
	# Cards off the top of a deck (arrange_deck) lift off it into the window, and drop
	# back onto it once it closes.
	var lift: Array = []
	if not arrange.is_empty():
		lift = _lift_deck(arrange[0], arrange[1])
		_fly_up(lift, false)
	await g.cards_chosen
	if not lift.is_empty():
		var rects := g.hud.pick_slots()
		g.hud.hide_cards()
		await _drop_deck(arrange[0], lift, rects, [], false)
	else:
		g.hud.hide_cards()
	g.phase = prev
	g.refresh()


## Show the human a short list of named options and wait until one is picked. Returns
## its index. `icons` names the small picture in front of each option (UiKit.item_icon);
## an option past its end, or named "", has none.
func choose_option(title: String, labels: Array, icons: Array = []) -> int:
	if g.online and g.asking == 1:
		return clampi(int((await g.netplay.take("c"))[1]), 0, labels.size() - 1)
	if g.online and g.bot:
		var b := randi() % labels.size()
		g.net.send(["c", b])
		return b
	# A single option is taken at once.
	if labels.size() == 1:
		if g.online:
			g.net.send(["c", 0])
		return 0
	var prev := g.phase
	g.phase = "choose"
	g.controls.close_menu()
	var items: Array = []
	for i in labels.size():
		items.append({"id": "opt:%d" % i, "text": String(labels[i]), "on": true, "icon": String(icons[i]) if i < icons.size() else ""})
	options_open = labels.size()
	var vs := g.get_viewport().get_visible_rect().size
	g.hud.show_menu(title, items, Vector2(vs.x * 0.5 - 140.0, vs.y * 0.36), true)
	g.refresh()
	var i: int = await g.choice_made
	g.hud.hide_menu()
	g.phase = prev
	g.refresh()
	i = clampi(i, 0, labels.size() - 1)
	if g.online:
		g.net.send(["c", i])
	return i


## Show the cards in `datas` to the person at this screen for a few seconds; a click
## on the window's Close button ends it sooner. Nothing is shown in a game without one.
func reveal(title: String, datas: Array) -> void:
	if g.auto or datas.is_empty():
		return
	g.hud.show_cards(title, datas.map(func(d: Dictionary) -> Dictionary: return g.table.tile(d)), false)
	var timer := g.get_tree().create_timer(2.5 + 0.5 * datas.size())
	while timer.time_left > 0.0 and g.hud.viewing():
		await g.get_tree().process_frame
	if g.hud.viewing():
		g.hud.hide_cards()


## Show player `q`'s hand to the other player before an effect picks the cards for which
## `taken` is true out of it, so the pick can be checked: always, even when the hand
## holds none of them. The person at this screen sees their own hand already, so only the
## opponent's (P1) is laid out, with the cards about to go marked `mark`; `skip` (the
## Tactic being played) is left out. The window closes by itself, or sooner on Close.
func show_hand(q: int, taken: Callable, mark: String, skip: Card = null) -> void:
	if g.auto or q != 1:
		return
	var hand: Array = g.P[1].hand.filter(func(h: Card) -> bool: return h != skip)
	g.journal.note(tr("P0 looks at the opponent's hand of %d cards") % hand.size())
	if hand.is_empty():
		g.hud.set_hint(tr("The opponent's hand is empty"))
		await g.wait(1.4)
		g.hud.set_hint("")
		return
	var items: Array = hand.map(func(h: Card) -> Dictionary:
		return g.table.tile(h, true, mark if taken.call(h) else ""))
	g.hud.show_cards(tr("The opponent's hand  ·  %d cards") % hand.size(), items, false)
	var timer := g.get_tree().create_timer(3.0 + 0.5 * hand.size())
	while timer.time_left > 0.0 and g.hud.viewing():
		await g.get_tree().process_frame
	if g.hud.viewing():
		g.hud.hide_cards()


## Fly `cards` to the middle of the screen and hold them up face up side by side, where
## both players see them. The cards are left hanging: the caller sends them on.
func show_cards(cards: Array, hold := 1.2) -> void:
	var n := cards.size()
	if n == 0:
		return
	# A long row is spaced tighter and its cards shrink so that it stays on screen.
	var sp := minf(1.1, 5.6 / float(n))
	var s := 0.8 * minf(1.0, sp / 1.1)
	Sfx.play("cards_reveal")
	for i in n:
		var c: Card = cards[i]
		g.table.printed(c)
		c.flying = true
		c.set_glow(Color.WHITE, 0.0)
		var x := (float(i) - float(n - 1) * 0.5) * sp
		c.move(g.cam_xf * Vector3(x, 0.25, -5.0 + 0.01 * i), g.cam_q, s, 0.45, g.cam_xf.basis * Vector3(0, 0.5, 0.8), Tween.TRANS_CUBIC, Tween.EASE_OUT)
		if i < n - 1:
			await g.wait(0.07)
	# A hold of 0 lets the cards fly on as soon as the last one is up, with no time to read.
	await g.wait(0.45 + (hold + minf(0.15 * (n - 1), 1.2) if hold > 0.0 else 0.0))


## Hold `cards` up for both players, then let them drop into player `p`'s hand. Each
## card must already be out of its old zone, lying where it starts from.
func reveal_to_hand(p: int, cards: Array) -> void:
	if cards.is_empty():
		return
	await show_cards(cards)
	for c: Card in cards:
		c.zone = "hand"
		g.P[p].hand.append(c)
		c.flying = false
	Sfx.play("reveal_to_hand")
	g.table.layout_hand(p, 0.32)
	await g.wait(0.45)
	g.refresh()


## Open a window showing every card in a discard pile, newest first.
func view_pile(p: int) -> void:
	var items: Array = []
	var pile: Array = g.P[p].grave
	for i in range(pile.size() - 1, -1, -1):
		items.append(g.table.tile(pile[i]))
	g.hud.show_cards((tr("Your Ashes  ·  %d cards") if p == 0 else tr("Opponent's Ashes  ·  %d cards")) % pile.size(), items, false)


## Open a window showing a creature with everything attached to it: its earlier
## stages, Gear and Energy.
func view_creature(c: Card) -> void:
	var where := tr("Vanguard") if c.zone == "active" else tr("Reserve")
	var st := g.status.status_text(c)
	var items: Array = [g.table.tile(c, true, tr("%s  ·  HP %d  ·  %d damage") % [where, c.max_hp, c.max_hp - c.hp])]
	items[0].note = st
	for i in range(c.under.size() - 1, -1, -1):
		items.append(g.table.tile(c.under[i], true, tr("Ascended from")))
	if c.tool != null:
		items.append(g.table.tile(c.tool, true, tr("Relic")))
	for t: Card in c.charms:
		items.append(g.table.tile(t, true, tr("Tactic")))
	for e: Card in c.attached:
		items.append(g.table.tile(e, true, tr("Crystal")))
	var title := tr("%s  ·  %d Aether") % [c.data.name, g.rules.energy_pool(c).size()]
	if st != "":
		title += "  ·  " + st
	g.hud.show_cards(title, items, false)


## What a coin toss decides, by the step it decides on (the op of an attack step, an
## ability or a tactic; for "status", the condition): shown as tr(PURPOSE[k]).
const PURPOSE := {
	"status:paralyzed":
		"Paralyze Check", #i18n
	"status:confused":
		"Confuse Check", #i18n
	"status:asleep":
		"Sleep Check", #i18n
	"status:poison":
		"Poison Check", #i18n
	"status:burn":
		"Burn Check", #i18n
	"shield":
		"Shield Check", #i18n
	"veil":
		"Untouchable Check", #i18n
	"disarm":
		"Disarm Check", #i18n
	"root":
		"Root Check", #i18n
	"switch_foe":
		"Switch Check", #i18n
	"call":
		"Call Check", #i18n
	"draw":
		"Draw Check", #i18n
	"heal":
		"Heal Check", #i18n
	"plus":
		"Damage Bonus", #i18n
	"recoil":
		"Recoil Check", #i18n
	"bench":
		"Reserve Damage Check", #i18n
	"search":
		"Search Check", #i18n
}


## What a coin toss for step `op` decides, translated: "Paralyze Check" for a step that
## paralyzes. `key` names the field that holds the step's kind ("fx" for a tactic).
static func purpose_of(op: Dictionary, key := "op") -> String:
	var k := String(op.get(key, ""))
	if k == "status":
		k += ":" + String(op.get("s", ""))
	elif k == "heal_self":
		k = "heal"
	return I18n.t(PURPOSE[k]) if PURPOSE.has(k) else I18n.t("Effect Check")


## What a coin decides between `heads` and `tails` (two lists of attack steps): the first
## step that does something, heads first.
static func purpose_either(heads: Array, tails: Array) -> String:
	for o: Dictionary in heads + tails:
		if String(o.get("op", "")) != "fail":
			return purpose_of(o)
	return I18n.t("Attack Check")


## Flip a coin for card `at`; `why` says what for (see flips()). Returns true for heads.
func flip(at: Card, why := {}) -> bool:
	return (await flips(1, at, why))[0]


## Flip `n` coins for card `at`, all at the same time, in the coin toss window. Returns
## true for each heads, in order. `why` is shown in the window: "purpose" what the toss
## decides ("Paralyze Check"), "effect" the attack, ability or rule it is for, and "p"
## the player who flips (the owner of `at` when not given), all translated already.
## `tags` may name what each coin is flipped for.
func flips(n: int, at: Card = null, why := {}, tags: Array = []) -> Array:
	var res: Array = []
	for i in n:
		res.append(g.rng.randf() < 0.5)
	if n <= 0:
		return res
	if g.coin_tex.is_empty():
		g.coin_tex = [g.table.load_image_tex("res://art/coin/heads"), g.table.load_image_tex("res://art/coin/tails")]
	Sfx.play("coin_toss")
	var info := {
		"p": int(why.get("p", at.owner_id if at != null else 0)),
		"card": at.data.name if at != null else "",
		"effect": String(why.get("effect", "")),
		"purpose": String(why.get("purpose", tr("Coin Toss"))),
	}
	await g.hud.coin_toss(res, g.coin_tex[0], g.coin_tex[1], info, tags)
	Sfx.play("coin_heads" if res.has(true) else "coin_tails")
	for heads: bool in res:
		g.journal.note(tr("coin flip: %s") % (tr("heads") if heads else tr("tails")), "#heads" if heads else "#tails")
	# Long enough for the result to be read and the window to have gone before
	# anything else happens.
	await g.wait(1.4)
	return res


## Have player `p` choose up to `n` cards of kind `what` from their hand. When it takes
## the whole hand (`n` or fewer cards, all of kind `what`) there is nothing to choose and
## both players know which cards go: they are taken at once, for a person too.
func pick_hand(p: int, n: int, title: String, what := "any") -> Array:
	var out: Array = []
	var hand: Array = g.P[p].hand
	if not hand.is_empty() and hand.size() <= n and hand.all(func(h: Card) -> bool: return DB.matches(h.data, what)):
		return hand.duplicate()
	# A person picks all of them in one window.
	if g.human(p):
		var all: Array = hand.filter(func(h: Card) -> bool: return DB.matches(h.data, what))
		var take := mini(n, all.size())
		if take > 0:
			var label := title if take == 1 else tr("%s  (%d cards)") % [title, take]
			for i: int in await choose_cards(label, all.map(func(h: Card) -> Dictionary: return g.table.tile(h)), take):
				if i >= 0 and i < all.size() and not out.has(all[i]):
					out.append(all[i])
		return out
	for k in n:
		var opts: Array = g.P[p].hand.filter(func(h: Card) -> bool: return not out.has(h) and DB.matches(h.data, what))
		if opts.is_empty():
			break
		out.append(g.ai.spare_card(p, opts))
	return out


## Have player `p` choose one of their Benched creatures: the human clicks one, the AI
## takes the best fighter.
func pick_bench(p: int, hint: String) -> Card:
	var pl: Dictionary = g.P[p]
	if pl.bench.is_empty():
		return null
	var c: Card = null
	if g.online and p == 1:
		var k := int((await g.netplay.take("b"))[1])
		if k >= 0 and k < pl.bench.size():
			c = pl.bench[k]
	elif pl.bench.size() == 1:
		# Only one to choose from: it is taken at once.
		c = pl.bench[0]
	elif not g.auto and p == 0 and not (g.online and g.bot):
		var prev := g.phase
		g.phase = "promote"
		g.controls.close_menu()
		g.hud.hide_cards()
		g.hud.set_hint(hint)
		g.refresh()
		var t: Variant = await g.target_chosen
		c = t as Card
		g.phase = prev
		g.hud.set_hint("")
		g.refresh()
	if c == null or not pl.bench.has(c):
		c = g.combat.best_bench(p)
	if g.online and p == 0:
		g.net.send(["b", pl.bench.find(c)])
	return c
