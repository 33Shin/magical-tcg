class_name PadDemo
extends Node
## `--pad-demo=<what>`: plays the game with a pretend controller (Pad.sim), printing what
## happens ("PAD: ...") and saving pictures to `--pad-out=<dir>` (the pointer is the pink
## ring), then quits. The system pointer is left alone. With it give `--bg`; for "duel"
## also `--auto --deck=<id>`, for "settings" and "controls" `--show=settings`, for
## "editor" `--show=editor`. What "settings" changes is put back, but it is the player's
## own settings file.
##   duel    the set-up (the coin, the Vanguard, Start), then your turn: the shoulder
##           buttons through the hand, cards picked up with a tap and put down with
##           another, a target, a card put back, a look at the opponent's Vanguard,
##           your Vanguard's actions, the menu, End Turn
##   sigils  the Sigil window on your first turn, with the D-pad, A and Y
##   menus   the title: the D-pad, a shoulder button, into Singleplayer and back
##   settings  the settings page: a drop-down, a slider and a button changed with the
##           controller, each put back after
##   editor  the deck editor's search box typed into with the keyboard on the screen
##   controls  the Controls page in pictures (with --lang=<code> to see it in a language)

var g: Game
var what := ""
var out := "user://pad_demo"
var _n := 0


static func maybe_start(game: Game) -> void:
	var w := ""
	var dir := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--pad-demo="):
			w = a.substr(11)
		elif a.begins_with("--pad-out="):
			dir = a.substr(10)
	if w == "":
		return
	var d := PadDemo.new()
	d.g = game
	d.what = w
	if dir != "":
		d.out = dir
	Pad.sim = {"b": {}, "a": {}}
	print("PAD: start " + w)
	game.add_child(d)


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	DirAccess.make_dir_recursive_absolute(out)
	# Smaller than the stage, so the pointer's pixels are scaled as on any window
	# (--pad-window=<w>x<h> for another size).
	var win := Vector2i(1120, 630)
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--pad-window="):
			var wh := a.get_slice("=", 1).split("x")
			win = Vector2i(int(wh[0]), int(wh[1]))
	get_window().size = win
	await _wait(1.0)
	_log("ready, window %s, gold arrow %d px" % [str(get_window().size), Pad.me._arrow_size()])
	var t := 0.0
	while LoadingScreen.is_up() and t < 90.0:
		await _wait(0.25)
		t += 0.25
	_log("loaded after %.1f s" % t)
	match what:
		"duel":
			await _duel()
		"menus":
			await _menus()
		"settings":
			await _settings()
		"editor":
			await _editor()
		"controls":
			await _controls_page()
		"sigils":
			await _sigils()
	_log("end")
	get_tree().quit()


# ── the pretend controller ──────────────────────────────────────────────────────

func _wait(t: float) -> void:
	await get_tree().create_timer(t, true, false, true).timeout


func press(b: int, hold := 0.08, after := 0.35) -> void:
	Pad.sim.b[b] = true
	await _wait(hold)
	Pad.sim.b.erase(b)
	await _wait(after)


func stick(v: Vector2, t: float) -> void:
	Pad.sim.a[JOY_AXIS_LEFT_X] = v.x
	Pad.sim.a[JOY_AXIS_LEFT_Y] = v.y
	await _wait(t)
	Pad.sim.a.erase(JOY_AXIS_LEFT_X)
	Pad.sim.a.erase(JOY_AXIS_LEFT_Y)
	await _wait(0.2)


func shot(tag: String) -> void:
	await RenderingServer.frame_post_draw
	var path := "%s/pad_%02d_%s.png" % [out, _n, tag]
	_n += 1
	get_viewport().get_texture().get_image().save_png(path)
	_log("shot " + path.get_file())


## Whether the controller's gold arrow shows (in a test run it is drawn by Pad).
func _ring_state() -> String:
	var r: Control = Pad.me._ring
	return "arrow %s" % ("shown" if r != null and r.visible else "hidden")


func _log(s: String) -> void:
	print("PAD: " + s)


## What is under the pointer: a Control's kind and words, or the table's.
func under() -> String:
	var c := get_viewport().gui_get_hovered_control()
	var s := "pointer %s" % str(Pad.me._pos.round())
	if c != null:
		var words: String = String(c.get("text")) if c.get("text") != null else ""
		s += " on %s '%s'" % [c.get_class(), words.left(30)]
	if g.P.size() == 2:
		s += " | game sees %s hover_hand=%d hover=%s" % [str(g.mouse_pos.round()), g.hover_hand, g.hover.data.name if g.hover != null else "-"]
	return s


func _glide_to(p: Vector2) -> void:
	Pad.me._glide(p, 0.1)
	await _wait(0.3)


# ── the battle ──────────────────────────────────────────────────────────────────

## Through the set-up to your first turn, with the controller.
func _to_my_turn() -> void:
	# The seat is the controller's from the start: the set-up's choices are made with it.
	g.auto = false
	await _until_my_move()
	if g.setup:
		# The Vanguard: a creature stepped to, picked up with a tap, put down with
		# another; then the main button (Start).
		var u := _hand_index(func(c: Card) -> bool: return g.rules.playable(c) and c.data.type == "unit")
		_log("set-up: hand %d, creature at %d" % [g.P[0].hand.size(), u])
		if u >= 0:
			await _step_to(u)
			await press(JOY_BUTTON_A, 0.06, 0.5)
			await press(JOY_BUTTON_A, 0.06, 1.2)
			_log("set-up: Vanguard %s" % (g.P[0].active.data.name if g.P[0].active != null else "none"))
		await shot("setup")
		await press(JOY_BUTTON_Y, 0.06, 1.5)
		_log("set-up: Y -> setup=%s" % g.setup)
		await _until_my_move()
	await _wait(1.0)


func _duel() -> void:
	await _to_my_turn()
	_log("my turn: hand %d, setup=%s" % [g.P[0].hand.size(), g.setup])
	# The shoulder buttons step through the hand.
	for i in 3:
		await press(JOY_BUTTON_RIGHT_SHOULDER)
		_log("RB -> " + under())
	await press(JOY_BUTTON_LEFT_SHOULDER)
	_log("LB -> " + under())
	await shot("hand_cycle")
	# The stick moves the pointer freely.
	Pad.sim.a[JOY_AXIS_LEFT_X] = 0.0
	Pad.sim.a[JOY_AXIS_LEFT_Y] = -0.8
	await _wait(0.45)
	_log("stick moving: %s, %s" % [_ring_state(), under()])
	await shot("stick_moving")
	Pad.sim.a.erase(JOY_AXIS_LEFT_X)
	Pad.sim.a.erase(JOY_AXIS_LEFT_Y)
	await _glide_to(Vector2(1250, 470))
	await _wait(0.5)
	_log("stopped on the open table: %s, %s" % [_ring_state(), under()])
	await shot("stick_stopped")
	# A second creature to the Reserve, so the Crystal next has two to go to.
	var u2 := _hand_index(func(c: Card) -> bool: return g.rules.playable(c) and c.data.type == "unit")
	if u2 >= 0:
		await _step_to(u2)
		await press(JOY_BUTTON_A, 0.06, 0.5)
		await press(JOY_BUTTON_A, 0.06, 1.5)
		_log("Reserve: %d creature(s)" % g.P[0].bench.size())
	# A Crystal: picked up with a tap, it is taken onto your Vanguard, and put down
	# with another tap it goes to it.
	var want := _hand_index(func(c: Card) -> bool: return g.rules.playable(c) and c.data.type == "energy")
	if want < 0:
		want = _hand_index(func(c: Card) -> bool: return g.rules.playable(c))
	_log("playable card index %d" % want)
	if want >= 0:
		await _step_to(want)
		var card: Card = g.P[0].hand[want]
		_log("on it: %s (%s) -> %s" % [card.data.name, card.data.type, under()])
		var n: int = g.P[0].hand.size()
		await press(JOY_BUTTON_A, 0.06, 0.5)
		_log("tap: drag=%s sticky=%s %s | Vanguard at %s" % [g.drag != null, Pad.me._sticky, under(), g.controls._screen_rect(g.P[0].active).get_center()])
		await shot("lifted")
		await press(JOY_BUTTON_A, 0.06, 1.2)
		_log("tap again: drag=%s phase=%s hand %d -> %d, card zone %s" % [g.drag != null, g.phase, n, g.P[0].hand.size(), card.zone])
		if g.phase == "target":
			await shot("target")
			await press(JOY_BUTTON_RIGHT_SHOULDER)
			_log("RB in target -> " + under())
			await press(JOY_BUTTON_A, 0.06, 1.5)
			_log("target A: phase=%s card zone %s on %s" % [g.phase, card.zone, card.host.data.name if card.host != null else "-"])
		while g.busy > 0:
			await _wait(0.1)
		_log("Crystal on %s" % (card.host.data.name if card.host != null else "-"))
		await shot("played")
	# Another Crystal, put down on the open table instead: it asks which creature
	# takes it, the pointer starting on your Vanguard.
	var c2 := _hand_index(func(c: Card) -> bool: return g.rules.playable(c) and c.data.type == "energy")
	if c2 >= 0 and g.rules.creatures(0).size() > 1:
		await _step_to(c2)
		var card2: Card = g.P[0].hand[c2]
		await press(JOY_BUTTON_A, 0.06, 0.5)
		await _glide_to(g.cam.unproject_position(Vector3(4.0, 0, 0)))
		await press(JOY_BUTTON_A, 0.06, 1.0)
		_log("on the open table: phase=%s %s | Vanguard at %s" % [g.phase, under(), g.controls._screen_rect(g.P[0].active).get_center()])
		await shot("target_default")
		if g.phase == "target":
			await press(JOY_BUTTON_A, 0.06, 1.5)
			_log("A: Crystal on %s" % (card2.host.data.name if card2.host != null else "-"))
	# Another card picked up and put back with the back button.
	var back_i := _hand_index(func(c: Card) -> bool: return g.rules.playable(c))
	if back_i >= 0:
		await _step_to(back_i)
		var n2: int = g.P[0].hand.size()
		await press(JOY_BUTTON_A, 0.06, 0.5)
		_log("lift for back: drag=%s" % (g.drag != null))
		await press(JOY_BUTTON_B, 0.06, 0.8)
		_log("B: drag=%s hand %d -> %d" % [g.drag != null, n2, g.P[0].hand.size()])
	# D-pad up from the hand onto the table.
	for i in 3:
		await press(JOY_BUTTON_DPAD_UP)
		_log("D-pad up -> " + under())
	await shot("dpad_up")
	# Look at the opponent's Vanguard, then back.
	await _glide_to(g.controls._screen_rect(g.P[1].active).get_center())
	_log("on the foe -> " + under())
	await press(JOY_BUTTON_X, 0.06, 0.8)
	_log("X: browser=%s" % (g.hud.browser != null))
	await shot("look")
	await press(JOY_BUTTON_B, 0.06, 0.8)
	_log("B: browser=%s" % (g.hud.browser != null))
	# Your Vanguard's actions, and the D-pad over them.
	await _glide_to(g.controls._screen_rect(g.P[0].active).get_center())
	await press(JOY_BUTTON_A, 0.06, 0.8)
	await _wait(0.5)
	_log("A on Vanguard: menu=%s -> %s" % [g.sel != null, under()])
	await shot("actions_default")
	for i in 3:
		await press(JOY_BUTTON_DPAD_RIGHT)
		_log("D-pad right -> " + under())
	await press(JOY_BUTTON_DPAD_DOWN)
	_log("D-pad down -> " + under())
	await shot("actions")
	await press(JOY_BUTTON_B, 0.06, 0.6)
	_log("B: menu=%s" % (g.sel != null))
	# The menu: open, the D-pad through it, closed again.
	await press(JOY_BUTTON_START, 0.06, 0.6)
	await _wait(0.4)
	_log("Start: menu up=%s -> %s" % [g.hud.settings.visible, under()])
	for i in 3:
		await press(JOY_BUTTON_DPAD_DOWN)
		_log("D-pad down -> " + under())
	await shot("menu")
	await press(JOY_BUTTON_B, 0.06, 0.6)
	_log("B: menu up=%s" % g.hud.settings.visible)
	# End the turn with the main button.
	await press(JOY_BUTTON_Y, 0.06, 2.0)
	_log("Y: turn of P%d" % g.turn_p)
	await shot("ended")


## The Sigil window on your turn (the opponent's Sigils, one to look at, as a card
## that peeks at one does): the D-pad onto the Sigils, A to choose, Y to confirm, Y to close.
func _sigils() -> void:
	await _to_my_turn()
	g.combat.look_at_sigil(1, "Look at a Sigil", "")
	while g.phase != "prize" or g.combat.prize_row.is_empty() or g.combat.prize_row[0].position.distance_to(g.combat._prize_slot(g.combat.prize_row[0].spot)[0]) > 0.05:
		await _wait(0.1)
	await _wait(0.6)
	_log("window: %d Sigils, pad sees %d points; pointer %s, Sigil 1 at %s" % [g.combat.prize_row.size(), g.pad_points().size(), under(), g.cam.unproject_position(g.combat._prize_slot(0)[0])])
	await shot("sigil_default")
	for i in 3:
		await press(JOY_BUTTON_DPAD_RIGHT)
		_log("D-pad right -> " + under() + " | Sigil under: %s" % (g.controls._prize_at_mouse() != null))
	await press(JOY_BUTTON_DPAD_LEFT)
	_log("D-pad left -> " + under())
	await press(JOY_BUTTON_RIGHT_SHOULDER)
	_log("RB -> " + under())
	await press(JOY_BUTTON_A, 0.06, 0.5)
	_log("A: chosen %d of %d" % [g.prize_sel.size(), g.prize_need])
	await shot("sigil_chosen")
	await press(JOY_BUTTON_DPAD_DOWN)
	_log("D-pad down -> " + under())
	await press(JOY_BUTTON_Y, 0.06, 1.2)
	_log("Y: shown %s" % (g.combat.prize_shown != null))
	await shot("sigil_shown")
	await press(JOY_BUTTON_Y, 0.06, 1.2)
	_log("Y: phase %s" % g.phase)
	# A target among every creature on the table: the pointer starts on your Vanguard.
	await _wait(0.8)
	var opts: Array = g.rules.creatures(1) + g.rules.creatures(0)
	g.choices.pick_target(g.P[0].active, opts, false)
	await _wait(1.0)
	_log("target: phase %s, %s | Vanguard at %s" % [g.phase, under(), g.controls._screen_rect(g.P[0].active).get_center()])
	await shot("target_default")
	await press(JOY_BUTTON_B, 0.06, 0.6)
	_log("B: phase %s" % g.phase)


## Until the player can act, answering any choice on the way with the controller.
func _until_my_move() -> void:
	var waited := 0.0
	var asked := 0
	while not g.rules.can_act() and waited < 120.0:
		await _wait(0.1)
		waited += 0.1
		if g.phase == "choose" and g.busy == 0 and asked < 8:
			asked += 1
			await _wait(1.2)
			await _answer_choose(asked)


func _hand_index(ok: Callable) -> int:
	for i in g.P[0].hand.size():
		if ok.call(g.P[0].hand[i]):
			return i
	return -1


## The shoulder button until the pointer is on card `i` of the hand.
func _step_to(i: int) -> void:
	var steps := 0
	while g.hover_hand != i and steps < 16:
		await press(JOY_BUTTON_RIGHT_SHOULDER, 0.08, 0.25)
		steps += 1


## A choice window: the pointer to its first answer (an option, or a card), a click,
## then the main button if the window is still up.
func _answer_choose(k: int) -> void:
	await shot("choose_%d" % k)
	if g.hud.tucked:
		g.hud.set_tucked(false)
		await _wait(0.5)
	var pick: Control = null
	for t: Dictionary in Pad.me._targets():
		var c: Control = t.get("ctrl")
		if c == null or not c is BaseButton:
			continue
		var words := String(c.get("text"))
		if words.ends_with("»") or words.ends_with("«") or c == g.hud.btn:
			continue
		for w: Variant in [g.hud.menu, g.hud.browser]:
			if w != null and is_instance_valid(w) and (w as Node).is_ancestor_of(c):
				pick = c
				break
		if pick != null:
			break
	_log("choose %d: answer %s" % [k, pick.get_class() + " '" + String(pick.get("text")) + "'" if pick != null else "none"])
	if pick == null:
		return
	await _glide_to(Pad.me._rect(pick).get_center())
	await press(JOY_BUTTON_A, 0.06, 0.8)
	_log("choose %d: A -> picked %d, phase %s, %s" % [k, g.hud.pick_sel.size(), g.phase, under()])
	await shot("chosen_%d" % k)
	if g.phase == "choose":
		await press(JOY_BUTTON_Y, 0.06, 1.0)
		_log("choose %d: Y -> phase %s" % [k, g.phase])


# ── the menus ───────────────────────────────────────────────────────────────────

func _menus() -> void:
	await _wait(2.0)
	await shot("title")
	for i in 4:
		await press(JOY_BUTTON_DPAD_DOWN)
		_log("D-pad down -> " + under())
	await shot("title_dpad")
	await press(JOY_BUTTON_DPAD_UP)
	await press(JOY_BUTTON_DPAD_UP)
	_log("D-pad up x2 -> " + under())
	await press(JOY_BUTTON_RIGHT_SHOULDER)
	_log("RB -> " + under())
	await press(JOY_BUTTON_A, 0.06, 1.5)
	_log("A -> " + under())
	await shot("after_a")
	await press(JOY_BUTTON_B, 0.06, 1.5)
	_log("B -> " + under())
	await shot("after_b")


func _settings() -> void:
	await _wait(2.0)
	_log("start -> " + under())
	await shot("settings_open")
	# Find the Controls tab and press it.
	var tab := _find_button(get_tree().root, _say("Controls"))
	_log("Controls tab found: %s" % (tab != null))
	if tab == null:
		return
	await _glide_to(Pad.me._rect(tab).get_center())
	await press(JOY_BUTTON_A, 0.06, 0.8)
	await shot("controls")
	# Down the page with the D-pad (it scrolls the list as it goes).
	for i in 14:
		await press(JOY_BUTTON_DPAD_DOWN, 0.06, 0.25)
		_log("D-pad down -> " + under())
	await shot("controls_down")
	# The pointer speed slider: right twice, then back.
	var speed0 := int(Settings.get_v("pad/speed"))
	var sl := _find_slider_near(_say("Pointer speed"))
	if sl != null:
		var sc: ScrollContainer = Pad.me._scroll_of(sl)
		if sc != null:
			sc.ensure_control_visible(sl)
			await _wait(0.1)
		await _glide_to(Pad.me._rect(sl).get_center())
		_log("on the slider -> " + under())
		await press(JOY_BUTTON_DPAD_RIGHT)
		await press(JOY_BUTTON_DPAD_RIGHT)
		_log("slider: %d -> %d" % [speed0, int(Settings.get_v("pad/speed"))])
		await shot("slider")
	Settings.set_v("pad/speed", speed0)
	# A drop-down (Gameplay: Game speed): opened with a click, the D-pad down a line,
	# chosen with another click, then put back.
	var game_tab := _find_button(get_tree().root, _say("Gameplay"))
	if game_tab != null:
		var speed_was: Variant = Settings.get_v("game/speed")
		await _glide_to(Pad.me._rect(game_tab).get_center())
		await press(JOY_BUTTON_A, 0.06, 0.8)
		var drop: OptionButton = null
		for o: Node in get_tree().root.find_children("*", "OptionButton", true, false):
			if (o as OptionButton).is_visible_in_tree() and drop == null:
				drop = o
		if drop != null:
			await _glide_to(Pad.me._rect(drop).get_center())
			await press(JOY_BUTTON_A, 0.06, 0.6)
			_log("list open: %s" % (Pad.me._popup() != null))
			await press(JOY_BUTTON_DPAD_DOWN, 0.06, 0.3)
			await shot("list")
			await press(JOY_BUTTON_A, 0.06, 0.6)
			_log("list: open %s, game speed %s -> %s" % [Pad.me._popup() != null, speed_was, Settings.get_v("game/speed")])
		Settings.set_v("game/speed", speed_was)
		var ctl := _find_button(get_tree().root, _say("Controls"))
		await _glide_to(Pad.me._rect(ctl).get_center())
		await press(JOY_BUTTON_A, 0.06, 0.8)
	# Change the look button to the right shoulder button: the two change places.
	var look0 := Settings.pad("look")
	var next0 := Settings.pad("next")
	var row := _find_button(get_tree().root, Settings.pad_name(look0))
	if row != null:
		var sc2: ScrollContainer = Pad.me._scroll_of(row)
		if sc2 != null:
			sc2.ensure_control_visible(row)
			await _wait(0.1)
		await _glide_to(Pad.me._rect(row).get_center())
		await press(JOY_BUTTON_A, 0.06, 0.5)
		_log("listening: %s" % Pad.listen.is_valid())
		await shot("listening")
		await press(JOY_BUTTON_RIGHT_SHOULDER, 0.06, 0.6)
		_log("look %d -> %d, next %d -> %d" % [look0, Settings.pad("look"), next0, Settings.pad("next")])
		await shot("bound")
	Settings.set_v("pad/look", look0)
	Settings.set_v("pad/next", next0)
	# Right stick scrolls the page.
	var page: ScrollContainer = null
	for sc3: Node in get_tree().root.find_children("*", "ScrollContainer", true, false):
		if (sc3 as ScrollContainer).is_visible_in_tree() and Pad.me._can_scroll(sc3):
			page = sc3
	if page != null:
		page.scroll_vertical = 100000
		await _wait(0.1)
	var at0 := page.scroll_vertical if page != null else -1
	await _glide_to(Pad.me._rect(page).get_center() if page != null else Pad.me._pos)
	Pad.sim.a[JOY_AXIS_RIGHT_Y] = -1.0
	await _wait(0.6)
	Pad.sim.a.erase(JOY_AXIS_RIGHT_Y)
	_log("right stick up: scroll %d -> %d, %s" % [at0, page.scroll_vertical if page != null else -1, under()])
	await press(JOY_BUTTON_B, 0.06, 1.0)
	_log("B -> " + under())
	await shot("closed")


## The settings page's Controls, from the top and scrolled to the end (nothing changed).
func _controls_page() -> void:
	await _wait(2.0)
	var tab := _find_button(get_tree().root, _say("Controls"))
	if tab == null:
		return
	await _glide_to(Pad.me._rect(tab).get_center())
	await press(JOY_BUTTON_A, 0.06, 0.8)
	var page: ScrollContainer = null
	for sc: Node in get_tree().root.find_children("*", "ScrollContainer", true, false):
		if (sc as ScrollContainer).is_visible_in_tree():
			page = sc
	for k in 4:
		if page != null:
			page.scroll_vertical = k * 330
		await _wait(0.4)
		await shot("controls_%d" % k)


## The deck editor's search box, typed into with the keyboard on the screen.
func _editor() -> void:
	await _wait(2.0)
	# The search box only: the deck's name and words are the player's, and saved.
	var box: LineEdit = null
	for ed: Node in get_tree().root.find_children("*", "", true, false):
		if ed is DeckScreen:
			box = (ed as DeckScreen).search
	if box == null or not box.is_visible_in_tree():
		_log("no search box")
		return
	_log("search box: '%s' text '%s'" % [box.placeholder_text, box.text])
	await _glide_to(Pad.me._rect(box).get_center())
	await press(JOY_BUTTON_A, 0.06, 0.8)
	var kb: PadKeyboard = Pad.me._keyboard
	_log("A on the box: keyboard=%s focus=%s %s" % [kb != null, box.has_focus(), under()])
	await shot("keyboard")
	if kb == null:
		return
	for ch in "fox":
		var key := _find_button(kb, ch.to_upper()) if kb._upper else _find_button(kb, ch)
		if key == null:
			_log("no key " + ch)
			continue
		await _glide_to(Pad.me._rect(key).get_center())
		await press(JOY_BUTTON_A, 0.06, 0.3)
	_log("typed: '%s'" % box.text)
	await press(JOY_BUTTON_X, 0.06, 0.3)
	_log("X (delete): '%s'" % box.text)
	# The D-pad stays on the keyboard.
	for i in 3:
		await press(JOY_BUTTON_DPAD_DOWN, 0.06, 0.25)
		_log("D-pad down -> " + under())
	await shot("typed")
	await press(JOY_BUTTON_Y, 0.06, 0.8)
	_log("Y (done): keyboard=%s text '%s' %s" % [Pad.me._keyboard != null, box.text, under()])
	await shot("done")


## Words as the screen shows them in the language in use (kept out of the list of
## words to translate: these are only looked for).
func _say(english: String) -> String:
	return TranslationServer.translate(english)


func _find_button(n: Node, text: String) -> Button:
	if n is Button and (n as Button).text == text and (n as Button).is_visible_in_tree():
		return n
	for c: Node in n.get_children():
		var f := _find_button(c, text)
		if f != null:
			return f
	return null


## The slider on the same row as the words `title`.
func _find_slider_near(title: String) -> Slider:
	var l := _find_label(get_tree().root, title)
	if l == null:
		return null
	var p: Node = l
	while p != null and not (p is PanelContainer):
		p = p.get_parent()
	return _find_kind(p, "Slider") if p != null else null


func _find_label(n: Node, text: String) -> Label:
	if n is Label and (n as Label).text == text:
		return n
	for c: Node in n.get_children():
		var f := _find_label(c, text)
		if f != null:
			return f
	return null


func _find_kind(n: Node, kind: String) -> Node:
	if n.is_class(kind):
		return n
	for c: Node in n.get_children():
		var f := _find_kind(c, kind)
		if f != null:
			return f
	return null
