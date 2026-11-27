class_name UIWipe
extends CanvasLayer
## The cut between screens: two slanted sheets of colour sweep across from the left,
## cover everything for a moment, and sweep off to the right. Whatever changes behind
## them changes while it is covered.
##
##     await UIWipe.cover(self)   # returns once the screen is covered
##     old_screen.queue_free()    # ... swap screens here, in the same frame

## The screen is covered: change what is behind now.
signal covered

## Where in its run a sheet covers the whole screen.
const FULL := 0.45

var _sheets: Array[Sheet] = []


## Start a wipe over everything and wait until it covers the screen. It then leaves
## by itself.
static func cover(host: Node) -> void:
	var w := UIWipe.new()
	host.get_tree().root.add_child(w)
	await w.covered


func _ready() -> void:
	layer = 50
	for col: Color in [UI.TEAL, UI.ACCENT]:
		var s := Sheet.new()
		s.col = col
		s.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		# Nothing can be clicked through the cut.
		s.mouse_filter = Control.MOUSE_FILTER_STOP
		add_child(s)
		_sheets.append(s)
	# The sheet behind runs a little ahead of the one in front, both ways.
	var tw := create_tween()
	tw.tween_property(_sheets[0], "t", FULL, 0.2).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(_sheets[1], "t", FULL, 0.26).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tw.tween_callback(func() -> void: covered.emit())
	tw.tween_interval(0.06)
	tw.tween_property(_sheets[0], "t", 1.0, 0.24).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(_sheets[1], "t", 1.0, 0.3).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_callback(queue_free)


class Sheet:
	extends Control
	var col := Color.WHITE
	## 0: not yet on the screen. FULL: covering it. 1: gone off the other side.
	var t := 0.0:
		set(v):
			t = v
			queue_redraw()

	func _draw() -> void:
		var w := size.x
		var h := size.y
		if t <= 0.0 or t >= 1.0:
			return
		if t <= UIWipe.FULL:
			var k := t / UIWipe.FULL
			draw_colored_polygon(PackedVector2Array([Vector2(0, 0), Vector2(k * 1.3 * w, 0), Vector2((k * 1.3 - 0.3) * w, h), Vector2(-0.3 * w, h)]), col)
		else:
			var k := (t - UIWipe.FULL) / (1.0 - UIWipe.FULL)
			draw_colored_polygon(PackedVector2Array([Vector2(k * 1.3 * w, 0), Vector2(1.3 * w, 0), Vector2(w, h), Vector2((k * 1.3 - 0.3) * w, h)]), col)
