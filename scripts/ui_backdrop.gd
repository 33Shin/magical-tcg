class_name UIBackdrop
extends Control
## What the menu screens stand on, drawn in code and never still: a field of colour,
## rays turning slowly from a point in the corner, and broad slanted bands that sweep
## in from the left when the screen opens and keep breathing after.

const RAYS := 18

var _t := 0.0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = true


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()


## A band leaning across the screen: `x` and `w` are its left edge and width at the
## top, as fractions of the screen's width; it leans left by `lean` on the way down.
func _band(x: float, w: float, lean: float, col: Color) -> void:
	var vs := size
	draw_colored_polygon(PackedVector2Array([
		Vector2(x * vs.x, 0), Vector2((x + w) * vs.x, 0),
		Vector2((x + w - lean) * vs.x, vs.y), Vector2((x - lean) * vs.x, vs.y),
	]), col)


func _draw() -> void:
	var vs := size
	draw_rect(Rect2(Vector2.ZERO, vs), UI.NIGHT)
	# Rays from the top right, turning.
	var hub := Vector2(vs.x * 0.8, vs.y * 0.1)
	var reach := vs.length() * 1.2
	for i in RAYS:
		var a := _t * 0.035 + TAU * i / RAYS
		var b := a + TAU / RAYS * 0.3
		draw_colored_polygon(PackedVector2Array([hub, hub + Vector2.from_angle(a) * reach, hub + Vector2.from_angle(b) * reach]), Color(UI.PAPER, 0.045))
	# The bands arrive one after another, each overshooting a little, then sway.
	var sway := sin(_t * 0.6) * 0.006
	var a1 := _arrive(0.0)
	var a2 := _arrive(0.1)
	var a3 := _arrive(0.2)
	_band(-0.1, 0.72 * a1 + sway, 0.14, UI.INK)
	_band(-0.1, 0.7 * a2 + sway, 0.14, UI.ACCENT)
	_band(0.6 * a3 + sway * 2.0, 0.035, 0.14, UI.TEAL)
	_band(0.655 * a3 + sway * 3.0, 0.012, 0.14, UI.GOLD)


## 0 to 1 (and a little past it on the way) for something that starts arriving `delay`
## seconds after the screen opened.
func _arrive(delay: float) -> float:
	var p := clampf((_t - delay) / 0.5, 0.0, 1.0)
	return ease(p, 0.3) + sin(p * PI) * 0.06
