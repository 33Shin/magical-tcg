class_name GameControls
extends RefCounted
## The human's mouse: hovering, dragging cards, targeting, the action window, and what
## is drawn each frame.

var g: Game

## The size a dragged card is held at, close to the camera.
const DRAG_S := 0.8
## The dragged card is over the table, where releasing it plays it.
var drag_ready := false
var _shot_t := 0.0
var _shot_i := 0
var _fx_t := 0.0
var _fx_next := 1.0
## The mouse is over the Sigil turned face up in the Prize window.
var _sigil_over := false
## Pass the Wound: the damage counter held on the mouse, the creature it was taken
## from, and where it is drawn (it eases after the mouse) and how big.
## A finger's press that, held long, may still become a right click (Touch): it came
## to the table, and did nothing that cannot be taken back (a card lifted from the hand
## goes back, an action window it opened closes).
var _hold_ok := false
## The creature whose action window this press opened.
var _press_menu: Card = null
## A finger aiming at a target (GameChoices.pick_target). A mouse is always somewhere, so
## its arrow follows it and its press picks. A finger is nowhere until it lands: the
## arrow is drawn only while the finger is down on the table, pointing at it from the
## moment it lands, and the target is picked where it lifts. Lifted anywhere else, the
## arrow goes and the target is still to be picked.
var _aim := false
var _held: Node3D = null
var _held_from: Card = null
var _held_pos := Vector3.ZERO
var _held_s := 1.0
## How far from the camera it is held, and its size there, set when it is picked up.
var _held_dist := 1.0
var _held_s_to := 1.0


func _init(game: Game) -> void:
	g = game


## The Prize window's Confirm button.
func on_prize_pressed() -> void:
	if g.phase == "prize" and g.prize_sel.size() == g.prize_need:
		g.prize_confirmed.emit()


func on_main_pressed() -> void:
	if g.phase == "wound":
		Sfx.play("counters_done")
		g.wound_done.emit()
		return
	if g.phase == "choose":
		g.hud.confirm_pick()
		return
	if not g.rules.can_act() or g.P[0].active == null:
		return
	if g.tutorial != null and not g.tutorial.may_end():
		return
	close_menu()
	g.hud.hide_cards()
	Sfx.play("end_turn")
	g.turn_done.emit()


## One attack as the action window shows it: its cost, what it says, the damage it
## would do now and where its coins fall.
func _attack_entry(c: Card, i: int, live: bool) -> Dictionary:
	var atk: Dictionary = g.rules.attacks_of(c)[i]
	var foe: Card = g.P[1 - c.owner_id].active
	var pv := g.combat.attack_preview(c, foe, atk)
	var chips: Array = []
	if pv.coin_before:
		chips.append({"text": tr("Coin before the attack"), "coin": true, "col": Color(1.0, 0.86, 0.5)})
	if pv.coin_after:
		chips.append({"text": tr("Coin after the attack"), "coin": true, "col": Color(0.75, 0.88, 1.0)})
	var ec: Dictionary = atk.get("extra_cost", {})
	if not ec.is_empty():
		var n_txt := tr("all") if str(ec.energy) == "all" else str(int(ec.energy))
		var el_txt := (tr(DB.elem_name(ec.elem)) + " ") if ec.get("elem", "") != "" else ""
		var dc := tr("Discard 1 %scrystal") % el_txt if n_txt == "1" else tr("Discard %s %scrystals") % [n_txt, el_txt]
		chips.append({"text": dc, "col": Color(1.0, 0.62, 0.5)})
	if pv.weak:
		chips.append({"text": tr("Weakness ×2"), "col": Color(1.0, 0.55, 0.45)})
	if pv.resist:
		chips.append({"text": tr("Resistance −20"), "col": Color(0.7, 0.82, 1.0)})
	if pv.blocked:
		chips.append({"text": tr("Reduced to 0 by the Defender"), "col": Color(0.7, 0.82, 1.0)})
	if pv.may_fail:
		chips.append({"text": tr("May fail"), "col": Color(1.0, 0.62, 0.5)})
	if pv.vary:
		chips.append({"text": tr("Damage is rolled"), "col": Color(0.85, 0.8, 1.0)})
	var dmg := ""
	if pv.fails:
		dmg = "—"
	elif pv.open:
		dmg = "%d+" % pv.lo
	elif pv.lo != pv.hi:
		dmg = "%d – %d" % [pv.lo, pv.hi]
	elif pv.hi > 0 or pv.printed > 0:
		dmg = str(pv.hi)
	# What is printed on the card, where the damage now differs from it.
	var printed := ""
	if pv.printed > 0 and (pv.lo != pv.printed or pv.hi != pv.printed):
		printed = tr("printed %d") % pv.printed
	# Only the Vanguard attacks: in the Reserve its attacks are greyed, there to be read.
	var why := g.combat.attack_why(c.owner_id, i) if live else ""
	return {"id": "atk:%d" % i, "kind": "attack", "name": atk.name, "cost": atk.cost, "text": I18n.card(atk.get("text", "")), "dmg": dmg, "printed": printed,
		"chips": chips, "on": live and why == "", "why": why,
		"hot": pv.weak, "cold": pv.resist or pv.blocked}


## Pop up the action window for one of the human's creatures: every attack and ability
## in full, with what it costs, what it does and the damage it would do now, then the
## things that can be done with the creature itself.
func open_menu(c: Card) -> void:
	g.sel = c
	c.armed = true
	g.table.layout_field(0, 0.22)
	Sfx.play("creature_select")
	var items: Array = []
	var is_active: bool = c == g.P[0].active
	var ab: Dictionary = c.data.get("ability", {})
	# Only an ability the player uses goes in the window; passive and on-summon ones
	# are read on the card.
	if ab.get("kind", "") == "active":
		var why := ""
		if not g.rules.can_use_ability(c):
			why = tr("Already used this turn") if c.ability_used else tr("Cannot be used now")
		items.append({"id": "abil", "kind": "ability", "name": ab.get("name", tr("Ability")), "cost": [], "text": I18n.card(ab.get("text", "")), "dmg": "", "printed": "",
			"chips": [{"text": tr("Once a turn"), "col": Color(0.8, 0.9, 1.0)}],
			"on": g.rules.can_use_ability(c), "why": why, "hot": false, "cold": false})
	# The ability first, then the attacks: the order they are printed on the card.
	for i in g.rules.attacks_of(c).size():
		items.append(_attack_entry(c, i, is_active))
	# Every card bound to it, shown small beside the button that lists them.
	var bound: Array = []
	for u: Card in c.under:
		bound.append(g.faces[u.data.id])
	if c.tool != null:
		bound.append(g.faces[c.tool.data.id])
	for e: Card in c.attached + c.charms:
		bound.append(g.faces[e.data.id])
	items.append({"id": "view", "kind": "action", "name": tr("View bound cards"), "text": "", "on": true, "cards": bound, "icon": "eye"})
	if c.data.get("token", false):
		items.append({"id": "discard", "kind": "action", "name": tr("Discard from play"), "text": "", "on": g.rules.can_act() and g.rules.creatures(0).size() > 1, "icon": "trash"})
	# Only the Vanguard withdraws; the Reserve creature to send in is picked after.
	if is_active:
		var cost := g.rules.retreat_cost(0)
		var pay := tr("free") if cost == 0 else tr("pay %d Aether") % cost
		var pips: Array = []
		pips.resize(cost)
		pips.fill("any")
		items.append({"id": "retreat", "kind": "action", "name": tr("Withdraw"), "text": pay, "on": g.rules.can_retreat(0), "cost": pips, "icon": "withdraw"})
	var at: Vector2 = g.cam.unproject_position(c.home[0]) + Vector2(110, -240)
	g.hud.show_actions(c.data.name, tr("%d / %d HP") % [c.hp, c.max_hp], items, at, DB.col(c.data.elem))
	g.refresh()


func close_menu() -> void:
	g.hud.hide_menu()
	if g.sel != null:
		g.sel.armed = false
		g.sel = null
		if g.P.size() == 2:
			g.table.layout_field(0, 0.2)
			g.refresh()


## A button in the creature menu was pressed.
func on_action(id: String) -> void:
	if id.begins_with("opt:"):
		if g.phase == "choose":
			g.choice_made.emit(int(id.substr(4)))
		return
	var c := g.sel
	close_menu()
	if c == null:
		return
	if id == "view":
		g.choices.view_creature(c)
		return
	if not g.rules.can_act() or g.setup:
		return
	g.busy += 1
	if id.begins_with("atk:"):
		var i := int(id.substr(4))
		if g.rules.can_use_attack(0, i):
			await g.combat.attack(0, i)
			g.busy -= 1
			g.turn_done.emit()
			return
	elif id == "abil":
		if g.rules.can_use_ability(c):
			await g.combat.use_ability(c)
	elif id == "discard":
		if c.data.get("token", false) and g.rules.creatures(0).size() > 1:
			await g.moves.discard_token(c)
	elif g.rules.can_retreat(0):
		var b: Card = c
		if id == "retreat":
			b = g.P[0].bench[0]
			if g.P[0].bench.size() > 1:
				# Only the retreat itself is told to an online opponent.
				g.asking = 0
				b = await g.choices.pick_target(g.P[0].active, g.P[0].bench.duplicate(), false)
		if b != null and g.P[0].bench.has(b):
			await g.combat.retreat(0, b)
	g.busy -= 1
	g.refresh()


func unhandled_input(e: InputEvent) -> void:
	# What is under the pointer is looked up each frame, and a press can come from
	# somewhere the pointer has not been (a finger lands without moving there first): it
	# acts on what is under it now.
	if e is InputEventMouseButton and e.pressed:
		_update_hover()
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed:
			_hold_ok = true
			_press_menu = null
			_press(e)
		else:
			_hold_ok = false
			# A press taken back (a finger held long: Touch) plays nothing.
			_release(e.canceled)
	elif e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_RIGHT and e.pressed:
		if g.phase == "wound":
			g.wound_done.emit()
		elif g.phase == "target":
			Sfx.play("target_cancel")
			g.target_chosen.emit(null)
		elif g.sel != null:
			close_menu()
		elif g.hud.browser != null:
			if not g.hud.browser_pick:
				g.hud.hide_cards()
		elif g.P.size() == 2 and g.drag == null and g.hover_hand >= 0:
			g.hand_peek = not g.hand_peek
		elif g.P.size() == 2 and g.drag == null:
			var c := g.rules.creature_of(_field_at_mouse())
			if c != null:
				g.choices.view_creature(c)
	elif Settings.pressed(e, "auto") and not g.online and g.tutorial == null:
		g.auto = not g.auto
		close_menu()
		g.refresh()


func _ray_hit(o: Vector3, d: Vector3, xf: Transform3D, ext_down := 0.0) -> float:
	var inv := xf.affine_inverse()
	var lo := inv * o
	var ld := inv.basis * d
	if absf(ld.z) < 0.00001:
		return -1.0
	var t := -lo.z / ld.z
	if t < 0.0:
		return -1.0
	var h := lo + ld * t
	if absf(h.x) <= CardMesh.W * 0.5 and h.y <= CardMesh.H * 0.5 and h.y >= -CardMesh.H * 0.5 - ext_down:
		return t
	return -1.0


func _mouse_on_plane(y: float) -> Vector3:
	var m := g.mouse_pos
	var o := g.cam.project_ray_origin(m)
	var d := g.cam.project_ray_normal(m)
	if absf(d.y) < 0.0001:
		return Vector3.ZERO
	return o + d * ((y - o.y) / d.y)


## The field card under the mouse (nearest to the camera), or null. A card still flying
## to its place cannot be looked at until it lands there.
func _field_at_mouse() -> Card:
	var o := g.cam.project_ray_origin(g.mouse_pos)
	var d := g.cam.project_ray_normal(g.mouse_pos)
	var best: Card = null
	var bt := INF
	for c: Card in g.rules.field_cards():
		if c.in_motion():
			continue
		var t := _ray_hit(o, d, c.global_transform)
		if t >= 0.0 and t < bt:
			bt = t
			best = c
	return best


## A card under the mouse that can be looked at but not played with: the top of either
## discard pile, the Field card, or a Sigil lying face up.
func _extra_at_mouse() -> Card:
	var o := g.cam.project_ray_origin(g.mouse_pos)
	var d := g.cam.project_ray_normal(g.mouse_pos)
	for p in 2:
		var pile: Array = g.P[p].grave
		if not pile.is_empty() and not pile[-1].in_motion() and _ray_hit(o, d, pile[-1].global_transform) >= 0.0:
			return pile[-1]
	if g.field != null and not g.field.in_motion() and _ray_hit(o, d, g.field.global_transform) >= 0.0:
		return g.field
	# Sigils played face up (tactic/open_sigils) can be read where they lie.
	for p in 2:
		if g.P[p].get("sigils_open", false):
			for s: Card in g.P[p].prizes:
				if not s.in_motion() and _ray_hit(o, d, s.global_transform) >= 0.0:
					return s
	return null


## What to say with the mouse (the ray from `o` along `d`) over a deck or an Ashes pile:
## whose it is and how many cards it holds. "" over neither, or over an empty one.
func _pile_tip(o: Vector3, d: Vector3) -> String:
	if g.table.deck_nodes.size() < 2:
		return ""
	for p in 2:
		var top: MeshInstance3D = g.table.deck_nodes[p].top
		if top.visible:
			# The top card, or the foot of the pile under it: between them, its side.
			var foot := top.global_transform
			foot.origin.y = g.deck_pos[p].y
			if _ray_hit(o, d, top.global_transform) >= 0.0 or _ray_hit(o, d, foot) >= 0.0:
				var n: int = g.P[p].deck.size()
				if p == 0:
					return (tr("Your deck: %d card") if n == 1 else tr("Your deck: %d cards")) % n
				return (tr("Opponent's deck: %d card") if n == 1 else tr("Opponent's deck: %d cards")) % n
		var pile: Array = g.P[p].grave
		if not pile.is_empty() and not pile[-1].in_motion() and _ray_hit(o, d, pile[-1].global_transform) >= 0.0:
			var n := pile.size()
			if p == 0:
				return (tr("Your Ashes: %d card") if n == 1 else tr("Your Ashes: %d cards")) % n
			return (tr("Opponent's Ashes: %d card") if n == 1 else tr("Opponent's Ashes: %d cards")) % n
	return ""


## Where card `c` is on screen: the box round its four corners.
func _screen_rect(c: Card) -> Rect2:
	var xf := c.global_transform
	var r := Rect2(g.cam.unproject_position(xf.origin), Vector2.ZERO)
	for k: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		r = r.expand(g.cam.unproject_position(xf * Vector3(k.x * CardMesh.W * 0.5, k.y * CardMesh.H * 0.5, 0.0)))
	return r


## The Sigil in the Prize window under the mouse, or null.
func _prize_at_mouse() -> Card:
	var o := g.cam.project_ray_origin(g.mouse_pos)
	var d := g.cam.project_ray_normal(g.mouse_pos)
	for c: Card in g.combat.prize_row:
		if _ray_hit(o, d, c.global_transform) >= 0.0:
			return c
	return null


func _update_hover() -> void:
	if g.P.size() < 2:
		return
	var m := g.mouse_pos
	var o := g.cam.project_ray_origin(m)
	var d := g.cam.project_ray_normal(m)
	var hh := -1
	var hand: Array = g.P[0].hand
	var n := hand.size()
	# A choice window put aside leaves the table free to be looked at (not played on).
	var free := (g.hud.browser == null and g.phase != "choose") or (g.hud.tucked and not g.hud.viewing())
	# Over the HUD (the open log, a corner panel, a button): nothing on the table beneath
	# is hovered, as if the mouse were not on the table.
	var on_hud: bool = g.drag == null and g.hud.over_ui(m)
	if free and not on_hud and g.drag == null and g.phase != "target" and g.phase != "promote" and g.phase != "prize" and g.phase != "wound" and not g.over:
		# Resting slots decide first, so sliding sideways switches cards even while the
		# enlarged hovered card overlaps its neighbours; its raised part is the fallback.
		# The leftmost card lies on top, so it is asked first.
		for i in n:
			if hand[i].flying:
				continue
			if _ray_hit(o, d, g.table.slot_xf(g.table.hand_slot(0, i, n)), 1.0) >= 0.0:
				hh = i
				break
		if hh < 0 and g.hover_hand >= 0 and g.hover_hand < n and _ray_hit(o, d, g.table.slot_xf(g.table.hand_slot(0, g.hover_hand, n, g.hover_hand)), 1.0) >= 0.0:
			hh = g.hover_hand
	if hh != g.hover_hand:
		g.hover_hand = hh
		if hh >= 0:
			Sfx.play("hand_hover")
		else:
			g.hand_peek = false
		g.table.layout_hand(0, 0.14)
	var raw: Card = null
	if hh < 0 and g.drag == null and free and not on_hud:
		raw = _field_at_mouse()
		# A face-down creature cannot be looked at or clicked.
		if raw != null and g.rules.creature_of(raw) != null and g.rules.creature_of(raw).hidden:
			raw = null
	g.hover = g.rules.creature_of(raw)
	# Over the opponent's hand: say how many cards they hold.
	var foe_n: int = g.P[1].hand.size()
	var on_foe := false
	if hh < 0 and g.drag == null and g.hud.browser == null and g.phase != "prize" and not on_hud:
		for c: Card in g.P[1].hand:
			if not c.flying and _ray_hit(o, d, c.global_transform) >= 0.0:
				on_foe = true
				break
	var tip := ""
	if on_foe:
		tip = (tr("Opponent's hand: %d card") if foe_n == 1 else tr("Opponent's hand: %d cards")) % foe_n
	elif hh < 0 and g.drag == null and g.hud.browser == null and g.phase != "prize" and not on_hud:
		# Over a deck or an Ashes pile: likewise.
		tip = _pile_tip(o, d)
	g.hud.set_tip(tip, m)
	# A Sigil turned over in the Prize window is read like any card: under the mouse it
	# is shown large.
	var shown: Card = g.combat.prize_shown if g.phase == "prize" else null
	var over: bool = shown != null and _ray_hit(o, d, shown.global_transform) >= 0.0
	if over:
		g.hud.show_preview(shown.face_tex, -1, 0, "", _screen_rect(shown), shown.foil_key())
	elif _sigil_over:
		g.hud.show_preview(null)
	_sigil_over = over
	# While a card window is open it drives the preview itself.
	if not free or g.phase == "prize":
		return
	# So does the open log, while the mouse is on one of its cards.
	if g.hud.log_over != null:
		return
	# A damage counter held on the mouse: nothing pops up to cover the table.
	if _held != null:
		g.hud.show_preview(null)
		return
	# Discard piles and the Field can be inspected, but are never a play target.
	if raw == null and hh < 0 and g.drag == null:
		raw = _extra_at_mouse()
	if g.hand_peek and hh >= 0 and hh < n and g.drag == null:
		raw = hand[hh]
		if raw.data.type == "unit":
			g.hud.show_preview(raw.face_tex, int(raw.data.hp), 0, "", _screen_rect(raw), raw.foil_key())
			return
	var live: bool = raw != null and raw.data.type == "unit" and (raw.zone == "active" or raw.zone == "bench")
	g.hud.show_preview(raw.face_tex if raw != null else null, raw.max_hp if live else -1, raw.max_hp - raw.hp if live else 0, g.status.status_text(raw) if live else "",
		_screen_rect(raw) if raw != null else Rect2(), raw.foil_key() if raw != null else "", g.status.explain(raw) if live else [])


## A left press on the table. `e` is the press itself (none when a test presses).
func _press(e: InputEventMouseButton = null) -> void:
	if g.over or g.P.size() < 2:
		return
	if g.phase == "wound":
		_wound_take()
		_hold_ok = _held == null
		return
	if g.phase == "choose":
		_hold_ok = false
		# With the choice window put away the table can be looked into: a click opens
		# a discard pile or a creature, the next click closes it again.
		if g.hud.tucked:
			if g.hud.viewing():
				g.hud.hide_cards()
			elif g.hover != null:
				g.choices.view_creature(g.hover)
			else:
				var pile := _extra_at_mouse()
				if pile != null and pile.zone == "grave":
					g.choices.view_pile(pile.owner_id)
		return
	if g.hud.browser != null:
		_hold_ok = false
		g.hud.hide_cards()
		return
	var had := g.sel
	close_menu()
	if g.phase == "target":
		if g.finger:
			# A finger aims first: the target is picked where it lifts (_release). Held
			# still it is a right click yet, which cancels.
			_aim = true
		elif g.hover != null and g.target_opts.has(g.hover):
			_hold_ok = false
			Sfx.play("target_pick")
			g.target_chosen.emit(g.hover)
	elif g.phase == "promote":
		if g.hover != null and g.P[0].bench.has(g.hover):
			_hold_ok = false
			Sfx.play("bench_pick")
			g.target_chosen.emit(g.hover)
	elif g.phase == "prize":
		_hold_ok = false
		var pz := _prize_at_mouse()
		if g.combat.prize_shown != null:
			# A Sigil is turned over to be looked at: a click outside the window closes it.
			if not g.combat.prize_rect.has_point(g.mouse_pos):
				g.prize_confirmed.emit()
		elif pz != null and Clicks.twice(e, pz) and g.prize_need == 1:
			# A double-click on the one Prize asked for takes it at once.
			if not g.prize_sel.has(pz):
				g.combat.toggle_prize(pz)
			g.prize_confirmed.emit()
		elif pz != null:
			g.combat.toggle_prize(pz)
	elif g.rules.can_act() and g.hover_hand >= 0 and g.hover_hand < g.P[0].hand.size():
		var c: Card = g.P[0].hand[g.hover_hand]
		if g.rules.playable(c):
			g.drag = c
			c.calm = false
			c.dragged = true
			Sfx.play("card_lift")
			c.set_glow(Game.COL_PLAY, 1.3)
			g.hover_hand = -1
			g.table.layout_hand(0, 0.2)
			g.refresh()
		else:
			c.nudge()
	elif g.hover != null:
		# Your own creatures open the action menu, which has the option to look at them;
		# when you cannot act, a click on them does nothing. The opponent's creatures
		# have no menu, so a click looks at them.
		if g.rules.creatures(0).has(g.hover):
			if g.rules.can_act() and not g.setup and g.hover != had:
				open_menu(g.hover)
				_press_menu = g.hover
		else:
			_hold_ok = false
			g.choices.view_creature(g.hover)
	else:
		var x := _extra_at_mouse()
		if x != null and x.zone == "grave":
			_hold_ok = false
			g.choices.view_pile(x.owner_id)


## The cursor for the table (Cursors): the system's pointing hand where a press would do
## something, its arrow elsewhere. Over the HUD its own Controls say.
func cursor_shape() -> int:
	return Input.CURSOR_POINTING_HAND if _clickable() else Input.CURSOR_ARROW


## Whether a press here would do something: a card to play, a creature or pile to open, a
## target, a Sigil, a damage counter to move, or a card already held on the mouse.
func _clickable() -> bool:
	if g.P.size() < 2 or g.over:
		return false
	if g.drag != null or _held != null:
		return true
	if g.hud.over_ui(g.mouse_pos):
		return false
	var mine: Array = g.rules.creatures(0)
	match g.phase:
		"wound":
			return g.hover != null and mine.has(g.hover) and bool(g.wound.take.call(g.hover))
		"target":
			return g.hover != null and g.target_opts.has(g.hover)
		"promote":
			return g.hover != null and g.P[0].bench.has(g.hover)
		"prize":
			return g.combat.prize_shown == null and _prize_at_mouse() != null
		"choose":
			# The choice window put away: the table can be looked into.
			if g.hud.tucked and not g.hud.viewing():
				if g.hover != null:
					return true
				var pile := _extra_at_mouse()
				return pile != null and pile.zone == "grave"
			return false
	if g.hud.browser != null:
		return false
	if g.hover_hand >= 0 and g.hover_hand < g.P[0].hand.size():
		return g.rules.can_act() and g.rules.playable(g.P[0].hand[g.hover_hand])
	if g.hover != null:
		# The opponent's creatures open to be looked at; your own open their menu on your turn.
		return not mine.has(g.hover) or (g.rules.can_act() and not g.setup)
	var x := _extra_at_mouse()
	return x != null and x.zone == "grave"


## Whether the cursor is over the play area rather than the hand, so that letting go
## of a dragged card plays it. The Bench reaches down close to the hand fan.
func _over_table() -> bool:
	return g.mouse_pos.y < g.get_viewport().get_visible_rect().size.y * 0.8


## Whether the finger held on the table may become a right click now (Touch).
func touch_hold() -> bool:
	return _hold_ok and g.P.size() == 2


## The left button let go. With `back` the press is taken back instead: what is held
## goes back where it came from, and the action window the press opened closes.
func _release(back := false) -> void:
	if back and _press_menu != null and g.sel == _press_menu:
		close_menu()
	_press_menu = null
	if _aim:
		# The aiming finger lifts: on a target it picks it, anywhere else the arrow goes.
		_aim = false
		if not back and g.phase == "target":
			_update_hover()
			if g.hover != null and g.target_opts.has(g.hover):
				Sfx.play("target_pick")
				g.target_chosen.emit(g.hover)
		return
	if _held != null:
		wound_drop(back)
		return
	if g.drag == null:
		return
	var c := g.drag
	g.drag = null
	c.dragged = false
	drag_ready = false
	c.set_hot(false)
	if g.drop_t != null:
		g.drop_t.set_hot(false)
		g.drop_t = null
	var play := not back and _over_table() and g.rules.playable(c)
	if not play:
		c.set_orb(false)
	if play:
		# Dropping straight onto a creature picks it as the target.
		g.moves.play_card(0, c, g.rules.creature_of(_field_at_mouse()))
	else:
		Sfx.play("card_return")
		g.table.layout_hand(0, 0.25)
		g.refresh()


# ── moving damage counters by hand (GameChoices.drag_counters) ──────────────

## Whether a damage counter is held on the mouse.
func holding() -> bool:
	return _held != null


## A press on a creature with a counter to give: one counter comes off it onto the mouse.
func _wound_take() -> void:
	var u := g.hover
	if _held != null or u == null or not g.rules.creatures(0).has(u):
		return
	if not g.wound.take.call(u):
		u.nudge()
		return
	var n: int = g.wound.n
	_held_from = u
	u.hp += n
	u.refresh_stats()
	_held = Card.make_counter(str(n))
	Card.light_counter(_held, 0.0, 1.0)
	Card.counter_on_top(_held)
	g.add_child(_held)
	g.fx.burst(u.dmg_disc.global_position, Color(1.0, 0.75, 0.35), 12, 1.6, false, 0.4, 0.06)
	# Lifted off the card towards the camera, a little bigger than the counters lying on
	# the cards: held at about half the distance, sized so it looks 1.25 times as big.
	_held_pos = u.dmg_disc.global_position
	var d := (_held_pos - g.cam.global_position).length()
	_held_s = u.dmg_disc.global_transform.basis.get_scale().x
	_held_dist = d * 0.55
	_held_s_to = _held_s * 1.25 * 0.55
	_wound_step(0.0)
	Sfx.play("counter_lift")
	g.refresh()


## Each frame: the held counter eases after the mouse. Over a creature it can be put on
## it shines brighter and ripples, as a counter that can be picked up does.
func _wound_step(dt: float) -> void:
	var m := g.mouse_pos
	var to := g.cam.project_ray_origin(m) + g.cam.project_ray_normal(m) * _held_dist
	var k := 1.0 - exp(-dt * 28.0)
	_held_pos = _held_pos.lerp(to, k)
	_held_s = lerpf(_held_s, _held_s_to, k)
	_held.global_transform = Transform3D(Basis(g.cam_q).scaled(Vector3.ONE * _held_s), _held_pos)
	var aim: Card = null
	var under := g.rules.creature_of(_field_at_mouse())
	if under != null and g.wound.put.call(_held_from, under):
		aim = under
	if aim != g.drop_t:
		g.drop_t = aim
		Card.light_counter(_held, 1.0 if aim != null else 0.0, 1.0)
		if aim != null:
			Sfx.play("counter_aim")


## Let go of the held counter: onto the lit creature under the mouse it moves the
## damage there; anywhere else (or with `back`) it goes back where it came from.
func wound_drop(back := false) -> void:
	if _held == null:
		return
	var from := _held_from
	var to: Card = null if back else g.drop_t
	var node := _held
	_held = null
	_held_from = null
	g.drop_t = null
	var n: int = g.wound.get("n", 10)
	var ok: bool = to != null and not g.wound.is_empty() and g.wound.put.call(from, to)
	var dest: Card = to if ok else from
	dest.hp -= n
	# The counter flies onto the disc of the card it lands on; that card's number changes
	# as it arrives.
	var tw := g.create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tw.tween_property(node, "global_position", dest.dmg_disc.global_position, 0.14)
	tw.tween_property(node, "scale", Vector3.ONE * dest.dmg_disc.global_transform.basis.get_scale().x, 0.14)
	tw.chain().tween_callback(func() -> void:
		node.queue_free()
		dest.refresh_stats()
		if ok:
			g.fx.burst(dest.dmg_disc.global_position, Color(1.0, 0.45, 0.3), 16, 2.0, false, 0.45, 0.07)
			dest.flash(Color(1.0, 0.35, 0.3), 0.35)
			dest.punch(0.06))
	Sfx.play("counter_drop" if ok else "counter_return")
	if ok:
		g.wound.moved.call(from, to)
	g.refresh()


func process(dt: float) -> void:
	# Camera shake: a smooth rumble rather than per-frame noise, so it reads as a jolt.
	g.trauma = maxf(g.trauma - dt * 1.9, 0.0)
	var k := g.trauma * g.trauma
	var st := Time.get_ticks_msec() * 0.001
	g.cam.h_offset = (sin(st * 83.0) + sin(st * 47.0 + 1.7)) * 0.11 * k
	g.cam.v_offset = (sin(st * 91.0 + 0.6) + sin(st * 53.0 + 4.1)) * 0.11 * k

	_update_hover()
	Cursors.use(cursor_shape())

	if g.drag != null:
		# Over the table the card is ready to play: its highlight swells, pulses and
		# turns orange. Back over the hand it returns to the resting blue outline.
		var ready := _over_table() and g.rules.playable(g.drag)
		if ready != drag_ready:
			drag_ready = ready
			g.drag.set_glow(Game.COL_DROP if ready else Game.COL_PLAY, 1.3)
			g.drag.set_hot(ready)
			# Over the table an Energy card is drawn through a vortex into an orb of
			# its element, small enough to see exactly which creature it is held over;
			# a card bound to a creature, or Ascending one, into a bigger seal of its art.
			# Also when there is only one creature it could go to (Ruby Spur on the Vanguard,
			# a Crystal with only the Vanguard in play).
			if g.drag.data.type == "energy" or DB.seals(g.drag.data):
				g.drag.set_orb(ready)
				Sfx.play("orb_form" if ready else "orb_unform")
				if ready:
					g.fx.burst(g.drag.position, DB.col(g.drag.data.elem), 14, 1.4, false, 0.4, 0.05)
		var m := g.mouse_pos
		var target := g.cam.project_ray_origin(m) + g.cam.project_ray_normal(m) * 5.0
		var size := DRAG_S
		# The creature a card would land on lights up while the card is held over it.
		var aim: Card = null
		if ready and g.rules.needs_target(g.drag):
			var under := g.rules.creature_of(_field_at_mouse())
			if under != null and g.rules.targets_for(0, g.drag).has(under):
				aim = under
		if aim != g.drop_t:
			if g.drop_t != null:
				g.drop_t.set_hot(false)
			g.drop_t = aim
			if aim != null:
				aim.set_hot(true)
				Sfx.play("drag_aim")
			g.refresh()
		# A stiff, critically damped spring: the card trails the cursor slightly and
		# leans with its speed (see Card._process), then keeps that momentum on release.
		g.drag.settle(target, g.cam_q, size, 0.11, 1.0)

	if _held != null:
		_wound_step(dt)

	# targeting arrow
	if g.phase != "target":
		_aim = false
	if g.phase == "target" and g.target_src != null and g.finger and not _aim:
		# A finger not down on the table points nowhere: no arrow.
		g.fx.arrow_hide()
	elif g.phase == "target" and g.target_src != null:
		var to := _mouse_on_plane(0.3)
		var col := Color(1.0, 0.4, 0.2)
		if g.target_src.data.type != "tactic" or not Effects.of("tactic", g.target_src.data.fx).hostile() or Game.OWN_AIMS.has(g.rules.tactic_aim(g.target_src)):
			col = (DB.col(g.target_src.data.elem) as Color).lightened(0.2)
		if g.hover != null and g.target_opts.has(g.hover):
			to = g.hover.position + Vector3(0, 0.15, 0)
		g.fx.arrow_show(g.target_src.position, to, col)
	elif g.fx_demo:
		_fx_t += dt
		var sw := sin(_fx_t * 0.8)
		if fmod(_fx_t, 6.0) < 3.0:
			g.fx.arrow_show(Vector3(0, 0.3, g.table.active_z), Vector3(5.5 * sw, 0.3, -g.bench_z), Color(1.0, 0.4, 0.2))
		else:
			g.fx.arrow_show(Vector3(-4.4, 0.3, g.bench_z), Vector3(4.0 + sw, 0.3, g.bench_z), Color(0.3, 0.7, 1.0))
		if _fx_t >= _fx_next and not g.P.is_empty():
			_fx_next = _fx_t + 1.6
			g.table.fx_draw()
	else:
		g.fx.arrow_hide()

	if g.shot_dir != "" and g.ui_demo != "":
		_shot_t += dt
		if _shot_t >= g.shot_start and not _ui_done and not g.P.is_empty() and g.P[0].active != null:
			_ui_done = true
			_ui_shot()
		return
	if g.shot_dir != "" and g.snap_at < 0.0:
		_shot_t += dt
		if _shot_t >= g.shot_next:
			g.shot_next += g.shot_dt
			var img := g.get_viewport().get_texture().get_image()
			if not g.shot_full:
				img.resize(roundi(630.0 * img.get_width() / img.get_height()), 630, Image.INTERPOLATE_BILINEAR)
			img.save_png("%s/shot_%03d.png" % [g.shot_dir, _shot_i])
			_shot_i += 1
		if _shot_t >= g.shot_end:
			g.get_tree().quit()


var _ui_done := false


## --ui=table: the bare battleground, with every card, pile, window and button hidden.
func _bare() -> void:
	for n in g.get_children():
		if n == g.table.ground or n is Camera3D or n is Light3D or n is WorldEnvironment:
			continue
		if n is Node3D or n is CanvasLayer or n is CanvasItem:
			n.visible = false
	for n in g.get_tree().root.get_children():
		if n is CanvasLayer:
			n.visible = false


## --ui=crowd: three Reserve creatures a side with 4 Crystals of one kind (a fan, or
## icons if it would overlap), 5 of 2 kinds and 9 of all 7 kinds (smaller icons), the
## last also with five bound Tactics (icons on its left), and 6 Crystals on the Vanguard
## (the opponent's middle one also has a Ruby Spur, which the 4 would overlap); an Ascension from the hand onto a Reserve creature (frames as it rears up over
## the hand); then a choice of two cards from the hand with two picked (the rest greyed,
## the table under a dark sheet), and the window put away (the round tab).
func _crowd_demo() -> void:
	g.auto = false
	var kinds := ["cor-222", "cor-223", "cor-224", "cor-225", "cor-226", "cor-227", "cor-228"]
	var unit: Dictionary = {}
	for d: Dictionary in DB.CARDS:
		if d.type == "unit" and int(d.get("stage", 0)) == 0:
			unit = d
			break
	for p in 2:
		var pl: Dictionary = g.P[p]
		while pl.bench.size() < 3:
			var u := g.rules.make_card(unit, p)
			u.zone = "bench"
			pl.bench.append(u)
		for k in 3:
			var host: Card = pl.bench[k]
			var want: int = [4, 5, 9][k]
			while host.attached.size() < want:
				var e := g.rules.make_card(DB.card(kinds[host.attached.size() % ([1, 2, 7][k])]), p)
				e.zone = "attached"
				e.host = host
				host.attached.append(e)
			# The opponent's middle one also wears a Ruby Spur, which the 4 Crystals
			# beside it would overlap.
			for t: String in (["cor-205", "cor-205", "cor-206", "cor-205", "cor-206"] if k == 2 else (["cor-205"] if k == 1 and p == 1 else [])):
				var b := g.rules.make_card(DB.card(t), p)
				b.zone = "attached"
				b.host = host
				host.charms.append(b)
		var top: Card = pl.active
		while top.attached.size() < 6:
			var e := g.rules.make_card(DB.card(kinds[top.attached.size() % 3]), p)
			e.zone = "attached"
			e.host = top
			top.attached.append(e)
		g.table.layout_field(p, 0.0)
	await g.get_tree().create_timer(1.2, true, false, true).timeout
	_save_shot("%s/ui_crowd_0.png" % g.shot_dir)
	await _crowd_ascend()
	await g.get_tree().create_timer(1.0, true, false, true).timeout
	var items: Array = g.P[0].hand.map(func(c: Card) -> Dictionary: return g.table.tile(c))
	g.choices.choose_cards("Choose 2 cards from your hand", items, 2, -1, false, true)
	await g.get_tree().create_timer(1.2, true, false, true).timeout
	g.hud._toggle_pick(0)
	g.hud._toggle_pick(1)
	await g.get_tree().create_timer(0.4, true, false, true).timeout
	_save_shot("%s/ui_crowd_1.png" % g.shot_dir)
	g.hud.set_tucked(true)
	await g.get_tree().create_timer(0.8, true, false, true).timeout
	_save_shot("%s/ui_crowd_2.png" % g.shot_dir)


func _crowd_ascend() -> void:
	var pl: Dictionary = g.P[0]
	for d: Dictionary in DB.CARDS:
		if d.type != "unit" or int(d.get("stage", 0)) != 1:
			continue
		var from := DB.evolves_species(d)
		var base: Dictionary = {}
		for b: Dictionary in DB.CARDS:
			if b.type == "unit" and int(b.get("stage", 0)) == 0 and DB.species_of(b) == from:
				base = b
				break
		if base.is_empty():
			continue
		var u := g.rules.make_card(base, 0)
		u.zone = "bench"
		u.fresh = false
		pl.bench.insert(0, u)
		# with Crystals enough to show as icons, which stay off while it ascends
		for k in 5:
			var e := g.rules.make_card(DB.card("cor-223"), 0)
			e.zone = "attached"
			e.host = u
			u.attached.append(e)
		var c := g.rules.make_card(d, 0)
		c.zone = "hand"
		pl.hand.append(c)
		g.table.layout_field(0, 0.0)
		g.table.layout_hand(0, 0.0)
		await g.get_tree().create_timer(0.6, true, false, true).timeout
		pl.turns = 3
		g.moves.play_card(0, c, u)
		for i in 14:
			await g.get_tree().create_timer(0.06, true, false, true).timeout
			_save_shot("%s/ui_crowd_up_%02d.png" % [g.shot_dir, i])
		return


## --ui=exalt: the opponent ascends a creature into an Exalted one, on the Vanguard and
## then in the Reserve: frames as the card rears up and slams down, and how far its
## highest corner stays from the top of the screen.
func _exalt_demo() -> void:
	g.auto = false
	while g.setup or g.busy > 0:
		await g.get_tree().process_frame
	var pl: Dictionary = g.P[1]
	var top: Dictionary = {}
	for d: Dictionary in DB.CARDS:
		if d.type == "unit" and int(d.get("stage", 0)) == 2 and not DB.card(d.evolves).is_empty():
			top = d
			break
	for k in 2:
		var u := g.rules.make_card(DB.card(top.evolves), 1)
		if k == 0:
			if pl.active != null:
				(pl.active as Card).queue_free()
			pl.active = u
			u.zone = "active"
		else:
			pl.bench.append(u)
			u.zone = "bench"
		u.fresh = false
		var c := g.rules.make_card(top, 1)
		c.zone = "hand"
		pl.hand.append(c)
		pl.turns = 3
		g.table.layout_field(1, 0.0)
		g.table.layout_hand(1, 0.0)
		await g.get_tree().create_timer(0.8, true, false, true).timeout
		g.moves.play_card(1, c, u)
		for i in 16:
			await g.get_tree().create_timer(0.05, true, false, true).timeout
			print("exalt %d frame %02d: top edge at %d" % [k, i, roundi(g.choices.fly_layer()._screen_rect(c).position.y)])
			_save_shot("%s/ui_exalt%d_%02d.png" % [g.shot_dir, k, i])
		await g.get_tree().create_timer(1.5, true, false, true).timeout


## --ui=wound: Grandmaster of the Silent Choir joins your Reserve, your Vanguard and it
## take some damage, and Pass the Wound is used by hand: frames with the counters big,
## one lifted off the Vanguard and carried over the Grandmaster, dropped on it, and the
## counters back to normal after a right-click. --ui=wound110,100 gives them that much
## damage instead (and the HP to stand it), to see large numbers on the counters; card
## ids after that (--ui=wound30,20,cor-014) add those creatures with 30 damage each, to
## see the counter on their pictures.
func _wound_demo() -> void:
	# On the player's own turn (the start can come before the game reaches it).
	while g.setup or g.turn_p != 0 or g.busy > 0:
		await g.get_tree().process_frame
	var gm: Card = g.rules.make_card(DB.card("cor-106"), 0)
	g.auto = false
	await g.moves.place_basic(0, gm)
	var act: Card = g.P[0].active
	var dmg := [30, 20]
	var hurt: Array = [[act, 0], [gm, 1]]
	var want := g.ui_demo.substr(5).split(",", false)
	for i in want.size():
		if i < 2:
			dmg[i] = int(want[i])
		else:
			# More creatures for the Reserve, by card id, each with 30 damage.
			var more: Card = g.rules.make_card(DB.card(want[i]), 0)
			await g.moves.place_basic(0, more)
			dmg.append(30)
			hurt.append([more, dmg.size() - 1])
	for h: Array in hurt:
		var pair: Array = [h[0], dmg[h[1]]]
		var c: Card = pair[0]
		if pair[1] >= c.hp:
			c.max_hp = pair[1] + 50
			c.hp = c.max_hp
		c.hp -= pair[1]
		c.refresh_stats()
	await g.get_tree().create_timer(0.8, true, false, true).timeout
	g.combat.use_ability(gm)
	await g.get_tree().create_timer(1.2, true, false, true).timeout
	var save := func(k: String) -> void:
		await RenderingServer.frame_post_draw
		_save_shot("%s/ui_wound_%s.png" % [g.shot_dir, k])
	await save.call("0_big")
	var a := g.cam.unproject_position(act.dmg_disc.global_position)
	var b := g.cam.unproject_position(gm.position)
	g.mouse_pos = a
	_update_hover()
	_press()
	await g.get_tree().create_timer(0.15, true, false, true).timeout
	await save.call("1_lifted")
	for i in 12:
		g.mouse_pos = a.lerp(b, (i + 1) / 12.0 * 0.55)
		await g.get_tree().create_timer(0.03, true, false, true).timeout
	await g.get_tree().create_timer(0.1, true, false, true).timeout
	await save.call("2_carried")
	g.mouse_pos = b
	await g.get_tree().create_timer(0.3, true, false, true).timeout
	await save.call("3_over")
	_release()
	await g.get_tree().create_timer(0.5, true, false, true).timeout
	await save.call("4_dropped")
	g.wound_done.emit()
	await g.get_tree().create_timer(0.6, true, false, true).timeout
	await save.call("5_done")


## --ui=aim: a target picked with a finger, checked step by step (an error for each that
## fails) with a frame of each: no arrow before the finger lands, the arrow to the finger
## as it lands and as it moves, gone again when it lifts off any target (the target still
## to be picked), the target picked where it lifts, and picked by a tap (its arrow shown).
## Then a mouse: its arrow shows at once, and its press picks.
func _aim_demo() -> void:
	while g.setup or g.turn_p != 0 or g.busy > 0:
		await g.get_tree().process_frame
	g.auto = false
	await g.get_tree().create_timer(2.5, true, false, true).timeout
	var src: Card = g.P[0].active
	var foe: Card = g.P[1].active
	var on: Vector2 = g.cam.unproject_position(foe.position)
	var off: Vector2 = g.cam.unproject_position(Vector3(0, 0, 0)) + Vector2(420, 0)
	var got := [null, false]
	var ask := func() -> void:
		got[1] = false
		got[0] = await g.choices.pick_target(src, [foe], false)
		got[1] = true
	var n := [0]
	var step := func(what: String, ok: bool) -> void:
		print("AIM %d %s: %s" % [n[0], what, "ok" if ok else "FAILED"])
		if not ok:
			push_error("AIM: " + what)
		_save_shot("%s/ui_aim_%d.png" % [g.shot_dir, n[0]])
		n[0] += 1
	var tick := func() -> void:
		for i in 4:
			await g.get_tree().process_frame
	ask.call()
	_aim_event(Touch.AWAY, 0, true)
	await tick.call()
	step.call("no arrow before the finger lands", not g.fx.arrow_shown() and g.phase == "target")
	_aim_event(off, 1, true)
	await tick.call()
	step.call("the arrow as the finger lands", g.fx.arrow_shown())
	_aim_event(off.lerp(on, 0.5), 0, true)
	await tick.call()
	step.call("the arrow as the finger moves", g.fx.arrow_shown())
	_aim_event(off.lerp(on, 0.5), -1, true)
	_aim_event(Touch.AWAY, 0, true)
	await tick.call()
	step.call("lifted off any target: no arrow, still to be picked", not g.fx.arrow_shown() and g.phase == "target" and not got[1])
	_aim_event(off, 1, true)
	await tick.call()
	_aim_event(on, 0, true)
	await tick.call()
	step.call("the arrow on the target", g.fx.arrow_shown() and g.hover == foe)
	_aim_event(on, -1, true)
	_aim_event(Touch.AWAY, 0, true)
	await tick.call()
	step.call("lifted on the target: picked", got[1] and got[0] == foe and g.phase != "target")
	await g.get_tree().create_timer(0.6, true, false, true).timeout
	ask.call()
	await tick.call()
	_aim_event(on, 1, true)
	await tick.call()
	var shown: bool = g.fx.arrow_shown()
	_aim_event(on, -1, true)
	_aim_event(Touch.AWAY, 0, true)
	await tick.call()
	step.call("a tap on the target: the arrow, then picked", got[1] and got[0] == foe and shown)
	await g.get_tree().create_timer(0.6, true, false, true).timeout
	ask.call()
	_aim_event(off, 0, false)
	await tick.call()
	step.call("a mouse: the arrow at once", g.fx.arrow_shown())
	_aim_event(on, 0, false)
	await tick.call()
	_aim_event(on, 1, false)
	await tick.call()
	step.call("a mouse: its press picks", got[1] and got[0] == foe)
	_aim_event(on, -1, false)
	await tick.call()


## A pointer event at `pos` for --ui=aim: a press (`btn` 1), a release (-1) or a move (0),
## from a finger (as the engine makes the mouse of a touch) or from a mouse.
func _aim_event(pos: Vector2, btn: int, finger: bool) -> void:
	var e: InputEventMouse
	if btn == 0:
		e = InputEventMouseMotion.new()
	else:
		var b := InputEventMouseButton.new()
		b.button_index = MOUSE_BUTTON_LEFT
		b.pressed = btn > 0
		e = b
	e.device = InputEvent.DEVICE_ID_EMULATION if finger else 0
	e.position = pos
	e.global_position = pos
	Input.parse_input_event(e)


## --ui: open a real window over the game in progress and save it full size (for UI design).
## Save the screen to `path`, after checking its text fits (--ui-audit: the window is up now).
func _save_shot(path: String) -> void:
	UiAudit.audit_now()
	g.get_viewport().get_texture().get_image().save_png(path)


func _ui_shot() -> void:
	if g.ui_demo == "discard":
		# the opponent throws away three cards: frames through their flight to the Ash pile
		var cards: Array = g.P[1].hand.slice(0, 3)
		g.moves.discard_from_hand(1, cards)
		for i in 12:
			await g.get_tree().create_timer(0.15, true, false, true).timeout
			_save_shot("%s/ui_discard_%02d.png" % [g.shot_dir, i])
		g.get_tree().quit()
		return
	if g.ui_demo == "stack":
		# The opponent plays Mira the Copyist: it waits on the stack beside the hover
		# preview of the same card; the two should be the same size and float alike.
		var c: Card = g.rules.make_card(DB.card("cor-189"), 1)
		c.zone = "hand"
		g.P[1].hand.append(c)
		c.snap(g.table.hand_slot(1, 0, 1)[0], g.cam_q, 0.42)
		g.moves.play_card(1, c)
		await g.get_tree().create_timer(0.7, true, false, true).timeout
		# Frames half a second apart, to see both float. The preview is shown at full
		# strength at once each time: the hover check fades it out again next frame.
		for i in 8:
			g.hud.show_preview(c.face_tex)
			g.hud._preview_tw.kill()
			g.hud._preview_show.modulate.a = 1.0
			g.hud._process(0.0)
			await RenderingServer.frame_post_draw
			_save_shot("%s/ui_stack_%d.png" % [g.shot_dir, i])
			await g.get_tree().create_timer(0.5, true, false, true).timeout
		g.get_tree().quit()
		return
	if g.ui_demo == "nofind":
		# A search for a Base creature in a deck that holds none: the deck is still shown,
		# with a note saying so, and Done goes on. Not during set-up, which sets the phase.
		while g.setup or g.turn_p != 0:
			await g.get_tree().process_frame
		g.auto = false
		var deck: Array = g.P[0].deck
		for i in range(deck.size() - 1, -1, -1):
			if DB.matches(deck[i], "basic"):
				deck.remove_at(i)
		g.moves.search_deck(0, "basic")
		await g.get_tree().create_timer(0.8, true, false, true).timeout
		_save_shot("%s/ui_nofind_0.png" % g.shot_dir)
		g.hud.main_pressed.emit()
		await g.get_tree().create_timer(1.5, true, false, true).timeout
		_save_shot("%s/ui_nofind_1.png" % g.shot_dir)
		g.get_tree().quit()
		return
	if g.ui_demo == "ko":
		# The opponent's Vanguard knocked out on your turn: frames a quarter of a second
		# apart, from its burning away to the Sigil window, which waits for it to have
		# landed on the Ashes. The log says when each happened.
		while g.setup or g.turn_p != 0 or g.P[1].active == null:
			await g.get_tree().process_frame
		g.auto = false
		var foe: Card = g.P[1].active
		foe.hp = 0
		var t0 := Time.get_ticks_msec()
		g.combat.check_ko()
		var landed := -1
		var opened := -1
		for i in 16:
			await g.get_tree().create_timer(0.25, true, false, true).timeout
			var ms := Time.get_ticks_msec() - t0
			if landed < 0 and g.P[1].grave.has(foe) and not foe.in_motion():
				landed = ms
			if opened < 0 and g.phase == "prize":
				opened = ms
			_save_shot("%s/ui_ko_%02d.png" % [g.shot_dir, i])
		print("ko: on the Ashes by %d ms, Sigil window by %d ms" % [landed, opened])
		g.get_tree().quit()
		return
	if g.ui_demo == "cursors":
		# The mouse over each kind of thing in turn, on your turn: prints the cursor the
		# game picks there (the system's arrow or pointing hand), then quits.
		# Past the set-up, the AI hands your seat back; then your next turn, with the
		# game waiting for you.
		while g.setup or g.P[0].turns < 2:
			await g.get_tree().process_frame
		g.auto = false
		while not g.rules.can_act():
			await g.get_tree().process_frame
		var names := {Input.CURSOR_ARROW: "arrow", Input.CURSOR_POINTING_HAND: "pointing hand"}
		var spots: Array = []
		var playable: Card = null
		var stuck: Card = null
		for c: Card in g.P[0].hand:
			if g.rules.playable(c) and playable == null:
				playable = c
			elif not g.rules.playable(c) and stuck == null:
				stuck = c
		if playable != null:
			spots.append(["hand card you can play", func() -> Vector2: return _screen_rect(playable).get_center() + Vector2(0, 20)])
		if stuck != null:
			spots.append(["hand card you cannot play", func() -> Vector2: return _screen_rect(stuck).get_center() + Vector2(0, 20)])
		spots.append(["your Vanguard", func() -> Vector2: return _screen_rect(g.P[0].active).get_center()])
		if not g.P[0].bench.is_empty():
			spots.append(["your Reserve", func() -> Vector2: return _screen_rect(g.P[0].bench[0]).get_center()])
		spots.append(["opponent's Vanguard", func() -> Vector2: return _screen_rect(g.P[1].active).get_center()])
		for p: int in [0, 1]:
			if not g.P[p].grave.is_empty():
				var top: Card = g.P[p].grave[-1]
				spots.append(["Ashes of P%d" % p, func() -> Vector2: return _screen_rect(top).get_center()])
		spots.append(["your deck", func() -> Vector2: return g.cam.unproject_position(g.deck_pos[0])])
		spots.append(["empty table", func() -> Vector2: return g.get_viewport().get_visible_rect().size * Vector2(0.35, 0.42)])
		for sp: Array in spots:
			for f in 8:
				g.mouse_pos = (sp[1] as Callable).call()
				await g.get_tree().process_frame
			print("cursor over %s: %s" % [sp[0], names[cursor_shape()]])
		print("cursor over the main button: %s" % names.get(g.hud.btn.mouse_default_cursor_shape, "other"))
		# A card picked up and carried over the table.
		if playable != null:
			g.mouse_pos = _screen_rect(playable).get_center() + Vector2(0, 20)
			_update_hover()
			_press()
			for f in 20:
				g.mouse_pos = g.mouse_pos.lerp(g.get_viewport().get_visible_rect().size * Vector2(0.5, 0.45), 0.2)
				await g.get_tree().process_frame
			print("cursor carrying a card: %s" % names[cursor_shape()])
		g.get_tree().quit()
		return
	if g.ui_demo == "hand":
		# Hands of 8, 10, 13 and 40 cards: past 8 they keep their width and close up. Each
		# with a card under the mouse, and the opponent's hand as big.
		while g.setup or g.turn_p != 0 or g.busy > 0:
			await g.get_tree().process_frame
		g.auto = false
		for want: int in [8, 10, 13, 40]:
			for p: int in [0, 1]:
				while g.P[p].hand.size() < want and not g.P[p].deck.is_empty():
					g.moves.draw_card(p, false)
					await g.get_tree().create_timer(0.05, true, false, true).timeout
			await g.get_tree().create_timer(1.2, true, false, true).timeout
			g.table.layout_hand(1)
			g.mouse_pos = g.cam.unproject_position((g.P[0].hand[want / 2] as Card).global_position) + Vector2(0, 30)
			_update_hover()
			await g.get_tree().create_timer(0.6, true, false, true).timeout
			_save_shot("%s/ui_hand_%02d.png" % [g.shot_dir, want])
		g.get_tree().quit()
		return
	if g.ui_demo == "board":
		# The battleground in play: both decks, Vanguards and Sigils dealt, and a card on
		# each Ashes pile. Saved as <ground id>.png.
		while g.setup or g.turn_p != 0 or g.busy > 0 or g.P[0].prizes.size() < 6 or g.P[1].prizes.size() < 6:
			await g.get_tree().process_frame
		g.auto = false
		for p in 2:
			if not g.P[p].hand.is_empty():
				await g.moves.discard_from_hand(p, [g.P[p].hand[0]])
		# (Past the turn banner and the flight to the Ashes.)
		await g.get_tree().create_timer(2.5, true, false, true).timeout
		await RenderingServer.frame_post_draw
		_save_shot("%s/%s.png" % [g.shot_dir, g.ground_id])
		g.get_tree().quit()
		return
	if g.ui_demo == "arrow":
		# The targeting arrow from your Vanguard to the pointer at several places around
		# it: far and near, either side of it and just either side of straight up.
		while g.setup or g.turn_p != 0 or g.busy > 0:
			await g.get_tree().process_frame
		g.auto = false
		# (Past the turn banner.)
		await g.get_tree().create_timer(2.5, true, false, true).timeout
		var spots := [Vector2(320, -260), Vector2(-320, -260), Vector2(70, -50), Vector2(-70, -50),
				Vector2(6, -230), Vector2(-6, -230), Vector2(260, 70), Vector2(30, 10)]
		for i in spots.size():
			g.target_src = g.P[0].active
			g.target_opts = []
			g.phase = "target"
			var at := g.cam.unproject_position(g.target_src.global_position)
			g.mouse_pos = at + (spots[i] as Vector2)
			await g.get_tree().create_timer(0.3, true, false, true).timeout
			_save_shot("%s/ui_arrow_%d.png" % [g.shot_dir, i])
		g.get_tree().quit()
		return
	if g.ui_demo == "aim":
		await _aim_demo()
		g.get_tree().quit()
		return
	if g.ui_demo == "menu":
		# The in-game menu over the battle, then Surrender armed (asks again), then the
		# settings page laid over the battle.
		while g.setup or g.turn_p != 0:
			await g.get_tree().process_frame
		g.auto = false
		g.hud.toggle_settings()
		await g.get_tree().create_timer(0.8, true, false, true).timeout
		_save_shot("%s/ui_menu_0.png" % g.shot_dir)
		g.hud._armed = "surrender"
		g.hud._refresh_settings()
		await g.get_tree().create_timer(0.4, true, false, true).timeout
		_save_shot("%s/ui_menu_1.png" % g.shot_dir)
		g.hud._armed = ""
		g.hud._open_settings_page()
		await g.get_tree().create_timer(1.2, true, false, true).timeout
		_save_shot("%s/ui_menu_2.png" % g.shot_dir)
		g.get_tree().quit()
		return
	if g.ui_demo == "win" or g.ui_demo == "lose":
		# The end of a game: the banner, and the reason left at the top.
		while g.setup or g.turn_p != 0:
			await g.get_tree().process_frame
		g.auto = false
		g.one_game = true
		g.end_game(0 if g.ui_demo == "win" else 1, tr("The opponent broke their last Sigil.") if g.ui_demo == "win" else tr("You broke your last Sigil."))
		for i in 4:
			await g.get_tree().create_timer(0.3 if i == 0 else 1.1, true, false, true).timeout
			_save_shot("%s/ui_%s_%d.png" % [g.shot_dir, g.ui_demo, i])
		g.get_tree().quit()
		return
	if g.ui_demo == "conds":
		# The frame explaining Special Conditions beside the preview, as full as it gets: the
		# opponent's Vanguard Poisoned, Burned and Paralyzed, yours Poisoned, Burned and
		# Asleep, each under the mouse in turn; then the preview made to sit on the right,
		# the frame on its left.
		while g.setup or g.turn_p != 0:
			await g.get_tree().process_frame
		g.auto = false
		var foe: Card = g.P[1].active
		var mine: Card = g.P[0].active
		for s: String in ["poison", "burn", "paralyzed"]:
			g.status.afflict(foe, s, 20)
		for s: String in ["poison", "burn", "asleep"]:
			g.status.afflict(mine, s)
		await g.get_tree().create_timer(1.5, true, false, true).timeout
		var i := 0
		for c: Card in [foe, mine]:
			g.mouse_pos = _screen_rect(c).get_center()
			await g.get_tree().create_timer(0.6, true, false, true).timeout
			_save_shot("%s/ui_conds_%d.png" % [g.shot_dir, i])
			print("conds frame %d tall, preview %d" % [g.hud.cond_fit.x, g.hud.cond_fit.y])
			i += 1
		g.mouse_pos = Vector2(-100, -100)
		await g.get_tree().create_timer(0.4, true, false, true).timeout
		# As while a card window is open: the hover leaves the preview alone.
		g.phase = "choose"
		g.hud.show_preview(foe.face_tex, foe.max_hp, foe.max_hp - foe.hp, g.status.status_text(foe), g.hud.preview_box(), foe.foil_key(), g.status.explain(foe))
		await g.get_tree().create_timer(0.6, true, false, true).timeout
		_save_shot("%s/ui_conds_2.png" % g.shot_dir)
		g.get_tree().quit()
		return
	if g.ui_demo == "masq" or g.ui_demo == "masq0":
		# Masquerade of Fates on the opponent: their hand is shown before anything is
		# taken from it, creatures marked; with masq0 it holds none and is shown all the same.
		while g.setup or g.turn_p != 0:
			await g.get_tree().process_frame
		g.auto = false
		if g.ui_demo == "masq0":
			var units: Array = g.P[1].hand.filter(func(h: Card) -> bool: return h.data.type == "unit")
			for h: Card in units:
				g.P[1].hand.erase(h)
				h.queue_free()
			g.table.layout_hand(1, 0.0)
		Effects.of("attack", "foe_unit_shuffle").after(g, {"p": 0}, {})
		await g.get_tree().create_timer(0.8, true, false, true).timeout
		_save_shot("%s/ui_%s.png" % [g.shot_dir, g.ui_demo])
		g.get_tree().quit()
		return
	if g.ui_demo == "pick3" or g.ui_demo == "pick3opt":
		# A choice of three of eight cards with three picked, in an order that is not the
		# cards' own, and the window as it is before any pick.
		while g.setup or g.turn_p != 0 or g.busy > 0:
			await g.get_tree().process_frame
		g.auto = false
		for i in 600:
			if g.rules.can_act():
				break
			await g.get_tree().process_frame
		var some: Array = g.P[0].deck.slice(-8)
		# pick3opt: only one is needed, so the second and third picks are optional ones.
		var opt: bool = g.ui_demo == "pick3opt"
		g.choices.choose_cards(tr("Your deck  ·  choose %s") % ("1 to 3" if opt else "3"), some.map(func(d: Dictionary) -> Dictionary: return g.table.tile(d)), 3, 1 if opt else -1)
		await g.get_tree().create_timer(0.9, true, false, true).timeout
		for k: int in [5, 1, 3]:
			g.hud._toggle_pick(k)
			await g.get_tree().create_timer(0.15, true, false, true).timeout
		await g.get_tree().create_timer(0.4, true, false, true).timeout
		await RenderingServer.frame_post_draw
		_save_shot("%s/ui_pick3.png" % g.shot_dir)
		g.get_tree().quit()
		return
	if g.ui_demo == "find1" or g.ui_demo == "find1twice":
		# A search for a Base creature in a deck that holds a single one: the whole deck is
		# still shown, that card lit, and the player takes it themselves. Opened once the
		# turn's own draw is over (the turn is the player's to act in), so that the deck
		# does not change under the window.
		while g.setup or g.turn_p != 0 or g.busy > 0:
			await g.get_tree().process_frame
		g.auto = false
		for i in 600:
			if g.rules.can_act():
				break
			await g.get_tree().process_frame
		var deck: Array = g.P[0].deck
		var kept := false
		for i in range(deck.size() - 1, -1, -1):
			if DB.matches(deck[i], "basic"):
				if kept:
					deck.remove_at(i)
				kept = true
		g.moves.search_deck(0, "basic")
		await g.get_tree().create_timer(0.8, true, false, true).timeout
		if g.ui_demo == "find1twice":
			# A sloppy double click on that card: two presses 0.25 s and 18 pixels apart,
			# which the system would not call a double click. It has to take the card.
			var took := [false]
			g.hud.cards_picked.connect(func(_p: Array) -> void: took[0] = true)
			var tile: Control = (g.hud._pick_frames.values()[0] as Control).get_parent()
			var at := g.get_viewport().get_final_transform() * tile.get_global_rect().get_center()
			for k in 2:
				for down: bool in [true, false]:
					var e := InputEventMouseButton.new()
					e.button_index = MOUSE_BUTTON_LEFT
					e.pressed = down
					e.position = at + Vector2(18.0 * k, 0.0)
					e.global_position = e.position
					Input.parse_input_event(e)
					await g.get_tree().create_timer(0.05, true, false, true).timeout
				await g.get_tree().create_timer(0.15, true, false, true).timeout
			await g.get_tree().create_timer(0.4, true, false, true).timeout
			print("TEST find1twice: ", "the double click took the card" if took[0] else "FAILED, the card was not taken")
			if not took[0]:
				push_error("TEST: a double click 18 pixels apart did not take the card")
		_save_shot("%s/ui_find1.png" % g.shot_dir)
		g.get_tree().quit()
		return
	if g.ui_demo == "top7" or g.ui_demo == "top7none" or g.ui_demo == "top7take":
		# Grand Lantern of Calling: the top 7 cards of the deck in a window, one of them a
		# creature that may be taken (top7) or none that fits (top7none). The window is
		# the same size either way. top7take takes that creature: frames of it being shown
		# while the other six drop back onto the deck.
		while g.setup or g.turn_p != 0:
			await g.get_tree().process_frame
		g.auto = false
		while g.phase != "main":
			await g.get_tree().process_frame
		var deck: Array = g.P[0].deck
		var units: Array = deck.filter(func(d: Dictionary) -> bool: return DB.matches(d, "unit"))
		var rest: Array = deck.filter(func(d: Dictionary) -> bool: return not DB.matches(d, "unit"))
		deck.clear()
		deck.append_array(units)
		deck.append_array(rest)
		if g.ui_demo != "top7none":
			deck.append(units[0])
			deck.remove_at(0)
		var lantern := Card.new()
		lantern.data = DB.card("din-192")
		Effects.of("tactic", "search").run(g, 0, lantern, null)
		await g.get_tree().create_timer(2.2, true, false, true).timeout
		var win: Control = g.hud.browser
		print("%s: window %s at %s, cards shown %d" % [g.ui_demo, win.size, win.position, g.hud.browser_items.size()])
		_save_shot("%s/ui_%s.png" % [g.shot_dir, g.ui_demo])
		if g.ui_demo == "top7take":
			var before: int = deck.size() + 7
			g.hud.pick_sel = [0]
			g.hud.confirm_pick()
			var t0 := Time.get_ticks_msec()
			for i in 12:
				await RenderingServer.frame_post_draw
				_save_shot("%s/ui_top7take_%02d.png" % [g.shot_dir, i])
				print("top7take frame %02d at %.2f s: cards still dropping %s, hand %d, deck %d" % [i, (Time.get_ticks_msec() - t0) / 1000.0, g.choices._drops > 0, g.P[0].hand.size(), deck.size()])
				await g.get_tree().create_timer(0.2, true, false, true).timeout
			await g.get_tree().create_timer(2.5, true, false, true).timeout
			print("top7take: deck %d (was %d), pile held back %d" % [deck.size(), before, g.table.deck_out[0]])
			if deck.size() != before - 1 or g.table.deck_out[0] != 0 or g.choices._drops != 0:
				push_error("TEST: the deck is not whole after taking a card from the top 7")
		g.get_tree().quit()
		return
	if g.ui_demo == "arrange":
		# Put the top 5 cards of your deck in order: they lift off the deck into the window,
		# one is dragged into slot 3 with the mouse, the rest set, and on Confirm they drop
		# back onto the deck, the last slot's first.
		while g.setup or g.turn_p != 0:
			await g.get_tree().process_frame
		g.auto = false
		while g.phase != "main":
			await g.get_tree().process_frame
		await g.get_tree().create_timer(1.0, true, false, true).timeout
		var shot := func(name: String) -> void:
			await RenderingServer.frame_post_draw
			_save_shot("%s/ui_arrange_%s.png" % [g.shot_dir, name])
		var before: Array = g.P[0].deck.slice(-5)
		before.reverse()
		print("arrange: deck top was ", before.map(func(d: Dictionary) -> String: return d.name))
		g.moves.scry(0, 0, 5)
		await g.get_tree().create_timer(0.3, true, false, true).timeout
		await shot.call("1_lift")
		await g.get_tree().create_timer(1.0, true, false, true).timeout
		await shot.call("2_open")
		var h: Hud = g.hud
		var from := h._arr_cards[0].get_global_rect().get_center()
		var to := h._arr_dst[2].get_global_rect().get_center()
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.pressed = true
		ev.position = from
		ev.global_position = from
		Input.parse_input_event(ev)
		for k in 13:
			await g.get_tree().process_frame
			var mv := InputEventMouseMotion.new()
			mv.position = from.lerp(to, k / 12.0)
			mv.global_position = mv.position
			Input.parse_input_event(mv)
			if k == 7:
				await g.get_tree().process_frame
				await shot.call("3_drag")
		await g.get_tree().process_frame
		var up := InputEventMouseButton.new()
		up.button_index = MOUSE_BUTTON_LEFT
		up.pressed = false
		up.position = to
		up.global_position = to
		Input.parse_input_event(up)
		await g.get_tree().create_timer(0.4, true, false, true).timeout
		print("arrange: after the drag ", h._arr_at)
		await shot.call("4_dropped")
		h._arr_at = [4, 3, 0, 1, 2] as Array[int]
		h._arr_sync()
		await g.get_tree().create_timer(0.4, true, false, true).timeout
		print("arrange: ready ", h.pick_ready(), " ", h.pick_sel)
		await shot.call("5_full")
		h.confirm_pick()
		await g.get_tree().create_timer(0.3, true, false, true).timeout
		await shot.call("6_drop")
		await g.get_tree().create_timer(0.35, true, false, true).timeout
		await shot.call("7_drop")
		await g.get_tree().create_timer(1.2, true, false, true).timeout
		await shot.call("8_done")
		var top: Array = g.P[0].deck.slice(-5)
		top.reverse()
		print("arrange: deck top now ", top.map(func(d: Dictionary) -> String: return d.name))
		g.get_tree().quit()
		return
	if g.ui_demo.begins_with("coins"):
		# --ui=coins8: the coin toss window with that many coins, lying still. A "t" after
		# the number (coins5t) gives each coin a tag, which makes its cell wider.
		while g.setup or g.turn_p != 0:
			await g.get_tree().process_frame
		var n := maxi(int(g.ui_demo.substr(5)), 1)
		var res: Array = []
		var tags: Array = []
		for i in n:
			res.append(i % 3 != 1)
			if g.ui_demo.ends_with("t"):
				tags.append("Reserve %d" % (i + 1))
		if g.coin_tex.is_empty():
			g.coin_tex = [g.table.load_image_tex("res://art/coin/heads"), g.table.load_image_tex("res://art/coin/tails")]
		var info := {"p": 0, "card": "Test Card", "effect": "Test Strike", "purpose": tr("Paralyze Check") if n == 1 else tr("Damage Multiplier ×%d") % 20}
		await g.hud.coin_toss(res, g.coin_tex[0], g.coin_tex[1], info, tags)
		await g.get_tree().create_timer(0.75).timeout
		await RenderingServer.frame_post_draw
		_save_shot("%s/ui_%s.png" % [g.shot_dir, g.ui_demo])
		g.get_tree().quit()
		return
	if g.ui_demo == "bind2":
		# The opponent binds two Aegis Brooches to its Vanguard: both should show, fanned.
		for k in 2:
			var c: Card = g.rules.make_card(DB.card("cor-206"), 1)
			c.zone = "hand"
			g.P[1].hand.append(c)
			c.snap(g.P[1].active.position + Vector3(0, 1.5, -1.0), g.cam_q, DRAG_S)
			await g.moves.play_card(1, c, g.P[1].active)
		await g.get_tree().create_timer(0.4, true, false, true).timeout
		_save_shot("%s/ui_bind2.png" % g.shot_dir)
		g.get_tree().quit()
		return
	if g.ui_demo == "bind":
		# Ruby Spur dropped as its bubble onto your Active creature: frames as it binds
		var c: Card = g.rules.make_card(DB.card("cor-205"), 0)
		c.zone = "hand"
		g.P[0].hand.append(c)
		c.flying = true
		c.snap(g.P[0].active.position + Vector3(0.6, 1.2, -0.4), g.cam_q, DRAG_S)
		c.set_orb(true, true)
		await g.get_tree().create_timer(0.3, true, false, true).timeout
		g.moves.play_card(0, c, g.P[0].active)
		for i in 14:
			_save_shot("%s/ui_bind_%02d.png" % [g.shot_dir, i])
			await g.get_tree().create_timer(0.1, true, false, true).timeout
		g.get_tree().quit()
		return
	if g.ui_demo == "seal":
		# cards that go onto a creature, held over the table: a Crystal's orb beside a
		# bound Tactic's seal and an Ascending creature's seal; frames as they change
		var cards: Array = []
		var names := ["cor-222", "cor-206", "cor-044", "cor-205"]
		for i in names.size():
			var c: Card = g.rules.make_card(DB.card(names[i]), 0)
			c.flying = true
			c.snap(g.cam_xf * Vector3((i - 1 if i < 3 else -0.5) * 2.2, -1.1 if i >= 2 else 0.0, -5.0), g.cam_q, DRAG_S)
			cards.append(c)
		await g.get_tree().create_timer(0.5, true, false, true).timeout
		for c: Card in cards:
			c.set_orb(true)
		for i in 6:
			await g.get_tree().create_timer(0.08 if i < 4 else 0.6, true, false, true).timeout
			_save_shot("%s/ui_seal_%02d.png" % [g.shot_dir, i])
		g.get_tree().quit()
		return
	if g.ui_demo == "exalt":
		await _exalt_demo()
		g.get_tree().quit()
		return
	if g.ui_demo == "crowd":
		await _crowd_demo()
		g.get_tree().quit()
		return
	if g.ui_demo.begins_with("wound"):
		await _wound_demo()
		g.get_tree().quit()
		return
	if g.ui_demo == "table":
		_bare()
	elif g.ui_demo == "attack":
		open_menu(g.P[0].active)
	elif g.ui_demo == "sigils":
		# The Sigil window with the second and fifth Sigils already broken (their spots
		# stay empty) and one of the rest chosen. (Once the Sigils are dealt: a slow start
		# can reach here before.)
		while g.setup or g.P[0].prizes.size() < 6:
			await g.get_tree().process_frame
		for i: int in [4, 1]:
			if i < g.P[0].prizes.size():
				var gone: Card = g.P[0].prizes[i]
				g.P[0].prizes.erase(gone)
				gone.visible = false
		g.auto = false
		g.combat.take_prizes(0, 1)
		await g.get_tree().create_timer(1.3, true, false, true).timeout
		g.combat.toggle_prize(g.P[0].prizes[2])
	elif g.ui_demo == "look" or g.ui_demo == "look5":
		# Lift the Veil's window on the opponent's Sigils, one of them chosen: the second,
		# which the preview would cover (it goes to the right), or with look5 the fifth.
		var at := 1 if g.ui_demo == "look" else 4
		while g.setup or g.P[1].prizes.size() < 6:
			await g.get_tree().process_frame
		g.combat.look_at_sigil(1, tr("One of the opponent's Sigils"), tr("Look at which Sigil?"))
		await g.get_tree().create_timer(1.3, true, false, true).timeout
		_save_shot("%s/ui_look_pick.png" % g.shot_dir)
		g.combat.toggle_prize(g.P[1].prizes[at])
		g.prize_confirmed.emit()
		await g.get_tree().create_timer(0.9, true, false, true).timeout
		_save_shot("%s/ui_look_flip.png" % g.shot_dir)
		# with the mouse on it, for its preview
		g.mouse_pos = g.cam.unproject_position(g.P[1].prizes[at].position)
		await g.get_tree().create_timer(0.7, true, false, true).timeout
		_save_shot("%s/ui_look_hover.png" % g.shot_dir)
		# and after a click outside the window, which closes it
		g.mouse_pos = Vector2(12, g.get_viewport().get_visible_rect().size.y - 12)
		_press()
		# and once it has gone: the creatures' numbers are back. (The AI's turn plays on
		# beside this and may have moved the phase on, so the click may not have closed it.)
		await g.get_tree().create_timer(0.3, true, false, true).timeout
		if g.combat.prize_shown != null:
			g.prize_confirmed.emit()
		await g.get_tree().create_timer(1.5, true, false, true).timeout
		_save_shot("%s/ui_look_closed.png" % g.shot_dir)
	elif g.ui_demo == "log":
		g.hud.toggle_log()
	elif g.ui_demo == "loghover":
		# The mouse moved onto a card of the open log (a real mouse move, so that the
		# picture has to catch it): that card is shown large on the right of the screen.
		g.hud.toggle_log()
		for f in 6:
			await g.get_tree().process_frame
		var pic: Control = null
		for n: Node in g.hud._log_rows.find_children("*", "TextureRect", true, false):
			var t := n as Control
			if t.mouse_filter == Control.MOUSE_FILTER_PASS and t.get_global_rect().end.y < g.get_viewport().get_visible_rect().size.y - 20.0 and t.get_global_rect().position.y > 60.0:
				pic = t
		if pic != null:
			var ev := InputEventMouseMotion.new()
			ev.position = pic.get_global_rect().get_center() * g.get_viewport().get_screen_transform().get_scale()
			ev.global_position = ev.position
			g.get_viewport().push_input(ev)
			g.mouse_pos = pic.get_global_rect().get_center()
		await g.get_tree().create_timer(0.5, true, false, true).timeout
		print("loghover: a card picture %s, under the mouse %s, preview on the right %s" % [pic != null, g.hud.log_over != null, g.hud._preview_right])
		await RenderingServer.frame_post_draw
		_save_shot("%s/ui_loghover.png" % g.shot_dir)
		# and moved off it, onto the table: the large card goes away.
		var off := InputEventMouseMotion.new()
		off.position = g.get_viewport().get_visible_rect().size * Vector2(0.55, 0.3) * g.get_viewport().get_screen_transform().get_scale()
		off.global_position = off.position
		g.get_viewport().push_input(off)
		g.mouse_pos = g.get_viewport().get_visible_rect().size * Vector2(0.55, 0.3)
		await g.get_tree().create_timer(0.5, true, false, true).timeout
		print("loghover: moved off: under the mouse %s, preview showing %s" % [g.hud.log_over != null, g.hud._preview_show.modulate.a > 0.01])
		await RenderingServer.frame_post_draw
		_save_shot("%s/ui_loghover_off.png" % g.shot_dir)
		g.get_tree().quit()
		return
	elif g.ui_demo == "piles":
		# The mouse over each deck and each Ashes pile in turn: the tip says how many
		# cards it holds. A frame of each.
		var spots: Array = [g.deck_pos[0], g.grave_pos[0], g.deck_pos[1], g.grave_pos[1]]
		for i in spots.size():
			for f in 6:
				g.mouse_pos = g.cam.unproject_position(spots[i] + Vector3(0, 0.05, 0))
				await g.get_tree().process_frame
			await RenderingServer.frame_post_draw
			_save_shot("%s/ui_piles_%d.png" % [g.shot_dir, i])
		# and with the log open over the player's deck: the deck under it says nothing.
		g.hud.toggle_log()
		for f in 6:
			g.mouse_pos = g.cam.unproject_position(spots[0] + Vector3(0, 0.05, 0))
			await g.get_tree().process_frame
		await RenderingServer.frame_post_draw
		_save_shot("%s/ui_piles_log.png" % g.shot_dir)
		print("piles: over the log %s, tip shown %s" % [g.hud.over_ui(g.mouse_pos), g.hud._tip != null and g.hud._tip.visible])
		g.get_tree().quit()
		return
	elif g.ui_demo == "deck":
		# A search of the whole deck: every card shown, only the creatures can be taken.
		var items: Array = g.P[0].deck.map(func(d: Dictionary) -> Dictionary:
			var it: Dictionary = g.table.tile(d)
			it.on = d.type == "unit"
			return it)
		g.hud.show_cards(tr("Choose a card from your deck"), items, true, 1)
	else:
		# As an effect asks: the hand's cards fly up into the window (a frame on the way).
		var items: Array = g.P[0].hand.map(func(c: Card) -> Dictionary: return g.table.tile(c))
		g.choices.choose_cards(tr("Choose a card from your hand"), items, 1, -1, false, true)
		await g.get_tree().create_timer(0.2, true, false, true).timeout
		_save_shot("%s/ui_%s_fly.png" % [g.shot_dir, g.ui_demo])
	await g.get_tree().create_timer(0.7, true, false, true).timeout
	_save_shot("%s/ui_%s.png" % [g.shot_dir, g.ui_demo])
	if g.ui_demo == "table":
		# and again 8 s later, to see what moves (leaf light and shadow, water)
		await g.get_tree().create_timer(8.0, true, false, true).timeout
		_bare()  # (cards dealt since)
		await g.get_tree().process_frame
		await g.get_tree().process_frame
		_save_shot("%s/ui_table_8s.png" % g.shot_dir)
	g.get_tree().quit()
