class_name PadKeyboard
extends CanvasLayer
## A keyboard on the screen, for typing into a text box with a controller (Pad opens it
## when a text box is clicked with one): letters, numbers and the marks a deck name or
## an address needs, Shift, Space, Delete and Done. It types into `edit` as the
## keyboard would; it sits at the bottom of the screen, or at the top when the text box
## is down there. The controller's look button deletes, its main button and the menu
## button are Done, back closes it.

signal closed

const KEY := Vector2(62, 54)
const ROWS := ["1234567890", "qwertyuiop", "asdfghjkl'", "zxcvbnm.:-"]

var edit: LineEdit
var _upper := false
var _letters: Array[Button] = []
var _shift: Button
var _start: Button
var _panel: Control


func _ready() -> void:
	layer = 120
	process_mode = Node.PROCESS_MODE_ALWAYS
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", UiKit.panel_style(16))
	root.add_child(pc)
	_panel = pc
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 6)
	pc.add_child(vb)
	for row: String in ROWS:
		var hb := _row(vb)
		for ch in row:
			var b := _key(hb, ch)
			if ch >= "a" and ch <= "z":
				_letters.append(b)
			b.pressed.connect(func() -> void: type(b.text))
			if ch == "g":
				_start = b
	var hb := _row(vb)
	_shift = _key(hb, "Aa", KEY.x * 1.6)
	_shift.toggle_mode = true
	_shift.toggled.connect(func(on: bool) -> void: _set_upper(on))
	var space := _key(hb, tr("Space"), KEY.x * 4.2)
	space.pressed.connect(func() -> void: type(" "))
	var del := _key(hb, tr("Delete"), KEY.x * 2.0)
	del.pressed.connect(backspace)
	var ok := UiKit.button(tr("Done"), 20, true)
	ok.custom_minimum_size = Vector2(KEY.x * 2.0, KEY.y)
	ok.pressed.connect(done)
	hb.add_child(ok)
	# A new name starts with a capital, as a word on a phone does.
	_set_upper(edit != null and edit.text == "")
	_place.call_deferred()
	UiKit.appear(pc, 0.0, 0.15)
	Sfx.play("menu_open")


func _row(parent: Control) -> HBoxContainer:
	var hb := HBoxContainer.new()
	hb.alignment = BoxContainer.ALIGNMENT_CENTER
	hb.add_theme_constant_override("separation", 6)
	parent.add_child(hb)
	return hb


func _key(parent: Control, text: String, w := KEY.x) -> Button:
	var b := UiKit.button(text, 22)
	b.custom_minimum_size = Vector2(w, KEY.y)
	b.set_meta("cue", "")
	parent.add_child(b)
	return b


## At the bottom middle, or the top when the text box is in the lower half.
func _place() -> void:
	var vs := _panel.get_viewport_rect().size
	_panel.size = _panel.get_combined_minimum_size()
	var low := true
	if is_instance_valid(edit):
		var xf := edit.get_global_transform_with_canvas()
		low = xf.origin.y + edit.size.y * xf.get_scale().y * 0.5 < vs.y * 0.5
	_panel.position = Vector2((vs.x - _panel.size.x) * 0.5, vs.y - _panel.size.y - 24.0 if low else 24.0)


## Where the pointer starts: on the middle letter.
func start_point() -> Vector2:
	var xf := _start.get_global_transform_with_canvas()
	return xf.origin + _start.size * xf.get_scale() * 0.5


func _set_upper(on: bool) -> void:
	_upper = on
	_shift.set_pressed_no_signal(on)
	for b: Button in _letters:
		b.text = b.text.to_upper() if on else b.text.to_lower()


func _live() -> bool:
	return is_instance_valid(edit) and edit.is_visible_in_tree() and edit.editable


func type(s: String) -> void:
	if not _live():
		close()
		return
	edit.grab_focus()
	edit.insert_text_at_caret(s)
	Sfx.play("ui_type")
	# One capital, then small letters again.
	if _upper and s.strip_edges() != "":
		_set_upper(false)


func backspace() -> void:
	if not _live():
		close()
		return
	edit.grab_focus()
	if edit.caret_column > 0:
		edit.delete_char_at_caret()
		Sfx.play("ui_type")


## Done: the text box is told its text was entered, as Enter does.
func done() -> void:
	if _live():
		edit.text_submitted.emit(edit.text)
		edit.release_focus()
	close()


func close() -> void:
	if is_queued_for_deletion():
		return
	Sfx.play("menu_close")
	closed.emit()
	queue_free()


func _process(_dt: float) -> void:
	if not _live():
		close()
