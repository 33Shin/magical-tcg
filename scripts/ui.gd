class_name UI
## The look and, above all, the movement of the interface, in one place: the loud,
## slanted, never-still menus of stylish RPGs. Ink and paper, a vermilion accent, flat
## offset shadows, nothing square. Nothing just appears: things slam in from the side
## one after another, highlights sweep across, numbers pop, screens are cut with a wipe.
##
## Everything is drawn in code; the only files are the typefaces. A screen dresses
## itself from here (colours, typefaces, boxes, buttons) and calls the movements at the
## bottom (enter, slam, kick, swap, card_in); it only lays things out itself.

const INK := Color("1d2240")
const PAPER := Color("fff6e6")
const ACCENT := Color("e8432e")
const TEAL := Color("17a99c")
const GOLD := Color("e0a63a")
const SAKURA := Color("f48fb8")
const NIGHT := Color("2a2f5c")
## Quiet text on paper, and on ink.
const DIM := Color(0.114, 0.133, 0.251, 0.62)
const DIM_LIGHT := Color(1.0, 0.965, 0.902, 0.6)
## Something is wrong (on paper), something is right.
const BAD := Color("c2261a")
const GOOD := Color("0f8076")

const FONT_DIR := "res://art/ui/fonts/"

static var _fonts := {}


static func _font(file: String) -> Font:
	if not _fonts.has(file):
		var f := FontFile.new()
		if f.load_dynamic_font(DB.disk_path(FONT_DIR + file)) != OK:
			# The file is missing: the cards' typeface will do.
			_fonts[file] = CardFace.title_font()
		else:
			_fonts[file] = f
	return _fonts[file]


## Headings, buttons, numbers.
static func display() -> Font:
	return _font("DelaGothicOne-Regular.ttf")


## Short labels.
static func heavy() -> Font:
	return _font("ZenMaruGothic-Black.ttf")


## Sentences.
static func text() -> Font:
	return _font("ZenMaruGothic-Bold.ttf")


# ── boxes ────────────────────────────────────────────────────────────────────

## A leaning strip of one colour with a flat shadow.
static func slab(fill: Color, shadow := Color(0, 0, 0, 0), off := Vector2(3, 3), lean := 7.0, margin := Vector2(16, 6)) -> UIBox:
	var b := UIBox.new()
	b.shape = UIBox.SLAB
	b.fill = fill
	b.shadow = shadow
	b.shadow_off = off
	b.lean = lean
	b.content_margin_left = margin.x
	b.content_margin_right = margin.x
	b.content_margin_top = margin.y
	b.content_margin_bottom = margin.y
	return b


## A sheet of paper, cut a little crooked, with a sheet of each accent behind it.
static func paper(margin := 22.0) -> UIBox:
	var b := UIBox.new()
	b.shape = UIBox.PAPER
	b.fill = PAPER
	b.shadow = TEAL
	b.shadow_off = Vector2(10, 10)
	b.accent = ACCENT
	b.lean = 12.0
	b.set_content_margin_all(margin)
	b.content_margin_left = margin + 6.0
	return b


## The same sheet in ink, for windows over the table.
static func dark(margin := 18.0) -> UIBox:
	var b := UIBox.new()
	b.shape = UIBox.PAPER
	b.fill = Color(INK, 0.95)
	b.shadow = ACCENT
	b.shadow_off = Vector2(8, 8)
	b.lean = 10.0
	b.set_content_margin_all(margin)
	b.content_margin_left = margin + 6.0
	return b


static func panel(box: StyleBox) -> PanelContainer:
	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", box)
	return pc


# ── text ─────────────────────────────────────────────────────────────────────

static func label(parent: Node, txt: String, fsize: int, col := INK, font: Font = null) -> Label:
	var l := Label.new()
	l.text = txt
	l.add_theme_font_override("font", font if font != null else display())
	l.add_theme_font_size_override("font_size", fsize)
	l.add_theme_color_override("font_color", col)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if parent != null:
		parent.add_child(l)
	return l


## A paragraph: the reading typeface, wrapped.
static func para(parent: Node, txt: String, fsize: int, col := INK) -> Label:
	var l := label(parent, txt, fsize, col, text())
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


## A small caption on an ink strip with a gold edge.
static func kicker(parent: Node, txt: String, fsize := 15) -> Label:
	var l := label(parent, txt, fsize, PAPER, heavy())
	var sb := slab(INK, Color(0, 0, 0, 0), Vector2.ZERO, 5.0, Vector2(14, 3))
	sb.bar = GOLD
	sb.content_margin_left = 20.0
	l.add_theme_stylebox_override("normal", sb)
	l.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	return l


# ── controls ─────────────────────────────────────────────────────────────────

## A button. `kind` is "ink" (on paper), "primary" (the one that matters), "menu"
## (a line in a list on a dark window) or "chip" (a small switch on a dark window).
## `lit` is the colour of an "ink" button or a "chip" while it is held down or
## switched on. When the pointer arrives the highlight sweeps across from the left and
## the button kicks.
static func button(txt: String, fsize := 20, kind := "ink", lit := ACCENT) -> Button:
	var b := Button.new()
	b.text = txt
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_override("font", display())
	b.add_theme_font_size_override("font_size", fsize)
	dress(b, kind, lit)
	return b


static func dress(b: Button, kind := "ink", lit := ACCENT) -> void:
	var margin := Vector2(18, 5)
	var none := Color(0, 0, 0, 0)
	var boxes := {}
	var inks := {}
	match kind:
		"primary":
			margin = Vector2(26, 8)
			boxes = {
				"normal": slab(ACCENT, INK, Vector2(5, 5), 12.0, margin),
				"hover": slab(GOLD, INK, Vector2(5, 5), 12.0, margin),
				"pressed": slab(INK, ACCENT, Vector2(2, 2), 12.0, margin),
				"disabled": slab(Color(INK, 0.4), none, Vector2.ZERO, 12.0, margin),
			}
			boxes["hover"].under = ACCENT
			inks = {"font_color": PAPER, "font_hover_color": INK, "font_pressed_color": PAPER, "font_disabled_color": Color(PAPER, 0.5)}
		"menu":
			boxes = {
				"normal": slab(none, none, Vector2.ZERO, 8.0, margin),
				"hover": slab(PAPER, ACCENT, Vector2(5, 4), 8.0, margin),
				"pressed": slab(ACCENT, none, Vector2.ZERO, 8.0, margin),
				"disabled": slab(none, none, Vector2.ZERO, 8.0, margin),
			}
			inks = {"font_color": PAPER, "font_hover_color": INK, "font_pressed_color": PAPER, "font_disabled_color": Color(PAPER, 0.32)}
		"chip":
			margin = Vector2(14, 4)
			boxes = {
				"normal": slab(Color(PAPER, 0.13), none, Vector2.ZERO, 6.0, margin),
				"hover": slab(PAPER, none, Vector2.ZERO, 6.0, margin),
				"pressed": slab(lit, PAPER, Vector2(3, 3), 6.0, margin),
				"disabled": slab(Color(PAPER, 0.05), none, Vector2.ZERO, 6.0, margin),
			}
			boxes["hover"].under = Color(PAPER, 0.13)
			inks = {"font_color": PAPER, "font_hover_color": INK, "font_pressed_color": PAPER, "font_disabled_color": Color(PAPER, 0.3)}
		_:
			boxes = {
				"normal": slab(INK, ACCENT, Vector2(3, 3), 7.0, margin),
				"hover": slab(GOLD, INK, Vector2(3, 3), 7.0, margin),
				"pressed": slab(lit, INK, Vector2(3, 3), 7.0, margin),
				"disabled": slab(Color(INK, 0.38), none, Vector2.ZERO, 7.0, margin),
			}
			boxes["hover"].under = INK
			inks = {"font_color": PAPER, "font_hover_color": INK, "font_pressed_color": PAPER, "font_disabled_color": Color(PAPER, 0.55)}
	boxes["hover_pressed"] = boxes["pressed"]
	boxes["focus"] = StyleBoxEmpty.new()
	inks["font_hover_pressed_color"] = inks["font_pressed_color"]
	inks["font_focus_color"] = inks["font_color"]
	for st: String in boxes:
		b.add_theme_stylebox_override(st, boxes[st])
	for c: String in inks:
		b.add_theme_color_override(c, inks[c])
	sweep(b, boxes["hover"])


## When the pointer arrives on `b`, sweep `box` (its hover box) across from the left
## and give the button a kick.
static func sweep(b: BaseButton, box: UIBox) -> void:
	if b.has_meta("ui_sweep"):
		b.mouse_entered.disconnect(b.get_meta("ui_sweep"))
	var on_enter := func() -> void:
		if b.disabled:
			return
		box.reveal = 0.0
		b.create_tween().tween_property(box, "reveal", 1.0, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		kick(b, 1.05)
	b.set_meta("ui_sweep", on_enter)
	b.mouse_entered.connect(on_enter)


## A line to type on: ruled paper when on a sheet, ink when `on_dark`.
static func edit(placeholder: String, fsize: int, on_dark := false) -> LineEdit:
	var e := LineEdit.new()
	e.placeholder_text = placeholder
	e.add_theme_font_override("font", heavy())
	e.add_theme_font_size_override("font_size", fsize)
	var ink := PAPER if on_dark else INK
	e.add_theme_color_override("font_color", ink)
	e.add_theme_color_override("font_uneditable_color", ink)
	e.add_theme_color_override("font_placeholder_color", Color(ink, 0.5))
	e.add_theme_color_override("caret_color", ACCENT)
	e.add_theme_color_override("selection_color", Color(GOLD, 0.6))
	e.add_theme_color_override("clear_button_color", ink)
	for st: String in ["normal", "focus", "read_only"]:
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(ink, 0.0 if st == "read_only" else 0.1)
		sb.border_color = ACCENT if st == "focus" else ink
		sb.border_width_bottom = 0 if st == "read_only" else 3
		sb.set_content_margin_all(6)
		sb.content_margin_left = 10
		sb.content_margin_right = 10
		e.add_theme_stylebox_override(st, sb)
	return e


## Dress a drop-down list and the list it drops.
static func option(ob: OptionButton, fsize := 19) -> void:
	ob.focus_mode = Control.FOCUS_NONE
	ob.add_theme_font_override("font", heavy())
	ob.add_theme_font_size_override("font_size", fsize)
	dress(ob)
	ob.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	ob.fit_to_longest_item = false
	var pm := ob.get_popup()
	pm.add_theme_font_override("font", heavy())
	pm.add_theme_font_size_override("font_size", fsize)
	pm.add_theme_font_override("font_separator", heavy())
	pm.add_theme_font_size_override("font_separator_size", fsize - 4)
	pm.add_theme_color_override("font_color", PAPER)
	pm.add_theme_color_override("font_hover_color", PAPER)
	pm.add_theme_color_override("font_separator_color", GOLD)
	var bg := StyleBoxFlat.new()
	bg.bg_color = INK
	bg.border_color = ACCENT
	bg.border_width_left = 5
	bg.set_content_margin_all(6)
	pm.add_theme_stylebox_override("panel", bg)
	var hv := StyleBoxFlat.new()
	hv.bg_color = ACCENT
	pm.add_theme_stylebox_override("hover", hv)


## A list that scrolls up and down, with a bar that shows on paper and on ink alike.
static func scroll(parent: Node, on_dark := false) -> ScrollContainer:
	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var ink := PAPER if on_dark else INK
	var bar := sc.get_v_scroll_bar()
	for st: String in ["scroll", "grabber", "grabber_highlight", "grabber_pressed"]:
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(ink, 0.12) if st == "scroll" else (ACCENT if st != "grabber" else Color(ink, 0.7))
		sb.content_margin_left = 4
		sb.content_margin_right = 4
		bar.add_theme_stylebox_override(st, sb)
	if parent != null:
		parent.add_child(sc)
	return sc


# ── movement ─────────────────────────────────────────────────────────────────

## One tween per kind of movement on a control: starting a movement again stops the
## last one of its kind, so they never pile up or fight.
static func _tween(c: Control, kind: String) -> Tween:
	if c.has_meta(kind):
		var old: Tween = c.get_meta(kind)
		if old != null and old.is_valid():
			old.kill()
	var tw := c.create_tween()
	c.set_meta(kind, tw)
	return tw


## Slam a control in from `from` (an offset from where it belongs) with a bounce,
## after `delay`. The control must already be where it belongs: for something a
## container places, use enter().
static func slam(c: Control, from := Vector2(-90, 0), delay := 0.0) -> void:
	# Where it belongs is remembered while it moves, so slamming it again half way
	# does not take the half-way point for home.
	var home: Vector2 = c.get_meta("ui_home", c.position)
	c.set_meta("ui_home", home)
	c.position = home + from
	c.modulate.a = 0.0
	var tw := _tween(c, "ui_slam")
	if delay > 0.0:
		tw.tween_interval(delay)
	tw.tween_property(c, "modulate:a", 1.0, 0.1)
	tw.parallel().tween_property(c, "position", home, 0.34).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_callback(_settle.bind(c))


## The movement is over: forget where home was, and let the container that places the
## control (if one does) put it exactly there, in case things moved meanwhile.
static func _settle(c: Control) -> void:
	c.remove_meta("ui_home")
	if c.get_parent() is Container:
		(c.get_parent() as Container).queue_sort()


## slam() for something inside a container: hidden until the container has placed it,
## then slammed in. Give each of a row of things a little more `delay` than the last
## and they arrive one after another.
static func enter(c: Control, from := Vector2(-90, 0), delay := 0.0) -> void:
	c.modulate.a = 0.0
	if not c.is_inside_tree():
		await c.tree_entered
	for i in 2:
		await c.get_tree().process_frame
		if not is_instance_valid(c) or not c.is_inside_tree():
			return
	slam(c, from, delay)


## A card arriving: it grows into place from a little below.
static func card_in(c: Control, delay := 0.0) -> void:
	c.modulate.a = 0.0
	if not c.is_inside_tree():
		await c.tree_entered
	for i in 2:
		await c.get_tree().process_frame
		if not is_instance_valid(c) or not c.is_inside_tree():
			return
	c.pivot_offset = c.size * 0.5
	c.scale = Vector2(0.6, 0.6)
	var tw := _tween(c, "ui_kick")
	if delay > 0.0:
		tw.tween_interval(delay)
	tw.tween_property(c, "modulate:a", 1.0, 0.1)
	tw.parallel().tween_property(c, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## A jolt: the control jumps to `s` times its size and springs back. For something
## that was just chosen, or a number that just changed.
static func kick(c: Control, s := 1.12) -> void:
	c.pivot_offset = c.size * 0.5
	c.scale = Vector2(s, s)
	_tween(c, "ui_kick").tween_property(c, "scale", Vector2.ONE, 0.26).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## What a panel shows has changed: its contents flick in from the right.
static func swap(c: Control) -> void:
	if not c.is_inside_tree():
		return
	var home: Vector2 = c.get_meta("ui_home", c.position)
	c.set_meta("ui_home", home)
	c.position = home + Vector2(26, 0)
	c.modulate.a = 0.25
	var tw := _tween(c, "ui_slam")
	tw.tween_property(c, "modulate:a", 1.0, 0.18)
	tw.parallel().tween_property(c, "position", home, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_callback(_settle.bind(c))
