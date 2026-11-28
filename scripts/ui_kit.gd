class_name UiKit
extends RefCounted
## The look the menu screens share (deck selection and the deck editor): the painted
## background, gold-trimmed panels and buttons, icons, and the large card that follows
## the mouse. The pictures are in art/ui and are read as plain files, like all art.

const DIR := "res://art/ui"
const GOLD := Color(1.0, 0.85, 0.5)
const INK := Color(0.88, 0.9, 0.96)
const DIM := Color(0.62, 0.66, 0.76)
const BAD := Color(1.0, 0.5, 0.42)
const GOOD := Color(0.6, 0.95, 0.65)
## The dark blue the panels are painted in, for things drawn to sit on them.
const NAVY := Color(0.045, 0.06, 0.11)
## Size of the large card shown beside the one under the mouse.
const PREVIEW := Vector2(330, 462)

static var _tex := {}
static var _art := {}


## A picture from art/ui, scaled to `width` pixels wide (0 = as painted). Null without one.
static func tex(name: String, width := 0) -> Texture2D:
	var key := "%s %d" % [name, width]
	if not _tex.has(key):
		var t: Texture2D = null
		var gp := DB.disk_path("%s/%s.png" % [DIR, name])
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
		_art[d.name] = CardFace.load_art(d)
	return _art[d.name]


static func flat(bg: Color, border := Color(0, 0, 0, 0), radius := 8, width := 0, margin := 8) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.set_corner_radius_all(radius)
	sb.set_border_width_all(width)
	sb.border_color = border
	sb.set_content_margin_all(margin)
	return sb


## A stretchable box cut from one of the painted pieces: its corners keep their size.
static func _slice(name: String, width: int, side: int, top: int, pad_x: int, pad_y: int, mod := Color.WHITE) -> StyleBox:
	var t := tex(name, width)
	if t == null:
		return flat(NAVY.lightened(0.05), GOLD.darkened(0.3), 10, 2, pad_x)
	var sb := StyleBoxTexture.new()
	sb.texture = t
	sb.texture_margin_left = side
	sb.texture_margin_right = side
	sb.texture_margin_top = top
	sb.texture_margin_bottom = top
	sb.content_margin_left = pad_x
	sb.content_margin_right = pad_x
	sb.content_margin_top = pad_y
	sb.content_margin_bottom = pad_y
	sb.modulate_color = mod
	return sb


## The gold-cornered panel.
static func panel_style(pad := 20) -> StyleBox:
	return _slice("panel", 566, 36, 36, pad, pad)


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


## Make a one-line label's text smaller, down to `least`, until it is no wider than `width`.
static func fit(l: Label, fsize: int, least: int, width: float) -> void:
	var font := l.get_theme_font("font")
	while fsize > least and font.get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize).x > width:
		fsize -= 1
	l.add_theme_font_size_override("font_size", fsize)


## A button. `gold` is the one main action of a screen; the rest are dark with a gold
## rim. A `toggle` button turns gold while it is held down.
static func button(text: String, fsize := 19, gold := false, toggle := false) -> Button:
	var b := Button.new()
	b.text = text
	b.toggle_mode = toggle
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size.y = 46
	b.add_theme_font_override("font", CardFace.title_font())
	b.add_theme_font_size_override("font_size", fsize)
	b.add_theme_constant_override("icon_max_width", 24)
	b.add_theme_constant_override("h_separation", 8)
	var dark_ink := Color(0.22, 0.11, 0.02)
	var lit := "button_gold" if gold else "button_dark"
	var held := "button_gold" if gold or toggle else "button_dark"
	b.add_theme_stylebox_override("normal", _slice(lit, 316, 24, 22, 16, 8))
	b.add_theme_stylebox_override("hover", _slice(lit, 316, 24, 22, 16, 8, Color(1.25, 1.25, 1.25)))
	b.add_theme_stylebox_override("pressed", _slice(held, 316, 24, 22, 16, 8, Color(0.85, 0.85, 0.85) if not toggle else Color.WHITE))
	b.add_theme_stylebox_override("hover_pressed", _slice(held, 316, 24, 22, 16, 8, Color(1.15, 1.15, 1.15)))
	b.add_theme_stylebox_override("disabled", _slice("button_dark", 316, 24, 22, 16, 8, Color(0.55, 0.55, 0.6, 0.75)))
	b.add_theme_color_override("font_color", dark_ink if gold else GOLD)
	b.add_theme_color_override("font_hover_color", dark_ink if gold else Color(1.0, 0.95, 0.78))
	b.add_theme_color_override("font_pressed_color", dark_ink if gold or toggle else GOLD)
	b.add_theme_color_override("font_hover_pressed_color", dark_ink if gold or toggle else GOLD)
	b.add_theme_color_override("font_disabled_color", Color(0.42, 0.44, 0.5))
	return b


## A small square toggle that shows only a picture, for the filter rows.
static func icon_toggle(icon: Texture2D, tip: String, px := 30) -> Button:
	var b := button("", 16, false, true)
	b.icon = icon
	b.tooltip_text = tip
	b.custom_minimum_size = Vector2(46, 46)
	b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.add_theme_constant_override("icon_max_width", px)
	for st: String in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
		var sb: StyleBox = b.get_theme_stylebox(st).duplicate()
		sb.content_margin_left = 6
		sb.content_margin_right = 6
		b.add_theme_stylebox_override(st, sb)
	return b


static func edit(placeholder: String, fsize: int, title := true) -> LineEdit:
	var e := LineEdit.new()
	e.placeholder_text = placeholder
	e.add_theme_font_override("font", CardFace.title_font() if title else CardFace.text_font())
	e.add_theme_font_size_override("font_size", fsize)
	e.add_theme_color_override("font_color", INK)
	e.add_theme_color_override("font_uneditable_color", GOLD)
	e.add_theme_color_override("font_placeholder_color", DIM.darkened(0.25))
	e.add_theme_stylebox_override("normal", flat(Color(0.02, 0.03, 0.06, 0.85), GOLD.darkened(0.55), 8, 1, 8))
	e.add_theme_stylebox_override("focus", flat(Color(0.02, 0.03, 0.06, 0.92), GOLD, 8, 1, 8))
	e.add_theme_stylebox_override("read_only", flat(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 8, 0, 8))
	return e


## A drop-down list in the screens' colours.
static func picker(fsize := 19) -> OptionButton:
	var p := OptionButton.new()
	p.focus_mode = Control.FOCUS_NONE
	p.custom_minimum_size.y = 42
	p.add_theme_font_override("font", CardFace.title_font())
	p.add_theme_font_size_override("font_size", fsize)
	p.add_theme_color_override("font_color", INK)
	p.add_theme_color_override("font_hover_color", GOLD)
	p.add_theme_stylebox_override("normal", flat(Color(0.02, 0.03, 0.06, 0.85), GOLD.darkened(0.55), 8, 1, 10))
	p.add_theme_stylebox_override("hover", flat(Color(0.05, 0.07, 0.12, 0.9), GOLD.darkened(0.2), 8, 1, 10))
	p.add_theme_stylebox_override("pressed", flat(Color(0.05, 0.07, 0.12, 0.9), GOLD, 8, 1, 10))
	var pop := p.get_popup()
	pop.add_theme_font_override("font", CardFace.title_font())
	pop.add_theme_font_size_override("font_size", fsize)
	pop.add_theme_stylebox_override("panel", flat(Color(0.03, 0.04, 0.08, 0.98), GOLD.darkened(0.4), 8, 1, 6))
	pop.add_theme_stylebox_override("hover", flat(GOLD.darkened(0.55), Color(0, 0, 0, 0), 6, 0, 4))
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


## The ornamental line under a heading.
static func divider(parent: Node, width := 0.0) -> TextureRect:
	var tr := TextureRect.new()
	tr.texture = tex("divider", 534)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_SCALE if width == 0.0 else TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.custom_minimum_size = Vector2(width, 18)
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(tr)
	return tr


## The painted hall behind a screen, dimmed by `shade` so panels and cards stand out.
static func background(root: Control, shade := 0.3) -> void:
	var under := ColorRect.new()
	under.color = Color(0.02, 0.025, 0.05)
	under.set_anchors_preset(Control.PRESET_FULL_RECT)
	under.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(under)
	var tr := TextureRect.new()
	tr.texture = tex("decks_bg")
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	tr.set_anchors_preset(Control.PRESET_FULL_RECT)
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(tr)
	var dim := ColorRect.new()
	dim.color = Color(0.01, 0.015, 0.035, shade)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(dim)


## The large card that appears beside whatever the mouse is over. Add it last, so it is
## drawn over everything.
static func make_preview(root: Control) -> TextureRect:
	var tr := TextureRect.new()
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.size = PREVIEW
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tr.visible = false
	tr.z_index = 20
	root.add_child(tr)
	return tr


## Show `face` beside `near`: on its right where there is room, otherwise on its left.
static func show_preview(pv: TextureRect, face: Texture2D, near: Control) -> void:
	if face == null:
		pv.visible = false
		return
	var view := pv.get_viewport_rect().size
	var r := near.get_global_rect()
	var x := r.end.x + 14.0
	if x + PREVIEW.x > view.x - 8.0:
		x = r.position.x - PREVIEW.x - 14.0
	pv.texture = face
	pv.position = Vector2(clampf(x, 8.0, view.x - PREVIEW.x - 8.0), clampf(r.get_center().y - PREVIEW.y * 0.5, 8.0, view.y - PREVIEW.y - 8.0))
	pv.visible = true
