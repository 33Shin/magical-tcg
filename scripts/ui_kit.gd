class_name UiKit
extends RefCounted
## The look the menu screens share (deck selection and the deck editor), and how it
## moves: glass panels, buttons and boxes drawn by shaders/ui_box.gdshader, the drifting
## background, the large card that follows the mouse, and the small animations (things
## that pop, rise, fade and shake). Only the background and the icons are pictures: they
## are in art/ui and are read as plain files, like all art. The icons are white shapes
## (tools/make_ui.py draws them) and take whatever colour they are given.

const DIR := "res://art/ui"
const GOLD := Color(1.0, 0.85, 0.5)
const INK := Color(0.88, 0.9, 0.96)
const DIM := Color(0.62, 0.66, 0.76)
const BAD := Color(1.0, 0.5, 0.42)
const GOOD := Color(0.6, 0.95, 0.65)
## The dark blue of the panels, for things drawn to sit on them.
const NAVY := Color(0.045, 0.06, 0.11)
## Size of the large card shown beside the one under the mouse.
const PREVIEW := Vector2(330, 462)
## Room kept around a box for its glow, in pixels.
const PAD := 12.0

static var _tex := {}
static var _art := {}
static var _shader: Shader


## The small picture in front of a menu item, by name: "elem:<element>" is that
## element's Aether crystal, "coin:heads" and "coin:tails" a side of the coin, and any
## other name the white icon art/ui/icon_<name>.png. Null for "" or a name with no picture.
static func item_icon(name: String) -> Texture2D:
	if name == "":
		return null
	if name.begins_with("elem:"):
		return CardFace.energy_icon(name.substr(5), 52)
	if name.begins_with("coin:"):
		var key := "coin " + name
		if not _tex.has(key):
			var t: Texture2D = null
			var gp := DB.disk_path("res://art/coin/%s.png" % name.substr(5))
			if FileAccess.file_exists(gp):
				var img := Image.load_from_file(gp)
				if img != null:
					img.resize(52, maxi(roundi(52.0 * img.get_height() / img.get_width()), 1), Image.INTERPOLATE_LANCZOS)
					t = ImageTexture.create_from_image(img)
			_tex[key] = t
		return _tex[key]
	return tex("icon_" + name)


## A picture from art/ui (name.png, or name.jpg for a painting with no see-through parts),
## scaled to `width` pixels wide (0 = as painted). Null without one.
static func tex(name: String, width := 0) -> Texture2D:
	var key := "%s %d" % [name, width]
	if not _tex.has(key):
		var t: Texture2D = null
		var gp := DB.disk_path("%s/%s.png" % [DIR, name])
		if not FileAccess.file_exists(gp):
			gp = DB.disk_path("%s/%s.jpg" % [DIR, name])
		if FileAccess.file_exists(gp):
			var img := Image.load_from_file(gp)
			if img != null:
				if width > 0:
					img.resize(width, maxi(roundi(float(width) * img.get_height() / img.get_width()), 1), Image.INTERPOLATE_LANCZOS)
				img.generate_mipmaps()
				t = ImageTexture.create_from_image(img)
		_tex[key] = t
	return _tex[key]


## A card's own picture (not its whole face), kept after the first read.
static func art(d: Dictionary) -> Texture2D:
	if d.is_empty():
		return null
	if not _art.has(d.name):
		_art[d.id] = CardFace.load_art(d)
	return _art[d.id]


static func flat(bg: Color, border := Color(0, 0, 0, 0), radius := 8, width := 0, margin := 8) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.set_corner_radius_all(radius)
	sb.set_border_width_all(width)
	sb.border_color = border
	sb.set_content_margin_all(margin)
	sb.anti_aliasing_size = 0.8
	return sb


# ── boxes ────────────────────────────────────────────────────────────────────

## A rounded box drawn by the shader, with `look` as its settings (see ui_box.gdshader).
## It does not take the mouse. Put it in a plain Control, or lay it over one with
## fill(); it keeps the shader told of its size.
static func box(look := {}) -> ColorRect:
	if _shader == null:
		_shader = load("res://shaders/ui_box.gdshader")
	var r := ColorRect.new()
	r.color = Color.WHITE
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m := ShaderMaterial.new()
	m.shader = _shader
	r.material = m
	# Everything glide() may change needs a value to start from.
	paint(r, {"top": Color(0.12, 0.15, 0.24), "bottom": Color(0.07, 0.09, 0.15), "rim": Color(1, 1, 1, 0.18), "glow": Color(0, 0, 0, 0), "shade": Color(0, 0, 0, 0),
		"lit": 0.0, "dull": 0.0, "spin": 0.0, "chase": 0.0, "sheen": 0.0, "glow_r": 8.0, "rim_w": 1.5, "tex_zoom": 1.0, "tex_shift": Vector2.ZERO})
	paint(r, look)
	var sync := func() -> void: m.set_shader_parameter("size", r.size)
	r.resized.connect(sync)
	r.ready.connect(sync)
	sync.call()
	return r


## Change a box's settings at once. A picture given as "tex" is cropped to cover the box.
static func paint(r: ColorRect, look: Dictionary) -> void:
	var m: ShaderMaterial = r.material
	for k: String in look:
		m.set_shader_parameter(k, look[k])
		if k == "tex" and look[k] != null:
			var t: Texture2D = look[k]
			m.set_shader_parameter("use_tex", true)
			m.set_shader_parameter("tex_aspect", float(t.get_width()) / maxf(t.get_height(), 1.0))


## Change a box's settings over `dur` seconds. A change still under way to the same
## setting is dropped.
static func glide(r: ColorRect, look: Dictionary, dur := 0.16) -> void:
	if not r.is_inside_tree():
		paint(r, look)
		return
	for k: String in look:
		var key := "tw_" + k
		if r.has_meta(key) and is_instance_valid(r.get_meta(key)):
			(r.get_meta(key) as Tween).kill()
		var tw := r.create_tween()
		tw.tween_property(r.material, "shader_parameter/" + k, look[k], dur).set_trans(Tween.TRANS_SINE)
		r.set_meta(key, tw)


## Lay `c` over the whole of `parent`, `grow` pixels larger on every side.
static func fill(parent: Control, c: Control, grow := 0.0, behind := false) -> void:
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.offset_left = -grow
	c.offset_top = -grow
	c.offset_right = grow
	c.offset_bottom = grow
	c.show_behind_parent = behind
	parent.add_child(c)


# ── motion ───────────────────────────────────────────────────────────────────

## Keep `c` turning and growing about its middle.
static func centre(c: Control) -> void:
	c.pivot_offset = c.size * 0.5
	if not c.has_meta("centred"):
		c.set_meta("centred", true)
		c.resized.connect(func() -> void: c.pivot_offset = c.size * 0.5)


## One change of `prop` at a time: a new one takes over from the one under way.
static func tween(c: Node, prop: String, to: Variant, dur := 0.16, trans := Tween.TRANS_SINE, easing := Tween.EASE_OUT, delay := 0.0) -> Tween:
	var key := "tw_" + prop.replace(":", "_")
	if c.has_meta(key) and is_instance_valid(c.get_meta(key)):
		(c.get_meta(key) as Tween).kill()
	var tw := c.create_tween()
	tw.tween_property(c, prop, to, dur).set_trans(trans).set_ease(easing).set_delay(delay)
	c.set_meta(key, tw)
	return tw


## Do `what` now if `c` is on screen, or as soon as it is.
static func _when_in(c: Node, what: Callable) -> void:
	if c.is_inside_tree():
		what.call()
	else:
		c.ready.connect(what, CONNECT_ONE_SHOT)


## Swell to `from` times its size and spring back: something just changed here.
static func pop(c: Control, from := 1.25, dur := 0.3) -> void:
	_when_in(c, func() -> void:
		centre(c)
		c.scale = Vector2.ONE * from
		tween(c, "scale", Vector2.ONE, dur, Tween.TRANS_BACK))


## Fade in after `delay` seconds.
static func appear(c: CanvasItem, delay := 0.0, dur := 0.25) -> void:
	c.modulate.a = 0.0
	_when_in(c, func() -> void: tween(c, "modulate:a", 1.0, dur, Tween.TRANS_SINE, Tween.EASE_OUT, delay))


## Fade in while rising `dy` pixels into place, after `delay` seconds. Only for
## something a container does not place: a container would put it straight back.
static func rise(c: Control, delay := 0.0, dy := 22.0, dur := 0.34) -> void:
	c.modulate.a = 0.0
	_when_in(c, func() -> void:
		var home := c.position
		c.position = home + Vector2(0, dy)
		centre(c)
		c.scale = Vector2.ONE * 0.92
		var tw := c.create_tween().set_parallel()
		tw.tween_property(c, "position", home, dur).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT).set_delay(delay)
		tw.tween_property(c, "modulate:a", 1.0, dur * 0.8).set_delay(delay)
		tw.tween_property(c, "scale", Vector2.ONE, dur).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_delay(delay))


## A quick shake from side to side: that cannot be done.
static func shake(c: Control) -> void:
	if not c.is_inside_tree() or (c.has_meta("tw_shake") and is_instance_valid(c.get_meta("tw_shake")) and (c.get_meta("tw_shake") as Tween).is_running()):
		return
	Sfx.play("ui_error")
	var home := c.position.x
	var tw := c.create_tween()
	for dx: float in [8.0, -7.0, 5.0, -3.0, 0.0]:
		tw.tween_property(c, "position:x", home + dx, 0.05)
	c.set_meta("tw_shake", tw)


# ── pieces ───────────────────────────────────────────────────────────────────

## The glass panel: dark, see-through, with a thin light edge and a soft shadow.
static func panel_style(pad := 20) -> StyleBox:
	var sb := flat(Color(0.04, 0.055, 0.105, 0.86), Color(0.72, 0.82, 1.0, 0.17), 18, 1, pad)
	sb.shadow_color = Color(0, 0, 0, 0.45)
	sb.shadow_size = 22
	sb.shadow_offset = Vector2(0, 6)
	return sb


static func panel(parent: Node, width := 0.0, grow := false, pad := 20) -> VBoxContainer:
	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", panel_style(pad))
	pc.custom_minimum_size.x = width
	if grow:
		pc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(pc)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	pc.add_child(vb)
	return vb


static func label(parent: Node, text: String, fsize: int, col: Color, title := true) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", CardFace.title_font() if title else CardFace.text_font())
	l.add_theme_font_size_override("font_size", fsize)
	l.add_theme_color_override("font_color", col)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if parent != null:
		parent.add_child(l)
	return l


## The box one line of `text` actually inks at `fsize`, accents and marks above and below
## included, relative to its baseline's left end (y negative above the baseline). The
## font's line box (ascent + descent) is taller than most words and shorter than some:
## Vietnamese and Thai stack marks past it.
static func ink_rect(font: Font, text: String, fsize: int) -> Rect2:
	var ts := TextServerManager.get_primary_interface()
	var line := TextLine.new()
	line.add_string(text, font, fsize)
	var x := 0.0
	var box := Rect2()
	var any := false
	for gl: Dictionary in ts.shaped_text_get_glyphs(line.get_rid()):
		var rid: RID = gl.get("font_rid", RID())
		var idx: int = gl.get("index", 0)
		if rid.is_valid() and idx != 0:
			var sz := Vector2i(int(gl.get("font_size", fsize)), 0)
			var off: Vector2 = ts.font_get_glyph_offset(rid, sz, idx)
			var gs: Vector2 = ts.font_get_glyph_size(rid, sz, idx)
			if gs.x > 0.0 and gs.y > 0.0:
				var r := Rect2(Vector2(x, 0) + gl.get("offset", Vector2.ZERO) + off, gs)
				box = r if not any else box.merge(r)
				any = true
		x += float(gl.get("advance", 0.0)) * int(gl.get("repeat", 1))
	return box if any else Rect2(0, -fsize * 0.7, x, fsize * 0.7)


## Make a one-line label's text smaller, down to `least`, until it is no wider than `width`.
static func fit(l: Label, fsize: int, least: int, width: float) -> void:
	var font := l.get_theme_font("font")
	while fsize > least and font.get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize).x > width:
		fsize -= 1
	l.add_theme_font_size_override("font_size", fsize)


## How a button is drawn: the screen's one main action in gold, a toggle that is on in
## dim gold, anything else in dark glass.
const LOOK_GOLD := {"top": Color(1.0, 0.83, 0.42), "bottom": Color(0.93, 0.56, 0.17), "rim": Color(1.0, 0.97, 0.85, 0.75), "glow": Color(1.0, 0.68, 0.22, 0.42), "sheen": 1.0}
const LOOK_ON := {"top": Color(0.50, 0.38, 0.15, 0.96), "bottom": Color(0.30, 0.21, 0.07, 0.96), "rim": Color(1.0, 0.85, 0.5, 0.95), "glow": Color(1.0, 0.75, 0.3, 0.3), "sheen": 0.0}
const LOOK_DARK := {"top": Color(0.14, 0.17, 0.28, 0.9), "bottom": Color(0.075, 0.095, 0.165, 0.9), "rim": Color(0.72, 0.82, 1.0, 0.24), "glow": Color(0.0, 0.0, 0.0, 0.3), "sheen": 0.0}


## A button. `gold` is the one main action of a screen; the rest are dark glass. A
## `toggle` button turns gold while it is on. It brightens and grows a little under the
## mouse and gives when pressed. Use enable() rather than `disabled`, so it looks it.
static func button(text: String, fsize := 19, gold := false, toggle := false) -> Button:
	var b := Button.new()
	b.text = text
	b.toggle_mode = toggle
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size.y = 46
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.add_theme_font_override("font", CardFace.title_font())
	b.add_theme_font_size_override("font_size", fsize)
	b.add_theme_constant_override("icon_max_width", 22)
	b.add_theme_constant_override("h_separation", 8)
	var space := StyleBoxEmpty.new()
	space.content_margin_left = 18
	space.content_margin_right = 18
	space.content_margin_top = 8
	space.content_margin_bottom = 8
	for st: String in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
		b.add_theme_stylebox_override(st, space)
	var dark_ink := Color(0.24, 0.12, 0.02)
	var on_ink := Color(1.0, 0.93, 0.72)
	b.add_theme_color_override("font_color", dark_ink if gold else INK)
	b.add_theme_color_override("font_hover_color", dark_ink if gold else Color.WHITE)
	b.add_theme_color_override("font_pressed_color", dark_ink if gold else (on_ink if toggle else INK))
	b.add_theme_color_override("font_hover_pressed_color", dark_ink if gold else (on_ink if toggle else Color.WHITE))
	# Greyed: on a dulled gold button (light grey) the words go dark to stay readable.
	var off_ink := Color(0.17, 0.18, 0.22) if gold else Color(0.45, 0.48, 0.56)
	b.add_theme_color_override("font_disabled_color", off_ink)
	b.add_theme_color_override("icon_disabled_color", off_ink)
	var look: Dictionary = (LOOK_GOLD if gold else LOOK_DARK).duplicate()
	look.merge({"pad": PAD, "radius": 12.0, "glow_r": 9.0, "sheen_at": randf()})
	var bg := box(look)
	fill(b, bg, PAD, true)
	b.set_meta("bg", bg)
	centre(b)
	sound(b)
	b.mouse_entered.connect(func() -> void:
		if not b.disabled:
			glide(bg, {"lit": 1.0})
			tween(b, "scale", Vector2.ONE * 1.035, 0.14, Tween.TRANS_BACK))
	b.mouse_exited.connect(func() -> void:
		glide(bg, {"lit": 0.0}, 0.22)
		tween(b, "scale", Vector2.ONE, 0.2))
	b.button_down.connect(func() -> void: tween(b, "scale", Vector2.ONE * 0.95, 0.07))
	b.button_up.connect(func() -> void: tween(b, "scale", Vector2.ONE * (1.035 if b.is_hovered() else 1.0), 0.22, Tween.TRANS_BACK))
	if toggle:
		b.toggled.connect(func(on: bool) -> void: glide(bg, LOOK_ON if on else LOOK_DARK, 0.18))
	return b


## The menu sounds of a button: a soft tick under the mouse, and on a press the cue in
## its "cue" meta (ui_click, or ui_toggle_on / ui_toggle_off for a toggle). Set the meta
## to "" where the press plays a sound of its own, or to another cue (ui_back, ui_tab).
## Only a press by the player sounds: a toggle set from code emits `toggled`, not `pressed`.
static func sound(b: BaseButton, cue := "ui_click") -> void:
	if not b.has_meta("cue"):
		b.set_meta("cue", cue)
	b.mouse_entered.connect(func() -> void:
		if not b.disabled:
			Sfx.play("ui_hover"))
	b.pressed.connect(func() -> void:
		var c := String(b.get_meta("cue", ""))
		if c == "ui_click" and b.toggle_mode:
			c = "ui_toggle_on" if b.button_pressed else "ui_toggle_off"
		if c != "":
			Sfx.play(c))


## The sounds of a drop-down: a tick under the mouse, one as its list opens, one as an
## item is chosen from it.
static func drop_sound(p: OptionButton) -> void:
	p.mouse_entered.connect(func() -> void:
		if not p.disabled:
			Sfx.play("ui_hover"))
	p.pressed.connect(func() -> void: Sfx.play("ui_dropdown"))
	p.get_popup().id_pressed.connect(func(_id: int) -> void: Sfx.play("ui_select"))


## The Back button every screen that can be left has, in its top left corner: an arrow
## and "Back". Put it first in the screen's top row.
static func back_button(on_press: Callable, tip := "") -> Button:
	var b := button(I18n.t("Back"), 21)
	b.icon = tex("icon_back")
	b.tooltip_text = tip if tip != "" else I18n.t("Go back")
	b.custom_minimum_size = Vector2(138, 50)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.add_theme_color_override("icon_normal_color", INK)
	b.add_theme_color_override("icon_hover_color", Color.WHITE)
	b.add_theme_color_override("icon_pressed_color", Color.WHITE)
	b.set_meta("cue", "ui_back")
	b.pressed.connect(on_press)
	return b


## A painted picture from art/ui (`path` without its extension), placed at `at` in
## `parent` and stretched to `size`.
static func picture(parent: Control, path: String, at: Vector2, size: Vector2) -> TextureRect:
	var tr := TextureRect.new()
	tr.texture = tex(path)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_SCALE
	tr.position = at
	tr.size = size
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if parent != null:
		parent.add_child(tr)
	return tr


## A button drawn as a painted plate from art/ui (`plate`, and `plate_on` while it is
## chosen, if given: then it is a toggle), `size` big, its words in `ink` (`ink_on`
## while chosen). It brightens under the mouse.
static func plate_button(text: String, plate: String, plate_on: String, size: Vector2, fsize: int, ink: Color, ink_on: Color) -> Button:
	var b := Button.new()
	b.text = text
	b.toggle_mode = plate_on != ""
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.size = size
	b.custom_minimum_size = size
	b.add_theme_font_override("font", CardFace.title_font())
	b.add_theme_font_size_override("font_size", fsize)
	for k: String in ["font_color", "font_hover_color", "font_disabled_color"]:
		b.add_theme_color_override(k, ink)
	for k: String in ["font_pressed_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(k, ink_on)
	var empty := StyleBoxEmpty.new()
	for st: String in ["normal", "hover", "pressed", "hover_pressed", "disabled", "focus"]:
		b.add_theme_stylebox_override(st, empty)
	# The plates are drawn behind the button's words.
	var bg := picture(b, plate, Vector2.ZERO, size)
	bg.show_behind_parent = true
	b.resized.connect(func() -> void: bg.size = b.size)
	if plate_on != "":
		var on := picture(b, plate_on, Vector2.ZERO, size)
		on.show_behind_parent = true
		on.visible = false
		b.resized.connect(func() -> void: on.size = b.size)
		b.toggled.connect(func(now: bool) -> void:
			on.visible = now
			bg.visible = not now)
	sound(b, "ui_tab" if plate_on != "" else "ui_click")
	b.mouse_entered.connect(func() -> void:
		if not b.disabled:
			tween(b, "modulate", Color(1.12, 1.1, 1.04), 0.12))
	b.mouse_exited.connect(func() -> void: tween(b, "modulate", Color.WHITE, 0.2))
	return b


## A drop-down drawn on the parchment field (settings/drop.png, about 8 : 1, which
## draws its own arrow), `w` wide, with a cream list.
static func painted_picker(w: float, fsize := 18) -> OptionButton:
	var ink := Color(0.12, 0.14, 0.27)
	var p := OptionButton.new()
	p.focus_mode = Control.FOCUS_NONE
	p.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	p.custom_minimum_size = Vector2(w, roundf(w / 8.05))
	p.add_theme_font_override("font", CardFace.title_font())
	p.add_theme_font_size_override("font_size", fsize)
	for k: String in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_disabled_color"]:
		p.add_theme_color_override(k, ink)
	p.add_theme_icon_override("arrow", ImageTexture.new())
	var field := StyleBoxTexture.new()
	field.texture = tex("settings/drop", 700)
	field.content_margin_left = 18
	field.content_margin_right = 40
	for st: String in ["normal", "hover", "pressed", "disabled", "focus"]:
		p.add_theme_stylebox_override(st, field)
	var pop_up := p.get_popup()
	pop_up.transparent_bg = true
	pop_up.add_theme_font_override("font", CardFace.title_font())
	pop_up.add_theme_font_size_override("font_size", fsize)
	pop_up.add_theme_color_override("font_color", ink)
	pop_up.add_theme_color_override("font_hover_color", Color(0.3, 0.16, 0.02))
	pop_up.add_theme_stylebox_override("panel", flat(Color(0.97, 0.93, 0.83, 0.99), Color(0.78, 0.58, 0.2), 10, 2, 6))
	pop_up.add_theme_stylebox_override("hover", flat(Color(0.93, 0.76, 0.38, 0.45), Color(0, 0, 0, 0), 6, 0, 4))
	drop_sound(p)
	p.mouse_entered.connect(func() -> void:
		if not p.disabled:
			tween(p, "modulate", Color(1.06, 1.05, 1.0), 0.12))
	p.mouse_exited.connect(func() -> void:
		if not p.disabled:
			tween(p, "modulate", Color.WHITE, 0.2))
	return p


## The painted Back button (the navy plate with an arrow) for the screens built from
## painted pieces; the top left corner of the screen is where it goes.
static func painted_back(on_press: Callable, tip := "") -> Button:
	var cream := Color(0.98, 0.94, 0.84)
	var b := plate_button(I18n.t("Back"), "settings/button", "", Vector2(150, 48), 21, cream, cream)
	b.icon = tex("icon_back")
	b.add_theme_constant_override("icon_max_width", 22)
	b.add_theme_constant_override("h_separation", 8)
	for k: String in ["icon_normal_color", "icon_hover_color", "icon_pressed_color"]:
		b.add_theme_color_override(k, cream)
	var room := StyleBoxEmpty.new()
	room.content_margin_left = 18
	room.content_margin_right = 18
	for st: String in ["normal", "hover", "pressed", "hover_pressed", "disabled", "focus"]:
		b.add_theme_stylebox_override(st, room)
	b.tooltip_text = tip if tip != "" else I18n.t("Go back")
	b.set_meta("cue", "ui_back")
	b.pressed.connect(on_press)
	return b


## Let a button be pressed or not, and show which.
const DIM_A := 1.0


static func enable(b: Button, on: bool) -> void:
	b.disabled = not on
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if on else Control.CURSOR_ARROW
	var bg: ColorRect = b.get_meta("bg")
	glide(bg, {"dull": 0.0 if on else 1.0}, 0.2)
	# Dulled but still solid: a see-through one lets what lies under it (the table's
	# gilt edge) show through its words.
	if bg.is_inside_tree():
		tween(bg, "modulate:a", 1.0 if on else DIM_A, 0.2)
	else:
		bg.modulate.a = 1.0 if on else DIM_A


## A small square toggle that shows only a picture, for the filter rows.
static func icon_toggle(icon_tex: Texture2D, tip: String, px := 28) -> Button:
	var b := button("", 16, false, true)
	b.icon = icon_tex
	b.tooltip_text = tip
	b.custom_minimum_size = Vector2(46, 46)
	b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.add_theme_constant_override("icon_max_width", px)
	var space := StyleBoxEmpty.new()
	space.set_content_margin_all(6)
	for st: String in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
		b.add_theme_stylebox_override(st, space)
	return b


static func edit(placeholder: String, fsize: int, title := true) -> LineEdit:
	var e := LineEdit.new()
	e.placeholder_text = placeholder
	e.add_theme_font_override("font", CardFace.title_font() if title else CardFace.text_font())
	e.add_theme_font_size_override("font_size", fsize)
	e.add_theme_color_override("font_color", INK)
	e.add_theme_color_override("font_uneditable_color", GOLD)
	e.add_theme_color_override("font_placeholder_color", DIM.darkened(0.25))
	e.add_theme_stylebox_override("normal", flat(Color(0.02, 0.03, 0.06, 0.7), Color(0.72, 0.82, 1.0, 0.2), 10, 1, 10))
	e.add_theme_stylebox_override("focus", flat(Color(0.02, 0.03, 0.06, 0.9), GOLD, 10, 1, 10))
	e.add_theme_stylebox_override("read_only", flat(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 10, 0, 10))
	e.text_changed.connect(func(_t: String) -> void: Sfx.play("ui_type"))
	return e


## A drop-down list in the screens' colours.
static func picker(fsize := 19) -> OptionButton:
	var p := OptionButton.new()
	p.focus_mode = Control.FOCUS_NONE
	p.custom_minimum_size.y = 42
	p.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	p.add_theme_font_override("font", CardFace.title_font())
	p.add_theme_font_size_override("font_size", fsize)
	p.add_theme_color_override("font_color", INK)
	p.add_theme_color_override("font_hover_color", Color.WHITE)
	p.add_theme_stylebox_override("normal", flat(Color(0.02, 0.03, 0.06, 0.7), Color(0.72, 0.82, 1.0, 0.2), 10, 1, 12))
	p.add_theme_stylebox_override("hover", flat(Color(0.07, 0.09, 0.16, 0.9), Color(0.8, 0.88, 1.0, 0.5), 10, 1, 12))
	p.add_theme_stylebox_override("pressed", flat(Color(0.07, 0.09, 0.16, 0.9), GOLD, 10, 1, 12))
	var pop_up := p.get_popup()
	pop_up.transparent_bg = true
	pop_up.add_theme_font_override("font", CardFace.title_font())
	pop_up.add_theme_font_size_override("font_size", fsize)
	pop_up.add_theme_stylebox_override("panel", flat(Color(0.035, 0.045, 0.09, 0.98), Color(0.72, 0.82, 1.0, 0.3), 10, 1, 6))
	pop_up.add_theme_stylebox_override("hover", flat(Color(1.0, 0.85, 0.5, 0.2), Color(0, 0, 0, 0), 6, 0, 4))
	drop_sound(p)
	return p


static func icon(t: Texture2D, px: float) -> TextureRect:
	var tr := TextureRect.new()
	tr.texture = t
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.custom_minimum_size = Vector2(px, px)
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return tr


## A picture that fills `size`, cropped at the edges, in a box that cuts it off.
static func cover(t: Texture2D, at: Vector2, size: Vector2) -> Control:
	var clip := Control.new()
	clip.position = at
	clip.size = size
	clip.custom_minimum_size = size
	clip.clip_contents = true
	clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tr := TextureRect.new()
	tr.texture = t
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	tr.set_anchors_preset(Control.PRESET_FULL_RECT)
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip.add_child(tr)
	return clip


## A soft fade from `a` to `b`, left to right or top to bottom.
static func fade(a: Color, b: Color, down := false) -> TextureRect:
	var g := Gradient.new()
	g.set_color(0, a)
	g.set_color(1, b)
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.width = 64
	gt.height = 64
	gt.fill_to = Vector2(0, 1) if down else Vector2(1, 0)
	var tr := TextureRect.new()
	tr.texture = gt
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_SCALE
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return tr


## The thin line of light under a heading, fading out at both ends.
static func divider(parent: Node, width := 0.0) -> TextureRect:
	var g := Gradient.new()
	g.set_color(0, Color(1.0, 0.85, 0.5, 0.0))
	g.set_color(1, Color(1.0, 0.85, 0.5, 0.0))
	g.add_point(0.5, Color(1.0, 0.88, 0.6, 0.6))
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.width = 256
	gt.height = 4
	var tr := TextureRect.new()
	tr.texture = gt
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_SCALE
	tr.custom_minimum_size = Vector2(width, 2)
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(tr)
	return tr


static func _soft_dot() -> Texture2D:
	var g := Gradient.new()
	g.set_color(0, Color(1, 1, 1, 1))
	g.set_color(1, Color(1, 1, 1, 0))
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.5)
	gt.fill_to = Vector2(1.0, 0.5)
	gt.width = 32
	gt.height = 32
	return gt


## The painted hall behind a screen, dimmed by `shade` so panels and cards stand out. It
## drifts slowly, motes of light float up through it, and its edges are darkened.
static func background(root: Control, shade := 0.3) -> void:
	var under := ColorRect.new()
	under.color = Color(0.02, 0.025, 0.05)
	under.set_anchors_preset(Control.PRESET_FULL_RECT)
	under.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(under)
	var clip := Control.new()
	clip.set_anchors_preset(Control.PRESET_FULL_RECT)
	clip.clip_contents = true
	clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(clip)
	var hall := TextureRect.new()
	hall.texture = tex("decks_bg")
	hall.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	hall.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	hall.set_anchors_preset(Control.PRESET_FULL_RECT)
	hall.mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip.add_child(hall)
	# The drift goes by the clock, so both screens are at the same point of it at the
	# same moment and going from one to the other does not make the hall jump.
	centre(hall)
	var drift := Drift.new()
	drift.hall = hall
	hall.add_child(drift)
	var dim := ColorRect.new()
	dim.color = Color(0.01, 0.015, 0.035, shade)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(dim)
	var motes := CPUParticles2D.new()
	motes.texture = _soft_dot()
	motes.amount = 46
	motes.lifetime = 11.0
	motes.preprocess = 11.0
	motes.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	motes.direction = Vector2(0.25, -1)
	motes.spread = 35.0
	motes.gravity = Vector2.ZERO
	motes.initial_velocity_min = 8.0
	motes.initial_velocity_max = 26.0
	motes.scale_amount_min = 0.12
	motes.scale_amount_max = 0.5
	var ramp := Gradient.new()
	ramp.set_color(0, Color(1.0, 0.86, 0.55, 0.0))
	ramp.set_color(1, Color(0.6, 0.75, 1.0, 0.0))
	ramp.add_point(0.25, Color(1.0, 0.88, 0.6, 0.55))
	ramp.add_point(0.7, Color(0.75, 0.85, 1.0, 0.4))
	motes.color_ramp = ramp
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	motes.material = add
	root.add_child(motes)
	var place := func() -> void:
		motes.position = root.size * 0.5
		motes.emission_rect_extents = root.size * 0.5
	root.resized.connect(place)
	place.call()
	# Darker towards the edges.
	var vg := Gradient.new()
	vg.set_color(0, Color(0, 0, 0, 0))
	vg.set_color(1, Color(0.0, 0.005, 0.02, 0.7))
	var vt := GradientTexture2D.new()
	vt.gradient = vg
	vt.fill = GradientTexture2D.FILL_RADIAL
	vt.fill_from = Vector2(0.5, 0.5)
	vt.fill_to = Vector2(1.1, 1.0)
	var edge := TextureRect.new()
	edge.texture = vt
	edge.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	edge.stretch_mode = TextureRect.STRETCH_SCALE
	edge.set_anchors_preset(Control.PRESET_FULL_RECT)
	edge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(edge)


## A painted picture from art/ui behind a screen, still, darkened by `shade`. `side`
## darkens its left edge further, fading out towards the middle, for a menu to stand on.
static func scene(root: Control, pic: String, shade := 0.0, side := 0.0) -> void:
	var under := ColorRect.new()
	under.color = Color(0.02, 0.03, 0.08)
	under.set_anchors_preset(Control.PRESET_FULL_RECT)
	under.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(under)
	var view := TextureRect.new()
	view.texture = tex(pic)
	view.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	view.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	view.set_anchors_preset(Control.PRESET_FULL_RECT)
	view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(view)
	if shade > 0.0:
		var dim := ColorRect.new()
		dim.color = Color(0.015, 0.025, 0.07, shade)
		dim.set_anchors_preset(Control.PRESET_FULL_RECT)
		dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
		root.add_child(dim)
	if side > 0.0:
		var edge := fade(Color(0.01, 0.02, 0.07, side), Color(0.01, 0.02, 0.07, 0.0))
		edge.set_anchors_preset(Control.PRESET_FULL_RECT)
		edge.anchor_right = 0.55
		root.add_child(edge)


## A dim sheet over a screen with a window in the middle of it: returns the sheet and
## the column the window's contents go in. A click on the sheet calls `on_miss`.
static func window(root: Control, width: float, on_miss := Callable()) -> Array:
	var sheet := Control.new()
	sheet.set_anchors_preset(Control.PRESET_FULL_RECT)
	sheet.mouse_filter = Control.MOUSE_FILTER_STOP
	root.add_child(sheet)
	var dim := ColorRect.new()
	dim.color = Color(0.0, 0.01, 0.04, 0.62)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sheet.add_child(dim)
	if on_miss.is_valid():
		sheet.gui_input.connect(func(e: InputEvent) -> void:
			if e is InputEventMouseButton and e.pressed:
				on_miss.call())
	var mid := CenterContainer.new()
	mid.set_anchors_preset(Control.PRESET_FULL_RECT)
	mid.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sheet.add_child(mid)
	var vb := panel(mid, width, false, 30)
	vb.add_theme_constant_override("separation", 14)
	(vb.get_parent() as Control).mouse_filter = Control.MOUSE_FILTER_STOP
	Sfx.play("ui_popup")
	appear(dim, 0.0, 0.15)
	appear(vb.get_parent(), 0.0, 0.15)
	pop(vb.get_parent(), 0.94, 0.22)
	return [sheet, vb]


## A switch: a button that reads On or Off, gold while it is on.
static func switch(on: bool) -> Button:
	var b := button(I18n.t("On") if on else I18n.t("Off"), 18, false, true)
	b.custom_minimum_size = Vector2(120, 42)
	b.set_pressed_no_signal(on)
	if on:
		paint(b.get_meta("bg"), LOOK_ON)
	b.toggled.connect(func(now: bool) -> void: b.text = I18n.t("On") if now else I18n.t("Off"))
	return b


static func _disc(px: int, col: Color) -> ImageTexture:
	var img := Image.create(px, px, false, Image.FORMAT_RGBA8)
	var mid := (px - 1) * 0.5
	for y in px:
		for x in px:
			var d := Vector2(x - mid, y - mid).length()
			var c := col
			c.a *= clampf(mid - d, 0.0, 1.0)
			img.set_pixel(x, y, c)
	return ImageTexture.create_from_image(img)


## A slider in the screens' colours: a dark groove, gold up to the knob.
static func slider(from: float, to: float, step: float) -> HSlider:
	var s := HSlider.new()
	s.min_value = from
	s.max_value = to
	s.step = step
	s.focus_mode = Control.FOCUS_NONE
	s.custom_minimum_size = Vector2(200, 30)
	s.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var groove := flat(Color(0.02, 0.03, 0.06, 0.8), Color(0.72, 0.82, 1.0, 0.2), 4, 1, 0)
	groove.content_margin_top = 4
	groove.content_margin_bottom = 4
	var filled := flat(Color(0.96, 0.7, 0.28), Color(1.0, 0.9, 0.6, 0.6), 4, 1, 0)
	filled.content_margin_top = 4
	filled.content_margin_bottom = 4
	s.add_theme_stylebox_override("slider", groove)
	s.add_theme_stylebox_override("grabber_area", filled)
	s.add_theme_stylebox_override("grabber_area_highlight", filled)
	if not _tex.has("knob"):
		_tex["knob"] = _disc(22, Color(1.0, 0.93, 0.74))
		_tex["knob_lit"] = _disc(26, Color.WHITE)
	s.add_theme_icon_override("grabber", _tex["knob"])
	s.add_theme_icon_override("grabber_highlight", _tex["knob_lit"])
	s.add_theme_icon_override("grabber_disabled", _tex["knob"])
	return s


## Moves the background picture a little, all the time.
class Drift extends Node:
	var hall: TextureRect

	func _process(_dt: float) -> void:
		var t := Time.get_ticks_msec() / 1000.0
		hall.scale = Vector2.ONE * (1.07 + 0.03 * sin(t * 0.11))
		hall.position = Vector2(sin(t * 0.07) * 18.0, cos(t * 0.09) * 10.0)


## The large card that appears beside whatever the mouse is over. Add it last, so it is
## drawn over everything.
static func make_preview(root: Control) -> TextureRect:
	var tr := TextureRect.new()
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.size = PREVIEW
	tr.pivot_offset = PREVIEW * 0.5
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tr.visible = false
	tr.z_index = 20
	root.add_child(tr)
	return tr


## Show `face` beside `near`: on its right where there is room, otherwise on its left.
## It fades and swells in when it appears or changes card.
static func show_preview(pv: TextureRect, face: Texture2D, near: Control) -> void:
	if face == null:
		pv.visible = false
		return
	var view := pv.get_viewport_rect().size
	var r := near.get_global_rect()
	var x := r.end.x + 14.0
	if x + PREVIEW.x > view.x - 8.0:
		x = r.position.x - PREVIEW.x - 14.0
	var fresh := not pv.visible or pv.texture != face
	pv.texture = face
	pv.position = Vector2(clampf(x, 8.0, view.x - PREVIEW.x - 8.0), clampf(r.get_center().y - PREVIEW.y * 0.5, 8.0, view.y - PREVIEW.y - 8.0))
	pv.visible = true
	if fresh:
		pv.modulate.a = 0.0
		pv.scale = Vector2.ONE * 0.93
		tween(pv, "modulate:a", 1.0, 0.12)
		tween(pv, "scale", Vector2.ONE, 0.2, Tween.TRANS_BACK)
