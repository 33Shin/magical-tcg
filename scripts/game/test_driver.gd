class_name GameTest
extends RefCounted
## `--test`: drives the human seat with synthetic mouse events, so drag-to-play,
## targeting, attacking, retreating and promoting can be exercised without a person.

var g: Game


func _init(game: Game) -> void:
	g = game


func _sim_move(pos: Vector2) -> void:
	var e := InputEventMouseMotion.new()
	e.position = pos
	e.global_position = pos
	Input.parse_input_event(e)


func _sim_button(pos: Vector2, pressed: bool, button := MOUSE_BUTTON_LEFT) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = button
	e.pressed = pressed
	e.position = pos
	e.global_position = pos
	Input.parse_input_event(e)


func _sim_glide(from: Vector2, to: Vector2, dur: float) -> void:
	var steps := int(dur * 60.0)
	for i in steps:
		_sim_move(from.lerp(to, smoothstep(0.0, 1.0, float(i + 1) / steps)))
		await g.get_tree().process_frame


func _sim_click(c: Card) -> void:
	var pos := g.cam.unproject_position(c.position)
	await _sim_glide(g.mouse_pos, pos, 0.25)
	await g.wait(0.15)
	_sim_button(pos, true)
	await g.wait(0.05)
	_sim_button(pos, false)
	await g.wait(0.3)


## The turn each creature last used its ability (so one usable again and again is
## not used for ever).
var _repeated := {}


## Pass the Wound: drag one damage counter from a creature that has one onto one that
## can take it, check the numbers moved, then end with a right-click.
func _drag_counter() -> void:
	var from: Card = null
	for u: Card in g.rules.creatures(0):
		if g.wound.take.call(u):
			from = u
			break
	if from != null:
		var to: Card = null
		for u: Card in g.rules.creatures(0):
			if g.wound.put.call(from, u):
				to = u
		var n: int = g.wound.n
		var hp_from := from.hp
		var hp_to := to.hp
		var a := g.cam.unproject_position(from.position)
		await _sim_glide(g.mouse_pos, a, 0.25)
		await g.wait(0.2)
		_sim_button(a, true)
		await g.wait(0.2)
		if from.hp != hp_from + n:
			push_error("TEST: picking up a damage counter did not take %d damage off" % n)
		var b := g.cam.unproject_position(to.position)
		await _sim_glide(a, b, 0.4)
		await g.wait(0.2)
		_sim_button(b, false)
		await g.wait(0.4)
		if from.hp != hp_from + n or to.hp != hp_to - n:
			push_error("TEST: dropping a damage counter did not move %d damage" % n)
	_sim_button(g.mouse_pos, true, MOUSE_BUTTON_RIGHT)
	await g.wait(0.5)
	if g.phase == "wound":
		push_error("TEST: right-click did not end moving damage counters")


func run() -> void:
	g.mouse_pos = Vector2(800, 450)
	var looked := 0
	var peeked := 0
	while not g.over:
		await g.wait(0.2)
		if g.phase == "target":
			if not g.target_opts.is_empty():
				await _sim_click(g.target_opts[randi() % g.target_opts.size()])
			continue
		if g.phase == "wound":
			await _drag_counter()
			continue
		if g.phase == "promote":
			if not g.P[0].bench.is_empty():
				await _sim_click(g.P[0].bench[0])
			continue
		if g.phase == "prize":
			if g.hud.prize_btn != null and not g.hud.prize_btn.disabled:
				await g.wait(0.5)
				g.hud.prize_pressed.emit()
				await g.wait(0.5)
			elif g.prize_need > 0:
				var left: Array = g.combat.prize_row.filter(func(c: Card) -> bool: return not g.prize_sel.has(c))
				await g.wait(0.4)
				await _sim_click(left[randi() % left.size()])
			continue
		if g.phase == "choose":
			await g.wait(0.6)
			if g.hud.menu != null:
				g.choice_made.emit(0)
				continue
			# Select as many cards as asked for; only then may the main button confirm.
			if not g.hud.btn.disabled and g.hud.pick_need > 0:
				push_error("TEST: Confirm is lit before any card is selected")
			for i in g.hud.browser_items.size():
				if g.hud.browser_items[i].get("on", true) and g.hud.pick_sel.size() < g.hud.pick_need:
					g.hud._toggle_pick(i)
			if g.hud.btn.disabled:
				push_error("TEST: Confirm is not lit with %d of %d cards selected" % [g.hud.pick_sel.size(), g.hud.pick_need])
			await g.wait(0.3)
			g.hud.main_pressed.emit()
			continue
		if not g.rules.can_act():
			continue
		if g.hud.browser != null:
			await g.wait(0.8)
			g.hud.hide_cards()
			continue
		var pick: Card = null
		for c: Card in g.P[0].hand:
			if g.rules.playable(c):
				pick = c
				break
		if pick != null:
			var i: int = g.P[0].hand.find(pick)
			var hp: Vector3 = g.table.hand_slot(0, i, g.P[0].hand.size())[0]
			var from := g.cam.unproject_position(hp) + Vector2(0, -20)
			await _sim_glide(g.mouse_pos, from, 0.3)
			await g.wait(0.35)
			# Now and then, right-click the hovered card to see it large first.
			if peeked < 3:
				peeked += 1
				_sim_button(from, true, MOUSE_BUTTON_RIGHT)
				await g.wait(0.8)
				if not g.hand_peek:
					push_error("TEST: right-click on a hand card did not show its preview")
			_sim_button(from, true)
			var drop := Vector2(1150, 330)
			var onto := g.rules.targets_for(0, pick)
			if g.rules.needs_target(pick) and not onto.is_empty():
				drop = g.cam.unproject_position(onto[randi() % onto.size()].position)
			await _sim_glide(from, drop, 0.45)
			await g.wait(0.7 if pick.data.type == "energy" else 0.25)
			_sim_button(drop, false)
			await g.wait(0.4)
			continue
		if g.setup:
			g.hud.main_pressed.emit()
			await g.wait(0.5)
			continue
		# Now and then look at a discard pile and at a creature's attached cards.
		if looked < g.P[0].turns and g.P[0].turns % 3 == 0:
			looked = g.P[0].turns
			if not g.P[1].grave.is_empty():
				await _sim_click(g.P[1].grave[-1])
				await g.wait(0.9)
				_sim_button(Vector2(300, 450), true)
				_sim_button(Vector2(300, 450), false)
				await g.wait(0.3)
			if g.P[1].active != null:
				await _sim_click(g.P[1].active)
				await g.wait(0.9)
				g.hud.hide_cards()
			continue
		var used := false
		for u: Card in g.rules.creatures(0):
			# An ability that can be used again and again is used once a turn here.
			if g.rules.can_use_ability(u) and _repeated.get(u, -1) != g.P[0].turns:
				_repeated[u] = g.P[0].turns
				await _sim_click(u)
				await g.wait(0.5)
				g.hud.action_chosen.emit("abil")
				await g.wait(0.8)
				used = true
				break
		if used:
			continue
		if not g.rules.can_attack(0) and g.rules.can_retreat(0):
			var sub: Card = null
			for u: Card in g.P[0].bench:
				if g.rules.can_pay(u):
					sub = u
			if sub != null:
				await _sim_click(sub)
				await g.wait(0.4)
				g.hud.action_chosen.emit("swap")
				await g.wait(0.8)
				continue
		var idx := g.ai.pick_attack(0)
		if idx >= 0:
			await _sim_click(g.P[0].active)
			await g.wait(0.6)
			g.hud.action_chosen.emit("atk:%d" % idx)
			await g.wait(0.5)
			continue
		await g.wait(0.3)
		g.hud.main_pressed.emit()
		await g.wait(0.5)
