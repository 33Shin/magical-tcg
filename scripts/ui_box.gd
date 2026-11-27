class_name UIBox
extends StyleBox
## The shapes the interface is cut from: flat sheets with hard, offset shadows and no
## square corners, drawn in code. Used wherever a StyleBoxFlat would be (panels,
## buttons, chips).

enum { PAPER, SLAB }

## PAPER: a sheet cut a little out of square. SLAB: a strip leaning to the right.
var shape := SLAB
var fill := Color.WHITE
## A flat copy of the shape behind it, moved by `shadow_off`. Clear for none.
var shadow := Color(0, 0, 0, 0)
var shadow_off := Vector2(4, 4)
## A second sheet peeking out on the other side. Clear for none.
var accent := Color(0, 0, 0, 0)
var accent_off := Vector2(-6, -5)
## How far out of square the shape is, in pixels.
var lean := 8.0
## A bar of this colour down the left edge. Clear for none.
var bar := Color(0, 0, 0, 0)
var bar_w := 6.0
## The shape at full size in this colour, under the fill. With it, `reveal` can sweep
## the fill across from the left (a highlight arriving) without the box vanishing.
var under := Color(0, 0, 0, 0)
## How much of the fill is drawn, from the left edge: 0 none, 1 all of it. May pass 1
## for a moment when it is animated with a bounce.
var reveal := 1.0:
	set(v):
		reveal = v
		emit_changed()


func _outline(r: Rect2) -> PackedVector2Array:
	var p := r.position
	var s := r.size
	if shape == PAPER:
		return PackedVector2Array([p + Vector2(lean, lean * 0.5), p + Vector2(s.x, 0), p + Vector2(s.x - lean * 0.8, s.y - lean * 0.4), p + Vector2(0, s.y - lean)])
	return PackedVector2Array([p + Vector2(lean, 0), p + Vector2(s.x, 0), p + Vector2(s.x - lean, s.y), p + Vector2(0, s.y)])


func _poly(ci: RID, pts: PackedVector2Array, off: Vector2, col: Color) -> void:
	if col.a <= 0.0:
		return
	var moved := PackedVector2Array()
	for v: Vector2 in pts:
		moved.append(v + off)
	RenderingServer.canvas_item_add_polygon(ci, moved, PackedColorArray([col]))
	# Polygons have hard edges; a thin smoothed line around them takes the steps off.
	var ring := moved.duplicate()
	ring.append(moved[0])
	RenderingServer.canvas_item_add_polyline(ci, ring, PackedColorArray([col]), 1.0, true)


func _draw(ci: RID, rect: Rect2) -> void:
	var full := _outline(rect)
	var part := full
	if reveal < 0.999 or reveal > 1.001:
		var w := maxf(rect.size.x * reveal, 0.0)
		part = _outline(Rect2(rect.position, Vector2(w, rect.size.y)))
	var shown := reveal > 0.02
	# With something underneath, the shadow belongs to the whole shape; otherwise it
	# travels with the fill.
	if under.a > 0.0:
		_poly(ci, full, shadow_off, shadow)
		_poly(ci, full, Vector2.ZERO, under)
	elif shown:
		_poly(ci, part, shadow_off, shadow)
	if shown:
		_poly(ci, part, accent_off, accent)
		_poly(ci, part, Vector2.ZERO, fill)
	if bar.a > 0.0:
		var p := rect.position
		var h := rect.size.y
		var b := PackedVector2Array([p + Vector2(lean, 0), p + Vector2(lean + bar_w, 0), p + Vector2(bar_w, h), p + Vector2(0, h)])
		_poly(ci, b, Vector2.ZERO, bar)
