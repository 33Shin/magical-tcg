class_name DragScroll
extends Node
## Lets a list be swiped: hold the left mouse button anywhere on a ScrollContainer and
## move up or down, and the list follows the mouse; let go while moving and it is thrown:
## it glides on at the speed the mouse had and slows down by itself. Made with DragScroll.on(scroll).
##
## What is under the mouse still gets the press, so anything in the list that reacts to
## a click must first ask `dragging`: it is true from the moment the hold has moved far
## enough to be a swipe until just after the button is let go.

## How far the mouse must move, in pixels, before a hold is a swipe and not a click.
const SLOP := 10.0

var scroll: ScrollContainer
var dragging := false
## How much of its speed a glide keeps after one second.
const KEEP := 0.1
## A glide goes no faster than this, in pixels a second, and ends below STOP.
const TOP := 9000.0
const STOP := 12.0

var _down := false
var _start := 0.0
var _from := 0.0
var _speed := 0.0
## Where the list is, with the fraction of a pixel a slow glide would otherwise lose.
var _at := 0.0
## The last moves of the hold as [seconds, mouse y]: the speed of the throw is taken
## from these, whatever the rate the mouse reports at.
var _trail: Array = []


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
				_trail = [[Time.get_ticks_msec() / 1000.0, e.position.y]]
		elif _down:
			_down = false
			if dragging:
				_throw()
				# Stay set while the release reaches what is under the mouse.
				get_tree().create_timer(0.05).timeout.connect(func() -> void: dragging = false)
	elif e is InputEventMouseMotion and _down:
		if not dragging and absf(e.position.y - _start) > SLOP:
			dragging = true
		if dragging:
			scroll.scroll_vertical = int(_from - (e.position.y - _start))
			var now := Time.get_ticks_msec() / 1000.0
			_trail.append([now, e.position.y])
			while _trail.size() > 2 and now - float(_trail[0][0]) > 0.1:
				_trail.pop_front()
	elif e is InputEventMouseButton and e.pressed and (e.button_index == MOUSE_BUTTON_WHEEL_UP or e.button_index == MOUSE_BUTTON_WHEEL_DOWN):
		# The wheel takes over from a glide.
		_speed = 0.0


## Let go: the list carries on at the speed the mouse had over its last tenth of a second.
func _throw() -> void:
	var now := Time.get_ticks_msec() / 1000.0
	_speed = 0.0
	if _trail.size() >= 2 and now - float(_trail[-1][0]) < 0.08:
		var span := float(_trail[-1][0]) - float(_trail[0][0])
		if span > 0.005:
			_speed = clampf(-(float(_trail[-1][1]) - float(_trail[0][1])) / span, -TOP, TOP)
	_at = scroll.scroll_vertical


func _process(dt: float) -> void:
	if _down or absf(_speed) < STOP:
		return
	_at += _speed * dt
	scroll.scroll_vertical = int(_at)
	# Up against either end there is nowhere left to go.
	if scroll.scroll_vertical != int(_at):
		_speed = 0.0
		return
	_speed *= pow(KEEP, dt)
