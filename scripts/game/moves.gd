class_name GameMoves
extends RefCounted
## Moving cards: drawing, playing them, evolving, attaching, searching the deck,
## discarding and the other ways cards change zone.

var g: Game

## Where the Field card in play lies.
const FIELD_POS := Vector3(-6.4, 0.02, 0.0)
const FIELD_S := 0.72
## What a search asks for, as a window's title says it: shown as tr(WHAT_NAME[what]).
const WHAT_NAME := {
	"basic":
		"a Base creature", #i18n
	"evolve":
		"an Ascension card", #i18n
	"energy":
		"a basic Crystal", #i18n
	"unit":
		"a creature", #i18n
	"anyenergy":
		"a Crystal", #i18n
	"tactic":
		"a Tactic", #i18n
	"normal":
		"a Cantrip", #i18n
	"divine":
		"a Divine Tactic", #i18n
	"any":
		"a card", #i18n
}


func _init(game: Game) -> void:
	g = game


func draw_card(p: int, present := true) -> void:
	var pl: Dictionary = g.P[p]
	if pl.deck.is_empty():
		return
	var start := g.rules.deck_top(p)
	var d: Dictionary = pl.deck.pop_back()
	var c := g.rules.make_card(d, p)
	c.position = start
	c.quaternion = Card.FLAT_DOWN
	c.scale = Vector3.ONE * Game.PILE_S
	g.table.update_deck(p)
	# The same sound whoever draws: what both players can see sounds the same for both.
	Sfx.play("card_draw")
	await into_hand(p, c, present, -1.0, Game.DRAW_SPEED)


## Fly a card from wherever it lies into the player's hand, flipping it face up for
## the human. `side` picks which half of the screen the card is presented on.
func into_hand(p: int, c: Card, present: bool, side: float, speed := 1.0) -> void:
	var pl: Dictionary = g.P[p]
	var start := c.position
	g.table.printed(c)
	c.zone = "hand"
	c.flying = true
	pl.hand.append(c)
	g.table.layout_hand(p, 0.3 / speed)
	var n: int = pl.hand.size()
	var s := g.table.hand_slot(p, n - 1, n)
	var end: Vector3 = s[0]
	if p == 0 and present:
		# Snap up off the table and flip towards the viewer, hang there, then let the
		# spring carry it down into the fan.
		var rv := g.cam_xf * Vector3(1.5 * side, -0.55, -4.5)
		c.fly(start + Vector3(-0.2 * side, 2.6, -0.3), rv + g.cam_xf.basis * Vector3(1.6 * side, -0.6, -0.4), rv, g.cam_q * Quaternion(Vector3.UP, -0.12 * side), Game.HAND_S * 0.95, 0.5 / speed, 0.0, Tween.TRANS_QUAD, Tween.EASE_OUT)
		await g.wait(0.66 / speed)
		c.flying = false
		g.table.layout_hand(p, 0.26 / speed)
		await g.wait(0.3 / speed)
		g.refresh()
		return
	var dur := (0.82 if p == 0 else 0.62) / speed
	if p == 0:
		# Lift off the library, sweep high across the table towards the viewer, then
		# drop into the fan: one big arc, flipping face-up on the way.
		c.fly(start + Vector3(0.6, 5.5, -1.0), g.cam_xf * Vector3(-0.5, 1.15, -4.0), end, s[1], s[2], dur, 0.1 / speed)
	else:
		c.fly(start + Vector3(-1.0 * side, 4.5, 1.2), end + g.cam_xf.basis * Vector3(2.2 * side, -1.8, -1.0), end, s[1], s[2], dur, 0.0)
	await g.wait(dur)
	c.flying = false
	g.table.layout_hand(p, 0.2 / speed)
	if p == 0:
		g.refresh()


## Raise the card over its slot, then drive it into the table.
func slam(c: Card, big: bool) -> void:
	var pos: Vector3 = c.home[0]
	var q: Quaternion = c.home[1]
	var s: float = c.home[2]
	# A face-down card gives nothing away, its element's colour included.
	var col: Color = Color(0.75, 0.78, 0.85) if c.hidden else DB.col(c.data.elem)
	var rise := 0.42 if big else 0.24
	c.flying = true
	# Wind-up: the card rears back towards the viewer at the top of its rise, then
	# flattens out as it accelerates into the table.
	var wind := q * Quaternion(Vector3.RIGHT, 0.42 if big else 0.22)
	var up := s * (1.7 if big else 1.25)
	c.move(_in_view(pos + Vector3(0, 3.4 if big else 1.5, 0.5), wind, up), wind, up, rise, Vector3(0, 0.8, 0), Tween.TRANS_CUBIC, Tween.EASE_OUT)
	await g.wait(rise + (0.28 if big else 0.03))
	c.move(pos, q, s, 0.11, Vector3.ZERO, Tween.TRANS_QUART if big else Tween.TRANS_QUAD, Tween.EASE_IN)
	await g.wait(0.11)
	c.flying = false
	Sfx.play("creature_slam" if big else "creature_land")
	c.punch(0.22 if big else 0.14)
	g.table.thump(pos, 3.2 if big else 1.0, c)
	if big:
		g.table.hitstop(0.09)
	g.fx.burst(pos, Color(0.9, 0.85, 0.75).lerp(col, 0.35), 46 if big else 20, 6.5 if big else 3.2, true, 0.8, 0.5 if big else 0.3)
	g.fx.shockwave(pos, col, 3.8 if big else 1.5, 0.75 if big else 0.5)
	if big:
		g.fx.shockwave(pos, Color.WHITE, 2.2, 0.45)
		g.fx.light(pos, col, 9.0, 0.9)
		g.fx.flash(pos + Vector3(0, 0.4, 0), col.lerp(Color.WHITE, 0.4), 5.0, 0.4)
		g.fx.burst(pos + Vector3(0, 0.2, 0), col, 40, 7.0, false, 0.9, 0.22, Vector3(0, -5, 0))
		c.flash(Color.WHITE, 0.5)
		g.table.shake(0.95)
	else:
		g.table.shake(0.3)
	await g.wait(0.28 if big else 0.12)


## `pos`, moved across the view just far enough that a card there, turned `q` and `s`
## large, is whole on the screen: over the far side of the table a big card held high
## would be cut off by the top of it.
func _in_view(pos: Vector3, q: Quaternion, s: float) -> Vector3:
	const EDGE := 30.0
	var mid := g.cam.unproject_position(pos)
	var r := Rect2(mid, Vector2.ZERO)
	for k: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		r = r.expand(g.cam.unproject_position(pos + q * Vector3(k.x * CardMesh.W * 0.5, k.y * CardMesh.H * 0.5, 0.0) * s))
	var view := g.get_viewport().get_visible_rect().grow(-EDGE)
	var by := Vector2.ZERO
	for i in 2:
		if r.position[i] < view.position[i]:
			by[i] = view.position[i] - r.position[i]
		elif r.end[i] > view.end[i]:
			by[i] = view.end[i] - r.end[i]
	if by == Vector2.ZERO:
		return pos
	var depth := -(g.cam.global_transform.affine_inverse() * pos).z
	return pos + g.cam.project_position(mid + by, depth) - g.cam.project_position(mid, depth)


## Play a card from hand. Cards that go onto a creature (Energy, evolutions, aimed
## tactics) use `target` if it is legal, otherwise ask for one; cancelling returns
## the card to the hand.
func play_card(p: int, c: Card, target: Card = null) -> void:
	# The opponent's set-up plays of an online game happen while this player is busy
	# with their own, and must not lock their input.
	var hold := 0 if (g.online and g.setup and p == 1) else 1
	g.busy += hold
	var pl: Dictionary = g.P[p]
	if g.online and p == 0:
		g.net.send(["play", c.net_id, target.net_id if target != null else ""])
	c.set_glow(Color.WHITE, 0.0)
	if g.rules.needs_target(c):
		var opts := g.rules.targets_for(p, c)
		if not opts.has(target):
			target = null
			if opts.size() == 1:
				target = opts[0]
			elif opts.size() > 1:
				if g.human(p):
					if p == 0:
						var st := g.table.stack_slot()
						c.set_orb(false)
						c.flying = true
						c.vel = c.vel.limit_length(10.0)
						c.settle(st[0], st[1], st[2], 0.3, 0.62)
					target = await g.choices.pick_target(c, opts)
					c.flying = false
				else:
					target = g.ai.target(p, c, opts)
		if target == null or g.over:
			g.table.layout_hand(p, 0.25)
			g.busy -= hold
			g.refresh()
			return
	pl.hand.erase(c)
	# On its way the card is drawn over the hands wherever it crosses them.
	var fly := g.choices.fly_layer()
	fly.watch(c)
	# A seal unwinds back into its card as it goes on its way. A bound Tactic dropped onto a
	# creature that way goes straight to bind, as an Ascending creature goes straight onto
	# the one beneath, without first being shown on the stack.
	if c.is_orb() and c.data.type != "energy":
		if seal_direct(c):
			c.set_meta("direct", true)
		c.set_orb(false)
	g.table.layout_hand(p, 0.3)
	g.refresh()
	match c.data.type:
		"energy":
			var free := g.rules.free_energy(p, c, target)
			var was: bool = pl.energy_played
			await attach_energy(p, c, target)
			if free:
				pl.energy_played = was
			# A Crystal that does something when it is bound from the hand names a tactic
			# effect as its "bind_fx": it happens to the creature it went on.
			if c.data.has("bind_fx") and c.host == target:
				g.journal.note(tr("%s takes effect on %s") % [c.data.name, target.data.name], target, c)
				await Effects.of("tactic", c.data.bind_fx).run(g, p, c, target)
				await g.combat.check_ko()
		"unit":
			if c.data.stage == 0:
				await place_basic(p, c)
			else:
				await evolve(p, c, target)
		"tactic":
			await run_tactic(p, c, target)
		"gear":
			await attach_gear(p, c, target)
		"field":
			await play_field(p, c)
	fly.unwatch(c)
	g.busy -= hold
	g.refresh()


func place_basic(p: int, c: Card) -> void:
	var pl: Dictionary = g.P[p]
	if pl.active == null:
		pl.active = c
		c.zone = "active"
	else:
		pl.bench.append(c)
		c.zone = "bench"
	c.fresh = true
	# During set-up the opponent's creatures go down unseen; do_setup turns them over.
	if g.setup and p == 1:
		c.hidden = true
		c.set_labels(false)
	g.status.update_status(c)
	g.journal.note(tr("P%d plays %s") % [p, c.data.name], c)
	g.table.layout_field(p, 0.3, c)
	await slam(c, false)
	await on_enter(p, c)


## `c` takes the place of `t`, keeping its damage, Energy, Gear and earlier stages.
## Evolving removes every Special Condition.
func evolve(p: int, c: Card, t: Card) -> void:
	var pl: Dictionary = g.P[p]
	var col: Color = DB.col(c.data.elem)
	if pl.active == t:
		pl.active = c
		c.zone = "active"
	else:
		pl.bench[pl.bench.find(t)] = c
		c.zone = "bench"
	c.under = t.under.duplicate()
	c.under.append(t)
	c.attached = t.attached
	c.tool = t.tool
	c.charms = t.charms
	c.shield = t.shield
	var taken: int = t.max_hp - t.hp
	t.attached = []
	t.under = []
	t.charms = []
	# Counters (Larder ...) stay with the creature as it ascends.
	if t.has_meta("counters"):
		c.set_meta("counters", t.get_meta("counters"))
	reset_unit(t)
	for e: Card in c.attached + c.charms:
		e.host = c
	if c.tool != null:
		c.tool.host = c
		Effects.of("passive", c.tool.data.op).equipped(g, c, int(c.tool.data.n), false)
	for u: Card in c.under:
		u.host = c
		u.zone = "under"
		u.set_labels(false)
		u.set_glow(Color.WHITE, 0.0)
	g.journal.note(tr("P%d ascends %s into %s") % [p, t.data.name, c.data.name], c)
	# The card falls clean: the damage it inherits shows only once it has landed on the
	# creature beneath.
	c.hp = c.max_hp
	c.refresh_stats()
	# The conditions were on the card beneath, which has just been reset; clear the new
	# card too rather than trust that it came into play clean.
	g.status.cure(c)
	c.fresh = true
	var big: bool = c.data.stage >= 2
	Sfx.play("evolve")
	t.flash(Color.WHITE, 0.7)
	g.fx.shockwave(t.position, col, 1.8, 0.55)
	g.fx.burst(t.position + Vector3(0, 0.15, 0), col.lerp(Color.WHITE, 0.4), 34, 2.6, false, 0.9, 0.18, Vector3(0, 4.5, 0))
	g.fx.light(t.position, col, 5.0, 0.7)
	g.table.layout_field(p, 0.3, c)
	# Creatures lie behind their player's hand: the card rearing up from one (most of all
	# from the Reserve) is drawn over the hand, not hidden behind it.
	var over := not c.hidden
	if over:
		g.choices.fly_layer().lift(c)
	await slam(c, big)
	if over:
		g.choices.fly_layer().drop(c)
	c.hp = c.max_hp - taken
	c.refresh_stats()
	c.flash(col.lerp(Color.WHITE, 0.5), 0.5)
	await on_enter(p, c)


## Abilities that trigger when the card comes into play from the hand.
func on_enter(p: int, c: Card) -> void:
	var ab := g.rules.ability_of(c, "enter")
	if ab.is_empty() or g.setup or g.over:
		return
	var col: Color = DB.col(c.data.elem)
	g.journal.note("%s: %s" % [c.data.name, ab.name], c)
	Sfx.play("ability_trigger")
	g.fx.number(c.position + Vector3(0, 0.9, 0), ab.name, col.lightened(0.45))
	await g.wait(0.5)
	if ab.get("flip", false) and not await g.choices.flip(c, {"effect": ab.name, "purpose": GameChoices.purpose_of(ab)}):
		Sfx.play("no_effect")
		g.fx.number(c.position + Vector3(0, 0.6, 0), tr("No effect"), Color(0.8, 0.8, 0.85))
		await g.wait(0.4)
		return
	await Effects.of("ability", ab.op).use(g, c, ab, null)


## Whether bound card `c`, dropped as its bubble, can go straight to bind: it asks
## nothing more of the player on the way (no cost to pay, no coin to flip).
func seal_direct(c: Card) -> bool:
	return DB.binds(c.data) and (c.data.get("cost", {}) as Dictionary).is_empty() and not c.data.get("flip", false)


## Attach a Gear card to creature `t`.
func attach_gear(p: int, c: Card, t: Card) -> void:
	var col: Color = DB.col(c.data.elem)
	t.tool = c
	c.zone = "attached"
	c.host = t
	Effects.of("passive", c.data.op).equipped(g, t, int(c.data.n), true)
	g.journal.note(tr("P%d binds %s to %s") % [p, c.data.name, t.data.name], t, c)
	var ts: float = t.home[2]
	c.flying = true
	c.move(t.position + Vector3(-0.5 * ts, 1.3, 0.2), Card.FLAT_UP, ts * 0.85, 0.3, Vector3(0, 0.8, 0), Tween.TRANS_CUBIC, Tween.EASE_OUT)
	await g.wait(0.36)
	c.flying = false
	g.table.layout_field(p, 0.2)
	await g.wait(0.13)
	Sfx.play("relic_bind")
	t.flash(col, 0.5)
	t.punch(0.12)
	g.fx.shockwave(t.position, col, 1.4, 0.5)
	await g.wait(0.28)


## Put a Field card into play, discarding the one already there.
func play_field(p: int, c: Card) -> void:
	var col: Color = DB.col(c.data.elem)
	if g.field != null:
		Sfx.play("domain_replaced")
		to_grave(g.field)
	g.field = c
	c.zone = "field"
	g.journal.note(tr("P%d plays the Domain %s") % [p, c.data.name], c)
	Sfx.play("domain_cast")
	c.flying = true
	c.move(FIELD_POS, Card.FLAT_UP, FIELD_S, 0.5, Vector3(0, 2.2, 0), Tween.TRANS_CUBIC, Tween.EASE_IN_OUT)
	await g.wait(0.55)
	c.flying = false
	c.home = [FIELD_POS, Card.FLAT_UP, FIELD_S]
	Sfx.play("domain_land")
	g.fx.shockwave(FIELD_POS, col, 3.2, 0.7)
	g.fx.light(FIELD_POS, col, 6.0, 0.8)
	g.table.shake(0.25)
	g.hud.banner(c.data.name, col.lightened(0.35), 0.5)
	await g.wait(0.6)


func attach_energy(p: int, c: Card, t: Card) -> void:
	var col: Color = DB.col(c.data.elem)
	g.P[p].energy_played = true
	t.attached.append(c)
	c.zone = "attached"
	c.host = t
	var ts: float = t.home[2]
	c.flying = true
	if c.is_orb():
		# A dragged Energy arrives as its orb: it glides to the middle of the creature
		# and sinks in, and waves of its colour roll out across the card. The Energy
		# card itself then slides out from underneath into its usual place.
		g.journal.note(tr("P%d binds %s to %s") % [p, c.data.name, t.data.name], t, c)
		# One unbroken dive that starts the instant the card is let go; the wave
		# breaks out as the orb reaches the card rather than after it has gone.
		c.move(t.position + Vector3(0, 0.06, 0), Card.FLAT_UP, 0.03, 0.2, Vector3.ZERO, Tween.TRANS_QUAD, Tween.EASE_OUT)
		await g.wait(0.11)
		Sfx.play("orb_sink")
		Sfx.play("energy_bind")
		t.wave(col)
		t.punch(0.1)
		g.fx.burst(t.position + Vector3(0, 0.15, 0), col, 14, 1.8, false, 0.6, 0.12, Vector3(0, 2.5, 0))
		await g.wait(0.4)
		c.set_orb(false, true)
		c.flying = false
		g.table.layout_field(p, 0.3)
		await g.wait(0.3)
		return
	c.move(t.position + Vector3(0.5 * ts, 1.3, 0.2), Card.FLAT_UP, ts * 0.85, 0.3, Vector3(0, 0.8, 0), Tween.TRANS_CUBIC, Tween.EASE_OUT)
	await g.wait(0.36)
	c.flying = false
	g.table.layout_field(p, 0.2)
	await g.wait(0.13)
	Sfx.play("energy_bind")
	t.flash(col, 0.5)
	t.punch(0.12)
	g.fx.shockwave(t.position, col, 1.4, 0.5)
	g.fx.burst(t.position + Vector3(0, 0.15, 0), col, 18, 2.4, false, 0.7, 0.16, Vector3(0, 3, 0))
	await g.wait(0.28)


func run_tactic(p: int, c: Card, target: Card) -> void:
	var col: Color = DB.col(c.data.elem)
	var pl: Dictionary = g.P[p]
	c.zone = "stack"
	if c.data.kind == "divine" and c.data.fx != "token_summon":
		pl.divine_played = true
	g.journal.note(tr("P%d plays %s on %s") % [p, c.data.name, target.data.name] if target != null else tr("P%d plays %s") % [p, c.data.name], c, target)
	Sfx.play("tactic_cast")
	# A bound Tactic dropped onto a creature as its bubble skips the stack: it flies from
	# where it was let go straight to its place on the creature.
	if c.get_meta("direct", false):
		c.remove_meta("direct")
		await Effects.of("tactic", c.data.fx).run(g, p, c, target)
		if c.zone == "stack":
			to_grave(c)
		await g.combat.check_ko()
		return
	var st := g.table.stack_slot()
	if p == 0:
		# Released from the hand: keep the throw's momentum and swing onto the stack.
		c.vel = c.vel.limit_length(10.0)
		c.settle(st[0], st[1], st[2], 0.3, 0.62)
	else:
		c.move(st[0], st[1], st[2], 0.4, g.cam_xf.basis * Vector3(0, 0.7, 1.2), Tween.TRANS_BACK, Tween.EASE_OUT)
	await g.wait(0.45)
	c.set_glow(col, 1.0)
	await g.wait(0.4)
	c.punch(0.1)
	Sfx.play("tactic_trigger")
	c.flash(col.lerp(Color.WHITE, 0.5), 0.4)
	await pay_cost(p, c, target)
	var ok := true
	if c.data.get("flip", false):
		ok = await g.choices.flip(c, {"purpose": GameChoices.purpose_of(c.data, "fx")})
	if ok:
		await Effects.of("tactic", c.data.fx).run(g, p, c, target)
	else:
		Sfx.play("no_effect")
		g.fx.number(c.position + Vector3(0, 0.4, 0), tr("No effect"), Color(0.8, 0.8, 0.85))
	await g.wait(0.3)
	c.set_glow(col, 0.0)
	# A card that was played as a creature has left the stack and stays in play.
	if c.zone == "stack":
		to_grave(c)
	await g.wait(0.5)
	await g.combat.check_ko()


## Take the card at `at` out of player `p`'s deck, lying face down on top of the pile.
func take_from_deck(p: int, at: int) -> Card:
	var deck: Array = g.P[p].deck
	var d: Dictionary = deck[at]
	deck.remove_at(at)
	var c := g.rules.make_card(d, p)
	c.snap(g.rules.deck_top(p), Card.FLAT_DOWN, Game.PILE_S)
	g.table.update_deck(p)
	return c


## Look through the whole deck, take one card of kind `what` into the hand, shuffle.
## The card is held up for both players on its way to the hand. `shuffle` false leaves
## out the shuffle animation, for a deck that was just seen shuffling.
func search_deck(p: int, what: String, shuffle := true) -> Dictionary:
	var pl: Dictionary = g.P[p]
	var deck: Array = pl.deck
	var pick := -1
	if not deck.any(func(d: Dictionary) -> bool: return DB.matches(d, what)):
		# Nothing to find: a person still looks through the deck, told so, and goes on.
		if g.human(p):
			await g.choices.look_through(tr("Your deck  ·  choose %s") % tr(WHAT_NAME[what]), _deck_tiles(deck, what), tr("No card in your deck is %s. Look through it, then press Done.") % tr(WHAT_NAME[what]))
		g.journal.note(tr("P%d searches the deck and finds nothing") % p)
		g.rules.mix(deck)
		if shuffle:
			await g.table.shuffle_anim(p)
		return {}
	if g.human(p):
		Sfx.play("deck_search")
		pick = await pick_from_deck(p, tr("Your deck  ·  choose %s") % tr(WHAT_NAME[what]), func(d: Dictionary) -> bool: return DB.matches(d, what))
	else:
		pick = g.ai.search(p, what)
	if pick < 0:
		return {}
	var c := take_from_deck(p, pick)
	var d: Dictionary = c.data
	g.rules.mix(deck)
	g.journal.note(tr("P%d searches the deck for %s") % [p, d.name], d)
	await g.choices.reveal_to_hand(p, [c])
	if shuffle:
		await g.table.shuffle_anim(p)
	return d


## Show a person (ask Game.human(p) first) the whole of player `p`'s deck and wait until
## they take one of the cards `ok` allows: those are lit, the rest are only there to be
## seen. Returns the card's place in the deck, or -1 if none was taken. The window opens
## even when a single card can be taken: a search is also the player's look at what the
## deck still holds.
func pick_from_deck(p: int, title: String, ok: Callable) -> int:
	var deck: Array = g.P[p].deck
	# Shown in the deck's own order, top card first (the top is the end of the array).
	# The deck is shuffled afterwards, so the order seen here tells nothing later.
	var order: Array = range(deck.size())
	order.reverse()
	var items: Array = order.map(func(i: int) -> Dictionary: return g.table.tile(deck[i], ok.call(deck[i])))
	var k: int = await g.choices.choose_card(title, items, true)
	if k < 0 or k >= order.size() or not ok.call(deck[order[k]]):
		return -1
	return order[k]


## A deck's cards as tiles for a card window, top card first, the ones of kind `what` lit.
func _deck_tiles(deck: Array, what: String) -> Array:
	var items: Array = []
	for i in range(deck.size() - 1, -1, -1):
		items.append(g.table.tile(deck[i], DB.matches(deck[i], what)))
	return items


## Take up to `n` cards of kind `what` from the discard pile into the hand: a person
## asked for more than one may take fewer, or none.
func recover(p: int, what: String, n: int) -> void:
	# A person picks all of them in one window.
	var picked: Array = []
	var person := g.human(p)
	if person:
		var all := g.rules.grave_cards(p, what)
		var take := mini(n, all.size())
		if take > 0:
			var title := tr("Your Ashes  ·  choose %s") % tr(WHAT_NAME[what])
			if n > 1:
				title += "  " + tr("(up to %d cards)") % take
			for i: int in await g.choices.choose_cards(title, all.map(func(x: Card) -> Dictionary: return g.table.tile(x)), take, 0 if n > 1 else -1):
				picked.append(all[clampi(i, 0, all.size() - 1)])
	var got: Array = []
	for k in n:
		var opts := g.rules.grave_cards(p, what)
		if opts.is_empty():
			break
		var c: Card = opts[-1]
		if person:
			if k >= picked.size():
				break
			c = picked[k]
		elif what == "unit":
			for x: Card in opts:
				if int(x.data.hp) > int(c.data.hp):
					c = x
		g.journal.note(tr("P%d recovers %s from the Ashes") % [p, c.data.name], c)
		g.P[p].grave.erase(c)
		got.append(c)
	restack_grave(p)
	# Held up for both players together, then into the hand.
	await g.choices.reveal_to_hand(p, got)


## Close up the gaps in a discard pile after a card left it.
func restack_grave(p: int) -> void:
	var pile: Array = g.P[p].grave
	for i in pile.size():
		var c: Card = pile[i]
		var base: Vector3 = g.grave_pos[p]
		c.settle(base + Vector3(0, i * Game.CARD_STEP + 0.02, 0), Card.FLAT_UP, Game.PILE_S, 0.2)


## Move an Energy card from its owner's discard pile onto creature `t`.
func attach_from_grave(e: Card, t: Card) -> void:
	var p := e.owner_id
	var col: Color = DB.col(e.data.elem)
	g.P[p].grave.erase(e)
	restack_grave(p)
	t.attached.append(e)
	e.zone = "attached"
	e.host = t
	g.journal.note(tr("%s is bound to %s from the Ashes") % [e.data.name, t.data.name], t, e)
	var ts: float = t.home[2]
	e.flying = true
	e.move(t.position + Vector3(0.5 * ts, 1.3, 0.2), Card.FLAT_UP, ts * 0.85, 0.4, Vector3(0, 1.4, 0), Tween.TRANS_CUBIC, Tween.EASE_IN_OUT)
	await g.wait(0.45)
	e.flying = false
	g.table.layout_field(t.owner_id, 0.2)
	Sfx.play("energy_rekindle")
	t.flash(col, 0.5)
	t.punch(0.12)
	g.fx.shockwave(t.position, col, 1.4, 0.5)
	await g.wait(0.3)
	g.refresh()


## Discard a card onto its owner's pile.
## `dur` is how long the card takes to land on the pile.
func to_grave(c: Card, dur := 0.5) -> void:
	var p := c.owner_id
	# A Crystal with "returns": "hand" that would go to the Ashes from play goes back to
	# its owner's hand instead (it is in the hand at once; only the flight takes time).
	if c.zone == "attached" and c.data.get("returns", "") == "hand":
		c.host = null
		c.armed = false
		c.set_glow(Color.WHITE, 0.0)
		g.journal.note(tr("%s returns to P%d's hand") % [c.data.name, p], c)
		into_hand(p, c, false, -1.0)
		return
	var gp := g.rules.grave_top(p)
	g.P[p].grave.append(c)
	c.zone = "grave"
	c.host = null
	c.flying = false
	c.armed = false
	c.set_glow(Color.WHITE, 0.0)
	if c.data.type == "unit":
		reset_unit(c)
		c.set_labels(true)
	g.table.printed(c)
	if g.field == c:
		g.field = null
	c.land(gp, Card.FLAT_UP, Game.PILE_S, dur, Vector3(0, 1.5, 0))


## Return a creature card to its printed state when it leaves play.
func reset_unit(c: Card) -> void:
	c.max_hp = int(c.data.hp)
	c.hp = c.max_hp
	c.poison = false
	c.burn = false
	c.cond = ""
	c.shield = false
	c.marks = {}
	if c.has_meta("counters"):
		c.remove_meta("counters")
	c.poison_n = 10
	c.weak_as = ""
	c.resist_as = ""
	c.last_hit = 0
	c.last_fx = []
	c.locked = []
	c.tool = null
	c.set_bound_icons(1, [])
	c.set_bound_icons(-1, [])
	c.fresh = false
	c.armed = false
	c.ability_used = false
	if g.faces.has(c.data.name):
		c.set_face(g.faces[c.data.id])
	c.refresh_stats()
	g.status.update_status(c)


## Discard `n` Energy cards from a creature, those of `elem` first.
## Discard `n` Energy from creature `c` (of element `elem` where it has some). Player
## `by` is the one doing it: the human picks which cards in a window whenever there is
## a real choice, the AI takes them from the top.
func discard_energy(c: Card, n: int, elem: String, by: int) -> void:
	var done := 0
	while done < n and not c.attached.is_empty():
		var pool: Array = c.attached.filter(func(x: Card) -> bool: return x.data.elem == elem)
		if pool.is_empty():
			pool = c.attached.duplicate()
		var gone: Array = [pool[-1]]
		var names := {}
		for x: Card in pool:
			names[x.data.name] = true
		var left := n - done
		if pool.size() > left and names.size() > 1 and g.human(by):
			# Everything still owed is picked in one window.
			var items: Array = []
			for x: Card in pool:
				items.append(g.table.tile(x))
			var title := tr("%s  ·  choose a crystal to discard") % c.data.name if left == 1 else tr("%s  ·  choose %d crystals to discard") % [c.data.name, left]
			var ks := await g.choices.choose_cards(title, items, left)
			if not ks.is_empty():
				gone = []
				for k: int in ks:
					gone.append(pool[clampi(k, 0, pool.size() - 1)])
		for e: Card in gone:
			if not c.attached.has(e):
				continue
			c.attached.erase(e)
			g.journal.note(tr("%s is discarded from %s") % [e.data.name, c.data.name], c, e)
			to_grave(e)
			Sfx.play("energy_discard")
		done += gone.size()
	g.table.layout_field(c.owner_id, 0.25)


func discard_from_hand(p: int, cards: Array) -> void:
	# The opponent's hand is hidden: the cards it throws away fly up to the reveal row in
	# the middle of the screen and straight on to the Ash pile, the same motion as cards
	# shown on their way back into the deck, without the pause to read them.
	if p == 1 and not cards.is_empty():
		for c: Card in cards:
			g.P[p].hand.erase(c)
		g.table.layout_hand(p, 0.25)
		await g.choices.show_cards(cards, 0.0)
		for c: Card in cards:
			g.journal.note(tr("P%d discards %s") % [p, c.data.name], c)
			to_grave(c, 0.35)
			g.get_tree().create_timer(0.3).timeout.connect(func() -> void: Sfx.play("hand_discard"))
			await g.wait(0.08)
		await g.wait(0.45)
		return
	for c: Card in cards:
		g.P[p].hand.erase(c)
		g.journal.note(tr("P%d discards %s") % [p, c.data.name], c)
		to_grave(c)
		Sfx.play("hand_discard")
		await g.wait(0.12)
	g.table.layout_hand(p, 0.25)
	await g.wait(0.3)


## Shuffle cards (from the hand or anywhere else) into their owner's deck. With `show`
## they are first held up in the middle of the screen for both players. Show them only when the
## effect picks out certain cards (a creature, a Tactic ...), so the other player can
## see the pick was legal; a whole hand going back unpicked goes face down.
func return_to_deck(p: int, cards: Array, shuffle := true, show := true) -> void:
	var pl: Dictionary = g.P[p]
	if show and not cards.is_empty():
		for c: Card in cards:
			pl.hand.erase(c)
			pl.grave.erase(c)
		g.table.layout_hand(p, 0.25)
		restack_grave(p)
		await g.choices.show_cards(cards)
	for c: Card in cards:
		pl.hand.erase(c)
		pl.grave.erase(c)
		g.table.printed(c)
		pl.deck.append(Foils.tagged(c.data, c.finish))
		c.zone = "deck"
		c.set_glow(Color.WHITE, 0.0)
		c.flying = true
		c.move(g.rules.deck_top(p), Card.FLAT_DOWN, Game.PILE_S, 0.35, Vector3(0, 1.5, 0), Tween.TRANS_CUBIC, Tween.EASE_IN_OUT)
		Sfx.play("return_to_deck")
		g.get_tree().create_timer(0.4).timeout.connect(c.queue_free)
		await g.wait(0.08)
	await g.wait(0.45)
	g.table.update_deck(p)
	g.table.layout_hand(p, 0.25)
	restack_grave(p)
	if shuffle:
		g.rules.mix(pl.deck)
		await g.table.shuffle_anim(p)


func pay_cost(p: int, c: Card, target: Card) -> void:
	var cost: Dictionary = c.data.get("cost", {})
	var n := int(cost.get("discard", 0))
	if n > 0:
		await discard_from_hand(p, await g.choices.pick_hand(p, n, tr("Choose a card to discard"), cost.get("what", "any")))
	n = int(cost.get("return", 0))
	if n > 0:
		await return_to_deck(p, await g.choices.pick_hand(p, n, tr("Choose a card to shuffle into your deck"), cost.get("what", "any")))
	n = int(cost.get("energy", 0))
	if n > 0:
		var from: Card = null
		if target != null and target.owner_id == p and target.attached.size() >= n:
			from = target
		else:
			var opts: Array = g.rules.creatures(p).filter(func(u: Card) -> bool: return u.attached.size() >= n)
			if opts.is_empty():
				return
			from = opts[0]
			for u: Card in opts:
				if from == g.P[p].active or (u != g.P[p].active and u.attached.size() > from.attached.size()):
					from = u
			if opts.size() > 1 and g.human(p):
				var t := await g.choices.pick_target(c, opts)
				if t != null:
					from = t
		await discard_energy(from, n, "", p)


## Put the top `n` cards of player `p`'s deck into the discard pile.
func mill(p: int, n: int) -> void:
	for i in n:
		if g.P[p].deck.is_empty():
			break
		var d: Dictionary = g.P[p].deck.pop_back()
		var c := g.rules.make_card(d, p)
		c.snap(g.rules.deck_top(p), Card.FLAT_DOWN, Game.PILE_S)
		g.table.update_deck(p)
		g.journal.note(tr("P%d's %s is discarded from the deck") % [p, d.name], d)
		Sfx.play("mill")
		to_grave(c)
		await g.wait(0.3)
	await g.wait(0.3)


## Take the top Evolution card off creature `c`: it goes to its owner's hand (or to the
## discard pile with `to` "grave") and the stage beneath takes over, keeping the
## damage, Energy and Gear but none of the Special Conditions. Returns the creature now
## in play.
func devolve(c: Card, to := "hand") -> Card:
	if c.under.is_empty():
		return c
	var p := c.owner_id
	var pl: Dictionary = g.P[p]
	var t: Card = c.under[-1]
	var taken: int = c.max_hp - c.hp
	g.journal.note(tr("%s descends to %s") % [c.data.name, t.data.name], c)
	t.under = c.under.slice(0, c.under.size() - 1)
	t.attached = c.attached
	var gear: Card = c.tool
	t.charms = c.charms
	c.attached = []
	c.under = []
	c.charms = []
	if pl.active == c:
		pl.active = t
		t.zone = "active"
	else:
		pl.bench[pl.bench.find(c)] = t
		t.zone = "bench"
	reset_unit(c)
	reset_unit(t)
	t.host = null
	t.set_labels(true)
	for e: Card in t.attached + t.charms:
		e.host = t
	for u: Card in t.under:
		u.host = t
	if gear != null:
		t.tool = gear
		gear.host = t
		Effects.of("passive", gear.data.op).equipped(g, t, int(gear.data.n), false)
	t.hp = t.max_hp - taken
	t.fresh = true
	t.refresh_stats()
	g.fx.shockwave(t.position, DB.col(t.data.elem), 1.6, 0.5)
	Sfx.play("devolve")
	c.host = null
	if to == "grave":
		to_grave(c)
	else:
		await into_hand(p, c, false, -1.0)
	g.table.layout_field(p, 0.3)
	g.refresh()
	await g.wait(0.4)
	return t


## Take creature `c` out of play. Its Basic card goes to its owner's hand and every
## other card on it to the discard pile; with `to` "deck" all of them are shuffled
## into the deck instead, and with "hand_all" all of them go to the hand.
func scoop(c: Card, to := "hand") -> void:
	var p := c.owner_id
	var pl: Dictionary = g.P[p]
	var basic: Card = c.under[0] if not c.under.is_empty() else c
	var loose: Array = c.attached + c.under + c.charms
	if c.tool != null:
		loose.append(c.tool)
	if basic != c:
		loose.erase(basic)
		loose.append(c)
	if pl.active == c:
		pl.active = null
	else:
		pl.bench.erase(c)
	c.attached = []
	c.under = []
	c.charms = []
	g.journal.note(tr("%s leaves play") % c.data.name, c)
	Sfx.play("leave_play")
	for e: Card in loose + [basic]:
		e.host = null
		if e.data.type == "unit":
			reset_unit(e)
			e.set_labels(true)
	if to == "deck":
		await return_to_deck(p, loose + [basic])
	else:
		for e: Card in loose:
			if to == "hand_all":
				await into_hand(p, e, false, -1.0)
			else:
				to_grave(e)
		await into_hand(p, basic, false, -1.0)
	g.table.layout_field(p, 0.3)
	g.refresh()
	await g.wait(0.3)
	if pl.active == null and not pl.bench.is_empty() and not g.over:
		await g.combat.promote(p)


## Its owner discards a tactic card that is in play as a creature, with everything on it.
func discard_token(c: Card) -> void:
	var p := c.owner_id
	var pl: Dictionary = g.P[p]
	g.busy += 1
	if g.online and p == 0:
		g.net.send(["toss", c.net_id])
	var loose: Array = c.attached + c.charms
	if c.tool != null:
		loose.append(c.tool)
	if pl.active == c:
		pl.active = null
	else:
		pl.bench.erase(c)
	c.attached = []
	c.charms = []
	g.journal.note(tr("P%d discards %s from play") % [p, c.data.name], c)
	Sfx.play("token_vanish")
	for e: Card in loose:
		to_grave(e)
	to_grave(c)
	g.table.layout_field(p, 0.3)
	g.refresh()
	await g.wait(0.5)
	if pl.active == null and not pl.bench.is_empty() and not g.over:
		await g.combat.promote(p)
	g.busy -= 1
	g.refresh()


## Put creature card `c` from a discard pile onto its owner's Bench, at half HP
## (rounded up to the next 10) with `half`.
func revive(c: Card, half := false) -> void:
	var p := c.owner_id
	var pl: Dictionary = g.P[p]
	if pl.bench.size() >= Game.BENCH_MAX or not pl.grave.has(c):
		return
	pl.grave.erase(c)
	restack_grave(p)
	if pl.active == null:
		pl.active = c
		c.zone = "active"
	else:
		pl.bench.append(c)
		c.zone = "bench"
	c.fresh = true
	if half:
		c.hp = maxi(ceili(c.max_hp / 20.0) * 10, 10)
	c.refresh_stats()
	g.journal.note(tr("%s returns to play") % c.data.name, c)
	Sfx.play("revive")
	g.table.layout_field(p, 0.3, c)
	await slam(c, false)


## Have player `p` look at the top `n` cards of player `q`'s deck and put them back in
## any order (the human picks the card to go on top first; the AI puts what `p` would
## rather see drawn on top if the deck is its own, underneath if it is the opponent's).
func scry(p: int, q: int, n: int) -> void:
	var deck: Array = g.P[q].deck
	n = mini(n, deck.size())
	if n <= 1:
		return
	var top: Array = []
	for i in n:
		top.append(deck.pop_back())
	var order: Array = []
	if g.human(p):
		# All of them are put in order in one window, the card to go on top first. They
		# are seen lifting off the deck into it, and dropping back in the new order.
		g.choices.arrange_deck = [q, top]
		var ks := await g.choices.choose_cards(tr("Your deck  ·  choose the cards in order, the top card first") if q == 0 else tr("The opponent's deck  ·  choose the cards in order, the top card first"), top.map(func(d: Dictionary) -> Dictionary: return g.table.tile(d)), top.size(), -1, true)
		var used := {}
		for k: int in ks:
			if k >= 0 and k < top.size() and not used.has(k):
				used[k] = true
				order.append(top[k])
		for k in top.size():
			if not used.has(k):
				order.append(top[k])
	else:
		var worth := func(d: Dictionary) -> int:
			return 3 if d.type == "energy" else (2 if d.type == "unit" else 1)
		top.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return worth.call(a) > worth.call(b))
		if q != p:
			top.reverse()
		order = top
	g.journal.note(tr("P%d rearranges the top %d cards of P%d's deck") % [p, n, q])
	# `order` runs from the new top card downwards; the deck's top is its last element.
	for i in range(order.size() - 1, -1, -1):
		deck.append(order[i])
	g.table.update_deck(q)
	g.fx.shockwave(g.rules.deck_top(q), Color(0.8, 0.85, 1.0), 1.6, 0.5)
	Sfx.play("scry_done")
	await g.wait(0.5)
