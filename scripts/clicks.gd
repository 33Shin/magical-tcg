class_name Clicks
## Double clicks, told by the game itself. The system's own (`double_click` on the event)
## is tight: on Windows the second press has to land within a few pixels of the first, so
## a quick double click with the mouse still moving comes through as two single clicks,
## and the second one undoes the first. Here two left presses on the same thing count as
## a double click when they are within TIME seconds and REACH of each other.

## Seconds between the two presses, at most.
const TIME := 0.6
## How far apart the two presses may be, as a share of the screen's height.
const REACH := 0.08

static var _ms := -100000
static var _at := Vector2.ZERO
static var _on: Variant = null
static var _frame := -1
static var _was := false


## Whether left press `e` is the second press of a double click on `what` (the thing
## pressed: a card, a tile's number or id; presses on different things never pair up).
## Ask once for every press on a thing that can be double-clicked, the first press too:
## that is how it is remembered. A third quick press starts over.
static func twice(e: InputEventMouseButton, what: Variant) -> bool:
	if e == null or not e.pressed or e.button_index != MOUSE_BUTTON_LEFT:
		return false
	var at := e.global_position
	var frame := Engine.get_process_frames()
	if frame == _frame and at == _at:
		# The same press, asked about again.
		return _was
	var now := Time.get_ticks_msec()
	var reach := (Engine.get_main_loop() as SceneTree).root.get_visible_rect().size.y * REACH
	var same: bool = typeof(what) == typeof(_on) and what == _on
	_was = same and now - _ms <= TIME * 1000.0 and at.distance_to(_at) <= reach
	# The system's word still counts (and the controller's, which sets it on its presses).
	_was = _was or (same and e.double_click)
	_ms = -100000 if _was else now
	_at = at
	_on = what
	_frame = frame
	return _was
