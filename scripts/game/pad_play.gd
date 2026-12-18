class_name GamePadPlay
extends RefCounted
## What a controller (Pad) needs to know of a battle: the cards and creatures on the
## table its D-pad can jump to, the order its shoulder buttons go through your hand in,
## where a card picked up with a tap is taken, and what its back and main buttons do.
## The menus need none of this: their buttons are found by Pad itself.

var g: Game


func _init(game: Game) -> void:
	g = game


## A battle is on the table and no menu or settings page is over it.
func _live() -> bool:
	return g.P.size() == 2 and g.hud != null and not g.hud.settings.visible and g.hud._settings_page == null


## Where card `c` is on screen: the middle of it.
func _at(c: Card) -> Vector2:
	return g.controls._screen_rect(c).get_center()


## The points on the table worth jumping to now: what a click there would act on.
func points() -> Array:
	if not _live() or g.over:
		return []
	var cards: Array = []
	var out: Array = []
	match g.phase:
		"target":
			cards = g.target_opts.duplicate()
		"promote":
			cards = g.P[0].bench.duplicate()
		"prize":
			if g.combat.prize_shown == null:
				cards = g.combat.prize_row.duplicate()
		"wound":
			cards = g.rules.creatures(0) if g.controls.holding() else g.rules.creatures(0).filter(func(u: Card) -> bool: return g.wound.take.call(u))
		"choose":
			# The choice window put away: the table can be looked into.
			if g.hud.tucked and not g.hud.viewing():
				cards = _creatures() + _piles()
		_:
			if g.hud.browser != null:
				return []
			if g.drag != null:
				# A card held: the creatures it can go to, and the open table.
				cards = g.rules.targets_for(0, g.drag) if g.rules.needs_target(g.drag) else []
				out.append(lift_spot())
			else:
				out.append_array(hand_points())
				cards = _creatures() + _piles()
	for c: Card in cards:
		# A card still flying to its place cannot be clicked until it lands; the
		# Sigils in the Prize window are held there flying, and can.
		if not c.in_motion() or g.phase == "prize":
			out.append(_at(c))
	return out.filter(func(p: Vector2) -> bool: return not g.hud.over_ui(p))


func _creatures() -> Array:
	return g.everyone().filter(func(c: Card) -> bool: return not c.hidden)


## The top of each Ashes pile, and the Field card.
func _piles() -> Array:
	var out: Array = []
	for p in 2:
		if not g.P[p].grave.is_empty():
			out.append(g.P[p].grave[-1])
	if g.field != null:
		out.append(g.field)
	return out


## A point over each card in your hand where the mouse picks out that card: the part of
## it its left-hand neighbour (which lies on top) does not cover.
func hand_points() -> Array:
	var out: Array = []
	var hand: Array = g.P[0].hand
	var n := hand.size()
	var bottom := g.get_viewport().get_visible_rect().size.y - 30.0
	for i in n:
		var c: Card = hand[i]
		if c.flying:
			continue
		var r := _slot_rect(i, n)
		var y := minf(r.position.y + r.size.y * 0.4, bottom)
		var at := Vector2(r.get_center().x, y)
		var x := r.end.x - 8.0
		while x > r.position.x:
			if _hand_at(Vector2(x, y)) == i:
				# A little in from the edge that is still this card's.
				at = Vector2(x - minf(14.0, r.size.x * 0.1), y)
				if _hand_at(at) != i:
					at.x = x
				break
			x -= 6.0
		out.append(at)
	return out


## The resting place of card `i` of `n` in your hand, on screen.
func _slot_rect(i: int, n: int) -> Rect2:
	var xf := g.table.slot_xf(g.table.hand_slot(0, i, n))
	var r := Rect2(g.cam.unproject_position(xf.origin), Vector2.ZERO)
	for k: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		r = r.expand(g.cam.unproject_position(xf * Vector3(k.x * CardMesh.W * 0.5, k.y * CardMesh.H * 0.5, 0.0)))
	return r


## The card of your hand the mouse would pick out at `p` (as Controls._update_hover does
## with the cards at rest), or -1.
func _hand_at(p: Vector2) -> int:
	var o := g.cam.project_ray_origin(p)
	var d := g.cam.project_ray_normal(p)
	var hand: Array = g.P[0].hand
	for i in hand.size():
		if not hand[i].flying and g.controls._ray_hit(o, d, g.table.slot_xf(g.table.hand_slot(0, i, hand.size())), 1.0) >= 0.0:
			return i
	return -1


## The order the shoulder buttons step through: your hand left to right, or whatever
## is to be picked on the table. Empty: the buttons on the screen.
func cycle() -> Array:
	if not _live() or g.over:
		return []
	if g.phase in ["target", "promote", "prize", "wound"] or g.drag != null:
		var pts := points()
		pts.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.x < b.x)
		return pts
	if g.phase == "choose" or g.hud.browser != null:
		return []
	return hand_points()


func dragging() -> bool:
	return g.drag != null or g.controls.holding()


## Where a card picked up with a tap is taken: onto your Vanguard when it can go there
## (a Crystal, a card bound to a creature), so the next tap plays it on it; else the
## open table on the centre line, where letting it go plays it (and a card that needs
## one then asks for its target).
func lift_spot() -> Vector2:
	if g.drag == null:
		return Vector2.INF
	var v: Card = g.P[0].active
	if v != null and g.rules.needs_target(g.drag) and g.rules.targets_for(0, g.drag).has(v) and not g.hud.over_ui(_at(v)):
		return _at(v)
	return g.cam.unproject_position(Vector3(0, 0, 0))


## Where the pointer starts when a window or a choice opens: [key, spot], the key
## naming that window (the pointer is put there once per key), the spot a point on the
## screen or a Control (the window: its first card, attack or button). [] for none.
func focus() -> Array:
	if g.P.size() < 2 or g.hud == null or g.over:
		return []
	if g.hud.settings.visible and g.hud._settings_page == null:
		return ["menu", g.hud.settings]
	if not _live():
		return []
	match g.phase:
		"prize":
			if g.combat.prize_shown != null:
				return ["prize-close", g.hud.prize_btn] if g.hud.prize_btn != null else []
			# The first Sigil not yet chosen, where it is held in the window.
			for c: Card in _left_first(g.combat.prize_row):
				if not g.prize_sel.has(c):
					var s: Array = g.combat._prize_slot(c.spot)
					return ["prize", g.cam.unproject_position(s[0])]
			return []
		"target":
			# Your Vanguard, if it can be picked; else the first from the left.
			var opts: Array = g.target_opts.filter(func(c: Card) -> bool: return not g.hud.over_ui(_at(c)))
			if opts.is_empty():
				return []
			var to: Card = g.P[0].active if opts.has(g.P[0].active) else _left_first(opts)[0]
			return ["target:%d" % (g.target_src.get_instance_id() if g.target_src != null else 0), _at(to)]
		"promote":
			if not g.P[0].bench.is_empty():
				return ["promote", _at(_left_first(g.P[0].bench)[0])]
		"wound":
			var give: Array = g.rules.creatures(0).filter(func(u: Card) -> bool: return g.wound.take.call(u))
			if not give.is_empty() and not g.controls.holding():
				return ["wound", _at(_left_first(give)[0])]
	# A window of cards to pick from or look at, a list of options, a creature's
	# attacks and abilities: its first.
	if g.hud.browser != null and not g.hud.tucked:
		return ["cards:%d" % g.hud.browser.get_instance_id(), g.hud.browser]
	if g.hud.menu != null and not g.hud.tucked:
		return ["menu:%d" % g.hud.menu.get_instance_id(), g.hud.menu]
	return []


## `cards` from the left of the screen to the right.
func _left_first(cards: Array) -> Array:
	var out := cards.duplicate()
	out.sort_custom(func(a: Card, b: Card) -> bool: return _at(a).x < _at(b).x)
	return out


## The back button: what it cancels in a battle, as a right click on the table does
## (done here: the pointer may be over a button, which would take the click).
func back() -> String:
	if g.P.size() < 2 or g.hud == null or g.hud._settings_page != null or g.hud.settings.visible or g.over:
		return ""
	if g.phase == "wound":
		g.wound_done.emit()
		return "done"
	if g.phase == "target":
		Sfx.play("target_cancel")
		g.target_chosen.emit(null)
		return "done"
	if g.sel != null:
		g.controls.close_menu()
		return "done"
	if g.hud.browser != null:
		# A viewer closes; a choice keeps its window.
		if not g.hud.browser_pick:
			g.hud.hide_cards()
			return "done"
		return "none"
	if g.hud.log_panel.visible:
		g.hud.toggle_log()
		return "done"
	if g.hand_peek:
		g.hand_peek = false
		return "done"
	return "none"


## The main button: End Turn, Confirm, Done; in the Sigil window, its own Confirm.
func main() -> bool:
	if not _live():
		return false
	if g.phase == "prize":
		g.controls.on_prize_pressed()
		return true
	var b: Button = g.hud.btn
	if b != null and b.is_visible_in_tree() and not b.disabled:
		b.pressed.emit()
		return true
	return false
