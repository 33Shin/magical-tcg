class_name Touch
extends Node
## Playing with a finger. The engine turns a touch into the mouse (a press where the
## finger lands, moves while it is down, a release where it lifts), so all the mouse
## does, a finger does. One thing is not alike: a mouse is somewhere between its
## presses, a finger is nowhere. So when the finger lifts, the pointer is taken off
## the screen, and nothing stays under it: a button does not stay lit, and a card in
## your hand does not stay raised, to be dragged by a touch somewhere else.
##
## (What is under a press is found as the press comes, not the frame before it: see
## GameControls.unhandled_input.)
##
## Lives above every scene, made by Settings.start().

## Where the pointer goes when the finger lifts, in the window's pixels: off the screen.
const AWAY := Vector2(-10000, -10000)

## The finger the engine is making the mouse of: the first one down (-1: none).
var _finger := -1


func _ready() -> void:
	name = "Touch"
	process_mode = Node.PROCESS_MODE_ALWAYS


func _input(e: InputEvent) -> void:
	var t := e as InputEventScreenTouch
	if t == null:
		return
	if t.pressed:
		if _finger < 0:
			_finger = t.index
	elif t.index == _finger:
		_finger = -1
		# The mouse's release has been acted on by now (it is sent before the touch).
		var m := InputEventMouseMotion.new()
		m.device = InputEvent.DEVICE_ID_EMULATION
		m.position = AWAY
		m.global_position = AWAY
		Input.parse_input_event(m)
