class_name DragScroll
extends Node
## Lets a list be swiped: hold the left mouse button anywhere on a ScrollContainer and
## move up or down, and the list follows the mouse; let go while moving and it glides
## on a little. Made with DragScroll.on(scroll).
##
## What is under the mouse still gets the press, so anything in the list that reacts to
## a click must first ask `dragging`: it is true from the moment the hold has moved far
## enough to be a swipe until just after the button is let go.

## How far the mouse must move, in pixels, before a hold is a swipe and not a click.
const SLOP := 10.0

var scroll: ScrollContainer
var dragging := false
var _down := false
var _start := 0.0
var _from := 0.0
var _speed := 0.0


static func on(sc: ScrollContainer) -> DragScroll:
	var d := DragScroll.new()
	d.scroll = sc
	sc.add_child(d)
	return d


func _input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed:
			_speed = 0.0
			if scroll.is_visible_in_tree() and scroll.get_global_rect().has_point(e.position):
				_down = true
				_start = e.position.y
				_from = scroll.scroll_vertical
		elif _down:
			_down = false
			if dragging:
				# Stay set while the release reaches what is under the mouse.
				get_tree().create_timer(0.05).timeout.connect(func() -> void: dragging = false)
	elif e is InputEventMouseMotion and _down:
		if not dragging and absf(e.position.y - _start) > SLOP:
			dragging = true
		if dragging:
			scroll.scroll_vertical = int(_from - (e.position.y - _start))
			_speed = lerpf(_speed, -e.relative.y * 60.0, 0.5)


func _process(dt: float) -> void:
	if _down or absf(_speed) < 20.0:
		return
	scroll.scroll_vertical += int(_speed * dt)
	_speed *= pow(0.02, dt)
