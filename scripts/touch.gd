class_name Touch
extends Node
## Playing with a finger. The engine turns a touch into the mouse (a press where the
## finger lands, moves while it is down, a release where it lifts), so all the left
## button does, a finger does. Two things are not alike, and are made up for here:
##
##   A mouse is somewhere between its presses, a finger is nowhere. When the finger
##   lifts, the pointer is taken off the screen, and nothing stays under it: a button
##   does not stay lit, and a card in your hand does not stay raised, to be dragged by
##   a touch somewhere else.
##
##   A finger has no right button. A finger held still for HOLD seconds is a right
##   click: on the duel table it looks closely at the card under it, cancels a target,
##   and so on. The left press the finger began with is taken back first (a release
##   marked `canceled`: the card it lifted goes back, nothing is played), and the
##   release when the finger lifts is marked so too. Only where the scene says so
##   (touch_hold): a button held long is still pressed, as buttons are.
##
## (What is under a press is found as the press comes, not the frame before it: see
## GameControls.unhandled_input.)
##
## The scene (Game) is asked through this, when it has it:
##   touch_hold() -> bool   the finger held where it is may become a right click now
##
## Lives above every scene, made by Settings.start().

## Where the pointer goes when the finger lifts, in the window's pixels: off the screen.
const AWAY := Vector2(-10000, -10000)
## A finger held this many seconds, without moving further than SLOP (pixels on the
## 1600 × 900 stage), is a right click.
const HOLD := 0.45
const SLOP := 14.0

## The finger the engine is making the mouse of: the first one down (-1: none).
var _finger := -1
## Where it landed (stage pixels), and when.
var _at := Vector2.ZERO
var _ms := 0
## It has not moved, nor been joined by another finger: it may yet be a long hold.
var _still := false
## It became a right click: the release when it lifts is taken back.
var _long := false


func _ready() -> void:
	name = "Touch"
	process_mode = Node.PROCESS_MODE_ALWAYS


func _input(e: InputEvent) -> void:
	if e is InputEventScreenTouch:
		if e.pressed and _finger < 0:
			_finger = e.index
			_at = e.position
			_ms = Time.get_ticks_msec()
			_still = true
			_long = false
		elif e.pressed:
			_still = false
		elif e.index == _finger:
			_finger = -1
			_still = false
			_long = false
			# The mouse's release has been acted on by now (it is sent before the touch).
			var m := InputEventMouseMotion.new()
			m.device = InputEvent.DEVICE_ID_EMULATION
			m.position = AWAY
			m.global_position = AWAY
			Input.parse_input_event(m)
	elif e is InputEventScreenDrag:
		if e.index == _finger and e.position.distance_to(_at) > SLOP:
			_still = false
	elif _long and e is InputEventMouseButton and e.device == InputEvent.DEVICE_ID_EMULATION \
			and e.button_index == MOUSE_BUTTON_LEFT and not e.pressed:
		# The finger lifting after a long hold: its press was taken back already.
		e.canceled = true
		_long = false


func _process(_dt: float) -> void:
	if not _still or Time.get_ticks_msec() - _ms < HOLD * 1000.0:
		return
	_still = false
	var scene := get_tree().current_scene
	if scene != null and scene.has_method("touch_hold") and scene.call("touch_hold"):
		_long = true
		_button(MOUSE_BUTTON_LEFT, false, true)
		_button(MOUSE_BUTTON_RIGHT, true)
		_button(MOUSE_BUTTON_RIGHT, false)


## A mouse button event where the finger landed, as the engine makes them from a touch.
func _button(idx: MouseButton, on: bool, back := false) -> void:
	var e := InputEventMouseButton.new()
	e.device = InputEvent.DEVICE_ID_EMULATION
	e.button_index = idx
	e.pressed = on
	e.canceled = back
	e.position = get_viewport().get_final_transform() * _at
	e.global_position = e.position
	e.button_mask = (1 << (idx - 1)) if on else 0
	Input.parse_input_event(e)
