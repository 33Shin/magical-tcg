class_name Hud
extends CanvasLayer
## 2D overlay: life badges, energy, phase text, the main action button, turn banner,
## hover preview and the damage vignette.

signal main_pressed
## A button in the creature action menu was pressed.
signal action_chosen(id: String)
## A card in a selectable browser window was clicked.
signal card_picked(i: int)
## The Confirm button of the Prize window was pressed.
signal prize_pressed
## Surrender was confirmed in the settings window.
signal surrender_pressed

## Where the player's settings are kept between runs.
const SETTINGS_FILE := "user://settings.cfg"

var settings_btn: Button
var settings: PanelContainer
var _sound_btn: Button
var _fullscreen_btn: Button
var _surrender_btn: Button
var _surrender_armed := false
var _settings_shade: ColorRect

var badge: Array[Panel] = []
var life_lbl: Array[Label] = []
var btn: Button
var phase_lbl: Label
var energy_lbl: Label
var banner_lbl: Label
var _banner: Control
var _banner_bands: Array[Panel] = []
var _btn_tw: Tween
var _hint_tw: Tween
var hint_lbl: Label
var _tip: PanelContainer
var _tip_lbl: Label
var preview: TextureRect
var vignette: ColorRect
var _banner_tw: Tween
var _preview_tw: Tween
var _preview_hp: Label
var _preview_hp_cover: ColorRect
var _preview_dmg: Label
var _preview_note: Label
var root: Control
var menu: PanelContainer
var browser: PanelContainer
var browser_items: Array = []
var browser_pick := false
## A window that asks for a choice can be put away off the right edge of the screen to
## look at the table; a tab on that edge brings it back. True while it is put away.
var tucked := false
var _tuck_tab: Button
var _tuck_x := 0.0
## The card picker that was put away, kept here while a viewer (a discard pile, a
## creature) is open in its place.
var _stash: PanelContainer
var _stash_items: Array = []
var prize_ui: Control
var prize_sub: Label
var prize_btn: Button


func _ready() -> void:
	root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	vignette = ColorRect.new()
	vignette.set_anchors_preset(Control.PRESET_FULL_RECT)
	vignette.color = Color(0.9, 0.05, 0.05, 0.0)
	vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(vignette)

	for i in 2:
		var p := Panel.new()
		p.size = Vector2(92, 92)
		p.pivot_offset = p.size * 0.5
		var s := StyleBoxFlat.new()
		s.bg_color = Color(0.07, 0.08, 0.12, 0.95)
		s.set_corner_radius_all(46)
		s.set_border_width_all(4)
		s.border_color = Color(0.35, 0.8, 1.0) if i == 0 else Color(1.0, 0.45, 0.35)
		s.shadow_color = Color(0, 0, 0, 0.6)
		s.shadow_size = 10
		p.add_theme_stylebox_override("panel", s)
		p.mouse_filter = Control.MOUSE_FILTER_IGNORE
		# Life totals are not used by the current rules (Prize cards track the score).
		p.visible = false
		root.add_child(p)
		var l := Label.new()
		l.set_anchors_preset(Control.PRESET_FULL_RECT)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		l.add_theme_font_override("font", CardFace.title_font())
		l.add_theme_font_size_override("font_size", 42)
		l.text = "20"
		p.add_child(l)
		badge.append(p)
		life_lbl.append(l)

	energy_lbl = _mk_label(root, 26, Color(0.6, 0.9, 1.0))
	energy_lbl.size = Vector2(220, 40)

	btn = Button.new()
	btn.text = "End Turn"
	btn.custom_minimum_size = Vector2(230, 66)
	btn.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	btn.position = Vector2(-270, -128)
	btn.size = Vector2(230, 66)
	btn.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	btn.grow_vertical = Control.GROW_DIRECTION_BEGIN
	btn.add_theme_font_override("font", UI.display())
	btn.add_theme_font_size_override("font_size", 25)
	btn.focus_mode = Control.FOCUS_NONE
	UI.dress(btn, "primary")
	# Nothing here sits square: the button and the strip above it lean back a little.
	btn.pivot_offset = btn.size * 0.5
	btn.rotation = deg_to_rad(-3.0)
	btn.pressed.connect(func() -> void: main_pressed.emit())
	root.add_child(btn)
	_build_settings()

	# The phase, on an ink strip with a gold edge.
	phase_lbl = UI.kicker(root, "", 19)
	phase_lbl.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	phase_lbl.position = Vector2(-270, -292)
	phase_lbl.size = Vector2(230, 36)
	phase_lbl.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	phase_lbl.grow_vertical = Control.GROW_DIRECTION_BEGIN
	phase_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	phase_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	phase_lbl.pivot_offset = phase_lbl.size * 0.5
	phase_lbl.rotation = deg_to_rad(-3.0)
	phase_lbl.visible = false

	hint_lbl = _mk_label(root, 20, UI.PAPER)
	hint_lbl.position = Vector2(20, 14)
	hint_lbl.size = Vector2(1500, 30)

	preview = TextureRect.new()
	preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	preview.set_anchors_preset(Control.PRESET_CENTER_LEFT)
	preview.position = Vector2(150, -250)
	preview.size = Vector2(350, 490)
	preview.modulate.a = 0.0
	preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(preview)

	# The banner: two slanted bands that sweep right across the screen, one chasing
	# the other, and the words slamming in on top.
	_banner = Control.new()
	_banner.set_anchors_preset(Control.PRESET_FULL_RECT)
	_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_banner.rotation = deg_to_rad(-5.0)
	_banner.modulate.a = 0.0
	root.add_child(_banner)
	for i in 2:
		# The accent's band first, a little down and to the right of the ink's.
		var off := 1.0 - i
		var band := Panel.new()
		band.add_theme_stylebox_override("panel", UI.slab(UI.ACCENT if i == 0 else UI.INK, Color(0, 0, 0, 0), Vector2.ZERO, 70.0))
		band.anchor_left = -0.1
		band.anchor_right = 1.1
		band.anchor_top = 0.5
		band.anchor_bottom = 0.5
		band.offset_top = -92.0 + off * 16.0
		band.offset_bottom = 92.0 + off * 16.0
		band.offset_left = off * 22.0
		band.offset_right = off * 22.0
		band.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_banner.add_child(band)
		_banner_bands.append(band)
	banner_lbl = Label.new()
	banner_lbl.set_anchors_preset(Control.PRESET_FULL_RECT)
	banner_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	banner_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	banner_lbl.add_theme_font_override("font", UI.display())
	banner_lbl.add_theme_font_size_override("font_size", 92)
	banner_lbl.add_theme_constant_override("outline_size", 22)
	banner_lbl.add_theme_color_override("font_outline_color", UI.INK)
	banner_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_banner.add_child(banner_lbl)


## Light text inked around, for words that lie straight on the table.
func _mk_label(parent: Control, fsize: int, col: Color, font: Font = null) -> Label:
	var l := UI.label(parent, "", fsize, col, font if font != null else UI.heavy())
	l.add_theme_constant_override("outline_size", 7)
	l.add_theme_color_override("font_outline_color", UI.INK)
	return l


func place_badge(i: int, center: Vector2) -> void:
	badge[i].position = center - badge[i].size * 0.5
	if i == 0:
		energy_lbl.position = center + Vector2(62, -20)


func badge_center(i: int) -> Vector2:
	return badge[i].position + badge[i].size * 0.5


func set_life(i: int, v: int, hit := false) -> void:
	life_lbl[i].text = str(v)
	if hit:
		var tw := create_tween()
		badge[i].scale = Vector2(1.45, 1.45)
		badge[i].modulate = Color(3.0, 0.6, 0.6)
		tw.tween_property(badge[i], "scale", Vector2.ONE, 0.5).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
		tw.parallel().tween_property(badge[i], "modulate", Color.WHITE, 0.4)
		if i == 0:
			vignette.color.a = 0.32
			create_tween().tween_property(vignette, "color:a", 0.0, 0.5)


func set_energy(avail: int, total: int) -> void:
	energy_lbl.text = "Lanterns  %d / %d" % [avail, total]


## The main button. When what it says or whether it can be pressed changes, it jumps;
## while it can be pressed it keeps beating, to say "this is yours to press".
func set_button(text: String, enabled: bool) -> void:
	if btn.text == text and btn.disabled == (not enabled):
		return
	btn.text = text
	btn.disabled = not enabled
	if _btn_tw != null and _btn_tw.is_valid():
		_btn_tw.kill()
	btn.pivot_offset = btn.size * 0.5
	btn.scale = Vector2(1.18, 1.18) if enabled else Vector2.ONE
	if not enabled:
		return
	_btn_tw = btn.create_tween()
	_btn_tw.tween_property(btn, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_btn_tw.tween_callback(func() -> void:
		_btn_tw = btn.create_tween().set_loops()
		_btn_tw.tween_property(btn, "scale", Vector2(1.045, 1.045), 0.55).set_trans(Tween.TRANS_SINE)
		_btn_tw.tween_property(btn, "scale", Vector2.ONE, 0.55).set_trans(Tween.TRANS_SINE)
	)


func set_phase(text: String) -> void:
	if phase_lbl.text == text:
		return
	phase_lbl.text = text
	phase_lbl.visible = text != ""
	UI.kick(phase_lbl, 1.2)


func set_hint(text: String) -> void:
	if hint_lbl.text == text:
		return
	hint_lbl.text = text
	if text == "":
		return
	# New words slide in from the left.
	if _hint_tw != null and _hint_tw.is_valid():
		_hint_tw.kill()
	hint_lbl.position.x = -40.0
	hint_lbl.modulate.a = 0.0
	_hint_tw = hint_lbl.create_tween().set_parallel()
	_hint_tw.tween_property(hint_lbl, "modulate:a", 1.0, 0.12)
	_hint_tw.tween_property(hint_lbl, "position:x", 20.0, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## A small tooltip beside the mouse at `at`; "" puts it away.
func set_tip(text: String, at := Vector2.ZERO) -> void:
	if _tip == null:
		if text == "":
			return
		_tip = UI.panel(UI.slab(UI.INK, UI.ACCENT, Vector2(4, 4), 8.0, Vector2(18, 7)))
		_tip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_tip.z_index = 50
		_tip_lbl = UI.label(_tip, "", 20, UI.PAPER, UI.heavy())
		hint_lbl.get_parent().add_child(_tip)
	_tip.visible = text != ""
	if text == "":
		return
	if _tip_lbl.text != text:
		_tip_lbl.text = text
		_tip.reset_size()
	# Below and to the right of the pointer, kept on the screen.
	var room := get_viewport().get_visible_rect().size - _tip.size - Vector2(8, 8)
	_tip.position = Vector2(clampf(at.x + 18.0, 8.0, room.x), clampf(at.y + 22.0, 8.0, room.y))


func banner(text: String, col: Color, hold := 0.7) -> void:
	if _banner_tw != null and _banner_tw.is_valid():
		_banner_tw.kill()
	banner_lbl.text = text
	banner_lbl.add_theme_color_override("font_color", col)
	# Long words (a creature's name) are set smaller so they stay on the screen.
	var vs := get_viewport().get_visible_rect().size
	var fs := 92
	while fs > 44 and UI.display().get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > vs.x * 0.86:
		fs -= 4
	banner_lbl.add_theme_font_size_override("font_size", fs)
	_banner.pivot_offset = vs * 0.5
	_banner.position = Vector2.ZERO
	_banner.modulate.a = 1.0
	_banner_tw = create_tween()
	# The bands sweep across from the left, the ink's just behind the accent's ...
	for i in 2:
		var box: UIBox = _banner_bands[i].get_theme_stylebox("panel")
		box.reveal = 0.0
		_banner_tw.parallel().tween_property(box, "reveal", 1.0, 0.24).set_delay(i * 0.06).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	# ... and the words slam in after them, too big at first.
	banner_lbl.modulate.a = 0.0
	banner_lbl.position = Vector2(-vs.x * 0.3, 0)
	banner_lbl.pivot_offset = vs * 0.5
	banner_lbl.scale = Vector2(1.5, 1.5)
	_banner_tw.parallel().tween_property(banner_lbl, "modulate:a", 1.0, 0.1).set_delay(0.1)
	_banner_tw.parallel().tween_property(banner_lbl, "position:x", 0.0, 0.3).set_delay(0.1).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_banner_tw.parallel().tween_property(banner_lbl, "scale", Vector2.ONE, 0.3).set_delay(0.1).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_banner_tw.tween_interval(hold)
	# Everything leaves to the right.
	_banner_tw.tween_property(_banner, "modulate:a", 0.0, 0.2)
	_banner_tw.parallel().tween_property(_banner, "position:x", vs.x * 0.4, 0.2).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)


## `hp` is the creature's current HP, drawn over the card's HP pill (-1 for none).
## `hp` is the creature's HP as it stands on the card (-1: leave the printed number);
## `dmg` the damage on it, shown as a red counter on the art.
func show_preview(tex: Texture2D, hp := -1, dmg := 0, note := "") -> void:
	if _preview_note == null:
		_preview_note = _mk_label(preview, 21, Color(1.0, 0.9, 0.6))
		_preview_note.position = Vector2(-40, 494)
		_preview_note.size = Vector2(430, 60)
		_preview_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_preview_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_preview_note.text = note
	if _preview_hp == null:
		# Covers the HP printed on the face; the live number goes on top.
		_preview_hp_cover = ColorRect.new()
		_preview_hp_cover.color = CardFace.HP_PLATE
		_preview_hp_cover.position = Vector2(282, 16)
		_preview_hp_cover.size = Vector2(44, 25)
		_preview_hp_cover.mouse_filter = Control.MOUSE_FILTER_IGNORE
		preview.add_child(_preview_hp_cover)
		# In the cards' own typeface: it stands in for a number printed on the card.
		_preview_hp = _mk_label(preview, 30, Color.WHITE, CardFace.title_font())
		_preview_hp.position = Vector2(269, 9)
		_preview_hp.size = Vector2(70, 40)
		_preview_hp.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_preview_hp.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_preview_hp.text = str(hp) if hp >= 0 else ""
	_preview_hp_cover.visible = hp >= 0
	if _preview_dmg == null:
		_preview_dmg = _mk_label(preview, 30, Color.WHITE, CardFace.title_font())
		_preview_dmg.position = Vector2(266, 84)
		_preview_dmg.size = Vector2(72, 72)
		_preview_dmg.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_preview_dmg.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		var ds := StyleBoxFlat.new()
		ds.bg_color = Color(0.86, 0.13, 0.12)
		ds.border_color = Color(0.12, 0.02, 0.02)
		ds.set_border_width_all(5)
		ds.set_corner_radius_all(36)
		_preview_dmg.add_theme_stylebox_override("normal", ds)
	_preview_dmg.text = str(dmg)
	_preview_dmg.visible = dmg > 0
	if tex == preview.texture and preview.modulate.a > 0.0:
		return
	if _preview_tw != null and _preview_tw.is_valid():
		_preview_tw.kill()
	_preview_tw = create_tween()
	if tex == null:
		_preview_tw.tween_property(preview, "modulate:a", 0.0, 0.1)
	else:
		preview.texture = tex
		_preview_tw.tween_property(preview, "modulate:a", 1.0, 0.12)


## Whether sound is on (the saved setting; on when nothing is saved).
static func sound_on() -> bool:
	var cf := ConfigFile.new()
	if cf.load(SETTINGS_FILE) != OK:
		return true
	return bool(cf.get_value("audio", "sound", true))


static func set_sound(on: bool) -> void:
	AudioServer.set_bus_mute(0, not on)
	var cf := ConfigFile.new()
	cf.load(SETTINGS_FILE)
	cf.set_value("audio", "sound", on)
	cf.save(SETTINGS_FILE)


## Whether the game fills the screen (the saved setting; windowed when nothing is saved).
static func fullscreen_on() -> bool:
	var cf := ConfigFile.new()
	if cf.load(SETTINGS_FILE) != OK:
		return false
	return bool(cf.get_value("display", "fullscreen", false))


static func set_fullscreen(on: bool) -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if on else DisplayServer.WINDOW_MODE_WINDOWED)
	var cf := ConfigFile.new()
	cf.load(SETTINGS_FILE)
	cf.set_value("display", "fullscreen", on)
	cf.save(SETTINGS_FILE)


## The Menu button in the top right corner and the window it opens: sound on or off,
## fullscreen on or off (also F11 and Alt+Enter), and
## Surrender, which asks once more before it gives the game away. Esc opens and closes it.
func _build_settings() -> void:
	AudioServer.set_bus_mute(0, not sound_on())
	if fullscreen_on():
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	settings_btn = _mk_button("Menu", "ink")
	settings_btn.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	settings_btn.position = Vector2(-112, 12)
	settings_btn.size = Vector2(100, 40)
	settings_btn.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	settings_btn.pressed.connect(toggle_settings)
	root.add_child(settings_btn)

	# A dim sheet under the window: a click on it (anywhere outside the window) closes
	# the menu, and nothing behind it can be clicked meanwhile.
	_settings_shade = ColorRect.new()
	_settings_shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_settings_shade.color = Color(0, 0, 0, 0.35)
	_settings_shade.mouse_filter = Control.MOUSE_FILTER_STOP
	_settings_shade.visible = false
	_settings_shade.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.pressed:
			toggle_settings())
	root.add_child(_settings_shade)

	settings = UI.panel(UI.dark(26.0))
	settings.set_anchors_preset(Control.PRESET_CENTER)
	settings.grow_horizontal = Control.GROW_DIRECTION_BOTH
	settings.grow_vertical = Control.GROW_DIRECTION_BOTH
	settings.visible = false
	root.add_child(settings)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	box.custom_minimum_size = Vector2(360, 0)
	settings.add_child(box)
	box.add_child(UITitle.new("Menu", 50, true))
	_sound_btn = _mk_button("")
	_sound_btn.pressed.connect(func() -> void:
		set_sound(not sound_on())
		_refresh_settings())
	box.add_child(_sound_btn)
	_fullscreen_btn = _mk_button("")
	_fullscreen_btn.pressed.connect(func() -> void:
		set_fullscreen(not fullscreen_on())
		_refresh_settings())
	box.add_child(_fullscreen_btn)
	_surrender_btn = _mk_button("")
	_surrender_btn.pressed.connect(func() -> void:
		if not _surrender_armed:
			_surrender_armed = true
			_refresh_settings()
			return
		toggle_settings()
		surrender_pressed.emit())
	box.add_child(_surrender_btn)
	var close := _mk_button("Back to the game")
	close.pressed.connect(toggle_settings)
	box.add_child(close)
	_refresh_settings()


func _refresh_settings() -> void:
	_sound_btn.text = "Sound: On" if sound_on() else "Sound: Off"
	_fullscreen_btn.text = "Fullscreen: On" if fullscreen_on() else "Fullscreen: Off"
	_surrender_btn.text = "Really surrender? Click again" if _surrender_armed else "Surrender"


func toggle_settings() -> void:
	settings.visible = not settings.visible
	_settings_shade.visible = settings.visible
	if settings.visible:
		# The window drops in at a tilt and settles.
		settings.pivot_offset = settings.size * 0.5
		settings.rotation = deg_to_rad(-7.0)
		settings.scale = Vector2(0.8, 0.8)
		var tw := settings.create_tween().set_parallel()
		tw.tween_property(settings, "rotation", deg_to_rad(-2.0), 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_property(settings, "scale", Vector2.ONE, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		var nth := 0
		for c: Node in settings.get_child(0).get_children():
			if c is UITitle:
				(c as UITitle).play()
			else:
				UI.enter(c, Vector2(-70, 0), 0.08 + nth * 0.04)
				nth += 1
	_surrender_armed = false
	_refresh_settings()


## Surrender is only offered while a game is being played.
func set_surrender_enabled(on: bool) -> void:
	_surrender_btn.disabled = not on


func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo 			and (event.keycode == KEY_F11 or (event.keycode == KEY_ENTER and event.alt_pressed)):
		set_fullscreen(not fullscreen_on())
		_refresh_settings()
		get_viewport().set_input_as_handled()
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		toggle_settings()
		get_viewport().set_input_as_handled()


## A line in one of the ink windows: plain words until the pointer is on it, then a
## stroke of paper under them. `kind` "ink" is a button in its own right instead.
func _mk_button(text: String, kind := "menu") -> Button:
	var b := UI.button(text, 21, kind)
	if kind == "menu":
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	return b


## Whether a window for looking at cards (not for picking one) is open.
func viewing() -> bool:
	return browser != null and not browser_pick


## The window that can be put away now: the card picker or the list of options.
func _tuck_window() -> Control:
	if browser != null and browser_pick:
		return browser
	return menu


## Put the choice window away off the right edge of the screen, or bring it back.
func set_tucked(on: bool) -> void:
	# Back to the choice: whatever was being looked at meanwhile closes.
	if not on and viewing():
		hide_cards()
	var win := _tuck_window()
	if win == null or on == tucked:
		return
	tucked = on
	var vs := get_viewport().get_visible_rect().size
	if on:
		_tuck_x = win.position.x
		show_preview(null)
	if _tuck_tab == null:
		_tuck_tab = _mk_button("«", "ink")
		_tuck_tab.tooltip_text = "Back to the choice"
		_tuck_tab.add_theme_font_size_override("font_size", 34)
		_tuck_tab.custom_minimum_size = Vector2(52, 130)
		_tuck_tab.pressed.connect(set_tucked.bind(false))
		root.add_child(_tuck_tab)
	_tuck_tab.position = Vector2(vs.x - 58.0, vs.y * 0.5 - 65.0)
	_tuck_tab.visible = on
	var tw := win.create_tween()
	tw.tween_property(win, "position:x", vs.x + 20.0 if on else _tuck_x, 0.22).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


func _tuck_reset() -> void:
	tucked = false
	if _tuck_tab != null:
		_tuck_tab.queue_free()
		_tuck_tab = null


## The button in a choice window's title bar that puts the window away.
func _mk_tuck_button() -> Button:
	var b := _mk_button("Hide »", "ink")
	b.tooltip_text = "Put this window aside to look at the table"
	b.pressed.connect(set_tucked.bind(true))
	return b


## Pop-up list of actions. `items` are {id, text, on}; a click emits action_chosen(id).
## With `tuck` it is a choice the game waits for, and gets a button to put it aside.
func show_menu(title: String, items: Array, at: Vector2, tuck := false) -> void:
	hide_menu()
	menu = UI.panel(UI.dark())
	root.add_child(menu)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 6)
	menu.add_child(vb)
	var head: Control = vb
	if tuck:
		head = HBoxContainer.new()
		head.add_theme_constant_override("separation", 16)
		vb.add_child(head)
	var t := UI.label(head, title, 23, UI.GOLD)
	if tuck:
		t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		head.add_child(_mk_tuck_button())
	var nth := 0
	for it: Dictionary in items:
		var b := _mk_button(it.text)
		b.disabled = not it.on
		# The lines arrive one after another.
		UI.enter(b, Vector2(-60, 0), 0.06 + nth * 0.035)
		nth += 1
		var id: String = it.id
		b.pressed.connect(func() -> void: action_chosen.emit(id))
		vb.add_child(b)
	var vs := get_viewport().get_visible_rect().size
	var sz := menu.get_combined_minimum_size()
	menu.position = Vector2(clampf(at.x, 10.0, vs.x - sz.x - 18.0), clampf(at.y, 10.0, vs.y - sz.y - 18.0))
	UI.slam(menu, Vector2(-50, 0))


func hide_menu() -> void:
	if menu != null:
		if _tuck_window() == menu:
			_tuck_reset()
		menu.queue_free()
		menu = null


## Window showing a grid of cards. `items` are {tex, on, tag, note}. With `pick`, a
## click on an enabled card selects it (a click on the selected card lets go of it
## again, a click on another moves the selection there) and the Confirm button emits
## card_picked(index); there is no Close button. Otherwise it is a viewer the player
## closes.
func show_cards(title: String, items: Array, pick: bool) -> void:
	if viewing():
		hide_cards()
	# A viewer opened while the card picker is put away takes its place for now.
	if not pick and tucked and browser != null and browser_pick:
		_stash = browser
		_stash_items = browser_items
		browser = null
	else:
		hide_cards()
	browser_items = items
	browser_pick = pick
	var vs := get_viewport().get_visible_rect().size
	var left := 540.0
	var width := vs.x - left - 40.0
	var cols := maxi(int((width - 40.0) / 158.0), 1)
	var rows := maxi(ceili(float(items.size()) / cols), 1)
	browser = UI.panel(UI.paper(20.0))
	root.add_child(browser)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	browser.add_child(vb)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 12)
	vb.add_child(head)
	var t := UI.label(head, title, 23, UI.INK)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	t.clip_text = true
	# The card selected so far (-1: none), its frame in each cell, and the button
	# that settles the choice.
	var chosen := [-1]
	var frames := {}
	var ok: Button = null
	if pick:
		ok = UI.button("Confirm", 21, "primary")
		ok.disabled = true
		ok.pressed.connect(func() -> void:
			if chosen[0] >= 0:
				card_picked.emit(chosen[0])
		)
		head.add_child(ok)
		head.add_child(_mk_tuck_button())
	else:
		var cb := _mk_button("Close", "ink")
		cb.pressed.connect(hide_cards)
		head.add_child(cb)
	var sc := UI.scroll(null)
	sc.custom_minimum_size = Vector2(cols * 158.0 + 14.0, minf(rows * 240.0, vs.y - 230.0))
	vb.add_child(sc)
	var grid := GridContainer.new()
	grid.columns = cols
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	sc.add_child(grid)
	for i in items.size():
		var it: Dictionary = items[i]
		var on: bool = it.get("on", true)
		var cell := VBoxContainer.new()
		cell.add_theme_constant_override("separation", 0)
		grid.add_child(cell)
		# The cards are dealt into the window.
		UI.card_in(cell, 0.08 + mini(i, 24) * 0.022)
		var tb := TextureButton.new()
		tb.texture_normal = it.tex
		tb.ignore_texture_size = true
		tb.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
		tb.custom_minimum_size = Vector2(150, 210)
		tb.focus_mode = Control.FOCUS_NONE
		tb.modulate = Color.WHITE if on else Color(0.36, 0.36, 0.4)
		var tex: Texture2D = it.tex
		var note: String = it.get("note", "")
		tb.mouse_entered.connect(func() -> void: show_preview(tex, -1, 0, note))
		if pick and on:
			var frame := Panel.new()
			var fs := StyleBoxFlat.new()
			fs.bg_color = Color(UI.ACCENT, 0.14)
			fs.set_border_width_all(6)
			fs.border_color = UI.ACCENT
			fs.set_corner_radius_all(9)
			frame.add_theme_stylebox_override("panel", fs)
			frame.set_anchors_preset(Control.PRESET_FULL_RECT)
			frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
			frame.visible = false
			tb.add_child(frame)
			frames[i] = frame
			tb.pressed.connect(func() -> void:
				chosen[0] = -1 if chosen[0] == i else i
				for k: int in frames:
					(frames[k] as Panel).visible = k == chosen[0]
				ok.disabled = chosen[0] < 0
			)
		cell.add_child(tb)
		var tag := UI.label(cell, it.get("tag", ""), 15, UI.INK, UI.heavy())
		tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		tag.custom_minimum_size = Vector2(150, 22)
	var sz := browser.get_combined_minimum_size()
	browser.position = Vector2(left, maxf((vs.y - sz.y) * 0.5 - 30.0, 50.0))
	UI.slam(browser, Vector2(70, 0))


func hide_cards() -> void:
	if browser != null:
		if browser_pick:
			_tuck_reset()
		browser.queue_free()
		browser = null
		browser_items = []
		show_preview(null)
		if _stash != null:
			browser = _stash
			browser_items = _stash_items
			browser_pick = true
			_stash = null
			_stash_items = []


## The text and button of the Prize window (its frame is drawn in 3D behind the cards).
## `top`..`head` is the frame's title strip on screen and `foot`..`bottom` its button
## strip; everything is sized from those so it fits the frame at any window size.
func show_prize_ui(need: int, top: float, head: float, foot: float, bottom: float) -> void:
	hide_prize_ui()
	var vs := get_viewport().get_visible_rect().size
	prize_ui = Control.new()
	prize_ui.set_anchors_preset(Control.PRESET_FULL_RECT)
	prize_ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(prize_ui)
	var h := head - top
	# The heading in cut-out letters, dropping in once the sheet has swept across.
	var fs := int(h * 0.36)
	var title := UITitle.new("Select your Prize" if need == 1 else "Select your Prizes", fs, true)
	title.position = Vector2((vs.x - title.custom_minimum_size.x) * 0.5, top + h * 0.36 - fs * 0.65)
	title.pivot_offset = title.custom_minimum_size * 0.5
	title.rotation = deg_to_rad(-2.0)
	prize_ui.add_child(title)
	prize_sub = _mk_label(prize_ui, int(h * 0.19), UI.GOLD)
	prize_sub.position = Vector2(0, top + h * 0.64)
	prize_sub.size = Vector2(vs.x, h * 0.28)
	prize_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prize_sub.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	prize_btn = Button.new()
	prize_btn.text = "Confirm"
	prize_btn.focus_mode = Control.FOCUS_NONE
	var bh := (bottom - foot) * 0.56
	prize_btn.size = Vector2(bh * 4.6, bh)
	prize_btn.position = Vector2((vs.x - bh * 4.6) * 0.5, (foot + bottom) * 0.5 - bh * 0.5)
	prize_btn.add_theme_font_override("font", UI.display())
	prize_btn.add_theme_font_size_override("font_size", int(bh * 0.44))
	UI.dress(prize_btn, "primary")
	prize_btn.pressed.connect(func() -> void: prize_pressed.emit())
	prize_ui.add_child(prize_btn)
	set_prize_count(0, need)
	# The count and the button come up from below, after the sheet.
	UI.slam(prize_sub, Vector2(-80, 0), 0.22)
	UI.slam(prize_btn, Vector2(0, 70), 0.28)


## Update the Prize window: the button only lights up once `need` cards are chosen.
func set_prize_count(chosen: int, need: int) -> void:
	if prize_ui == null:
		return
	var said := "%d of %d chosen" % [chosen, need]
	var ready := chosen == need
	# The count jumps when it changes, and the button when it becomes pressable.
	if prize_sub.text != "" and prize_sub.text != said:
		UI.kick(prize_sub, 1.3)
	if ready and prize_btn.disabled:
		UI.kick(prize_btn, 1.15)
	prize_sub.text = said
	prize_btn.disabled = not ready


func hide_prize_ui() -> void:
	if prize_ui != null:
		prize_ui.queue_free()
		prize_ui = null
		prize_sub = null
		prize_btn = null
