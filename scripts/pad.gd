class_name Pad
extends Node
## Playing with a controller. Any gamepad the engine knows (Xbox, PlayStation, Switch,
## 8BitDo, Steam Deck and most others, through SDL's list of controllers; one it does not
## know still gives its buttons by number) works the game the way the mouse does: the
## left stick moves the pointer and the click button presses where it points, so all
## the mouse does, the controller does, on every screen. On top of that:
##
##   D-pad         jumps the pointer to the nearest button, card or creature that way
##                 (on a slider, left and right move it)
##   right stick   scrolls the list under the pointer
##   click         a tap on a card in your hand picks it up and takes it to the table,
##                 the next tap puts it down (or hold, move and let go: a drag)
##   back          cancels what is under way (a target, a window), else the menu key
##   look          a right click: look closely at a card
##   main          the battle's main button (End Turn, Confirm)
##   menu          the menu key
##   prev / next   the card before / after in your hand (on a menu, the button)
##   auto          the key that lets the computer play your turn
##
## Which button does what is set in Settings → Controls (Settings.PAD_KEYS). A text box
## clicked with the controller opens a keyboard on the screen (PadKeyboard).
##
## While the controller is used, the pointer is the system's arrow in gold with a dark
## border (art/ui/pad_cursor/arrow.png, drawn by tools/make_pad_cursor.py), twice the
## system's size on the 1600 × 900 stage and scaled with the window, over everything. The mouse moving brings back the system's own.
##
## A phone or a handheld has no pointer to move and none to show (the system can neither
## be told where its pointer is nor given the gold arrow): there the pointer is the
## game's own. Pad keeps where it is, draws the arrow itself, and marks the pointer's
## events (DEVICE) to tell them from a finger's or a mouse's, which take the pointer
## over as the mouse does on a computer.
##
## The scene (Game) is asked through these, when it has them:
##   pad_points() -> Array       points worth jumping to that are not Controls (on the table)
##   pad_cycle() -> Array        the points prev and next step through, in order ([] = the buttons)
##   pad_dragging() -> bool      something is held on the pointer (a card, a damage counter)
##   pad_lift_spot() -> Vector2  where a card picked up with a tap is taken (INF: stays)
##   pad_back() -> String        "right" (a right click does it), "done", "none", "" (the menu key)
##   pad_main() -> bool          the main button was pressed
##   pad_focus() -> Array        [key, spot]: where the pointer starts in a window just
##                               opened (a point, or a Control: its first card, row or
##                               button); once per key, and only if the controller was
##                               used last
##
## Lives above every scene, made by Settings.start().

## How far a stick must lean before it counts.
const DEAD := 0.2
## The pointer's top speed, in pixels a second on the 1600 × 900 stage, at 100 %.
const SPEED := 1150.0
## A press let go within this many seconds, without moving, is a tap.
const TAP := 0.3
## Two presses this close (seconds, pixels) are a double click.
const TWICE := 0.4
const TWICE_PX := 12.0
## The first repeat of a held D-pad, then the next ones.
const REPEAT_FIRST := 0.38
const REPEAT_NEXT := 0.11
## The pointer while the controller is used: 256 × 256, the tip (the point clicked) at
## ARROW_TIP. Its arrow is drawn at ARROW_UNIT pixels to one pixel of the system's
## 32-pixel cursor; shown at ARROW_SCALE times that, scaled with the window.
const ARROW := "res://art/ui/pad_cursor/arrow.png"
const ARROW_TIP := Vector2(17, 17)
const ARROW_UNIT := 10.4
const ARROW_SCALE := 2.0
## The cursor shapes the game shows, each the gold arrow while the controller is used.
## The device the pointer's events are given where the pointer is the game's own.
const DEVICE := 90
const SHAPES := [Input.CURSOR_ARROW, Input.CURSOR_POINTING_HAND, Input.CURSOR_IBEAM, Input.CURSOR_DRAG, Input.CURSOR_CAN_DROP]
## Buttons read on each controller (an unknown one may number them past the 21 named).
const BUTTONS := 40
const DPAD := {
	JOY_BUTTON_DPAD_UP: Vector2.UP,
	JOY_BUTTON_DPAD_DOWN: Vector2.DOWN,
	JOY_BUTTON_DPAD_LEFT: Vector2.LEFT,
	JOY_BUTTON_DPAD_RIGHT: Vector2.RIGHT,
}

## The settings page waiting for a button: called with the next one pressed, then cleared.
static var listen := Callable()
## A test run (--pad-demo) plays the controller from here instead: {"b": {button: true},
## "a": {axis: value}}. The pointer then is not the system's (it would move yours).
static var sim := {}
static var me: Pad

## The buttons held last frame.
var _held := {}
## The pointer, in the stage's pixels (as the Controls and events see them).
var _pos := Vector2(-1, -1)
## Where the system pointer was put last: if it is elsewhere now, the mouse moved it.
var _os_last := Vector2(-1, -1)
var _glide_from := Vector2.ZERO
var _glide_to := Vector2.ZERO
var _glide_t := 1.0
var _glide_dur := 0.1
## The left button as the game has been told it.
var _mask := 0
## A card picked up with a tap: the button is kept down until the next press.
var _sticky := false
## The press that ended a sticky hold: its release does nothing.
var _swallow := false
var _press_ms := 0
var _press_at := Vector2.ZERO
var _moved := 0.0
var _last_click_ms := -1000
var _last_click_at := Vector2.ZERO
## The text box the click button went down on.
var _edit: LineEdit = null
## Seconds until each held D-pad button repeats.
var _repeat := {}
## How long the stick has been leaning all the way.
var _full := 0.0
var _scroll_left := 0.0
var _keyboard: PadKeyboard = null
## In a test run, the arrow drawn where the pointer is (the system's is not moved).
var _ring: TextureRect = null
## The controller was used last (not the mouse): a window opening brings the pointer.
var _used := false
## The window the pointer was last brought to (pad_focus), and one waiting to be: its
## spot must hold still a moment (it flies or grows in) before the pointer goes.
var _focus_key := ""
var _focus_wait_key := ""
var _focus_at := Vector2.INF
var _focus_still := 0.0
var _focus_age := 0.0
## The gold arrow is shown in place of the system's cursors.
var _gold := false
## The pointer is the game's own: the system's cannot be moved or made the gold arrow.
var _soft := false
## Where a finger or the mouse last pointed, when the pointer is the game's own (INF:
## nowhere since the controller last moved it).
var _seen := Vector2.INF
## The arrow made for the screen, and the size it was made at.
var _arrow: ImageTexture = null
var _arrow_px := 0


func _ready() -> void:
	me = self
	name = "Pad"
	process_mode = Node.PROCESS_MODE_ALWAYS
	process_priority = -10
	_soft = not DisplayServer.has_feature(DisplayServer.FEATURE_MOUSE_WARP) \
			or not DisplayServer.has_feature(DisplayServer.FEATURE_CUSTOM_CURSOR_SHAPE)
	if _soft:
		_show_ring()
	# The engine's own ui_* actions answer the controller too (the D-pad moves through
	# an open list): this node does all a controller does, so they keep only the keys.
	for a: StringName in InputMap.get_actions():
		if String(a).begins_with("ui_"):
			for e: InputEvent in InputMap.action_get_events(a):
				if e is InputEventJoypadButton or e is InputEventJoypadMotion:
					InputMap.action_erase_event(a, e)


## Joypad events are this node's alone (see _ready): nothing else acts on them.
func _input(e: InputEvent) -> void:
	if (e is InputEventJoypadButton or e is InputEventJoypadMotion) and _on():
		get_viewport().set_input_as_handled()
	elif _soft and e is InputEventMouse and e.device != DEVICE \
			and get_viewport().get_visible_rect().has_point(e.position):
		_seen = e.position


func _on() -> bool:
	return not sim.is_empty() or bool(Settings.get_v("pad/on"))


func _process(delta: float) -> void:
	var dt := delta / maxf(Engine.time_scale, 0.001)
	if not _on() or (sim.is_empty() and not Settings.focused()):
		# Off, or the game is not the window in front: let go of anything held.
		if _mask != 0:
			_button(MOUSE_BUTTON_LEFT, false)
		_sticky = false
		_held = {}
		if not _on():
			_set_gold(false)
			if _ring != null:
				_ring_look()
		return
	var now := _read_buttons()
	var down: Array = []
	var up: Array = []
	for b: int in now:
		if not _held.has(b):
			down.append(b)
	for b: int in _held:
		if not now.has(b):
			up.append(b)
	_held = now
	if not down.is_empty() or _lean(JOY_AXIS_LEFT_X, JOY_AXIS_LEFT_Y) != Vector2.ZERO \
			or _lean(JOY_AXIS_RIGHT_X, JOY_AXIS_RIGHT_Y) != Vector2.ZERO:
		_used = true
	if listen.is_valid():
		for b: int in down:
			if not DPAD.has(b):
				var f := listen
				listen = Callable()
				f.call(b)
				break
		return
	_follow_mouse()
	if _keyboard != null and not is_instance_valid(_keyboard):
		_keyboard = null
	# A card held with a tap that the game has let go of by itself.
	if _sticky and not _ask("pad_dragging", false):
		_sticky = false
		_button(MOUSE_BUTTON_LEFT, false)
	_focus(dt)
	for b: int in down:
		_pressed(b)
	for b: int in up:
		_released(b)
	_dpad_repeat(dt)
	_stick(dt)
	_scroll(dt)
	_glide_step(dt)
	_set_gold(_used)
	if _ring != null:
		_ring_look()


func _read_buttons() -> Dictionary:
	if not sim.is_empty():
		return (sim.get("b", {}) as Dictionary).duplicate()
	var out := {}
	for d: int in Input.get_connected_joypads():
		for b in BUTTONS:
			if Input.is_joy_button_pressed(d, b):
				out[b] = true
	return out


## The axis from whichever controller leans it most.
func _axis(a: int) -> float:
	if not sim.is_empty():
		return float((sim.get("a", {}) as Dictionary).get(a, 0.0))
	var best := 0.0
	for d: int in Input.get_connected_joypads():
		var v := Input.get_joy_axis(d, a)
		if absf(v) > absf(best):
			best = v
	return best


## A stick's lean with the dead middle taken out: 0 to 1 long.
func _lean(ax: int, ay: int) -> Vector2:
	var v := Vector2(_axis(ax), _axis(ay))
	var m := v.length()
	if m < DEAD:
		return Vector2.ZERO
	return v / m * minf((m - DEAD) / (1.0 - DEAD), 1.0)


## The action a button does ("" for none: the D-pad, or one not given an action).
func _action(b: int) -> String:
	for k: Array in Settings.PAD_KEYS:
		if Settings.pad(k[0]) == b:
			return k[0]
	return ""


# ── the pointer ─────────────────────────────────────────────────────────────────

## The mouse moved the system pointer since the controller last put it somewhere: go
## on from there.
func _follow_mouse() -> void:
	if not sim.is_empty():
		if _pos.x < 0.0:
			_pos = Vector2.ZERO
			_move_to(get_viewport().get_visible_rect().size * 0.5)
			_show_ring()
		_used = true
		return
	if _soft:
		# The system has no pointer to ask: a finger or a mouse says where it points.
		if _pos.x < 0.0:
			_pos = get_viewport().get_visible_rect().get_center()
		if _seen.is_finite():
			_used = false
			_pos = _seen
			_seen = Vector2.INF
			_glide_t = 1.0
		return
	var os := get_viewport().get_mouse_position()
	if _pos.x < 0.0 or os.distance_to(_os_last) > 1.5:
		_used = _used and _pos.x < 0.0
		_pos = os
		_os_last = os
		_glide_t = 1.0


## Put the pointer at `p` (stage pixels) and tell the game it moved.
func _move_to(p: Vector2) -> void:
	var r := get_viewport().get_visible_rect()
	p = p.clamp(r.position, r.end - Vector2.ONE)
	if p == _pos:
		return
	if _mask != 0:
		_moved += p.distance_to(_pos)
	var e := InputEventMouseMotion.new()
	e.position = _win(p)
	e.global_position = e.position
	e.relative = e.position - _win(_pos)
	e.screen_relative = e.relative
	e.button_mask = _mask
	_pos = p
	if sim.is_empty() and not _soft:
		get_viewport().warp_mouse(p)
		_os_last = get_viewport().get_mouse_position()
	_send(e)


## A window just opened (pad_focus): once its spot holds still, the pointer goes there,
## if the controller was used last; with the mouse, nothing moves by itself.
func _focus(dt: float) -> void:
	var f: Array = _ask("pad_focus", [])
	var key := String(f[0]) if f.size() == 2 else ""
	if key == "":
		_focus_key = ""
		_focus_wait_key = ""
		return
	if key == _focus_key:
		return
	var at := _spot(f[1])
	if key != _focus_wait_key:
		_focus_wait_key = key
		_focus_at = at
		_focus_still = 0.0
		_focus_age = 0.0
		return
	_focus_age += dt
	if not at.is_finite() or at.distance_to(_focus_at) > 2.0:
		_focus_at = at
		_focus_still = 0.0
		if _focus_age < 2.0:
			return
	_focus_still += dt
	if _focus_still < 0.12 and _focus_age < 2.0:
		return
	if not at.is_finite():
		return
	_focus_key = key
	_focus_wait_key = ""
	if _used and _mask == 0 and not _sticky and _keyboard == null and _popup() == null:
		_glide(at, 0.14)


## Where a pad_focus spot is: a point as it is. For a window, the first of: a card or
## row to be chosen in it (an attack that can be used), a button marked "pad_first"
## (Back to the game), anything marked so (an attack not usable yet), its first button.
## INF: none to be seen yet.
func _spot(s: Variant) -> Vector2:
	if s is Vector2:
		return s
	var win := s as Control
	if win == null or not is_instance_valid(win) or not win.is_visible_in_tree():
		return Vector2.INF
	var marked := Vector2.INF
	var button := Vector2.INF
	for t: Dictionary in _targets():
		var c: Control = t.get("ctrl")
		if c == null or t.has("sc") or not (c == win or win.is_ancestor_of(c)) or c.has_meta("pad_skip"):
			continue
		if not (c is BaseButton or c is Slider or c is LineEdit):
			return t.pos
		if c.has_meta("pad_first") and not marked.is_finite():
			marked = t.pos
		if not button.is_finite():
			button = t.pos
	if marked.is_finite():
		return marked
	for c: Node in win.find_children("*", "Control", true, false):
		if c.has_meta("pad_first") and (c as Control).is_visible_in_tree():
			var r := _shown_rect(c)
			if r.has_area():
				return r.get_center()
	return button


## Tell the game the pointer is where it is: what lies under it changed (a list
## scrolled), and only a move makes the engine look again.
func _poke() -> void:
	var e := InputEventMouseMotion.new()
	e.position = _win(_pos)
	e.global_position = e.position
	e.button_mask = _mask
	_send(e)


## Stage pixels to the window's, which input events are given in.
func _win(p: Vector2) -> Vector2:
	return get_viewport().get_final_transform() * p


## Give the game one of the pointer's events.
func _send(e: InputEventMouse) -> void:
	if _soft:
		e.device = DEVICE
	Input.parse_input_event(e)


func _button(idx: MouseButton, on: bool, twice := false) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = idx
	e.pressed = on
	e.double_click = twice
	e.position = _win(_pos)
	e.global_position = e.position
	var bit := 1 << (idx - 1)
	_mask = (_mask | bit) if on else (_mask & ~bit)
	e.button_mask = _mask
	_send(e)


func _click(idx: MouseButton) -> void:
	_button(idx, true)
	_button(idx, false)


## A key pressed and let go, as if typed.
func _key(code: int) -> void:
	if code == KEY_NONE:
		return
	for on: bool in [true, false]:
		var e := InputEventKey.new()
		e.keycode = code as Key
		e.physical_keycode = code as Key
		e.pressed = on
		Input.parse_input_event(e)


func _glide(to: Vector2, dur := 0.09) -> void:
	_glide_from = _pos
	_glide_to = to
	_glide_dur = dur
	_glide_t = 0.0


func _glide_step(dt: float) -> void:
	if _glide_t >= 1.0:
		return
	_glide_t = minf(_glide_t + dt / _glide_dur, 1.0)
	_move_to(_glide_from.lerp(_glide_to, 1.0 - pow(1.0 - _glide_t, 3.0)))


func _stick(dt: float) -> void:
	var v := _lean(JOY_AXIS_LEFT_X, JOY_AXIS_LEFT_Y)
	if v == Vector2.ZERO:
		_full = 0.0
		return
	_glide_t = 1.0
	var m := v.length()
	_full = _full + dt if m > 0.95 else 0.0
	# Leaning all the way for a moment speeds it up, to cross the screen quickly.
	var boost := 1.0 + clampf((_full - 0.25) / 0.5, 0.0, 1.0) * 0.7
	var speed := SPEED * float(Settings.get_v("pad/speed")) / 100.0 * boost * pow(m, 1.7)
	# Over something to press it slows down a little, so it is easy to stop on.
	if m < 0.9 and Input.get_current_cursor_shape() == Input.CURSOR_POINTING_HAND:
		speed *= 0.6
	_move_to(_pos + v / m * speed * dt)


## The right stick scrolls the list under the pointer (or the one nearest it).
func _scroll(dt: float) -> void:
	var y := _lean(JOY_AXIS_RIGHT_X, JOY_AXIS_RIGHT_Y).y
	if y == 0.0:
		_scroll_left = 0.0
		return
	var sc := _scroller()
	if sc == null:
		return
	_scroll_left += y * absf(y) * 1600.0 * dt
	var n := int(_scroll_left)
	_scroll_left -= n
	if n != 0:
		sc.scroll_vertical += n
		_poke()


func _scroller() -> ScrollContainer:
	var c: Node = get_viewport().gui_get_hovered_control()
	while c != null:
		if c is ScrollContainer and _can_scroll(c):
			return c
		c = c.get_parent()
	var best: ScrollContainer = null
	var bd := INF
	for t: Array in _controls():
		var sc := t[0] as ScrollContainer
		if sc != null and _can_scroll(sc):
			var d := _rect(sc).get_center().distance_to(_pos)
			if d < bd:
				bd = d
				best = sc
	return best


func _can_scroll(sc: ScrollContainer) -> bool:
	var bar := sc.get_v_scroll_bar()
	return sc.is_visible_in_tree() and bar.max_value - bar.page > 1.0


## The gold arrow in place of the system's cursors, or the system's own back.
func _set_gold(on: bool) -> void:
	var px := _arrow_size()
	if on == _gold and (not on or px == _arrow_px):
		return
	_gold = on
	if _soft:
		# Drawn by Pad itself (_ring_look).
		return
	var tex := _arrow_tex() if on else null
	for shape: int in SHAPES:
		if tex == null:
			Input.set_custom_mouse_cursor(null, shape)
		else:
			Input.set_custom_mouse_cursor(tex, shape, (ARROW_TIP * px / 256.0).round())


## How big the gold arrow is: ARROW_SCALE times the system's 32-pixel cursor on the
## 1600 × 900 stage, scaled with the window as the stage is (bigger in a bigger window,
## smaller in a smaller one).
func _arrow_size() -> int:
	var k := get_viewport().get_final_transform().get_scale().y
	return clampi(roundi(256.0 / ARROW_UNIT * ARROW_SCALE * k), 16, 256)


func _arrow_tex() -> ImageTexture:
	var px := _arrow_size()
	if _arrow == null or px != _arrow_px:
		var img := DB.art_image(ARROW)
		if img == null:
			return null
		img.resize(px, px, Image.INTERPOLATE_LANCZOS)
		_arrow = ImageTexture.create_from_image(img)
		_arrow_px = px
	return _arrow


## In a test run, and where the pointer is the game's own: the arrow drawn where the
## pointer is, as the system's would show it.
func _show_ring() -> void:
	if _ring != null:
		return
	var layer := CanvasLayer.new()
	layer.layer = 128
	add_child(layer)
	_ring = TextureRect.new()
	_ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ring.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	layer.add_child(_ring)


func _ring_look() -> void:
	var tex := _arrow_tex() if _gold else null
	_ring.visible = tex != null
	if tex == null:
		return
	# A cursor keeps its size in screen pixels; the stage is scaled to the window.
	var k := get_viewport().get_final_transform().get_scale().y
	_ring.texture = tex
	_ring.size = Vector2(_arrow_px, _arrow_px) / k
	_ring.position = _pos - ARROW_TIP * _arrow_px / 256.0 / k


# ── the buttons ─────────────────────────────────────────────────────────────────

func _pressed(b: int) -> void:
	var act := _action(b)
	if act == "" and DPAD.has(b):
		_repeat[b] = REPEAT_FIRST
		_dpad(DPAD[b])
		return
	var popup := _popup()
	# A card held since a tap: only putting it down, back, the menu and moving on; the
	# menu first puts it back where it came from.
	if _sticky and act in ["main", "look", "auto"]:
		return
	if _sticky and act == "menu":
		_put_back()
	match act:
		"click":
			_click_down(popup)
		"back":
			if _keyboard != null:
				_keyboard.close()
			elif popup != null:
				_key(KEY_ESCAPE)
			elif _sticky:
				_put_back()
			else:
				match String(_ask("pad_back", "")):
					"right":
						_click(MOUSE_BUTTON_RIGHT)
					"done", "none":
						pass
					_:
						_key(Settings.key("menu"))
		"look":
			if _keyboard != null:
				_keyboard.backspace()
			elif popup == null:
				_click(MOUSE_BUTTON_RIGHT)
		"main":
			if _keyboard != null:
				_keyboard.done()
			elif popup == null:
				_ask("pad_main", false)
		"menu":
			if _keyboard != null:
				_keyboard.done()
			elif popup != null:
				_key(KEY_ESCAPE)
			else:
				_key(Settings.key("menu"))
		"prev", "next":
			if popup == null:
				_cycle(-1 if act == "prev" else 1)
		"auto":
			if _keyboard == null and popup == null:
				_key(Settings.key("auto"))


func _released(b: int) -> void:
	_repeat.erase(b)
	if _action(b) == "click":
		_click_up()


func _click_down(popup: Window) -> void:
	if popup != null and popup is PopupMenu and not Rect2(popup.position, popup.size).has_point(_pos) \
			and (popup as PopupMenu).get_focused_item() >= 0:
		# An item of an open list chosen with the D-pad, the pointer elsewhere.
		_key(KEY_ENTER)
		_swallow = true
		return
	if _sticky:
		# The card held since a tap goes down here.
		_sticky = false
		_swallow = true
		_button(MOUSE_BUTTON_LEFT, false)
		return
	var now := Time.get_ticks_msec()
	var twice := now - _last_click_ms < TWICE * 1000.0 and _pos.distance_to(_last_click_at) < TWICE_PX
	_last_click_ms = -1000 if twice else now
	_last_click_at = _pos
	_press_ms = now
	_press_at = _pos
	_moved = 0.0
	_edit = get_viewport().gui_get_hovered_control() as LineEdit
	# The controller types on the game's keyboard (PadKeyboard): the system's own, which
	# a text box brings up on a phone, stays down until that one closes.
	if _edit != null and _edit.virtual_keyboard_enabled and DisplayServer.has_feature(DisplayServer.FEATURE_VIRTUAL_KEYBOARD):
		_edit.virtual_keyboard_enabled = false
		_edit.set_meta("pad_no_vk", true)
	_button(MOUSE_BUTTON_LEFT, true, twice)


func _click_up() -> void:
	if _swallow:
		_swallow = false
		return
	if _mask & MOUSE_BUTTON_MASK_LEFT == 0:
		return
	# A tap that picked something up: it stays held, taken to where it is put down.
	if Time.get_ticks_msec() - _press_ms < TAP * 1000.0 and _moved < 14.0 and _ask("pad_dragging", false):
		_sticky = true
		var spot: Vector2 = _ask("pad_lift_spot", Vector2.INF)
		if spot.is_finite():
			_glide(spot, 0.2)
		return
	_button(MOUSE_BUTTON_LEFT, false)
	var e := _edit
	_edit = null
	if e != null and e.editable and e.is_visible_in_tree() and _keyboard == null:
		_open_keyboard.call_deferred(e)
	else:
		_system_keyboard_back(e)


## Back while holding a card picked up with a tap: it goes back where it came from.
func _put_back() -> void:
	_sticky = false
	_glide_t = 1.0
	_move_to(_press_at)
	_button(MOUSE_BUTTON_LEFT, false)


## The text box brings up the system's keyboard again (see _click_down).
func _system_keyboard_back(e: LineEdit) -> void:
	if e != null and is_instance_valid(e) and e.has_meta("pad_no_vk"):
		e.remove_meta("pad_no_vk")
		e.virtual_keyboard_enabled = true


func _open_keyboard(e: LineEdit) -> void:
	if not is_instance_valid(e) or _keyboard != null:
		_system_keyboard_back(e)
		return
	_keyboard = PadKeyboard.new()
	_keyboard.edit = e
	_keyboard.closed.connect(func() -> void:
		_keyboard = null
		_system_keyboard_back(e)
		if is_instance_valid(e) and e.is_visible_in_tree():
			_glide(_rect(e).get_center(), 0.12))
	get_tree().root.add_child(_keyboard)
	await get_tree().process_frame
	if _keyboard != null and is_instance_valid(_keyboard):
		_glide(_keyboard.start_point(), 0.14)


## The drop-down list open now, if any (a window of its own; a tooltip is not one).
func _popup() -> Window:
	for w: Window in get_viewport().get_embedded_subwindows():
		if w is PopupMenu and w.visible:
			return w
	return null


func _dpad_repeat(dt: float) -> void:
	for b: int in _repeat.keys():
		_repeat[b] = float(_repeat[b]) - dt
		if _repeat[b] <= 0.0:
			_repeat[b] = REPEAT_NEXT
			_dpad(DPAD[b])


## The D-pad: an open list moves its choice up and down, a slider under the pointer
## moves sideways; otherwise the pointer jumps.
func _dpad(dir: Vector2) -> void:
	var popup := _popup() as PopupMenu
	if popup != null:
		# A list opened by a click has no line picked out: start from the one chosen.
		if popup.get_focused_item() < 0:
			for i in popup.item_count:
				if popup.is_item_checked(i):
					popup.set_focused_item(i)
					break
		if dir.y != 0.0:
			_key(KEY_DOWN if dir.y > 0.0 else KEY_UP)
		return
	var h := get_viewport().gui_get_hovered_control()
	if dir.y == 0.0 and h is Slider and (h as Slider).editable:
		var s := h as Slider
		s.value += dir.x * maxf(s.step, (s.max_value - s.min_value) / 20.0)
		return
	var ts := _targets()
	var best := _nearest(ts, dir)
	if best.is_empty() and not _on_target(ts):
		# Nothing that way, and the pointer is on nothing (a window has just opened
		# elsewhere): the nearest thing at all.
		var bd := INF
		for t: Dictionary in ts:
			var d := (t.pos as Vector2).distance_to(_pos)
			if d < bd:
				bd = d
				best = t
	if not best.is_empty():
		_go(best)


func _on_target(ts: Array) -> bool:
	for t: Dictionary in ts:
		var c: Control = t.get("ctrl")
		if (t.pos as Vector2).distance_to(_pos) < 24.0 or (c != null and _rect(c).has_point(_pos)):
			return true
	return false


## Of `ts`, the one the pointer should jump to going `dir`: within a cone that way,
## the nearest, with going off to the side counting double; failing that, the
## nearest anywhere that way.
func _nearest(ts: Array, dir: Vector2) -> Dictionary:
	for cone: bool in [true, false]:
		var best := {}
		var bs := INF
		for t: Dictionary in ts:
			var d: Vector2 = t.pos - _pos
			var along := d.dot(dir)
			if along < 8.0:
				continue
			var c: Control = t.get("ctrl")
			if c != null and _rect(c).has_point(_pos):
				continue
			var across := absf(d.cross(dir))
			if cone and across > along * 1.8:
				continue
			var s := along + across * (2.0 if cone else 4.0)
			if s < bs:
				bs = s
				best = t
		if not best.is_empty():
			return best
	return {}


## Jump to a target; one scrolled out of its list is scrolled in first.
func _go(t: Dictionary) -> void:
	var sc: ScrollContainer = t.get("sc")
	var c: Control = t.get("ctrl")
	if sc != null and c != null:
		sc.ensure_control_visible(c)
		await get_tree().process_frame
		if is_instance_valid(c) and c.is_visible_in_tree():
			var to := _shown_rect(c).get_center()
			if to.distance_to(_pos) < 1.0:
				_poke()
			_glide(to)
		return
	_glide(t.pos)


## Previous / next: through the scene's own order (the cards in your hand), or the
## buttons on the screen in reading order.
func _cycle(step: int) -> void:
	var ts: Array = []
	if _keyboard == null:
		for p: Vector2 in _ask("pad_cycle", []):
			ts.append({"pos": p})
	if ts.is_empty():
		ts = _targets()
		ts.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
			var ra := roundi(a.pos.y / 30.0)
			var rb := roundi(b.pos.y / 30.0)
			return ra < rb or (ra == rb and a.pos.x < b.pos.x))
	if ts.is_empty():
		return
	# The one the pointer is on, or else where the pointer falls in the order.
	var at := -1
	for i in ts.size():
		var c: Control = ts[i].get("ctrl")
		if (ts[i].pos as Vector2).distance_to(_pos) < 24.0 or (c != null and _rect(c).has_point(_pos)):
			at = i
			break
	var next := 0
	if at >= 0:
		next = posmod(at + step, ts.size())
	else:
		next = 0 if step > 0 else ts.size() - 1
		for i in ts.size():
			var p: Vector2 = ts[i].pos
			if roundi(p.y / 30.0) > roundi(_pos.y / 30.0) or (roundi(p.y / 30.0) == roundi(_pos.y / 30.0) and p.x > _pos.x):
				next = i if step > 0 else posmod(i - 1, ts.size())
				break
	_go(ts[next])


# ── what can be pressed ─────────────────────────────────────────────────────────

## Everything the pointer can jump to: {pos, ctrl (or none, on the table), sc (the
## list it must be scrolled into view in, if any)}. Only what a click would reach: not
## a button under a window.
func _targets() -> Array:
	var all := _controls(_keyboard if _keyboard != null else null)
	var out: Array = []
	var vis := get_viewport().get_visible_rect()
	for t: Array in all:
		var c: Control = t[0]
		if not _pressable(c):
			continue
		var r := _rect(c)
		if r.get_area() > vis.get_area() * 0.35 or r.get_area() < 16.0:
			continue
		var shown := _shown_rect(c)
		if shown.get_area() >= minf(r.get_area() * 0.3, 400.0):
			var p := shown.get_center()
			if _owns(c, _top_at(all, p)):
				out.append({"pos": p, "ctrl": c})
		else:
			# Scrolled out of its list: it can be scrolled in, if the list can be reached.
			var sc := _scroll_of(c)
			if sc != null and _owns(sc, _top_at(all, _shown_rect(sc).get_center())):
				out.append({"pos": r.get_center(), "ctrl": c, "sc": sc})
	if _keyboard == null:
		for p: Vector2 in _ask("pad_points", []):
			if vis.has_point(p):
				out.append({"pos": p})
	return out


## A click on it does something: a button, a slider, a text box, or anything shown
## with the pointing hand (cards and rows the screens make clickable).
func _pressable(c: Control) -> bool:
	if c is BaseButton:
		return not (c as BaseButton).disabled
	if c is Slider:
		return (c as Slider).editable
	if c is LineEdit:
		return (c as LineEdit).editable
	return c.mouse_default_cursor_shape == Control.CURSOR_POINTING_HAND


## Every Control shown that takes the mouse, under `from` (the whole scene if null),
## ordered as the engine asks them for a click: the last one on top.
func _controls(from: Node = null) -> Array:
	var out: Array = []
	_collect(from if from != null else get_tree().root, 0, out)
	out.sort_custom(func(a: Array, b: Array) -> bool:
		return a[1] < b[1] or (a[1] == b[1] and a[2] < b[2]))
	return out


func _collect(n: Node, layer: int, out: Array) -> void:
	# The cards and the table (the scene itself is a Node3D, with the HUD in it).
	if (n is Node3D and n != get_tree().current_scene) or n is SubViewport:
		return
	if n is Window and n != get_tree().root:
		return
	if n is CanvasLayer:
		if not (n as CanvasLayer).visible:
			return
		layer = (n as CanvasLayer).layer
	elif n is CanvasItem and not (n as CanvasItem).visible:
		return
	if n is Control and (n as Control).mouse_filter != Control.MOUSE_FILTER_IGNORE:
		out.append([n, layer, out.size()])
	for ch: Node in n.get_children():
		_collect(ch, layer, out)


## The Control a click at `p` goes to (null: the table, or nothing).
func _top_at(all: Array, p: Vector2) -> Control:
	for i in range(all.size() - 1, -1, -1):
		var c: Control = all[i][0]
		if _shown_rect(c).has_point(p):
			return c
	return null


## Whether a click on `hit` reaches `c` (it is `c` or inside it).
func _owns(c: Control, hit: Control) -> bool:
	return hit != null and (hit == c or c.is_ancestor_of(hit))


## Where `c` is on the screen.
func _rect(c: Control) -> Rect2:
	var xf := c.get_global_transform_with_canvas()
	return Rect2(xf.origin, c.size * xf.get_scale()).abs()


## The part of `c` that is not cut off by a box around it (a scrolled list) or the screen.
func _shown_rect(c: Control) -> Rect2:
	var r := _rect(c).intersection(get_viewport().get_visible_rect())
	var p := c.get_parent()
	while p != null and r.has_area():
		if p is Control and (p as Control).clip_contents:
			r = r.intersection(_rect(p))
		p = p.get_parent()
	return r if r.has_area() else Rect2()


func _scroll_of(c: Control) -> ScrollContainer:
	var p := c.get_parent()
	while p != null:
		if p is ScrollContainer:
			return p
		p = p.get_parent()
	return null


## Ask the scene; `none` if it does not say.
func _ask(what: String, none: Variant) -> Variant:
	var s := get_tree().current_scene
	if s != null and s.has_method(what):
		return s.call(what)
	return none
