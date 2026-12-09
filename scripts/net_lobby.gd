class_name NetLobby
extends CanvasLayer
## The window shown while an online game is being set up: hosting and waiting for a
## player, or connecting to a host.

signal cancelled

var title_lbl: Label
var text_lbl: Label
var btn: Button


func _ready() -> void:
	layer = 6
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(root)
	var bg := ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.02, 0.025, 0.04, 0.92)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(bg)
	var mid := CenterContainer.new()
	mid.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(mid)
	var pc := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.05, 0.06, 0.09, 0.98)
	sb.border_color = Color(1.0, 0.85, 0.5)
	sb.set_corner_radius_all(12)
	sb.set_border_width_all(2)
	sb.set_content_margin_all(28)
	pc.add_theme_stylebox_override("panel", sb)
	pc.custom_minimum_size = Vector2(640, 0)
	mid.add_child(pc)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 18)
	pc.add_child(vb)
	title_lbl = _label(vb, 34, Color(1.0, 0.85, 0.5))
	text_lbl = _label(vb, 20, Color(0.85, 0.88, 0.95))
	text_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	btn = Button.new()
	btn.text = tr("Cancel")
	btn.focus_mode = Control.FOCUS_NONE
	btn.custom_minimum_size = Vector2(220, 52)
	btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	btn.add_theme_font_override("font", CardFace.title_font())
	btn.add_theme_font_size_override("font_size", 22)
	UiKit.sound(btn, "ui_back")
	btn.pressed.connect(func() -> void: cancelled.emit())
	vb.add_child(btn)


func _label(parent: Node, fsize: int, col: Color) -> Label:
	var l := Label.new()
	l.add_theme_font_override("font", CardFace.title_font())
	l.add_theme_font_size_override("font_size", fsize)
	l.add_theme_color_override("font_color", col)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	parent.add_child(l)
	return l


func say(title: String, text: String, button := "") -> void:
	Sfx.play("net_fail" if button == tr("Back") else "net_status")
	title_lbl.text = title
	text_lbl.text = text
	btn.text = button if button != "" else tr("Cancel")
