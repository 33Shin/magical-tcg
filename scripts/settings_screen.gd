class_name SettingsScreen
extends CanvasLayer
## The settings page: Display, Graphics, Audio, Gameplay and Controls, the chosen
## group's settings beside them, each with a line saying what it does. A change takes
## effect and is saved at once (see Settings). It is laid over the title screen, or over
## a battle (`in_game`), and says `closed` when the player goes back.
##
## It comes in two looks, painted pieces in art/ui/settings (made in ChatGPT; the sheets
## they were cut from, with tools/slice_ui.py, are in art/sheets/ui_settings, kept out of git):
##   card  a card-framed panel (panel.png) beside a navy column of tabs (column.png,
##         tab.png, tab_on.png), over the title painting
##   book  an open grimoire (book.jpg): bookmark ribbons (ribbon.png, ribbon_on.png) on
##         the left page, the settings on the right
## One button switches between them; the choice is the setting "ui/settings_style"
## (the book unless the card is chosen).
## Both use the same buttons, drop-downs, switches and sliders.

signal closed

const PAGES := ["Display", "Graphics", "Audio", "Gameplay", "Controls"] #i18n
const ABOUT := {
	"Display": "The window and how the picture is shown.", #i18n
	"Graphics": "How the table and the cards are drawn.", #i18n
	"Audio": "How loud the game is.", #i18n
	"Gameplay": "How a battle plays and what your cards look like.", #i18n
	"Controls": "The keys, the mouse and the controller.", #i18n
}
## What the mouse does: it cannot be changed.
const MOUSE := [
	["Left click", "Choose a card, a creature or a button"], #i18n
	["Drag", "Play a card from your hand; swipe through a list"], #i18n
	["Right click", "Look closely at a creature; cancel a choice"], #i18n
	["Double click", "Open a deck"], #i18n
	["Alt + Enter", "Fullscreen on and off"], #i18n
]
const ART := "settings/"
## The page is laid out on a stage of this size, in the middle of the screen.
const STAGE := Vector2(1600, 900)
## A drop-down's width; its height follows the picture (drop.png is about 8 : 1).
const CONTROL_W := 340.0
## Ink on parchment: the names of things, the lines under them, and a quieter brown.
const INK := Color(0.12, 0.14, 0.27)
const INK_SOFT := Color(0.34, 0.31, 0.3)
const BRONZE := Color(0.5, 0.32, 0.08)
const CREAM := Color(0.98, 0.94, 0.84)

## Laid over a battle: a dark sheet stands behind the page instead of the painting.
var in_game := false
## The group shown first.
var start_page := "Display"

var _root: Control
var _tabs := {}
var _rows: VBoxContainer
var _scroll: ScrollContainer
var _about: Label
var _heading: Label
var _page := "Display"
var _reset_btn: Button
var _reset_armed := false
## The key setting waiting for a key to be pressed ("" = none), and its button.
var _listening := ""
var _listen_btn: Button


func _ready() -> void:
	layer = 20
	_page = start_page if PAGES.has(start_page) else "Display"
	_build()


## Lay the page out in the look chosen, on the group shown.
func _build() -> void:
	if _root != null:
		_root.queue_free()
	_tabs = {}
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_root)
	if _style() == "book":
		_build_book()
	else:
		_build_card()
	_show(_page)


func _style() -> String:
	# `--settings-style=card|book` shows that look for this run, the saved one untouched.
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--settings-style="):
			return "card" if a.substr(17) == "card" else "book"
	return "card" if String(Settings.get_v("ui/settings_style")) == "card" else "book"


## The fixed-size stage in the middle of the screen that everything is placed on.
func _stage() -> Control:
	var st := Control.new()
	st.set_anchors_preset(Control.PRESET_CENTER)
	st.offset_left = -STAGE.x * 0.5
	st.offset_right = STAGE.x * 0.5
	st.offset_top = -STAGE.y * 0.5
	st.offset_bottom = STAGE.y * 0.5
	st.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(st)
	return st


## The room past the book picture's edges, seen on a screen that is not 16:9: the picture
## again beyond each edge, turned over there so that the two meet without a seam, sinking
## into `dark` within FADE of the edge.
func _beyond(st: Control, dark: Color) -> void:
	const FADE := 100.0
	for side: Vector2 in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
		var more := _pic(st, "book", side * STAGE, STAGE)
		more.flip_v = side.y != 0.0
		more.flip_h = side.x != 0.0
		var ramp := Gradient.new()
		var reach := FADE / absf(side.dot(STAGE))
		ramp.offsets = PackedFloat32Array([0.0, reach * 0.5, reach, 1.0])
		ramp.colors = PackedColorArray([Color(dark, 0.0), Color(dark, 0.7), dark, dark])
		var shade := GradientTexture2D.new()
		shade.gradient = ramp
		shade.width = 256
		shade.height = 256
		# From the edge shared with the picture, outwards.
		shade.fill_from = Vector2(0.5, 0.5) - side * 0.5
		shade.fill_to = Vector2(0.5, 0.5) + side * 0.5
		var veil := TextureRect.new()
		veil.texture = shade
		veil.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		veil.stretch_mode = TextureRect.STRETCH_SCALE
		veil.position = side * STAGE
		veil.size = STAGE
		veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
		st.add_child(veil)


## A picture placed at `at`, `size` big, stretched to fill it.
func _pic(parent: Control, pic_name: String, at: Vector2, size: Vector2) -> TextureRect:
	return UiKit.picture(parent, ART + pic_name, at, size)


# ── the card look ────────────────────────────────────────────────────────────

func _build_card() -> void:
	if in_game:
		var sheet := ColorRect.new()
		sheet.color = Color(0.015, 0.02, 0.05, 0.93)
		sheet.set_anchors_preset(Control.PRESET_FULL_RECT)
		sheet.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_root.add_child(sheet)
	else:
		UiKit.scene(_root, TitleScreen.pic, 0.6)
	var st := _stage()
	_back_button(st, Vector2(50, 24))
	var title := UiKit.label(st, tr("Settings"), 50, UiKit.GOLD)
	title.position = Vector2(214, 22)
	title.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.7))
	title.add_theme_constant_override("shadow_offset_y", 3)

	# The tabs, down a navy column.
	var col := Control.new()
	col.position = Vector2(50, 104)
	col.size = Vector2(300, 774)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	st.add_child(col)
	_pic(col, "column", Vector2.ZERO, col.size)
	var y := 30.0
	for p: String in PAGES:
		var b := _plate_button(tr(p), "tab", "tab_on", Vector2(254, 47), 23, CREAM, INK)
		b.position = Vector2(23, y)
		b.pressed.connect(func() -> void: _show(p))
		col.add_child(b)
		_tabs[p] = b
		y += 60.0
	_foot_buttons(col, Vector2(25, 646), 250.0)

	# The chosen group, in the card-framed panel: its name in the navy band at the top,
	# the settings on the parchment above the painted valley.
	var panel := Control.new()
	panel.position = Vector2(372, 84)
	panel.size = Vector2(1180, 800)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	st.add_child(panel)
	_pic(panel, "panel", Vector2.ZERO, panel.size)
	_heading = UiKit.label(panel, "", 24, Color(1.0, 0.9, 0.62))
	_heading.position = Vector2(64, 34)
	_heading.size = Vector2(300, 34)
	_heading.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_body(panel, Rect2(66, 92, 1048, 500))
	UiKit.appear(col, 0.0, 0.25)
	UiKit.appear(panel, 0.06, 0.3)


# ── the book look ────────────────────────────────────────────────────────────

func _build_book() -> void:
	var dark := ColorRect.new()
	dark.color = Color(0.035, 0.03, 0.06)
	dark.set_anchors_preset(Control.PRESET_FULL_RECT)
	dark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(dark)
	var st := _stage()
	# book.jpg is 16:9, as the stage is: the pages are where the picture has them.
	_pic(st, "book", Vector2.ZERO, STAGE)
	_beyond(st, dark.color)
	_back_button(st, Vector2(34, 22))
	var left := Control.new()
	left.position = Vector2(160, 124)
	left.size = Vector2(408, 632)
	left.mouse_filter = Control.MOUSE_FILTER_IGNORE
	st.add_child(left)
	var title := UiKit.label(left, tr("Settings"), 46, INK)
	title.position = Vector2(0, 26)
	title.size = Vector2(left.size.x, 60)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var rule := UiKit.divider(left, 260)
	rule.position = Vector2((left.size.x - 260) * 0.5, 92)
	rule.modulate = Color(0.55, 0.38, 0.12)
	# The bookmarks: ribbons laid across the left page, out past the edge of the book.
	var y := 132.0
	for p: String in PAGES:
		var b := _plate_button(tr(p), "ribbon", "ribbon_on", Vector2(330, 65), 23, CREAM, CREAM)
		b.position = Vector2(-62, y)
		b.set_meta("ui_overhang", 64.0)
		b.pressed.connect(func() -> void: _show(p))
		left.add_child(b)
		_tabs[p] = b
		y += 66.0
	_foot_buttons(left, Vector2(79, 520), 250.0)
	_pic(st, "ribbon_tail", Vector2(1362, 776), Vector2(42, 118))

	var right := Control.new()
	right.position = Vector2(600, 122)
	right.size = Vector2(850, 636)
	right.mouse_filter = Control.MOUSE_FILTER_IGNORE
	st.add_child(right)
	_heading = UiKit.label(right, "", 34, INK)
	_heading.position = Vector2(24, 22)
	_body(right, Rect2(24, 72, 810, 548))
	UiKit.appear(left, 0.0, 0.25)
	UiKit.appear(right, 0.06, 0.3)


# ── shared by both ───────────────────────────────────────────────────────────

## The line about the group and the list of its settings, in `area` of `parent`.
func _body(parent: Control, area: Rect2) -> void:
	var vb := VBoxContainer.new()
	vb.position = area.position
	vb.size = area.size
	vb.add_theme_constant_override("separation", 6)
	parent.add_child(vb)
	_about = UiKit.label(vb, "", 18, INK_SOFT, false)
	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vb.add_child(_scroll)
	_rows = VBoxContainer.new()
	_rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_rows.add_theme_constant_override("separation", 0)
	_scroll.add_child(_rows)


## Back, in the top left corner of the stage.
func _back_button(parent: Control, at: Vector2) -> void:
	var b := UiKit.painted_back(_close)
	b.position = at
	parent.add_child(b)


## The switch between the two looks and Restore defaults, one under the other.
func _foot_buttons(parent: Control, at: Vector2, w: float) -> void:
	var h := w / 5.7
	var other := "Book" if _style() == "card" else "Card"
	var look := _plate_button(tr("Style: %s") % (tr("Book") if other == "Book" else tr("Card")), "button", "", Vector2(w, h), 18, CREAM, CREAM)
	look.tooltip_text = tr("Show the settings as an open book") if other == "Book" else tr("Show the settings as a card-framed panel")
	look.position = at
	look.pressed.connect(func() -> void:
		Settings.set_v("ui/settings_style", other.to_lower())
		_build())
	parent.add_child(look)
	_reset_btn = _plate_button(tr("Restore defaults"), "button", "", Vector2(w, h), 18, CREAM, CREAM)
	_reset_btn.tooltip_text = tr("Put every setting back as it was when the game was new")
	_reset_btn.position = at + Vector2(0, h + 12)
	_reset_btn.set_meta("cue", "")
	_reset_btn.pressed.connect(_on_reset)
	parent.add_child(_reset_btn)


## A button drawn as a painted plate (`plate`, and `plate_on` while it is chosen, if
## given), `size` big, its words in `ink` (`ink_on` while chosen). It brightens under the
## mouse.
func _plate_button(text: String, plate: String, plate_on: String, size: Vector2, fsize: int, ink: Color, ink_on: Color) -> Button:
	return UiKit.plate_button(text, ART + plate, ART + plate_on if plate_on != "" else "", size, fsize, ink, ink_on)


func _close() -> void:
	Pad.listen = Callable()
	closed.emit()


func _on_reset() -> void:
	if not _reset_armed:
		_reset_armed = true
		_reset_btn.text = tr("Really? Press again")
		Sfx.play("ui_arm")
		return
	Sfx.play("settings_reset")
	Settings.restore_defaults()
	_build()


## Fill the settings side with `page`'s settings.
func _show(page: String, keep_scroll := false) -> void:
	_page = page
	_listening = ""
	Pad.listen = Callable()
	_reset_armed = false
	_reset_btn.text = tr("Restore defaults")
	for p: String in _tabs:
		_tabs[p].button_pressed = p == page
	var at := _scroll.scroll_vertical
	for c: Node in _rows.get_children():
		_rows.remove_child(c)
		c.queue_free()
	_heading.text = tr(page)
	_about.text = tr(ABOUT[page])
	match page:
		"Display":
			_page_display()
		"Graphics":
			_page_graphics()
		"Audio":
			_page_audio()
		"Gameplay":
			_page_gameplay()
		"Controls":
			_page_controls()
	if keep_scroll:
		_scroll.set_deferred("scroll_vertical", at)
	else:
		_scroll.scroll_vertical = 0
		var i := 0
		for r: Control in _rows.get_children():
			UiKit.appear(r, 0.025 * i, 0.18)
			i += 1


# ── the groups ───────────────────────────────────────────────────────────────

func _page_display() -> void:
	var langs: Array = [[tr("System language"), ""]]
	for l: Array in I18n.LANGS:
		langs.append([l[1], l[0]])
	var lang_pick := _choice("ui/language", langs)
	# Words composed here do not follow a change of language by themselves: the whole
	# page is laid out again, in the new language, on the same group.
	lang_pick.item_selected.connect(func(_i: int) -> void: _build.call_deferred())
	_row(tr("Language"), tr("The language of menus, buttons, messages and card text. Card names stay in English."), lang_pick)
	if Settings.fill_offered():
		_row(tr("Fill the screen"), tr("Off, the picture keeps its 16:9 shape, with black bars on a screen of another shape. On, it fills the whole screen."), _toggle("display/fill_screen"))
	var windowed := int(Settings.get_v("display/mode")) == 0
	_row(tr("Window mode"), tr("Borderless fullscreen switches to other programs quickly; exclusive fullscreen takes the whole screen for the game."),
		_choice("display/mode", [[tr("Windowed"), 0], [tr("Borderless fullscreen"), 1], [tr("Exclusive fullscreen"), 2]], true))
	var res: Array = []
	for r: String in Settings.resolutions():
		res.append([r.replace("x", " × "), r])
	var res_pick := _choice("display/resolution", res)
	_enable(res_pick, windowed)
	_row(tr("Resolution"), tr("The size of the window.") if windowed else tr("The size of the window. Fullscreen uses the whole screen."), res_pick)
	var screens: Array = []
	for i in DisplayServer.get_screen_count():
		var sz := DisplayServer.screen_get_size(i)
		screens.append([tr("Monitor %d  ·  %d × %d") % [i + 1, sz.x, sz.y], i])
	var scr_pick := _choice("display/screen", screens)
	_enable(scr_pick, screens.size() >= 2)
	_row(tr("Monitor"), tr("The screen the game is shown on."), scr_pick)
	_row(tr("Vertical sync"), tr("Matches the picture to the screen so it does not tear. Adaptive lets go of the screen's pace when the game falls behind it."),
		_choice("display/vsync", [[tr("Off"), 0], [tr("On"), 1], [tr("Adaptive"), 2]]))
	var caps: Array = []
	for f: int in Settings.FPS_LIMITS:
		caps.append([tr("No limit") if f == 0 else tr("%d FPS") % f, f])
	_row(tr("Frame rate limit"), tr("The most pictures drawn each second. A lower limit keeps the computer cooler and quieter."), _choice("display/max_fps", caps))
	_row(tr("Show frame rate"), tr("A small counter in the corner of the screen."), _toggle("display/show_fps"))


func _page_graphics() -> void:
	_row(tr("Anti-aliasing"), tr("Smooths the edges of the cards and the table. Higher is smoother and asks more of the computer."),
		_choice("graphics/msaa", [[tr("Off"), 0], ["2×", 1], ["4×", 2], ["8×", 3]]))
	_row(tr("Render scale"), tr("How finely the table is drawn. Lower it if the game runs slowly; words and menus stay sharp."), _slide("graphics/render_scale", 50, 100, 5, "%"))
	_row(tr("Battlefield light on cards"), tr("Off, cards show their printed colours. On, they take the colour of the battleground's light."), _toggle("display/cards_lit"))
	_row(tr("Screen shake"), tr("The table jolts when a heavy blow lands."), _toggle("graphics/shake"))


func _page_audio() -> void:
	_row(tr("Sound"), tr("Turns every sound on or off."), _toggle("audio/sound"))
	_row(tr("Master volume"), tr("How loud everything is."), _slide("audio/master", 0, 100, 5, "%", true))
	_row(tr("Sound effects"), tr("Cards, attacks and the table."), _slide("audio/sfx", 0, 100, 5, "%", true))
	_row(tr("Music"), tr("The title, the menus and every duel."), _slide("audio/music", 0, 100, 5, "%"))
	_row(tr("Mute in the background"), tr("Silent while another window is in front."), _toggle("audio/mute_unfocused"))


func _page_gameplay() -> void:
	_row(tr("Game speed"), tr("How fast a battle against the computer plays out. Online games always run at normal speed."),
		_choice("game/speed", [[tr("Normal"), 0], [tr("Fast  ·  1.5×"), 1], [tr("Very fast  ·  2×"), 2]]))
	# The card back, with a small picture of the one chosen.
	var hold := HBoxContainer.new()
	hold.add_theme_constant_override("separation", 12)
	var view := UiKit.icon(Card.load_back(String(Settings.get_v("cards/back"))), 0)
	view.custom_minimum_size = Vector2(46, 64)
	hold.add_child(view)
	var backs: Array = []
	for b: String in Card.back_ids():
		backs.append([Card.back_title(b), b])
	var pick := _choice("cards/back", backs, false, CONTROL_W - 58)
	pick.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	pick.item_selected.connect(func(i: int) -> void:
		view.texture = Card.load_back(pick.get_item_metadata(i))
		UiKit.pop(view, 1.2))
	hold.add_child(pick)
	_row(tr("Card back"), tr("The back of every card on the table."), hold)


func _page_controls() -> void:
	for k: Array in Settings.KEYS:
		var key: String = k[0]
		var b := _plate_button(Settings.key_name(int(Settings.get_v(key))), "button", "", Vector2(240, 42), 18, CREAM, CREAM)
		b.tooltip_text = tr("Press, then press the key to use")
		b.pressed.connect(func() -> void:
			if _listening != "":
				_show(_page, true)
				return
			_listening = key
			_listen_btn = b
			b.text = tr("Press a key ..."))
		_row(tr(k[1]), "", b)
	for m: Array in MOUSE:
		var l := UiKit.label(null, tr(m[0]), 19, BRONZE)
		l.custom_minimum_size.x = 240
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_row(tr(m[1]), "", l)
	# The controller: whether it is used, how fast it moves the pointer, its buttons
	# (named as on the controller connected), and what its sticks and D-pad do.
	_row(tr("Play with a controller"), tr("Any gamepad: Xbox, PlayStation, Switch and others. Turn it off if a controller moves the pointer by itself."),
		_toggle("pad/on"))
	_row(tr("Pointer speed"), tr("How fast the left stick moves the pointer."), _slide("pad/speed", 50, 200, 5, "%"))
	for k: Array in Settings.PAD_KEYS:
		var key := "pad/" + String(k[0])
		var b := _plate_button(Settings.pad_name(int(Settings.get_v(key))), "button", "", Vector2(240, 42), 18, CREAM, CREAM)
		b.tooltip_text = tr("Press, then press the controller button to use")
		b.pressed.connect(func() -> void:
			if _listening != "":
				_show(_page, true)
				return
			_listening = key
			_listen_btn = b
			b.text = tr("Press a button ...")
			Pad.listen = _bind_pad.bind(key))
		_row(tr(k[1]), "", b)
	for m: Array in Settings.PAD_FIXED:
		var l := UiKit.label(null, tr(m[0]), 19, BRONZE)
		l.custom_minimum_size.x = 240
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_row(tr(m[1]), "", l)


## The controller button pressed for `key`: it does that now. A button another action
## already uses changes places with it.
func _bind_pad(button: int, key: String) -> void:
	if _listening != key:
		return
	var old := int(Settings.get_v(key))
	for k: Array in Settings.PAD_KEYS:
		var other := "pad/" + String(k[0])
		if other != key and int(Settings.get_v(other)) == button:
			Settings.set_v(other, old)
	Settings.set_v(key, button)
	Sfx.play("key_bound")
	_show(_page, true)


# ── the pieces ───────────────────────────────────────────────────────────────

## One setting: its name and what it does on the left, the control on the right, and a
## faint gold rule under it.
func _row(title: String, about: String, control: Control) -> void:
	var pc := PanelContainer.new()
	var line := StyleBoxFlat.new()
	line.bg_color = Color(0, 0, 0, 0)
	line.border_color = Color(0.62, 0.45, 0.16, 0.28)
	line.border_width_bottom = 1
	line.content_margin_top = 11
	line.content_margin_bottom = 11
	line.content_margin_right = 8
	pc.add_theme_stylebox_override("panel", line)
	_rows.add_child(pc)
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 24)
	pc.add_child(hb)
	var words := VBoxContainer.new()
	words.add_theme_constant_override("separation", 1)
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hb.add_child(words)
	# It wraps, so a long name (German) cannot widen the page past the book's edge.
	var name_lbl := UiKit.label(words, title, 22, INK)
	name_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if about != "":
		var a := UiKit.label(words, about, 15, INK_SOFT, false)
		a.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var side := HBoxContainer.new()
	side.custom_minimum_size.x = CONTROL_W
	side.alignment = BoxContainer.ALIGNMENT_END
	side.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hb.add_child(side)
	side.add_child(control)


## A drop-down for `key`, drawn on the parchment field: `items` are [words, value].
## `redraw` fills the page again after a change, for a setting that others on the page
## depend on.
func _choice(key: String, items: Array, redraw := false, w := CONTROL_W) -> OptionButton:
	var p := UiKit.painted_picker(w)
	var now: Variant = Settings.get_v(key)
	for it: Array in items:
		p.add_item(it[0])
		p.set_item_metadata(p.item_count - 1, it[1])
		if it[1] == now:
			p.select(p.item_count - 1)
	p.item_selected.connect(func(i: int) -> void:
		Settings.set_v(key, p.get_item_metadata(i))
		if redraw:
			_show.call_deferred(_page, true))
	return p


func _enable(p: OptionButton, on: bool) -> void:
	p.disabled = not on
	p.modulate = Color.WHITE if on else Color(1, 1, 1, 0.5)
	p.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if on else Control.CURSOR_ARROW


## An on/off switch for `key`: the gold switch with its knob on the right is on, the
## navy one with its knob on the left is off.
func _toggle(key: String) -> Button:
	var size := Vector2(94, 35)
	var b := Button.new()
	b.toggle_mode = true
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.custom_minimum_size = size
	b.tooltip_text = tr("On or off")
	var empty := StyleBoxEmpty.new()
	for st: String in ["normal", "hover", "pressed", "hover_pressed", "disabled", "focus"]:
		b.add_theme_stylebox_override(st, empty)
	var off := _pic(b, "toggle_off", Vector2.ZERO, size)
	var on := _pic(b, "toggle_on", Vector2.ZERO, size)
	var now := bool(Settings.get_v(key))
	b.set_pressed_no_signal(now)
	on.modulate.a = 1.0 if now else 0.0
	off.modulate.a = 0.0 if now else 1.0
	b.toggled.connect(func(yes: bool) -> void:
		Sfx.play("ui_toggle_on" if yes else "ui_toggle_off")
		Settings.set_v(key, yes)
		UiKit.tween(on, "modulate:a", 1.0 if yes else 0.0, 0.14)
		UiKit.tween(off, "modulate:a", 0.0 if yes else 1.0, 0.14))
	b.mouse_entered.connect(func() -> void:
		Sfx.play("ui_hover")
		UiKit.tween(b, "modulate", Color(1.1, 1.08, 1.02), 0.12))
	b.mouse_exited.connect(func() -> void: UiKit.tween(b, "modulate", Color.WHITE, 0.2))
	return b


## A slider for `key` with its value in a small parchment box beside it. The groove,
## its gold filling and the knob are pictures; an unseen HSlider over them takes the
## mouse. `sound` plays a tap when it is let go, so the new loudness can be heard.
func _slide(key: String, from: float, to: float, step: float, unit: String, sound := false) -> Control:
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 14)
	hb.custom_minimum_size.x = CONTROL_W
	var track_w := CONTROL_W - 84.0
	var holder := Control.new()
	holder.custom_minimum_size = Vector2(track_w, 30)
	holder.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hb.add_child(holder)
	var groove_h := 15.0
	var gy := (30.0 - groove_h) * 0.5
	_pic(holder, "track", Vector2(0, gy), Vector2(track_w, groove_h))
	var clip := Control.new()
	clip.clip_contents = true
	clip.position = Vector2(0, gy)
	clip.size = Vector2(0, groove_h)
	clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(clip)
	_pic(clip, "track_fill", Vector2.ZERO, Vector2(track_w, groove_h))
	var knob := _pic(holder, "knob", Vector2.ZERO, Vector2(30, 30))
	var s := HSlider.new()
	s.min_value = from
	s.max_value = to
	s.step = step
	s.focus_mode = Control.FOCUS_NONE
	s.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	s.set_anchors_preset(Control.PRESET_FULL_RECT)
	var none := StyleBoxEmpty.new()
	none.content_margin_top = 15
	none.content_margin_bottom = 15
	for st: String in ["slider", "grabber_area", "grabber_area_highlight"]:
		s.add_theme_stylebox_override(st, none)
	var blank := ImageTexture.create_from_image(Image.create(30, 30, false, Image.FORMAT_RGBA8))
	for ic: String in ["grabber", "grabber_highlight", "grabber_disabled"]:
		s.add_theme_icon_override(ic, blank)
	holder.add_child(s)
	var box := Control.new()
	box.custom_minimum_size = Vector2(70, 32)
	box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hb.add_child(box)
	_pic(box, "value_box", Vector2.ZERO, Vector2(70, 32))
	var v := UiKit.label(box, "", 17, INK)
	v.size = Vector2(70, 32)
	v.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var place := func(x: float) -> void:
		var f := (x - from) / maxf(to - from, 0.001)
		clip.size.x = 8.0 + (track_w - 16.0) * f
		knob.position.x = (track_w - 30.0) * f
		v.text = "%d%s" % [int(x), unit]
	s.value = float(Settings.get_v(key))
	place.call(s.value)
	s.value_changed.connect(func(x: float) -> void:
		Sfx.play("ui_slider")
		place.call(x)
		Settings.set_v(key, int(x)))
	s.mouse_entered.connect(func() -> void: UiKit.tween(knob, "modulate", Color(1.15, 1.12, 1.05), 0.12))
	s.mouse_exited.connect(func() -> void: UiKit.tween(knob, "modulate", Color.WHITE, 0.2))
	if sound:
		s.drag_ended.connect(func(_changed: bool) -> void: Sfx.play("volume_test"))
	return hb


## While a key setting is waiting, the next key pressed becomes its key. A key another
## setting already uses changes places with it. Otherwise the menu key goes back.
func _input(event: InputEvent) -> void:
	if not (event is InputEventKey and event.pressed and not event.echo):
		return
	if _listening.begins_with("pad/"):
		# Waiting for a controller button: the menu key stops waiting.
		get_viewport().set_input_as_handled()
		if Settings.pressed(event, "menu"):
			_show(_page, true)
		return
	if _listening != "":
		get_viewport().set_input_as_handled()
		var code: int = event.keycode
		if code in [KEY_SHIFT, KEY_CTRL, KEY_ALT, KEY_META]:
			return
		var old := int(Settings.get_v(_listening))
		for k: Array in Settings.KEYS:
			if k[0] != _listening and int(Settings.get_v(k[0])) == code:
				Settings.set_v(k[0], old)
		Settings.set_v(_listening, code)
		Sfx.play("key_bound")
		_show(_page, true)
	elif Settings.pressed(event, "menu"):
		get_viewport().set_input_as_handled()
		_close()
