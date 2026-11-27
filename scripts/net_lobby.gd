class_name NetLobby
extends CanvasLayer
## The window shown while an online game is being set up: hosting and waiting for a
## player, or connecting to a host.

signal cancelled

var title_lbl: UITitle
var sub_lbl: Label
var text_lbl: Label
var btn: Button


func _ready() -> void:
	layer = 6
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(root)
	root.add_child(UIBackdrop.new())
	var mid := CenterContainer.new()
	mid.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(mid)
	var pc := UI.panel(UI.paper(34.0))
	pc.custom_minimum_size = Vector2(680, 0)
	mid.add_child(pc)
	UI.enter(pc, Vector2(0, 120), 0.1)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 20)
	pc.add_child(vb)
	title_lbl = UITitle.new("", 46)
	title_lbl.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	vb.add_child(title_lbl)
	sub_lbl = UI.kicker(vb, "", 19)
	sub_lbl.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	text_lbl = UI.para(vb, "", 20)
	text_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	btn = UI.button("Cancel", 24, "primary")
	btn.custom_minimum_size = Vector2(240, 56)
	btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	btn.pressed.connect(func() -> void: cancelled.emit())
	vb.add_child(btn)


func say(title: String, text: String, button := "Cancel") -> void:
	# "Hosting  ·  Deck name": the first part is the heading, the rest goes under it.
	var parts := title.split("  ·  ", true, 1)
	title_lbl.text = parts[0]
	sub_lbl.text = parts[1] if parts.size() > 1 else ""
	sub_lbl.visible = sub_lbl.text != ""
	text_lbl.text = text
	UI.kick(btn, 1.1)
	btn.text = button
