class_name InputDebug
extends Node
## `--input-debug`: prints what the game is told by the controller, the mouse and the
## touch screen ("IN: ..."), to find out why one of them misbehaves on a device.
##
## An Android game is started without flags, so there a file asks for it instead:
##   adb shell mkdir -p /sdcard/Android/data/<package>/files/Documents
##   adb shell touch /sdcard/Android/data/<package>/files/Documents/input_debug
## and the lines are read with `adb logcat -s godot` (delete the file to stop).
##
## Made by Settings.start() when asked for.

const FLAG_FILE := "input_debug"

var _axes := {}
var _motion_ms := 0


static func wanted() -> bool:
	if "--input-debug" in OS.get_cmdline_user_args():
		return true
	return OS.get_name() == "Android" \
			and FileAccess.file_exists(OS.get_system_dir(OS.SYSTEM_DIR_DOCUMENTS, false).path_join(FLAG_FILE))


static func say(s: String) -> void:
	print("IN: %6d %s" % [Time.get_ticks_msec() % 1000000, s])


func _ready() -> void:
	name = "InputDebug"
	process_mode = Node.PROCESS_MODE_ALWAYS
	process_priority = -100
	var feats := {
		"mouse": DisplayServer.FEATURE_MOUSE,
		"warp": DisplayServer.FEATURE_MOUSE_WARP,
		"cursor": DisplayServer.FEATURE_CURSOR_SHAPE,
		"custom_cursor": DisplayServer.FEATURE_CUSTOM_CURSOR_SHAPE,
		"touch": DisplayServer.FEATURE_TOUCHSCREEN,
	}
	var has: Array = []
	for k: String in feats:
		if DisplayServer.has_feature(feats[k]):
			has.append(k)
	say("%s, display has %s, touchscreen %s" % [OS.get_name(), str(has), str(DisplayServer.is_touchscreen_available())])
	say("window %s, stage %s, final %s" % [str(get_window().size), str(get_viewport().get_visible_rect().size), str(get_viewport().get_final_transform())])
	for d: int in Input.get_connected_joypads():
		_joy(d, true)
	Input.joy_connection_changed.connect(_joy)


func _joy(d: int, on: bool) -> void:
	if on:
		say("joypad %d '%s' guid %s info %s" % [d, Input.get_joy_name(d), Input.get_joy_guid(d), str(Input.get_joy_info(d))])
	else:
		say("joypad %d gone" % d)


func _input(e: InputEvent) -> void:
	if e is InputEventJoypadButton:
		say("joy%d button %d %s" % [e.device, e.button_index, "down" if e.pressed else "up"])
	elif e is InputEventJoypadMotion:
		# A stick is told only as it crosses a quarter of its way.
		var k := "%d/%d" % [e.device, e.axis]
		var step := roundi(e.axis_value * 4.0)
		if int(_axes.get(k, 0)) != step:
			_axes[k] = step
			say("joy%d axis %d %.2f" % [e.device, e.axis, e.axis_value])
	elif e is InputEventScreenTouch:
		say("touch %d %s at %s" % [e.index, "down" if e.pressed else "up", str(e.position.round())])
	elif e is InputEventMouseButton:
		say("mouse%d button %d %s%s at %s%s" % [e.device, e.button_index, "down" if e.pressed else "up", " (taken back)" if e.canceled else "", str(e.position.round()), _under()])
	elif e is InputEventMouseMotion or e is InputEventScreenDrag:
		var now := Time.get_ticks_msec()
		if now - _motion_ms > 250:
			_motion_ms = now
			say("%s%d at %s mask %d" % ["mouse" if e is InputEventMouseMotion else "drag", e.device if e is InputEventMouseMotion else e.index, str(e.position.round()), e.button_mask if e is InputEventMouseMotion else 0])
	elif e is InputEventKey and not e.echo:
		say("key %s %s" % [OS.get_keycode_string(e.keycode), "down" if e.pressed else "up"])


## What the press is on, and what the duel table has under the pointer.
func _under() -> String:
	var s := ""
	var c := get_viewport().gui_get_hovered_control()
	if c != null:
		var words: String = String(c.get("text")) if c.get("text") != null else ""
		s += " on %s '%s'" % [c.get_class(), words.left(24)]
	var g := get_tree().current_scene as Game
	if g != null and g.P.size() == 2:
		s += " | table: mouse %s hand %d hover %s drag %s" % [str(g.mouse_pos.round()), g.hover_hand,
			g.hover.data.name if g.hover != null else "-", g.drag.data.name if g.drag != null else "-"]
	if Pad.me != null:
		s += " | pad at %s used %s" % [str(Pad.me._pos.round()), str(Pad.me._used)]
	return s
