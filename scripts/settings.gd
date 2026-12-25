class_name Settings
extends RefCounted
## The player's settings: what each one is when nothing is saved, the file they are kept
## in between runs, and how each one is put to work (the window, the picture, the sound,
## the speed of a battle, the keys). The settings page (SettingsScreen) shows and changes
## them; the rest of the game asks here.

const FILE := "user://settings.cfg"

## Every setting as "section/key", with its value when nothing is saved.
const DEFAULTS := {
	# 0 windowed, 1 borderless fullscreen, 2 exclusive fullscreen.
	"display/mode": 0,
	"display/resolution": "1600x900",
	"display/screen": 0,
	# 0 off, 1 on, 2 adaptive.
	"display/vsync": 1,
	# Frames per second at most; 0 = no limit.
	"display/max_fps": 0,
	"display/show_fps": false,
	# Whether the picture takes the screen's own shape, where that is on offer (see
	# fill_offered). Off, it keeps 16:9 and leaves black bars beside or above it.
	"display/fill_screen": false,
	# 0 off, 1 = 2x, 2 = 4x, 3 = 8x.
	"graphics/msaa": 2,
	# How much of the window's resolution the table is drawn at, in percent.
	"graphics/render_scale": 100,
	"graphics/shake": true,
	"display/cards_lit": false,
	"audio/sound": true,
	"audio/master": 100,
	"audio/sfx": 100,
	"audio/music": 100,
	"audio/mute_unfocused": false,
	# 0 normal, 1 fast, 2 very fast: see SPEEDS.
	"game/speed": 0,
	# Whether the expansions' cards are in play (the switch at the top left of the title
	# screen). Off: only the Core Set's cards are in the deck editor, and ready-made decks
	# that use an expansion's cards are not offered. The player's own decks always are.
	"game/expansions": true,
	"cards/back": "",
	# The player's avatar, an id from Avatars; "" is the default one. Everything under
	# "player/" is the player's own and stays when the settings are put back to defaults.
	"player/avatar": "",
	# What the player is called on their corner of the table and to an online opponent;
	# "" shows as "You" (there is no screen to set it yet).
	"player/name": "",
	# How the settings page looks: "book" (an open grimoire) or "card" (a card-framed panel).
	"ui/settings_style": "book",
	# The interface's language, a code from I18n.LANGS; "" follows the system.
	"ui/language": "",
	"keys/menu": KEY_ESCAPE,
	"keys/fullscreen": KEY_F11,
	"keys/auto": KEY_F1,
	# A controller (Pad): whether it is used, how fast its stick moves the pointer (in
	# percent), and its buttons. The buttons are numbered by where they sit (the engine's
	# JOY_BUTTON_*): the bottom one is A on an Xbox pad, Cross on a PlayStation one.
	"pad/on": true,
	"pad/speed": 100,
	"pad/click": JOY_BUTTON_A,
	"pad/back": JOY_BUTTON_B,
	"pad/look": JOY_BUTTON_X,
	"pad/main": JOY_BUTTON_Y,
	"pad/menu": JOY_BUTTON_START,
	"pad/prev": JOY_BUTTON_LEFT_SHOULDER,
	"pad/next": JOY_BUTTON_RIGHT_SHOULDER,
	"pad/auto": JOY_BUTTON_BACK,
}

const RESOLUTIONS := ["1280x720", "1366x768", "1600x900", "1920x1080", "2560x1440", "3840x2160"]
const FPS_LIMITS := [0, 30, 60, 90, 120, 144, 165, 240]
const SPEEDS := [1.0, 1.5, 2.0]
## The keys that can be changed: [setting, what it does].
const KEYS := [
	["keys/menu",
		"Open the menu, or go back"], #i18n
	["keys/fullscreen",
		"Fullscreen on and off"], #i18n
	["keys/auto",
		"Let the computer play your turn (not online)"], #i18n
]
## The controller buttons that can be changed: [action (Pad), what it does].
const PAD_KEYS := [
	["click",
		"Click: choose a card or a button; hold to drag"], #i18n
	["back",
		"Cancel a choice, or go back"], #i18n
	["look",
		"Look closely at a card (a right click)"], #i18n
	["main",
		"The main button: end your turn, confirm"], #i18n
	["menu",
		"Open the menu, or go back"], #i18n
	["prev",
		"The card before in your hand"], #i18n
	["next",
		"The card after in your hand"], #i18n
	["auto",
		"Let the computer play your turn (not online)"], #i18n
]
## What the sticks and the D-pad do: they cannot be changed.
const PAD_FIXED := [
	["Left stick", "Move the pointer"], #i18n
	["D-pad", "Jump to the nearest card or button"], #i18n
	["Right stick", "Scroll a list"], #i18n
]
## The buttons' names on each kind of controller, by where they sit.
const PAD_NAMES := {
	"xbox": ["A", "B", "X", "Y", "View", "Xbox", "Menu", "LS", "RS", "LB", "RB"],
	"ps": ["Cross", "Circle", "Square", "Triangle", "Create", "PS", "Options", "L3", "R3", "L1", "R1"],
	"nintendo": ["B", "A", "Y", "X", "−", "Home", "+", "LS", "RS", "L", "R"],
}
const PAD_MORE := {JOY_BUTTON_MISC1: "Share", JOY_BUTTON_PADDLE1: "P1", JOY_BUTTON_PADDLE2: "P2",
	JOY_BUTTON_PADDLE3: "P3", JOY_BUTTON_PADDLE4: "P4", JOY_BUTTON_TOUCHPAD: "Touchpad"}
## The sound buses under Master: what the game plays, and music.
const BUS_SFX := "SFX"
const BUS_MUSIC := "Music"

static var _cf: ConfigFile
static var _started := false
static var _base_time := 1.0
static var _runtime: Runtime
## (Small, up in the corner: clear of the Back button the menus have below it.)
const FPS_AT := Vector2(8, 1)
static var _fps_pos := FPS_AT
## Whether a battle against the computer is being played: only then does the game
## speed setting hurry things along (menus, and online games, keep their own pace).
static var in_battle := false


static func _file() -> ConfigFile:
	if _cf == null:
		_cf = ConfigFile.new()
		_cf.load(FILE)
		# The older fullscreen switch.
		if not _cf.has_section_key("display", "mode") and bool(_cf.get_value("display", "fullscreen", false)):
			_cf.set_value("display", "mode", 1)
	return _cf


static func default_of(key: String) -> Variant:
	if key == "cards/back":
		return Card.BACK_DEFAULT
	if key == "player/avatar":
		return Avatars.default_id()
	return DEFAULTS[key]


static func get_v(key: String) -> Variant:
	var at := key.split("/")
	return _file().get_value(at[0], at[1], default_of(key))


## Change a setting: it is saved and takes effect at once.
static func set_v(key: String, value: Variant) -> void:
	var at := key.split("/")
	_file().set_value(at[0], at[1], value)
	if key == "display/mode":
		_cf.set_value("display", "fullscreen", int(value) != 0)
	_cf.save(FILE)
	apply(key)


## Put every setting back to what it is when nothing is saved.
static func restore_defaults() -> void:
	for key: String in DEFAULTS:
		if key.begins_with("player/"):
			continue
		var at := key.split("/")
		_file().set_value(at[0], at[1], default_of(key))
	_cf.set_value("display", "fullscreen", false)
	_cf.save(FILE)
	for key: String in ["display/mode", "display/fill_screen", "display/vsync", "display/max_fps", "display/show_fps", "graphics/msaa", "graphics/render_scale", "display/cards_lit", "audio/master", "game/speed", "cards/back", "ui/language"]:
		apply(key)


## Called when the game starts (and again whenever its scene is loaded anew): the first
## call puts the saved settings to work.
static func start() -> void:
	if _started:
		return
	_started = true
	_base_time = Engine.time_scale
	var tree := Engine.get_main_loop() as SceneTree
	_runtime = Runtime.new()
	tree.root.add_child.call_deferred(_runtime)
	tree.root.add_child.call_deferred(Pad.new())
	tree.root.add_child.call_deferred(Touch.new())
	if InputDebug.wanted():
		tree.root.add_child.call_deferred(InputDebug.new())
	_buses()
	I18n.start()
	# The window is left as it opened unless the player has chosen otherwise; a run
	# started by a script keeps it where it opened (on the screen `--screen` chose).
	if background_run():
		pass
	elif int(get_v("display/mode")) != 0 or _file().has_section_key("display", "resolution"):
		apply("display/mode")
	for key: String in ["display/fill_screen", "display/vsync", "display/max_fps", "display/show_fps", "graphics/msaa", "graphics/render_scale", "audio/master"]:
		apply(key)


## True for a run started by a script (--bg, or a test, screenshot or bot run): its
## window must not take the focus from the app you are using, nor take on the saved
## window mode (fullscreen on your main screen).
static func background_run() -> bool:
	for a in OS.get_cmdline_user_args():
		if a == "--bg" or a == "--test" or a == "--auto" or a.begins_with("--net-bot") \
				or a.begins_with("--shots=") or a.begins_with("--snap=") \
				or a.begins_with("--ui-audit=") or a.begins_with("--faces=") or a.begins_with("--pad-demo=") \
				or a.begins_with("--card-check"):
			return true
	return false


static func apply(key: String) -> void:
	var tree := Engine.get_main_loop() as SceneTree
	match key:
		"display/mode", "display/resolution", "display/screen":
			_apply_window()
		"display/vsync":
			var modes := [DisplayServer.VSYNC_DISABLED, DisplayServer.VSYNC_ENABLED, DisplayServer.VSYNC_ADAPTIVE]
			DisplayServer.window_set_vsync_mode(modes[clampi(int(get_v(key)), 0, 2)])
		"display/fill_screen":
			if fill_offered():
				tree.root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND if bool(get_v(key)) else Window.CONTENT_SCALE_ASPECT_KEEP
		"display/max_fps":
			Engine.max_fps = int(get_v(key))
		"display/show_fps":
			if _runtime != null:
				_runtime.show_fps(bool(get_v(key)))
		"graphics/msaa":
			var levels := [Viewport.MSAA_DISABLED, Viewport.MSAA_2X, Viewport.MSAA_4X, Viewport.MSAA_8X]
			tree.root.msaa_3d = levels[clampi(int(get_v(key)), 0, 3)]
		"graphics/render_scale":
			tree.root.scaling_3d_scale = clampf(float(get_v(key)) / 100.0, 0.5, 1.0)
		"display/cards_lit":
			Card.set_lit(bool(get_v(key)))
		"audio/sound", "audio/master", "audio/sfx", "audio/music", "audio/mute_unfocused":
			_apply_audio()
		"game/speed":
			Engine.time_scale = time_scale()
		"cards/back":
			Card.set_back(Card.load_back(String(get_v(key))))
		"ui/language":
			I18n.set_lang(String(get_v(key)))


# ── the window ───────────────────────────────────────────────────────────────

static func resolution() -> Vector2i:
	var parts := String(get_v("display/resolution")).split("x")
	if parts.size() != 2 or int(parts[0]) < 640 or int(parts[1]) < 360 \
			or absf(float(parts[0]) / float(parts[1]) - 16.0 / 9.0) > 0.01:
		return Vector2i(1600, 900)
	return Vector2i(int(parts[0]), int(parts[1]))


## The window sizes on offer: those that fit the screen the game is on, and the one in use.
static func resolutions() -> Array:
	var area := DisplayServer.screen_get_size(DisplayServer.window_get_current_screen())
	var r_now := resolution()
	var now := "%dx%d" % [r_now.x, r_now.y]
	var out: Array = []
	for r: String in RESOLUTIONS:
		var p := r.split("x")
		if r == now or (int(p[0]) <= area.x and int(p[1]) <= area.y):
			out.append(r)
	if not out.has(now):
		out.append(now)
	return out


static func _apply_window() -> void:
	var mode := clampi(int(get_v("display/mode")), 0, 2)
	var screen := clampi(int(get_v("display/screen")), 0, DisplayServer.get_screen_count() - 1)
	if mode == 0:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		var area := DisplayServer.screen_get_usable_rect(screen)
		var res := resolution()
		var fit := minf(1.0, minf(float(area.size.x) / res.x, float(area.size.y) / res.y))
		res = Vector2i(roundi(res.x * fit), roundi(res.y * fit))
		DisplayServer.window_set_size(res)
		DisplayServer.window_set_position(area.position + (area.size - res) / 2)
	else:
		if DisplayServer.window_get_current_screen() != screen:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
			DisplayServer.window_set_current_screen(screen)
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if mode == 1 else DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN)


## Whether "Fill the screen" is on offer: on a phone or a handheld, whose screen has the
## shape it has (4:3 on some, far wider than 16:9 on others). On a computer the window is
## 16:9 by its resolution. Every screen of the game lays itself out by the shape it is
## given: the table shows more floor (Table.fit_view), menus keep their middle.
static func fill_offered() -> bool:
	return OS.has_feature("mobile")


static func fullscreen() -> bool:
	return int(get_v("display/mode")) != 0


## Fullscreen on or off, as the fullscreen key does it: on goes back to the kind of
## fullscreen used last.
static func set_fullscreen(on: bool) -> void:
	if on:
		set_v("display/mode", maxi(int(_file().get_value("display", "last_full", 1)), 1))
	else:
		if fullscreen():
			_file().set_value("display", "last_full", int(get_v("display/mode")))
		set_v("display/mode", 0)


# ── sound ────────────────────────────────────────────────────────────────────

static func _buses() -> void:
	for bus: String in [BUS_SFX, BUS_MUSIC]:
		if AudioServer.get_bus_index(bus) < 0:
			AudioServer.add_bus()
			var i := AudioServer.bus_count - 1
			AudioServer.set_bus_name(i, bus)
			AudioServer.set_bus_send(i, "Master")


static func _apply_audio() -> void:
	_buses()
	var away := bool(get_v("audio/mute_unfocused")) and _runtime != null and not _runtime.focused
	AudioServer.set_bus_mute(0, away or not bool(get_v("audio/sound")))
	for pair: Array in [["Master", "audio/master"], [BUS_SFX, "audio/sfx"], [BUS_MUSIC, "audio/music"]]:
		var v := clampf(float(get_v(pair[1])) / 100.0, 0.0, 1.0)
		var i := AudioServer.get_bus_index(pair[0])
		AudioServer.set_bus_volume_db(i, linear_to_db(maxf(v, 0.0001)))
		if i != 0:
			AudioServer.set_bus_mute(i, v <= 0.0)


# ── the game ─────────────────────────────────────────────────────────────────

## How fast time runs now: the speed the game was started at, hurried by the game speed
## setting while a battle against the computer is being played.
static func time_scale() -> float:
	return _base_time * (SPEEDS[clampi(int(get_v("game/speed")), 0, SPEEDS.size() - 1)] if in_battle else 1.0)


static func key(action: String) -> int:
	return int(get_v("keys/" + action))


static func key_name(code: int) -> String:
	return OS.get_keycode_string(code) if code != KEY_NONE else I18n.t("None")


## The controller button for `action` (one of PAD_KEYS).
static func pad(action: String) -> int:
	return int(get_v("pad/" + action))


## What a controller button is called on the controller in use: "A" on an Xbox pad,
## "Cross" on a PlayStation one, "B" on a Switch one (the same, bottom, button).
static func pad_name(b: int) -> String:
	var names: Array = PAD_NAMES[pad_kind()]
	if b >= 0 and b < names.size():
		return names[b]
	if PAD_MORE.has(b):
		return PAD_MORE[b]
	return I18n.t("Button %d") % b


## The kind of controller connected first (Xbox's names when there is none).
static func pad_kind() -> String:
	for d: int in Input.get_connected_joypads():
		var n := Input.get_joy_name(d).to_lower()
		var vendor := int(Input.get_joy_info(d).get("vendor_id", 0))
		if vendor == 0x054c or "playstation" in n or "dualsense" in n or "dualshock" in n or n.begins_with("ps"):
			return "ps"
		if vendor == 0x057e or "nintendo" in n or "switch" in n or "joy-con" in n:
			return "nintendo"
		return "xbox"
	return "xbox"


## Whether the game is the window in front.
static func focused() -> bool:
	return _runtime == null or _runtime.focused


## Where the frames-per-second counter is drawn: its usual corner, or `at` while
## something else (a duel's corner panel) has that corner.
static func fps_at(at := FPS_AT) -> void:
	if _runtime != null and _runtime._fps != null:
		_runtime._fps.position = at
	_fps_pos = at


## Whether `event` is the key for `action` going down.
static func pressed(event: InputEvent, action: String) -> bool:
	return event is InputEventKey and event.pressed and not event.echo and event.keycode == key(action) and event.keycode != KEY_NONE


## Lives above every scene: the frames-per-second counter, and the hush when the game
## is not the window in front.
class Runtime extends CanvasLayer:
	var focused := true
	var _fps: Label
	var _t := 0.0

	func _ready() -> void:
		layer = 100
		process_mode = Node.PROCESS_MODE_ALWAYS
		_fps = Label.new()
		_fps.position = Settings._fps_pos
		_fps.add_theme_font_size_override("font_size", 14)
		_fps.add_theme_color_override("font_color", Color(1.0, 0.92, 0.7))
		_fps.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
		_fps.add_theme_constant_override("outline_size", 5)
		_fps.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_fps)
		show_fps(bool(Settings.get_v("display/show_fps")))
		# Every button gets the pointing hand (the system cursors, see Cursors).
		Cursors.install()

	func show_fps(on: bool) -> void:
		if _fps != null:
			_fps.visible = on
			set_process(on)

	func _process(dt: float) -> void:
		_t -= dt / maxf(Engine.time_scale, 0.001)
		if _t <= 0.0:
			_t = 0.25
			_fps.text = tr("%d FPS") % Engine.get_frames_per_second()

	func _notification(what: int) -> void:
		if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_APPLICATION_FOCUS_IN:
			focused = what == NOTIFICATION_APPLICATION_FOCUS_IN
			Settings._apply_audio()
