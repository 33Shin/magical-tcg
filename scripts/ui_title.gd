class_name UITitle
extends Control
## A heading in cut-out lettering: every letter on its own scrap of colour, in its own
## typeface, a little crooked. The letters drop into place one after another. The same
## text always comes out the same way.

## Seconds between one letter starting to drop and the next, and how long a drop takes.
const STAGGER := 0.028
const DROP := 0.32

var text := "":
	set(v):
		if v == text:
			return
		text = v
		_layout()
		play()
var font_size := 56:
	set(v):
		font_size = v
		_layout()
## Letters drawn straight onto a dark surface are light instead of ink.
var on_dark := false
## How unruly the letters are, 0 to 1.
var chaos := 0.65

var _letters: Array = []
var _t := 0.0


func _init(t := "", fsize := 56, dark := false) -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	on_dark = dark
	font_size = fsize
	text = t


## Drop the letters in again.
func play() -> void:
	_t = 0.0
	set_process(true)
	queue_redraw()


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()
	if _t > _letters.size() * STAGGER + DROP:
		set_process(false)


func _layout() -> void:
	_letters = []
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(text)
	var fonts: Array = [UI.display(), UI.display(), CardFace.title_font(), UI.heavy()]
	var x := 0.0
	var last := -1
	for ch: String in text.to_upper():
		if ch == " ":
			x += font_size * 0.34
			continue
		var font: Font = fonts[rng.randi() % fonts.size()]
		# Six kinds of scrap; never the same one twice in a row.
		var kind := rng.randi() % 6
		if kind == last:
			kind = (kind + 1) % 6
		last = kind
		var w := font.get_string_size(ch, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
		var pad := font_size * 0.12
		_letters.append({
			"ch": ch, "font": font, "kind": kind, "x": x, "w": w + pad * 2.0, "pad": pad,
			"rot": rng.randf_range(-0.14, 0.14) * chaos,
			"dy": rng.randf_range(-0.07, 0.07) * chaos * font_size,
			"scale": 1.0 + rng.randf_range(-0.1, 0.12) * chaos,
		})
		x += w + pad * 2.0 + font_size * 0.03
	custom_minimum_size = Vector2(x, font_size * 1.3)
	queue_redraw()


func _draw() -> void:
	var h := font_size * 1.16
	for i in _letters.size():
		var l: Dictionary = _letters[i]
		# 0 while the letter waits its turn, 1 once it has landed.
		var p := clampf((_t - i * STAGGER) / DROP, 0.0, 1.0)
		if p <= 0.0:
			continue
		var land := ease(p, 0.35)
		var grow: float = l.scale * lerpf(2.0, 1.0, land)
		var centre := Vector2(l.x + l.w * 0.5, font_size * 0.65 + l.dy - font_size * 0.8 * (1.0 - land))
		draw_set_transform(centre, l.rot * land, Vector2(grow, grow))
		var fade := Color(1, 1, 1, p)
		var box := Rect2(-l.w * 0.5, -h * 0.5, l.w, h)
		var ink := UI.INK
		match l.kind:
			0:
				draw_rect(box, UI.INK * fade)
				ink = UI.PAPER
			1:
				draw_rect(box, UI.ACCENT * fade)
				ink = UI.PAPER
			2:
				draw_rect(box.grow(2.0), UI.INK * fade)
				draw_rect(box, UI.PAPER * fade)
			3:
				# No scrap at all: the bare letter.
				ink = UI.PAPER if on_dark else UI.INK
			4:
				draw_rect(box, UI.TEAL * fade)
				ink = UI.PAPER
			5:
				draw_rect(box, UI.GOLD * fade)
		var font: Font = l.font
		var base := Vector2(-l.w * 0.5 + l.pad, font.get_ascent(font_size) - font.get_height(font_size) * 0.5)
		if l.kind == 3 and on_dark:
			draw_string_outline(font, base, l.ch, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, maxi(font_size / 6, 4), UI.INK * fade)
		draw_string(font, base, l.ch, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, ink * fade)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
