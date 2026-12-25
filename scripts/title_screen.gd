class_name TitleScreen
extends CanvasLayer
## The first screen: one of several painted scenes, the game's name over it, and the menu
## laid out the way that scene asks (ribbons down the left, words along the foot, signs on
## a wall...). A scene and a logo are picked at random each time the screen loads.
## Singleplayer opens its own short menu in the same place; Settings and the question
## before leaving are laid over this screen; Multiplayer and Vs. Computers lead away from
## it, and the game is told which.
## The pictures are in art/ui/title: scene_NN.jpg (the painting, with no words on it),
## logo_NN.png (the name, on nothing), piece_*.png (what a menu option is written on, and
## piece_*_on.png the same option chosen) and fx_*.png (what drifts through the scenes).
## While the scenes are being chosen, a bar at the top right steps through them.

## Where the player is going: "online" (the Online Multiplayer screen), "decks" (deck
## selection, for a battle against the computer) or "tutorial" (the tutorial duel).
signal chosen(where: String)

## The menus: [id, what the button says, the line shown while the mouse is on it, whether
## it can be pressed].
const MAIN := [
	["single",
		"Singleplayer", "Travel the six realms in the adventure.", true], #i18n
	["online",
		"Multiplayer", "Play a friend online: host a game, or join one.", true], #i18n
	["decks",
		"Vs. Computers", "Choose a deck and battle the computer.", true], #i18n
	["settings",
		"Settings", "Display, graphics, sound, the game and its keys.", true], #i18n
	["exit",
		"Exit", "Leave the game.", true], #i18n
]
const SINGLE := [
	["tutorial",
		"Tutorial", "Learn to duel, step by step, with Oriel of the Archive.", true], #i18n
	["new",
		"New Game", "The adventure is not ready yet.", false], #i18n
	["continue",
		"Continue", "The adventure is not ready yet.", false], #i18n
	["main",
		"Go Back", "Back to the main menu.", true], #i18n
]

## The size every scene is laid out for; the whole scene is scaled to cover the window.
const SIZE := Vector2(1600, 900)
## The widest a row of options may be (a margin of 60 each side).
const ROW_MOST := 1480.0
const CREAM := Color(0.97, 0.94, 0.85)
const NAVY := Color(0.11, 0.12, 0.25)
## The midnight navy of scene 29's words and logo (measured from its design).
const INK29 := Color8(27, 50, 98)
const WOOD := Color(0.27, 0.13, 0.04)
const RUST := Color(0.62, 0.22, 0.04)

## The scenes. `wears` is the name (of LOGOS) the scene shows and `points` its pointer (of
## PTRS), both as chosen for it. `logo` is the box the name is fitted in. `flow` "v" is a column whose
## first option's top left corner is `at`; "h" is a row centred on `at`. `size` and `gap`
## are an option's size and the space between two. `plate` is the picture an option is
## written on ("" = bare words), `ink` and `hot` its colour at rest and under the mouse,
## `edge` whether the words get a dark outline (for words straight on the painting),
## `star` whether each option has a star above it, `hint` where the line about the option
## under the mouse is centred, `head` false where there is no room to name a submenu.
## How the option under the mouse is shown: `on` is the picture of a chosen option, laid
## over (or behind the words of) that option; `ptr` true for a pointer (one of
## PTRS) that glides to it. `loose` scales how far the options lean and stagger (1 when left out).
## `on_size` sets the lit picture's size outright (centred on the option) and `on_add` draws it
## as added light; `still` keeps the options from swaying; `face` "text" sets the words in the
## regular serif; `card` is where the turning card (TitleCard) is drawn; `crystal` lays the
## great crystal (TitleCrystal) over the stage. `fit` sizes each option to its words, `pad`
## past them on each side; `pill` draws the chosen option's mark as a rounded bar of that
## colour, the option's size; `words` is the colour of the line about an option (cream with
## an outline when left out); `curtain` the colour the scene fades in from.
## The scene the title shows (by id). The others are kept, switched off; --scene=N shows
## one of them for screenshots.
const SCENE_ON := "29"
const SCENES := [
	{"id": "29", "wears": "29", "name": "The Great Crystal", "logo": Rect2(394, 617, 814, 80), "flow": "h", "at": Vector2(818, 792),
		"size": Vector2(0, 75), "gap": 25, "pad": 41, "fit": true, "plate": "", "ink": INK29, "hot": Color(0.953, 0.949, 0.937), "edge": false, "star": false, "font": 37,
		"hint": Vector2(800, 846), "head": false, "on": "", "pill": INK29, "still": true, "loose": 0.0, "crystal": true, "words": INK29, "curtain": Color(0.996, 0.955, 0.9)},
	{"id": "26", "wears": "26", "name": "One Card", "logo": Rect2(414, 10, 773, 116), "flow": "v", "at": Vector2(540, 534),
		"size": Vector2(520, 58), "gap": 7, "plate": "", "ink": CREAM, "hot": Color(1.0, 0.99, 0.95), "edge": false, "star": false, "font": 43, "face": "text",
		"hint": Vector2(800, 866), "head": false, "on": "piece_glow_on", "on_size": Vector2(730, 104), "on_add": true, "still": true, "loose": 0.0, "card": Rect2(360, 118, 880, 470)},
	{"id": "06", "wears": "54", "name": "The Champions", "logo": Rect2(50, 16, 620, 300), "flow": "v", "at": Vector2(90, 330),
		"size": Vector2(360, 64), "gap": 12, "plate": "piece_ribbon", "ink": NAVY, "hot": RUST, "edge": false, "star": false, "font": 26, "hint": Vector2(800, 850), "on": "piece_ribbon_on"},
	{"id": "07", "wears": "41", "name": "The Rose Window", "logo": Rect2(50, 8, 590, 195), "flow": "v", "at": Vector2(193, 305),
		"size": Vector2(300, 68), "gap": 8, "plate": "", "ink": Color(0.21, 0.19, 0.32), "hot": UiKit.GOLD, "edge": false, "star": false, "font": 29, "hint": Vector2(800, 850), "on": "piece_bar_on", "loose": 0.35},
	{"id": "09", "wears": "37", "points": "36", "name": "Duel at Dawn", "logo": Rect2(430, 16, 740, 260), "flow": "h", "at": Vector2(800, 832),
		"size": Vector2(260, 60), "gap": 16, "plate": "", "ink": CREAM, "hot": UiKit.GOLD, "edge": true, "star": false, "font": 28, "hint": Vector2(800, 754), "ptr": true},
	{"id": "11", "wears": "37", "points": "01", "name": "One Shard", "logo": Rect2(330, 432, 940, 336), "flow": "h", "at": Vector2(800, 810),
		"size": Vector2(260, 60), "gap": 16, "plate": "", "ink": CREAM, "hot": UiKit.GOLD, "edge": true, "star": false, "font": 26, "hint": Vector2(800, 854), "head": false, "ptr": true},
	{"id": "12", "wears": "44", "name": "The Card Shop", "logo": Rect2(30, 20, 450, 250), "flow": "v", "at": Vector2(62, 300),
		"size": Vector2(380, 70), "gap": 12, "plate": "piece_sign", "ink": WOOD, "hot": Color(0.6, 0.12, 0.03), "edge": false, "star": false, "font": 26, "hint": Vector2(900, 850), "on": "piece_sign_on"},
	{"id": "13", "wears": "24", "points": "09", "name": "The Star Chart", "logo": Rect2(420, 8, 760, 235), "flow": "h", "at": Vector2(800, 790),
		"size": Vector2(260, 56), "gap": 16, "plate": "", "ink": CREAM, "hot": UiKit.GOLD, "edge": true, "star": true, "font": 24, "hint": Vector2(800, 846), "ptr": true},
	{"id": "17", "wears": "47", "name": "The Collector's Box", "logo": Rect2(40, 12, 640, 225), "flow": "v", "at": Vector2(1110, 330),
		"size": Vector2(430, 74), "gap": 12, "plate": "piece_tab", "ink": NAVY, "hot": UiKit.GOLD, "edge": false, "star": false, "font": 28, "hint": Vector2(800, 850), "on": "piece_tab_on"},
	{"id": "20", "wears": "57", "name": "The Living Card", "logo": Rect2(472, 18, 656, 76), "flow": "h", "at": Vector2(790, 814),
		"size": Vector2(220, 44), "gap": 6, "plate": "", "ink": NAVY, "hot": UiKit.GOLD, "edge": false, "star": false, "font": 25, "hint": Vector2(790, 700), "head": false, "on": "piece_bar_on", "loose": 0.5},
]

## The names: [the picture's number, a short description].
const LOGOS := [
	["26", "One Card"], ["29", "Great Crystal"], ["10", "Key Art"], ["15", "Cut Paper"], ["19", "Competitive"], ["24", "Anime Title"],
	["37", "Flowing Aether"], ["41", "Fox Mascot"], ["44", "Seal, Breaking"], ["48", "Seal, Key Art"],
	["50", "Seal, Competitive"], ["54", "Seal, Anime (flat)"], ["56", "Seal, Anime"],
	["60", "Seal, Shattering"], ["62", "Seal, Aether (flat)"], ["64", "Seal, Aether"], ["43", "Seal left, Breaking"], ["47", "Seal left, Key Art"], ["51", "Seal left, Competitive"], ["57", "Seal left, Anime"], ["61", "Seal left, Shattering"],
]

## The pointers (ptr_NN.png, each pointing right): [the picture's number, its name, and
## for one whose point is not at mid height, how far down to draw it, in pointer widths].
const PTRS := [["01", "Crystal in Gold"], ["07", "Crystal Chevron"], ["08", "Crystal Blade", 0.17], ["09", "Filigree Arrow"],
	["15", "Deco Chevrons"], ["27", "Fox Tail"], ["35", "Crystal Key"], ["36", "Quill", -0.09]]
## A pointer is sized to the words it points at: this many times the font size tall, but
## no wider than that many, with this much space between its point and the words.
const PTR_TALL := 1.5
const PTR_LONG := 2.8
const PTR_GAP := 12.0

## The six colours of the fallen crystal, for shards and motes.
const SIX := [Color(1.0, 0.5, 0.12), Color(0.25, 0.6, 1.0), Color(0.3, 0.95, 0.4), Color(1.0, 0.88, 0.2), Color(0.68, 0.38, 1.0), Color(0.95, 0.97, 1.0)]
## How many painted crystal shards there are (fx_shard_N.png); a "shard" entry of FX is
## shared out among them, so no two falling next to each other need look alike.
const SHARDS := 6
const WARM := [Color(1.0, 0.86, 0.5), Color(1.0, 0.97, 0.85)]
const COOL := [Color(1.0, 1.0, 1.0), Color(0.75, 0.85, 1.0)]

## What drifts through each scene, by the scene's number. Each entry is one kind of
## particle: `tex` (art/ui/title/fx_<tex>.png), `n` how many, `life` seconds, `at` and
## `box` the middle and half-size of where they start, `dir`/`spread`/`speed` (least,
## most) how they set off, `grav`, `size` (least, most), `spin` and `turn` (degrees a
## second, and at the start), `orbit` (turns a second around `at`), `tint` their colours,
## `add` for light that adds to the painting, `pulse` to swell and shrink (a twinkle),
## `align` to point along their path, `clip` a window they are only seen through.
const FX := {
	"06": [
		{"tex": "shard", "n": 24, "life": 9.0, "at": Vector2(800, -50), "box": Vector2(840, 10), "dir": Vector2(-0.15, 1), "spread": 6.0, "speed": Vector2(60, 130), "size": Vector2(0.22, 0.55), "spin": Vector2(-30, 30), "turn": Vector2(-20, 20), "tint": SIX},
		{"tex": "spark", "n": 22, "life": 2.4, "at": Vector2(800, 450), "box": Vector2(800, 450), "size": Vector2(0.12, 0.4), "tint": WARM, "add": true, "pulse": true},
		{"tex": "petal", "n": 9, "life": 9.0, "at": Vector2(-30, 640), "box": Vector2(10, 220), "dir": Vector2(1, -0.1), "spread": 20.0, "speed": Vector2(50, 110), "grav": Vector2(0, 6), "size": Vector2(0.3, 0.55), "spin": Vector2(-90, 90), "turn": Vector2(0, 360), "tint": [Color(1, 1, 1), Color(1.0, 0.86, 0.95)]},
	],
	"07": [
		{"tex": "glow", "n": 60, "life": 7.0, "at": Vector2(1010, 440), "box": Vector2(480, 380), "dir": Vector2(-0.4, -1), "spread": 60.0, "speed": Vector2(4, 16), "size": Vector2(0.06, 0.2), "tint": [Color(1.0, 0.86, 0.5), Color(1.0, 0.8, 1.0), Color(0.7, 1.0, 0.9), Color(0.8, 0.85, 1.0)], "add": true, "pulse": true},
		{"tex": "glow", "n": 9, "life": 1.8, "at": Vector2(40, 606), "box": Vector2(10, 4), "dir": Vector2(0, -1), "spread": 18.0, "speed": Vector2(30, 70), "size": Vector2(0.05, 0.13), "tint": [Color(1.0, 0.6, 0.2), Color(1.0, 0.88, 0.45)], "add": true},
		{"tex": "glow", "n": 9, "life": 1.8, "at": Vector2(672, 630), "box": Vector2(10, 4), "dir": Vector2(0, -1), "spread": 18.0, "speed": Vector2(30, 70), "size": Vector2(0.05, 0.13), "tint": [Color(1.0, 0.6, 0.2), Color(1.0, 0.88, 0.45)], "add": true},
		{"tex": "glow", "n": 9, "life": 1.8, "at": Vector2(1536, 606), "box": Vector2(10, 4), "dir": Vector2(0, -1), "spread": 18.0, "speed": Vector2(30, 70), "size": Vector2(0.05, 0.13), "tint": [Color(1.0, 0.6, 0.2), Color(1.0, 0.88, 0.45)], "add": true},
	],
	"09": [
		{"tex": "glow", "n": 40, "life": 4.0, "at": Vector2(360, 330), "box": Vector2(300, 180), "dir": Vector2(0.3, -1), "spread": 40.0, "speed": Vector2(15, 50), "size": Vector2(0.05, 0.18), "tint": [Color(1.0, 0.6, 0.2), Color(1.0, 0.9, 0.5)], "add": true},
		{"tex": "spark", "n": 24, "life": 2.2, "at": Vector2(1240, 300), "box": Vector2(300, 160), "size": Vector2(0.12, 0.38), "tint": [Color(0.6, 0.85, 1.0), Color(1, 1, 1)], "add": true, "pulse": true},
		{"tex": "glow", "n": 30, "life": 6.0, "at": Vector2(800, 640), "box": Vector2(700, 160), "dir": Vector2(0, -1), "spread": 30.0, "speed": Vector2(5, 18), "size": Vector2(0.04, 0.12), "tint": WARM, "add": true, "pulse": true},
	],
	"11": [
		{"tex": "shard", "n": 20, "life": 6.0, "at": Vector2(900, -70), "box": Vector2(950, 10), "dir": Vector2(-0.35, 1), "spread": 4.0, "speed": Vector2(160, 300), "size": Vector2(0.18, 0.45), "tint": SIX, "align": true},
		{"tex": "spark", "n": 36, "life": 2.6, "at": Vector2(800, 450), "box": Vector2(800, 450), "size": Vector2(0.1, 0.35), "tint": COOL, "add": true, "pulse": true},
		{"tex": "glow", "n": 30, "life": 5.0, "at": Vector2(800, 520), "box": Vector2(280, 60), "dir": Vector2(0, 1), "spread": 50.0, "speed": Vector2(8, 30), "size": Vector2(0.05, 0.16), "tint": SIX, "add": true, "pulse": true},
	],
	"12": [
		{"tex": "glow", "n": 45, "life": 8.0, "at": Vector2(900, 430), "box": Vector2(650, 380), "dir": Vector2(0.3, -1), "spread": 80.0, "speed": Vector2(3, 12), "size": Vector2(0.04, 0.12), "tint": [Color(1.0, 0.85, 0.55)], "add": true, "pulse": true},
		{"tex": "glow", "n": 9, "life": 3.2, "at": Vector2(1246, 520), "box": Vector2(10, 4), "dir": Vector2(0.06, -1), "spread": 14.0, "speed": Vector2(18, 34), "size": Vector2(0.3, 0.75), "tint": [Color(1, 1, 1, 0.3)], "pulse": true},
		{"tex": "shard", "n": 8, "life": 3.0, "at": Vector2(1420, 70), "box": Vector2(200, 6), "dir": Vector2(-0.3, 1), "spread": 3.0, "speed": Vector2(120, 200), "size": Vector2(0.1, 0.22), "tint": SIX, "align": true, "clip": Rect2(1190, 90, 400, 380)},
	],
	"13": [
		{"tex": "spark", "n": 50, "life": 3.0, "at": Vector2(800, 300), "box": Vector2(800, 300), "size": Vector2(0.1, 0.4), "tint": [Color(1, 1, 1), Color(1.0, 0.9, 0.6), Color(0.75, 0.85, 1.0)], "add": true, "pulse": true},
		{"tex": "spark", "n": 40, "life": 1.8, "at": Vector2(800, 745), "box": Vector2(800, 140), "size": Vector2(0.06, 0.22), "tint": COOL, "add": true, "pulse": true},
		{"tex": "shard", "n": 1, "life": 7.0, "at": Vector2(1500, -40), "box": Vector2(500, 10), "dir": Vector2(-1, 0.55), "spread": 3.0, "speed": Vector2(700, 900), "size": Vector2(0.28, 0.36), "tint": COOL, "add": true, "align": true},
		{"tex": "glow", "n": 24, "life": 7.0, "at": Vector2(800, 330), "box": Vector2(780, 260), "dir": Vector2(0, -1), "spread": 90.0, "speed": Vector2(2, 9), "size": Vector2(0.04, 0.1), "tint": WARM, "add": true, "pulse": true},
	],
	"17": [
		{"tex": "spark", "n": 10, "life": 1.4, "at": Vector2(448, 790), "box": Vector2(320, 45), "size": Vector2(0.15, 0.45), "tint": SIX, "add": true, "pulse": true},
		{"tex": "spark", "n": 8, "life": 1.6, "at": Vector2(740, 560), "box": Vector2(640, 300), "size": Vector2(0.1, 0.35), "tint": WARM, "add": true, "pulse": true},
		{"tex": "glow", "n": 35, "life": 8.0, "at": Vector2(800, 400), "box": Vector2(800, 400), "dir": Vector2(0.2, -1), "spread": 90.0, "speed": Vector2(2, 10), "size": Vector2(0.03, 0.1), "tint": [Color(1.0, 0.9, 0.7)], "add": true, "pulse": true},
		{"tex": "petal", "n": 5, "life": 10.0, "at": Vector2(1500, 110), "box": Vector2(80, 40), "dir": Vector2(-0.4, 1), "spread": 30.0, "speed": Vector2(15, 35), "grav": Vector2(0, 4), "size": Vector2(0.25, 0.45), "spin": Vector2(-60, 60), "turn": Vector2(0, 360), "tint": [Color(1, 1, 1)]},
	],
	"20": [
		{"tex": "shard", "n": 24, "life": 5.0, "at": Vector2(770, 248), "box": Vector2(30, 30), "dir": Vector2(0, 1), "spread": 110.0, "speed": Vector2(40, 140), "size": Vector2(0.15, 0.45), "spin": Vector2(-40, 40), "turn": Vector2(0, 360), "tint": SIX, "clip": Rect2(20, 112, 1560, 668)},
		{"tex": "spark", "n": 30, "life": 2.2, "at": Vector2(790, 425), "box": Vector2(720, 290), "size": Vector2(0.1, 0.36), "tint": [Color(1, 1, 1), Color(1.0, 0.86, 0.5), Color(0.8, 0.75, 1.0)], "add": true, "pulse": true},
		{"tex": "petal", "n": 6, "life": 7.0, "at": Vector2(150, 650), "box": Vector2(120, 30), "dir": Vector2(1, -0.6), "spread": 40.0, "speed": Vector2(15, 40), "size": Vector2(0.25, 0.4), "spin": Vector2(-60, 60), "turn": Vector2(0, 360), "tint": [Color(1, 1, 1), Color(1.0, 0.86, 0.95)]},
	],
}

## How far each option leans (degrees) and steps aside (pixels), in a column and in a row.
const TILT_V := [-3.5, 2.0, -2.5, 3.0, -1.5]
const STEP_V := [0.0, 20.0, -8.0, 24.0, 6.0]
const TILT_H := [-2.5, 2.0, -1.5, 2.5, -2.0]
const STEP_H := [0.0, 8.0, -4.0, 9.0, 2.0]
## How far a chosen option's lit picture reaches past the option, as parts of its size.
const ON_GROW := Vector2(0.035, 0.16)

## The painting last shown here: the settings and online screens stand on the same one.
static var pic := "title/scene_11"

var _root: Control
var _stage: Control
## What must be seen whole on a screen of any shape (the name, the menu, the crystal): it
## lies on the stage, made smaller there by as much as the stage outgrows the screen (see
## _fit). `_fronts` are the stage-sized layers that take that size.
var _front: Control
var _fronts: Array[Control] = []
var _menu: Control
var _head: Label
var _hint: Label
var _page := "main"
var _scene := 0
var _logo := 0
var _ask: Control
var _settings: SettingsScreen
## The options showing: {b, rest (degrees), lit (the chosen picture), mark (its star), live}.
var _opts: Array[Dictionary] = []
## Which option the mouse is on, or -1.
var _hot := -1
var _ptr: Node2D
var _ptr_main: Sprite2D
var _ptr_glow: Sprite2D
var _ptr_to := Vector2.ZERO
var _ptr_sparks: CPUParticles2D
## Which pointer shows, the option it last went to, and the swell left from arriving there.
var _pointer := 0
var _ptr_at := -1
var _ptr_pop := 0.0
var _ptr_w := 80.0
var _t := 0.0
## For screenshots (--hot=N): the option shown as if the mouse were on it, or -1.
var _held := -1
## The card faces the turning card of scene 26 shows, and the back it shows between them
## (set by the game before the screen is added).
var faces: Array[Texture2D] = []
var back: Texture2D


func _ready() -> void:
	layer = 5
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_root)
	var under := ColorRect.new()
	under.color = Color(0.02, 0.03, 0.08)
	under.set_anchors_preset(Control.PRESET_FULL_RECT)
	under.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(under)
	_stage = Control.new()
	_stage.size = SIZE
	_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_stage)
	get_viewport().size_changed.connect(_fit)
	_fit()
	_expansion_switch()
	_scene = _find(SCENES, SCENE_ON, 0)
	var todo := []
	var asked := {}
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--scene="):
			_scene = _find(SCENES, arg.substr(8), _scene)
		elif arg.begins_with("--logo="):
			asked["logo"] = arg.substr(7)
		elif arg.begins_with("--ptr="):
			asked["ptr"] = arg.substr(6)
		elif arg.begins_with("--hot="):
			_held = int(arg.substr(6))
		elif arg.begins_with("--show="):
			todo.append(_press.bind(arg.substr(7)))
		elif arg.begins_with("--settings="):
			todo.append(_open_settings.bind(arg.substr(11)))
	_pair()
	if asked.has("logo"):
		_logo = _find(LOGOS, asked.logo, _logo)
	if asked.has("ptr"):
		_pointer = _find(PTRS, asked.ptr, _pointer)
	_dress()
	for c: Callable in todo:
		c.call_deferred()


## The switch at the top left: whether the expansions' cards are in play (Settings
## "game/expansions"; see Decks.premade()). It sits on the window's corner, outside the
## scaled scene, on a cream plate inked in the scenes' navy, so it reads over any painting.
func _expansion_switch() -> void:
	var plate := PanelContainer.new()
	plate.name = "ExpansionSwitch"
	plate.position = Vector2(18, 26)
	plate.mouse_filter = Control.MOUSE_FILTER_PASS
	var sb := UiKit.flat(Color(CREAM, 0.92), Color(INK29, 0.45), 12, 1, 0)
	sb.shadow_color = Color(0.1, 0.08, 0.05, 0.18)
	sb.shadow_size = 6
	sb.content_margin_left = 16
	sb.content_margin_right = 10
	sb.content_margin_top = 7
	sb.content_margin_bottom = 7
	plate.add_theme_stylebox_override("panel", sb)
	_root.add_child(plate)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	plate.add_child(row)
	var words := UiKit.label(row, "", 19, INK29)
	_exp_words = words
	words.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var size := Vector2(94, 35)
	var b := Button.new()
	b.name = "Toggle"
	b.toggle_mode = true
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.custom_minimum_size = size
	_exp_toggle = b
	_expansion_words()
	var empty := StyleBoxEmpty.new()
	for st: String in ["normal", "hover", "pressed", "hover_pressed", "disabled", "focus"]:
		b.add_theme_stylebox_override(st, empty)
	var off := UiKit.picture(b, "settings/toggle_off", Vector2.ZERO, size)
	var on := UiKit.picture(b, "settings/toggle_on", Vector2.ZERO, size)
	var now := Decks.expansions_on()
	b.set_pressed_no_signal(now)
	on.modulate.a = 1.0 if now else 0.0
	off.modulate.a = 0.0 if now else 1.0
	b.toggled.connect(func(yes: bool) -> void:
		Sfx.play("ui_toggle_on" if yes else "ui_toggle_off")
		Settings.set_v("game/expansions", yes)
		UiKit.tween(on, "modulate:a", 1.0 if yes else 0.0, 0.14)
		UiKit.tween(off, "modulate:a", 0.0 if yes else 1.0, 0.14))
	b.mouse_entered.connect(func() -> void:
		Sfx.play("ui_hover")
		UiKit.tween(b, "modulate", Color(1.1, 1.08, 1.02), 0.12))
	b.mouse_exited.connect(func() -> void: UiKit.tween(b, "modulate", Color.WHITE, 0.2))
	row.add_child(b)


## The switch's words, in the language of the moment: written again when it changes.
## It names the expansion it switches (a set's name stays in English in every language).
var _exp_words: Label
var _exp_toggle: Button


func _expansion_words() -> void:
	_exp_words.text = tr("Expansion: %s") % "Darkness Invasion"
	_exp_toggle.tooltip_text = tr("Darkness Invasion and every later set. Off: only Core Set cards in the deck editor, and no ready-made decks that use other cards. Your own decks are always there.")
	# (The plate is as wide as its words.)
	(_exp_words.get_parent().get_parent() as Control).reset_size.call_deferred()


## Give the scene the name and the pointer chosen for it.
func _pair() -> void:
	var sc: Dictionary = SCENES[_scene]
	_logo = _find(LOGOS, sc.get("wears", ""), _logo)
	_pointer = _find(PTRS, sc.get("points", ""), _pointer)


## Which entry of `list` has this number ("06" in a scene's id, "10" first in a logo).
func _find(list: Array, id: String, otherwise: int) -> int:
	for i in list.size():
		var e: Variant = list[i]
		var have: String = e.id if e is Dictionary else e[0]
		if have == id:
			return i
	return otherwise


## Scale the scene to cover the window, centred, whatever the window's shape. On a
## screen that is not 16:9 the painting then runs off two of its sides; the name and the
## menu are made smaller in its middle so that they still fit.
func _fit() -> void:
	var vs := get_viewport().get_visible_rect().size
	var s := maxf(vs.x / SIZE.x, vs.y / SIZE.y)
	_stage.scale = Vector2(s, s)
	_stage.position = (vs - SIZE * s) / 2.0
	var whole := minf(vs.x / SIZE.x, vs.y / SIZE.y) / s
	for c: Control in _fronts:
		c.pivot_offset = SIZE / 2.0
		c.scale = Vector2(whole, whole)


## Put the scene together and play it in: the painting fades up from the dark with what
## drifts through it, the name comes in large and settles to its size, then the menu
## arrives.
func _dress() -> void:
	for c: Node in _stage.get_children():
		_stage.remove_child(c)
		c.queue_free()
	_fronts.clear()
	_opts.clear()
	_hot = -1
	var sc: Dictionary = SCENES[_scene]
	var id: String = sc.id
	pic = "title/scene_" + id
	var bg := TextureRect.new()
	bg.texture = UiKit.tex(pic)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_SCALE
	bg.size = SIZE
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.add_child(bg)
	for d: Dictionary in FX.get(id, []):
		_drift(d)
	if sc.has("card"):
		var where: Rect2 = sc.card
		var card := TitleCard.new()
		card.faces = faces
		card.back = back
		card.position = where.position
		card.size = where.size
		card.pivot_offset = where.size / 2.0
		card.modulate.a = 0.0
		card.scale = Vector2.ONE * 0.86
		_stage.add_child(card)
		var rise := card.create_tween().set_parallel()
		rise.tween_property(card, "modulate:a", 1.0, 0.7).set_delay(0.5)
		rise.tween_property(card, "scale", Vector2.ONE, 0.9).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT).set_delay(0.5)
	if sc.get("crystal", false):
		var crystal := TitleCrystal.new()
		crystal.size = SIZE
		_stage.add_child(crystal)
		_fronts.append(crystal)
	var dark := ColorRect.new()
	dark.color = sc.get("curtain", Color(0.02, 0.03, 0.08))
	dark.size = SIZE
	dark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.add_child(dark)
	Sfx.play("title_intro")
	var up := dark.create_tween()
	up.tween_property(dark, "modulate:a", 0.0, 0.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	up.tween_callback(dark.queue_free)
	_front = Control.new()
	_front.size = SIZE
	_front.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.add_child(_front)
	_fronts.append(_front)
	var box: Rect2 = sc.logo
	var logo_id: String = LOGOS[_logo][0]
	var logo := TextureRect.new()
	logo.texture = UiKit.tex("title/logo_" + logo_id)
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	logo.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	logo.position = box.position
	logo.size = box.size
	logo.pivot_offset = box.size / 2.0
	logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	logo.scale = Vector2.ONE * 2.6
	logo.modulate.a = 0.0
	_front.add_child(logo)
	var land := logo.create_tween().set_parallel()
	land.tween_property(logo, "scale", Vector2.ONE, 0.6).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT).set_delay(0.4)
	land.tween_property(logo, "modulate:a", 1.0, 0.3).set_delay(0.4)
	land.tween_callback(func() -> void: Sfx.play("title_logo")).set_delay(0.4)
	_head = UiKit.label(_front, "", 28, CREAM)
	if id == "07":
		var stone: Color = sc.ink
		_head.add_theme_color_override("font_color", stone)
	else:
		_outline(_head, true)
	_head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_menu = Control.new()
	_menu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_front.add_child(_menu)
	_ptr = null
	_ptr_at = -1
	if sc.get("ptr", false):
		var ptr_tex := UiKit.tex("title/ptr_" + PTRS[_pointer][0])
		var letters: int = sc.font
		_ptr_w = ptr_tex.get_width() * minf(letters * PTR_TALL / ptr_tex.get_height(), letters * PTR_LONG / ptr_tex.get_width())
		_ptr = Node2D.new()
		_ptr.modulate.a = 0.0
		_front.add_child(_ptr)
		var lit := CanvasItemMaterial.new()
		lit.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		# Sparks shed from the pointer's tail, a glow at its point, then the pointer itself.
		_ptr_sparks = CPUParticles2D.new()
		_ptr_sparks.texture = UiKit.tex("title/fx_spark")
		_ptr_sparks.material = lit
		_ptr_sparks.amount = 10
		_ptr_sparks.lifetime = 0.9
		_ptr_sparks.local_coords = false
		_ptr_sparks.position = Vector2(-_ptr_w * 0.3, 0)
		_ptr_sparks.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
		_ptr_sparks.emission_rect_extents = Vector2(_ptr_w * 0.25, 8)
		_ptr_sparks.direction = Vector2.LEFT
		_ptr_sparks.spread = 35.0
		_ptr_sparks.initial_velocity_min = 20.0
		_ptr_sparks.initial_velocity_max = 60.0
		_ptr_sparks.gravity = Vector2.ZERO
		_ptr_sparks.scale_amount_min = 0.1
		_ptr_sparks.scale_amount_max = 0.28
		var swell := Curve.new()
		swell.add_point(Vector2(0.0, 0.0))
		swell.add_point(Vector2(0.3, 1.0))
		swell.add_point(Vector2(1.0, 0.0))
		_ptr_sparks.scale_amount_curve = swell
		_ptr_sparks.emitting = false
		_ptr.add_child(_ptr_sparks)
		_ptr_glow = Sprite2D.new()
		_ptr_glow.texture = UiKit.tex("title/fx_glow")
		_ptr_glow.material = lit
		_ptr_glow.position = Vector2(_ptr_w * 0.42, 0)
		_ptr.add_child(_ptr_glow)
		_ptr_main = Sprite2D.new()
		_ptr_main.texture = ptr_tex
		_ptr_main.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		_ptr.add_child(_ptr_main)
	var hint_at: Vector2 = sc.hint
	var ink: Color = sc.ink
	_hint = UiKit.label(_front, "", 20, sc.get("words", ink if id == "20" else CREAM), false)
	_outline(_hint, id != "20" and not sc.has("words"))
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint.position = Vector2(hint_at.x - 450.0, hint_at.y)
	_hint.size = Vector2(900, 30)
	if id == "20":
		# This scene's words are on the card's own text box: the line sits under the row.
		_hint.position.y = 842
	_fit()
	_show(_page, 1.0)


## Words composed here do not follow a change of language by themselves (the screen
## stays up under Settings), so they are written again in the new one.
func _notification(what: int) -> void:
	if what != NOTIFICATION_TRANSLATION_CHANGED or not is_node_ready() or _menu == null:
		return
	_expansion_words()
	var items: Array = SINGLE if _page == "single" else MAIN
	for i in mini(items.size(), _opts.size()):
		var b: Button = _opts[i].b
		b.text = tr(items[i][1])
	_hint.text = ""
	if _head.text != "":
		_head.text = tr("Singleplayer")


## Words that sit straight on the painting get a dark outline so they read anywhere.
func _outline(c: Control, on: bool) -> void:
	c.add_theme_constant_override("outline_size", 9 if on else 0)
	c.add_theme_color_override("font_outline_color", Color(0.03, 0.05, 0.14, 0.92))


## One kind of particle drifting through the scene (see FX).
func _drift(d: Dictionary) -> void:
	if d.tex == "shard":
		var many: int = d.n
		var big: Vector2 = d.get("size", Vector2.ONE)
		for v in SHARDS:
			# A lone shard (the shooting one) is the long spike.
			if many < SHARDS and v != 4:
				continue
			var one := d.duplicate()
			one.tex = "shard_%d" % (v + 1)
			one.n = maxi(1, roundi(many / float(SHARDS))) if many >= SHARDS else many
			one.size = big * 0.72
			# The painted shards carry their own colours; a tint would flatten them.
			one.tint = [Color.WHITE]
			_drift(one)
		return
	var p := CPUParticles2D.new()
	var tex_name: String = d.tex
	p.texture = UiKit.tex("title/fx_" + tex_name)
	p.amount = d.n
	p.lifetime = d.life
	p.preprocess = d.life
	p.local_coords = true
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = d.get("box", Vector2(4, 4))
	var dir: Vector2 = d.get("dir", Vector2.UP)
	p.direction = dir.normalized()
	p.spread = d.get("spread", 180.0)
	var speed: Vector2 = d.get("speed", Vector2.ZERO)
	p.initial_velocity_min = speed.x
	p.initial_velocity_max = speed.y
	p.gravity = d.get("grav", Vector2.ZERO)
	var size: Vector2 = d.get("size", Vector2.ONE)
	p.scale_amount_min = size.x
	p.scale_amount_max = size.y
	var spin: Vector2 = d.get("spin", Vector2.ZERO)
	p.angular_velocity_min = spin.x
	p.angular_velocity_max = spin.y
	var turn: Vector2 = d.get("turn", Vector2.ZERO)
	p.angle_min = turn.x
	p.angle_max = turn.y
	var orbit: Vector2 = d.get("orbit", Vector2.ZERO)
	p.orbit_velocity_min = orbit.x
	p.orbit_velocity_max = orbit.y
	p.particle_flag_align_y = d.get("align", false)
	var tint: Array = d.get("tint", [Color.WHITE])
	var hues := Gradient.new()
	var offs := PackedFloat32Array()
	var cols := PackedColorArray()
	for i in tint.size():
		offs.append(float(i) / tint.size())
		cols.append(tint[i])
	if tint.size() == 1:
		offs.append(1.0)
		cols.append(tint[0])
	# Each particle takes one of the colours whole, not a blend of two neighbours.
	hues.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CONSTANT
	hues.offsets = offs
	hues.colors = cols
	p.color_initial_ramp = hues
	# Each one fades in, stays, and fades out, so none pops into or out of the scene.
	var fade := Gradient.new()
	fade.offsets = PackedFloat32Array([0.0, 0.15, 0.75, 1.0])
	fade.colors = PackedColorArray([Color(1, 1, 1, 0), Color.WHITE, Color.WHITE, Color(1, 1, 1, 0)])
	p.color_ramp = fade
	if d.get("pulse", false):
		var swell := Curve.new()
		swell.add_point(Vector2(0.0, 0.0))
		swell.add_point(Vector2(0.5, 1.0))
		swell.add_point(Vector2(1.0, 0.0))
		p.scale_amount_curve = swell
	if d.get("add", false):
		var lit := CanvasItemMaterial.new()
		lit.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		p.material = lit
	var at: Vector2 = d.at
	if d.has("clip"):
		var hole: Rect2 = d.clip
		var view := Control.new()
		view.clip_contents = true
		view.position = hole.position
		view.size = hole.size
		view.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_stage.add_child(view)
		p.position = at - hole.position
		view.add_child(p)
	else:
		p.position = at
		_stage.add_child(p)


## Put a menu's options in place: each leans its own way and steps a little aside, and
## they fly in one after another, `wait` seconds from now.
func _show(page: String, wait := 0.0) -> void:
	_page = page
	for c: Node in _menu.get_children():
		_menu.remove_child(c)
		c.queue_free()
	_opts.clear()
	_hot = -1
	var items: Array = SINGLE if page == "single" else MAIN
	var sc := _fit_row(SCENES[_scene], items)
	var at: Vector2 = sc.at
	var size: Vector2 = sc.size
	var gap: int = sc.gap
	var star: bool = sc.star
	var flow: String = sc.flow
	var loose: float = sc.get("loose", 1.0)
	_hint.text = ""
	# Options may be as wide as their words (`fit`), so they are made first, then laid out.
	var btns: Array[Button] = []
	var wide := (items.size() - 1) * gap
	for i in items.size():
		btns.append(_option(sc, items[i], i))
		wide += btns[i].size.x
	var x := -wide / 2.0
	for i in items.size():
		var b := btns[i]
		var home: Vector2
		var from: Vector2
		if flow == "v":
			home = at + Vector2(STEP_V[i % 5] * loose, i * (size.y + gap))
			from = home + Vector2(-520.0 if at.x < SIZE.x / 2.0 else 520.0, 0)
		else:
			home = at + Vector2(x, -size.y / 2.0 + STEP_H[i % 5] * loose)
			from = home + Vector2(0, 170)
		x += b.size.x + gap
		var lean: float = (TILT_V[i % 5] if flow == "v" else TILT_H[i % 5]) * loose
		_opts[i].rest = lean
		b.position = from
		b.rotation = deg_to_rad(lean * 3.0)
		b.modulate.a = 0.0
		_menu.add_child(b)
		var tw := b.create_tween().set_parallel()
		var after := wait + 0.07 * i
		tw.tween_property(b, "position", home, 0.36).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_delay(after)
		tw.tween_property(b, "modulate:a", 1.0, 0.16).set_delay(after)
	Sfx.play("menu_whoosh")
	var headed: bool = sc.get("head", true)
	_head.text = tr("Singleplayer") if page == "single" and headed else ""
	_head.size = Vector2(size.x if flow == "v" else 600.0, 40)
	if flow == "v":
		_head.position = at - Vector2(0, 52)
	else:
		_head.position = Vector2(at.x - 300.0, at.y - size.y / 2.0 - (88.0 if star else 50.0))
	if _head.text != "":
		UiKit.appear(_head, wait, 0.2)


## A row of options as wide as their words (`fit`), set smaller all over (letters, the
## space round them and between them) when the words of a language would not fit in
## ROW_MOST.
func _fit_row(sc: Dictionary, items: Array) -> Dictionary:
	if sc.flow != "h" or not sc.get("fit", false):
		return sc
	var font: Font = CardFace.text_font() if sc.get("face", "") == "text" else CardFace.title_font()
	var out := sc.duplicate()
	var k := 1.0
	while k > 0.6:
		out.font = roundi(float(sc.font) * k)
		out.pad = float(sc.get("pad", 20)) * k
		out.gap = roundi(float(sc.gap) * k)
		var wide: float = (items.size() - 1) * out.gap
		for item: Array in items:
			wide += ceilf(font.get_string_size(tr(item[1]), HORIZONTAL_ALIGNMENT_LEFT, -1, out.font).x + out.pad * 2.0)
		if wide <= ROW_MOST:
			break
		k -= 0.02
	return out


## One option of the menu: bare words, or words on the scene's own plate. The picture of
## a chosen option, if the scene has one, lies on it unseen until the mouse comes.
func _option(sc: Dictionary, item: Array, index: int) -> Button:
	var ink: Color = sc.ink
	var hot: Color = sc.hot
	var fsize: int = sc.font
	var plate_name: String = sc.plate
	var on_name: String = sc.get("on", "")
	var star: bool = sc.star
	var edge: bool = sc.edge
	var size: Vector2 = sc.size
	var b := Button.new()
	b.text = tr(item[1])
	b.focus_mode = Control.FOCUS_NONE
	var font: Font = CardFace.text_font() if sc.get("face", "") == "text" else CardFace.title_font()
	if sc.get("fit", false):
		var pad: float = sc.get("pad", 20)
		size.x = ceilf(font.get_string_size(b.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize).x + pad * 2.0)
	b.size = size
	b.pivot_offset = size / 2.0
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.add_theme_font_override("font", font)
	b.add_theme_font_size_override("font_size", fsize)
	for st: String in ["normal", "hover", "pressed", "hover_pressed", "disabled", "focus"]:
		b.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	b.add_theme_color_override("font_color", ink)
	b.add_theme_color_override("font_hover_color", hot)
	b.add_theme_color_override("font_pressed_color", hot)
	b.add_theme_color_override("font_hover_pressed_color", hot)
	b.add_theme_color_override("font_disabled_color", Color(ink.r, ink.g, ink.b, 0.42))
	_outline(b, edge)
	var live: bool = item[3]
	var lit: Control = null
	if plate_name != "":
		var plate := _picture(plate_name, size, Vector2.ZERO)
		if not live:
			plate.modulate = Color(0.75, 0.75, 0.78, 0.7)
		b.add_child(plate)
	if sc.has("pill") and live:
		var bar := Panel.new()
		bar.add_theme_stylebox_override("panel", UiKit.flat(sc.pill, Color(0, 0, 0, 0), int(size.y / 2.0), 0, 0))
		bar.size = size
		bar.show_behind_parent = true
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bar.modulate.a = 0.0
		b.add_child(bar)
		lit = bar
	elif on_name != "" and live:
		lit = _picture(on_name, size, ON_GROW)
		if sc.has("on_size"):
			var on_size: Vector2 = sc.on_size
			lit.size = on_size
			lit.position = (size - on_size) / 2.0
		if sc.get("on_add", false):
			var light := CanvasItemMaterial.new()
			light.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
			lit.material = light
		lit.modulate.a = 0.0
		b.add_child(lit)
	var mark: Polygon2D = null
	if star:
		mark = Polygon2D.new()
		var pts := PackedVector2Array()
		for k in 8:
			pts.append(Vector2.UP.rotated(k * TAU / 8.0) * (13.0 if k % 2 == 0 else 3.2))
		mark.polygon = pts
		mark.color = CREAM if live else Color(CREAM.r, CREAM.g, CREAM.b, 0.4)
		mark.position = Vector2(size.x / 2.0, -20)
		b.add_child(mark)
	_opts.append({"b": b, "rest": 0.0, "lit": lit, "mark": mark, "live": live})
	var id: String = item[0]
	# Looked up each time, so the line follows a change of language.
	var about: String = item[2]
	b.mouse_entered.connect(func() -> void:
		_hint.text = tr(about)
		if live:
			Sfx.play("ui_hover")
			_hot = index)
	b.mouse_exited.connect(func() -> void:
		if _hint.text == tr(about):
			_hint.text = ""
		if _hot == index:
			_hot = -1)
	b.pressed.connect(func() -> void: _press(id))
	if not live:
		b.disabled = true
		b.mouse_default_cursor_shape = Control.CURSOR_ARROW
		b.mouse_filter = Control.MOUSE_FILTER_STOP
	return b


## A picture laid behind an option's words, reaching `grow` (parts of the option's size)
## past it on every side.
func _picture(pic_name: String, size: Vector2, grow: Vector2) -> TextureRect:
	var t := TextureRect.new()
	t.texture = UiKit.tex("title/" + pic_name)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_SCALE
	t.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	t.position = -size * grow
	t.size = size * (Vector2.ONE + grow * 2.0)
	t.show_behind_parent = true
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t


## The menu never sits still: every option sways a little around its lean, the one under
## the mouse swings upright and grows, its lit picture comes up, and the pointer glides
## to it, bobbing.
func _process(delta: float) -> void:
	_t += delta
	if _held >= 0 and _held < _opts.size():
		_hot = _held
	var quick := 1.0 - exp(-14.0 * delta)
	var sc: Dictionary = SCENES[_scene]
	var flow: String = sc.flow
	var hot_col: Color = sc.hot
	for i in _opts.size():
		var o: Dictionary = _opts[i]
		var b: Button = o.b
		var rest: float = o.rest
		var chosen_now := i == _hot
		var lean := deg_to_rad(-rest * 0.35) if chosen_now else deg_to_rad(rest) + sin(_t * 1.4 + i * 1.9) * deg_to_rad(0.9)
		if sc.get("still", false):
			lean = 0.0
		b.rotation = lerpf(b.rotation, lean, quick)
		# A lit plate already reaches past its option: growing as well would lay it over
		# the options next to it, so only bare words grow.
		var grown := 1.1 if chosen_now and o.lit == null else 1.0
		b.scale = b.scale.lerp(Vector2.ONE * grown, quick)
		b.z_index = 1 if chosen_now else 0
		if chosen_now != o.get("on", false):
			# The words take the chosen colour with the plate, not only under a real mouse.
			o["on"] = chosen_now
			var ink: Color = sc.ink
			b.add_theme_color_override("font_color", hot_col if chosen_now else ink)
		var lit: Control = o.lit
		if lit != null:
			lit.modulate.a = lerpf(lit.modulate.a, 1.0 if chosen_now else 0.0, quick)
		var mark: Polygon2D = o.mark
		if mark != null:
			mark.rotation = sin(_t * 0.9 + i) * 0.5
	if _ptr == null:
		return
	var shown := _hot >= 0 and _hot < _opts.size()
	if shown:
		var hb: Button = _opts[_hot].b
		var size: Vector2 = sc.size
		var font := hb.get_theme_font("font")
		var fsize: int = sc.font
		var text_w := font.get_string_size(hb.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize).x
		# Its point stops just short of the first letter.
		_ptr_to = hb.position + size / 2.0 + Vector2(-text_w / 2.0 - PTR_GAP - _ptr_w / 2.0, 0)
		if _ptr.modulate.a < 0.02:
			_ptr.position = _ptr_to + Vector2(-90, 0)
		if _hot != _ptr_at:
			_ptr_pop = 1.0
	_ptr_at = _hot if shown else -1
	_ptr_sparks.emitting = shown
	_ptr.modulate.a = lerpf(_ptr.modulate.a, 1.0 if shown else 0.0, quick)
	_ptr.position = _ptr.position.lerp(_ptr_to, 1.0 - exp(-18.0 * delta))
	# It swells as it arrives, then keeps thrusting gently at the words, its point glinting.
	_ptr_pop = maxf(0.0, _ptr_pop - delta * 4.0)
	var beat := sin(_t * 5.0)
	var fit := _ptr_w / float(_ptr_main.texture.get_width())
	_ptr_main.scale = Vector2.ONE * fit * (1.0 + 0.3 * _ptr_pop * _ptr_pop + 0.03 * beat)
	var entry: Array = PTRS[_pointer]
	var drop: float = entry[2] * _ptr_w if entry.size() > 2 else 0.0
	_ptr_main.position = Vector2(beat * 3.0 - 12.0 * _ptr_pop, drop)
	_ptr_main.rotation = sin(_t * 2.5) * 0.045
	_ptr_glow.position = Vector2(_ptr_w * 0.42 + beat * 3.0, 0)
	_ptr_glow.scale = Vector2.ONE * (0.55 + 0.15 * beat + 0.6 * _ptr_pop)
	_ptr_glow.modulate = Color(hot_col.r, hot_col.g, hot_col.b, 0.55 + 0.4 * _ptr_pop)


func _press(id: String) -> void:
	if id != "exit":
		Sfx.play("ui_back" if id == "main" else "title_start" if id in ["online", "decks", "tutorial"] else "ui_click")
	match id:
		"single", "main":
			_show(id)
		"online", "decks", "tutorial":
			chosen.emit(id)
		"settings":
			_open_settings()
		"exit":
			_ask_exit()


func _open_settings(page := "") -> void:
	if _settings != null:
		return
	_settings = SettingsScreen.new()
	if page != "":
		_settings.start_page = page
	add_child(_settings)
	await _settings.closed
	_settings.queue_free()
	_settings = null


## Ask before leaving: Exit closes the game, Stay (or a click beside the window) does not.
func _ask_exit() -> void:
	if _ask != null:
		return
	var made := UiKit.window(_root, 470, _close_ask)
	_ask = made[0]
	var vb: VBoxContainer = made[1]
	var title := UiKit.label(vb, tr("Leave Aetherfall?"), 36, UiKit.GOLD)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var text := UiKit.label(vb, tr("Your decks and settings are kept."), 19, UiKit.INK, false)
	text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var gap := Control.new()
	gap.custom_minimum_size.y = 8
	vb.add_child(gap)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	vb.add_child(row)
	var stay := UiKit.button(tr("Stay"), 22)
	stay.custom_minimum_size = Vector2(0, 54)
	stay.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stay.set_meta("cue", "")
	stay.pressed.connect(_close_ask)
	row.add_child(stay)
	var leave := UiKit.button(tr("Exit"), 22, true)
	leave.custom_minimum_size = Vector2(0, 54)
	leave.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	leave.set_meta("cue", "")
	leave.pressed.connect(func() -> void:
		# The farewell is heard before the window goes.
		Sfx.play("ui_quit")
		await get_tree().create_timer(0.3).timeout
		get_tree().quit())
	row.add_child(leave)


func _close_ask() -> void:
	if _ask != null:
		Sfx.play("ui_back")
		_ask.queue_free()
		_ask = null


## The menu key steps back: out of the question, out of Singleplayer, and from the main
## menu it asks whether to leave.
func _unhandled_key_input(event: InputEvent) -> void:
	if _settings != null or not Settings.pressed(event, "menu"):
		return
	get_viewport().set_input_as_handled()
	if _ask != null:
		_close_ask()
	elif _page != "main":
		_show("main")
	else:
		_ask_exit()
