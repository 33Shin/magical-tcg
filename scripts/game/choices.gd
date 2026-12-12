class_name GameChoices
extends RefCounted
## The choices a player makes during an effect: picking cards, creatures and options,
## coin flips, and showing cards.

var g: Game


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
## search of the deck is also the player's look at what the deck holds.
func choose_cards(title: String, items: Array, need: int, least := -1, order := false, always := false) -> Array:
	var open: Array = range(items.size()).filter(func(i: int) -> bool: return items[i].get("on", true))
	need = mini(need, open.size())
	var picks: Array = []
	if need <= 0:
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
	if not always and open.size() == need and (least < 0 or least >= need) and not (order and need > 1):
		if g.online:
			for i: int in open:
				g.net.send(["c", i])
		return open
	var prev := g.phase
	g.phase = "choose"
	g.controls.close_menu()
	g.hud.show_cards(title, items, true, need, least, order)
	g.refresh()
	picks = await g.cards_chosen
	g.hud.hide_cards()
	g.phase = prev
	g.refresh()
	if g.online:
		for i: int in picks:
			g.net.send(["c", i])
		for k in need - picks.size():
			g.net.send(["c", -1])
	return picks


## Show the human a window of cards none of which can be picked, with `note` standing out
## at its top, and wait for the main button (Done). Used when a search finds nothing:
## the player still sees the deck. Nothing is sent online, and only the person at this
## screen sees it.
func look_through(title: String, items: Array, note: String) -> void:
	if g.auto or (g.online and (g.asking == 1 or g.bot)):
		return
	var prev := g.phase
	g.phase = "choose"
	g.controls.close_menu()
	g.hud.show_cards(title, items, true, 0, 0, false, note)
	g.refresh()
	await g.cards_chosen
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
		return g.table.tile(h.data, true, mark if taken.call(h) else ""))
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
		items.append(g.table.tile(pile[i].data))
	g.hud.show_cards((tr("Your Ashes  ·  %d cards") if p == 0 else tr("Opponent's Ashes  ·  %d cards")) % pile.size(), items, false)


## Open a window showing a creature with everything attached to it: its earlier
## stages, Gear and Energy.
func view_creature(c: Card) -> void:
	var where := tr("Vanguard") if c.zone == "active" else tr("Reserve")
	var st := g.status.status_text(c)
	var items: Array = [g.table.tile(c.data, true, tr("%s  ·  HP %d  ·  %d damage") % [where, c.max_hp, c.max_hp - c.hp])]
	items[0].note = st
	for i in range(c.under.size() - 1, -1, -1):
		items.append(g.table.tile(c.under[i].data, true, tr("Ascended from")))
	if c.tool != null:
		items.append(g.table.tile(c.tool.data, true, tr("Relic")))
	for t: Card in c.charms:
		items.append(g.table.tile(t.data, true, tr("Tactic")))
	for e: Card in c.attached:
		items.append(g.table.tile(e.data, true, tr("Crystal")))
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


## Have player `p` choose up to `n` cards of kind `what` from their hand.
func pick_hand(p: int, n: int, title: String, what := "any") -> Array:
	var out: Array = []
	# A person picks all of them in one window.
	if g.human(p):
		var all: Array = g.P[p].hand.filter(func(h: Card) -> bool: return DB.matches(h.data, what))
		var take := mini(n, all.size())
		if take > 0:
			var label := title if take == 1 else tr("%s  (%d cards)") % [title, take]
			for i: int in await choose_cards(label, all.map(func(h: Card) -> Dictionary: return g.table.tile(h.data)), take):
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
