class_name AvatarPicker
extends Control
## The window a player picks their avatar in: every avatar in a grid that scrolls, the
## one under consideration shown large beside it with its name and number, and Choose
## and Cancel. It lies over the whole screen that opens it, dims it, and is painted like
## the settings page (art/ui/settings: the parchment panel and its buttons).
##
##     var p := AvatarPicker.new()
##     some_full_rect_control.add_child(p)
##     var id: String = await p.done      # "" when the player backed out
##     p.queue_free()
##
## It only reports the choice: the screen that opened it saves it (Avatars.choose).

## The avatar chosen, or "" if the player backed out.
signal done(id: String)

## The window, in the middle of the screen (settings/panel.png is about 1.47 : 1).
const WIN := Vector2(1240, 841)
const COLS := 8
const TILE := 84.0
const GAP := 8.0
## Where the grid lies in the window, and the column beside it.
const GRID := Rect2(46, 148, COLS * (TILE + GAP) - GAP + 16, 646)
const SIDE_X := 846.0
const SIDE_W := 348.0
const BIG := 288.0
const INK := Color(0.12, 0.14, 0.27)
const INK_SOFT := Color(0.33, 0.3, 0.28)
const BRONZE := Color(0.5, 0.32, 0.08)
const CREAM := Color(0.98, 0.94, 0.84)
const RIM := Color(0.5, 0.32, 0.08, 0.75)
const RIM_ON := Color(1.0, 0.72, 0.16, 1.0)

## The avatar marked when the window opens (the player's own unless set before it is shown).
var picked := ""

var _win: Control
var _tiles := {}
var _big: ColorRect
var _name: Label
var _num: Label
var _scroll: ScrollContainer
var _swipe: DragScroll


func _ready() -> void:
	# Already in the tree: the offsets must go with the anchors, or it keeps no size.
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	if not Avatars.has(picked):
		picked = Avatars.chosen()
	# A dim sheet: a click on it, outside the window, backs out.
	var shade := ColorRect.new()
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.02, 0.02, 0.05, 0.62)
	shade.gui_input.connect(func(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			_finish(""))
	add_child(shade)
	UiKit.appear(shade, 0.0, 0.18)

	_win = Control.new()
	_win.set_anchors_preset(Control.PRESET_CENTER)
	_win.offset_left = -WIN.x * 0.5
	_win.offset_right = WIN.x * 0.5
	_win.offset_top = -WIN.y * 0.5
	_win.offset_bottom = WIN.y * 0.5
	_win.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_win)
	UiKit.picture(_win, "settings/panel", Vector2.ZERO, WIN)
	var title := UiKit.label(_win, tr("Choose your avatar"), 36, INK)
	# Under the panel's navy head.
	title.position = Vector2(0, 88)
	title.size = Vector2(WIN.x, 50)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	# The grid.
	_scroll = ScrollContainer.new()
	_scroll.position = GRID.position
	_scroll.size = GRID.size
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_win.add_child(_scroll)
	_style_bar(_scroll.get_v_scroll_bar())
	var grid := GridContainer.new()
	grid.columns = COLS
	grid.add_theme_constant_override("h_separation", int(GAP))
	grid.add_theme_constant_override("v_separation", int(GAP))
	_scroll.add_child(grid)
	_swipe = DragScroll.on(_scroll)
	for a: Dictionary in Avatars.all():
		grid.add_child(_tile(a))

	# The one under consideration, large.
	var big_at := Vector2(SIDE_X + (SIDE_W - BIG) * 0.5, 152)
	var hold := Control.new()
	hold.position = big_at
	hold.size = Vector2(BIG, BIG)
	hold.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_win.add_child(hold)
	_big = UiKit.box({"pad": 12.0, "radius": 16.0, "rim": Color(0.78, 0.56, 0.18), "rim_w": 4.0, "glow": Color(0.2, 0.12, 0.02, 0.35), "glow_r": 9.0,
		"top": UiKit.NAVY, "bottom": UiKit.NAVY})
	UiKit.fill(hold, _big, 12.0)
	_num = UiKit.label(_win, "", 15, BRONZE)
	_num.position = Vector2(SIDE_X, big_at.y + BIG + 14)
	_num.size = Vector2(SIDE_W, 20)
	_num.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_name = UiKit.label(_win, "", 28, INK)
	_name.position = Vector2(SIDE_X, big_at.y + BIG + 36)
	_name.size = Vector2(SIDE_W, 76)
	_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var ink_gold := Color(0.27, 0.13, 0.02)
	var ok := UiKit.plate_button(tr("Choose"), "settings/button_gold", "", Vector2(300, 56), 27, ink_gold, ink_gold)
	ok.position = Vector2(SIDE_X + (SIDE_W - 300) * 0.5, 588)
	ok.pressed.connect(func() -> void: _finish(picked))
	_win.add_child(ok)
	var no := UiKit.plate_button(tr("Cancel"), "settings/button", "", Vector2(300, 50), 22, CREAM, CREAM)
	no.position = Vector2(SIDE_X + (SIDE_W - 300) * 0.5, 656)
	no.set_meta("cue", "ui_back")
	no.pressed.connect(func() -> void: _finish(""))
	_win.add_child(no)

	_mark(picked, false)
	UiKit.rise(_win, 0.0, 18.0, 0.28)
	Sfx.play("menu_open")
	_fill()
	_show_picked.call_deferred()


## One avatar in the grid: its picture comes a moment later (_fill).
func _tile(a: Dictionary) -> Button:
	var id := String(a.id)
	var b := Button.new()
	b.custom_minimum_size = Vector2(TILE, TILE)
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.tooltip_text = String(a.name)
	for st: String in ["normal", "hover", "pressed", "hover_pressed", "focus", "disabled"]:
		b.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	var box := UiKit.box({"radius": 9.0, "rim": RIM, "rim_w": 1.5, "top": Color(0.2, 0.2, 0.28), "bottom": Color(0.12, 0.12, 0.2)})
	UiKit.fill(b, box)
	b.mouse_entered.connect(func() -> void:
		UiKit.glide(box, {"lit": 1.0}, 0.1)
		if not _swipe.dragging:
			Sfx.play("ui_hover"))
	b.mouse_exited.connect(func() -> void: UiKit.glide(box, {"lit": 0.0}, 0.2))
	var last := [-10000]
	b.pressed.connect(func() -> void:
		# The end of a swipe through the list is not a pick.
		if _swipe.dragging:
			return
		var now := Time.get_ticks_msec()
		# A second click on the marked one chooses it.
		if id == picked and now - int(last[0]) < 450:
			_finish(id)
			return
		last[0] = now
		Sfx.play("ui_select")
		_mark(id))
	_tiles[id] = box
	return b


## Read the avatars' small pictures a few at a time, so the window opens at once.
func _fill() -> void:
	var n := 0
	for id: String in _tiles:
		if not is_inside_tree():
			return
		UiKit.paint(_tiles[id], {"tex": Avatars.texture(id, true)})
		n += 1
		if n % 16 == 0:
			await get_tree().process_frame


## Mark `id` as the one under consideration: gold round its tile, and shown large.
func _mark(id: String, moved := true) -> void:
	if _tiles.has(picked):
		UiKit.glide(_tiles[picked], {"rim": RIM, "rim_w": 1.5}, 0.12)
	picked = id
	if _tiles.has(id):
		UiKit.glide(_tiles[id], {"rim": RIM_ON, "rim_w": 5.0}, 0.12)
	UiKit.paint(_big, {"tex": Avatars.texture(id)})
	_name.text = Avatars.title(id)
	# Its place in the list, as shown: the grid counts from the top left.
	_num.text = tr("No. %d") % (Avatars.ids().find(id) + 1)
	if moved:
		UiKit.pop(_big.get_parent() as Control, 1.03, 0.22)


## Bring the marked avatar's row into view.
func _show_picked() -> void:
	await get_tree().process_frame
	if not is_inside_tree() or not _tiles.has(picked):
		return
	var tile := (_tiles[picked] as Control).get_parent() as Control
	_scroll.scroll_vertical = int(maxf(tile.position.y - (GRID.size.y - TILE) * 0.5, 0.0))


## The list's scroll bar, in the parchment's colours.
func _style_bar(bar: VScrollBar) -> void:
	bar.add_theme_stylebox_override("scroll", UiKit.flat(Color(0.5, 0.32, 0.08, 0.16), Color(0, 0, 0, 0), 5, 0, 5))
	for st: String in ["grabber", "grabber_highlight", "grabber_pressed"]:
		bar.add_theme_stylebox_override(st, UiKit.flat(Color(0.62, 0.42, 0.12, 0.85 if st == "grabber" else 1.0), Color(0, 0, 0, 0), 5, 0, 5))


func _finish(id: String) -> void:
	if not is_inside_tree() or mouse_filter == Control.MOUSE_FILTER_IGNORE:
		return
	# Once only.
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	if id == "":
		Sfx.play("menu_close")
	done.emit(id)


## The menu key backs out.
func _unhandled_key_input(event: InputEvent) -> void:
	if Settings.pressed(event, "menu"):
		get_viewport().set_input_as_handled()
		_finish("")
