class_name Hud
extends CanvasLayer
## 2D overlay: life badges, energy, phase text, the main action button, turn banner,
## hover preview and the damage vignette.

signal main_pressed
## A button in the creature action menu was pressed.
signal action_chosen(id: String)
## The choice in a card picking window was settled: the indices of the cards, in the
## order they were selected.
signal cards_picked(picks: Array)
## The selection in a card picking window changed.
signal pick_changed
## The Confirm button of the Prize window was pressed.
signal prize_pressed
## Surrender was confirmed in the settings window.
signal surrender_pressed
## Main menu was confirmed there: leave the battle for the title screen.
signal leave_pressed
## Exit was confirmed there: close the game.
signal exit_pressed
## The language changed: the HUD has rewritten its own words, and the game should write
## the ones it gives the HUD (the phase, the main button) again.
signal language_changed
## The choice window was put away (`on`) or brought back. A pick from the hand
## (hold_for_hand) gives its cards back to the hand meanwhile, and flies them in again.
signal tuck_changed(on: bool)

## Where the player's settings are kept between runs.
const SETTINGS_FILE := "user://settings.cfg"

var settings_btn: Button
var settings: PanelContainer
var _surrender_btn: Button
var _leave_btn: Button
var _exit_btn: Button
## The menu button clicked once, which asks to be clicked again: "surrender", "leave",
## "exit", or "" for none.
var _armed := ""
var _settings_shade: ColorRect
var _settings_page: SettingsScreen
var log_btn: Button
## The HUD's own fixed words, to write again when the language changes:
## [node, property, the English].
var _words: Array = []
var log_panel: PanelContainer
var _log_scroll: ScrollContainer
var _log_rows: VBoxContainer
var _log_head := ""
## For each line of the log, the label of each of its cards' HP (null for a card that
## is not a creature).
var _log_states: Array = []
## Gives the picture of a card's face by its name; the game sets it.
var face_of: Callable

var badge: Array[Panel] = []
var life_lbl: Array[Label] = []
var btn: Button
var phase_lbl: Label
var energy_lbl: Label
var banner_lbl: Label
var hint_lbl: Label
## The two players' corner panels: the player's own (bottom left), then the opponent's
## (top left). Hidden until the duel seats them (set_duelist).
var duelists: Array[DuelistPanel] = []
var _tip: PanelContainer
var _tip_lbl: Label
## The hover preview: the large card on the left. It is drawn into `_preview_vp` with
## what lies over it (live HP, damage, the note), and that picture is put on screen by
## `_preview_show`, turned in towards the middle like the card on the stack.
var preview: TextureRect
## How much larger than 350 x 490 the hover preview is drawn. The card being played on
## the stack is drawn the same size (GameTable.stack_slot). 1 on a computer; on a phone
## or a handheld, whose screen is small in the hand, as large as fits (_preview_fit).
var preview_k := 1.0
## How far the preview lies from the screen's left edge, and the card on the stack from
## its right one. On a small screen they move out to the edges as they grow, the preview
## over the players' corner panels.
var preview_gap := PREVIEW_GAP
const PREVIEW_GAP := 150.0
const PREVIEW_GAP_LEAST := 16.0
## On a small screen: half the width left clear in the middle of the table (the two
## Vanguards and what is bound to them), the room left above the cards, and the room
## left below them for the main button.
const PREVIEW_MID := 130.0
const PREVIEW_TOP := 16.0
const PREVIEW_BOTTOM := 140.0
## The preview's height with the note that hangs under it, at size 1.
const PREVIEW_NOTED := 554.0
## The Menu and Log buttons in the top right corner: a card on the right that comes
## nearer the edge than PREVIEW_GAP_BUTTONS lies under them, PREVIEW_TOP_BUTTONS down
## (its near corners, leaning out, reach some way above its box).
const PREVIEW_GAP_BUTTONS := 70.0
const PREVIEW_TOP_BUTTONS := 130.0
## How far below its box the near corner of the card on the right reaches, leaning.
const PREVIEW_LEAN := 20.0
## Room round the card in its picture, at size 1: the note hangs below it, a little wider.
const PREVIEW_PAD := Vector2(48, 8)
const PREVIEW_PAD_BOTTOM := 80.0
## Where the preview's corners go on screen (top-left, top-right, bottom-right,
## bottom-left), given its flat box (preview_box) and whether it has moved to the right
## of the screen; unset, it is drawn flat in the box.
var preview_quad: Callable
## The card the preview is of, where it is on screen (no area: nowhere to keep clear of),
## and whether the preview has moved to the right of the screen so as not to cover it.
var _preview_avoid := Rect2()
## The frame beside the preview that explains the Special Conditions of the creature in
## it (GameStatus.explain): on the preview's right while the preview is on the left of
## the screen, on its left while it is on the right. It fades with the preview.
var _cond_box: PanelContainer
var _cond_rows: VBoxContainer
var _cond_key := ""
var _cond_on := false
## The frame's height and the preview's on screen, last time it was placed (--ui=conds).
var cond_fit := Vector2.ZERO
## Narrow and small enough that the most a creature can be under at once (Poisoned,
## Burned and one of Asleep, Paralyzed, Confused) stays within the preview's height.
const COND_W := 380.0
var _preview_right := false
var _preview_vp: SubViewport
var _preview_show: ColorRect
var vignette: ColorRect
var _banner_tw: Tween
var _preview_tw: Tween
var _preview_hp: Control
var _preview_hp_cover: ColorRect
var _preview_dmg: Control
var _preview_note: Label
var root: Control
## The canvas layer of the Menu window: over the HUD (layer 1) and the online lobby's
## messages (6), under the full Settings page it opens (20).
const MENU_LAYER := 15
## The turn and game-end banner's layer.
const BANNER_LAYER := 12
var menu: PanelContainer
var browser: PanelContainer
## The title of the card window (see _fit_head).
var _browser_head: Label
var browser_items: Array = []
var browser_pick := false
## The card picking window: how many cards it asks for, the indices selected so far
## (in the order they were selected) and the frame that marks each selectable card.
var pick_need := 1
## The fewest cards a pick may settle on (`pick_need` unless the pick is "up to").
var pick_least := 1
var pick_sel: Array = []
## The arranging window (show_cards with `order`): each card's place in the row of cards
## to arrange, by item; the numbered slots of the new order; which item each slot holds
## (-1: empty); and the card pictures, by item.
var _arr_src: Array[Control] = []
var _arr_dst: Array[Control] = []
var _arr_at: Array[int] = []
var _arr_cards: Array[Control] = []
## The card being dragged (-1: none), where the press was, where on the card it took
## hold, and whether it has moved far enough to be a drag (not a click).
var _arr_drag := -1
var _arr_press := Vector2.ZERO
var _arr_grab := Vector2.ZERO
var _arr_moved := false
## How long a card of the arranging window takes to glide to its new place.
const ARR_GLIDE := 0.16
var _pick_frames := {}
## The hexagon under a picked card's number, and how wide it is drawn: charcoal with a cream
## outline on a card the choice needs, silver with a black outline on one picked beyond that
## (an "up to" choice: the cards past `pick_least` are optional). The card's frame takes the
## same side: orange, or silver for an optional pick. The number is white on the charcoal
## and dark on the silver. Pictures from tools/make_pick_badge.py. It lies wholly inside
## the card, in the middle of its bottom edge just within the frame (PICK_INSET: from the
## card's bottom edge to its square, which is taller than the hexagon), so nothing of it is
## ever cut off by the window.
const PICK_BADGE := 48.0
const PICK_INSET := 4.0
const PICK_FRAME := Color(1.0, 0.62, 0.12)
const PICK_FRAME_OPT := Color(0.875, 0.89, 0.918)
## The number's size on the hexagon, for one figure and for two.
const PICK_FS: Array[int] = [23, 18]
static var _pick_tex: Array[Texture2D] = [null, null]
## The card picker's cards, by item (in the arranging window, its card pictures).
var _slots: Array[Control] = []
## True while the card picker shows cards of the player's hand: the hand's own cards fly
## into its slots (GameChoices), so it waits unseen until they are there (hold_for_hand).
var pick_hand := false
## With pick_hand: whether the cards fly back in when the window is brought back after
## being put away (a pick from the hand gives its cards back meanwhile).
var pick_refly := false
## A window that asks for a choice can be put away off the right edge of the screen to
## look at the table; a tab on that edge brings it back. True while it is put away.
var tucked := false
var _tuck_tab: Button
var _tuck_x := 0.0
## The dark see-through sheet over the table while a card choice window is up; only the
## window, the main button (which settles the choice), the card preview and the
## players' corner panels are drawn over it (_set_shade).
var _pick_shade: ColorRect
var _shade_tw: Tween
## The card picker that was put away, kept here while a viewer (a discard pile, a
## creature) is open in its place.
var _stash: PanelContainer
var _stash_items: Array = []
## Its pick_hand and _slots.
var _stash_hand: Array = [false, []]
var prize_ui: Control
## The coin toss window, while one is up.
var _coin_ui: Control
var _coin_icon: Texture2D
## Who sits in each seat, as set_duelist() gave it: {avatar, name}. The coin toss window
## shows whose coins they are.
var _seats: Array = [{}, {}]
var prize_sub: Label
var prize_btn: Button
## What the Prize window says under its title, in place of how many Sigils are chosen.
var _prize_note := ""


func _ready() -> void:
	root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Every word the HUD shows is translated where it is written (tr()), and much of it is
	# the cards' own words (names, attacks, the log): no Control here looks its text up
	# again as a translation key.
	root.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	add_child(root)

	vignette = ColorRect.new()
	vignette.set_anchors_preset(Control.PRESET_FULL_RECT)
	vignette.color = Color(0.9, 0.05, 0.05, 0.0)
	vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(vignette)

	# The players' corners, under everything a duel opens over the table.
	for i in 2:
		var dp := DuelistPanel.new()
		var m := DuelistPanel.MARGIN
		if i == 0:
			dp.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
			dp.offset_top = -m - DuelistPanel.SIZE.y
			dp.offset_bottom = -m
		else:
			dp.offset_top = m
			dp.offset_bottom = m + DuelistPanel.SIZE.y
		dp.offset_left = m
		dp.offset_right = m + DuelistPanel.SIZE.x
		dp.visible = false
		root.add_child(dp)
		duelists.append(dp)
		_word(dp.tips[0], "Cards in hand", true) #i18n
		_word(dp.tips[1], "Cards in the deck", true) #i18n
		_word(dp.tips[2], "Cards in the Ashes", true) #i18n
		_word(dp.tips[3], "Time left for the game", true) #i18n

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

	btn = UiKit.button(tr("End Turn"), BTN_FONT, true)
	btn.set_meta("cue", "")
	btn.custom_minimum_size = Vector2(230, 66)
	btn.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	btn.position = Vector2(-270, -128)
	btn.size = Vector2(230, 66)
	btn.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	btn.grow_vertical = Control.GROW_DIRECTION_BEGIN
	btn.pressed.connect(func() -> void: main_pressed.emit())
	root.add_child(btn)
	_build_settings()
	_build_log()

	phase_lbl = _mk_label(root, 22, Color(0.85, 0.88, 0.95))
	phase_lbl.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	phase_lbl.position = Vector2(-270, -292)
	phase_lbl.size = Vector2(230, 36)
	phase_lbl.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	phase_lbl.grow_vertical = Control.GROW_DIRECTION_BEGIN
	phase_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	hint_lbl = _mk_label(root, 20, Color(0.8, 0.84, 0.92, 0.85))
	# Beside the opponent's corner panel.
	hint_lbl.position = Vector2(HINT_X, 20)
	# On a dark band of its own: it runs over the opponent's hand.
	var band := UiKit.flat(Color(0.03, 0.04, 0.08, 0.72), Color(1.0, 0.85, 0.5, 0.35), 8, 1, 0)
	band.content_margin_left = 12
	band.content_margin_right = 12
	band.content_margin_top = 2
	band.content_margin_bottom = 3
	hint_lbl.add_theme_stylebox_override("normal", band)
	hint_lbl.visible = false
	hint_lbl.clip_text = true
	hint_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS

	_preview_vp = SubViewport.new()
	_preview_vp.transparent_bg = true
	_preview_vp.disable_3d = true
	_preview_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	_preview_vp.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	add_child(_preview_vp)
	preview = TextureRect.new()
	preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	preview.position = PREVIEW_PAD
	preview.size = Vector2(350, 490)
	preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_preview_vp.add_child(preview)
	_preview_show = ColorRect.new()
	_preview_show.set_anchors_preset(Control.PRESET_FULL_RECT)
	_preview_show.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_preview_show.modulate.a = 0.0
	_preview_show.visible = false
	var sm := ShaderMaterial.new()
	sm.shader = load("res://shaders/preview_tilt.gdshader")
	sm.set_shader_parameter("tex", _preview_vp.get_texture())
	_preview_show.material = sm
	root.add_child(_preview_show)

	banner_lbl = Label.new()
	banner_lbl.set_anchors_preset(Control.PRESET_FULL_RECT)
	banner_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	banner_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	banner_lbl.add_theme_font_override("font", CardFace.title_font())
	banner_lbl.add_theme_font_size_override("font_size", 96)
	banner_lbl.add_theme_constant_override("outline_size", 24)
	banner_lbl.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	banner_lbl.modulate.a = 0.0
	banner_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# On a layer of its own: over the tutorial's window (layer 10), which stays up the
	# whole duel, but under the menu. A card window or the menu puts it away instead.
	var banner_layer := CanvasLayer.new()
	banner_layer.layer = BANNER_LAYER
	add_child(banner_layer)
	banner_layer.add_child(banner_lbl)


func _mk_label(parent: Control, fsize: int, col: Color) -> Label:
	var l := Label.new()
	l.add_theme_font_override("font", CardFace.title_font())
	l.add_theme_font_size_override("font_size", fsize)
	l.add_theme_color_override("font_color", col)
	l.add_theme_constant_override("outline_size", 6)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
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
	energy_lbl.text = tr("Lanterns  %d / %d") % [avail, total]


## While true (the Sigil window is open) the main button is put away.
var btn_hidden := false


func set_button(text: String, enabled: bool) -> void:
	btn.text = text
	if btn.get_meta("fit_for", "") != text:
		btn.set_meta("fit_for", text)
		# Long words (Italian "Gioco automatico") are set smaller, clear of the frame.
		var font := btn.get_theme_font("font")
		var fs := BTN_FONT
		while fs > 18 and font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > BTN_TEXT_W:
			fs -= 1
		btn.add_theme_font_size_override("font_size", fs)
	# With nothing to say (before the game is laid out) there is no button.
	btn.visible = text != "" and not btn_hidden
	if btn.disabled == enabled or not btn.has_meta("set"):
		btn.set_meta("set", true)
		UiKit.enable(btn, enabled)
		# It is this player's move again: the button says so.
		if enabled:
			Sfx.play("your_move")
			UiKit.pop(btn, 1.12, 0.35)


func set_phase(text: String) -> void:
	phase_lbl.text = text


func set_hint(text: String) -> void:
	hint_lbl.text = text
	hint_lbl.visible = text != ""
	# As wide as the words, but never into the Log and Menu buttons on the right: a
	# longer line ends in "…".
	var font := hint_lbl.get_theme_font("font")
	var wide := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, hint_lbl.get_theme_font_size("font_size")).x + 32.0
	hint_lbl.size = Vector2(minf(wide, root.size.x - HINT_X - 300.0), 0.0)


## The main button's letters, and the most room they may take (the button is 230 wide).
const BTN_FONT := 26
const BTN_TEXT_W := 176.0


## Where the hint line starts: clear of the opponent's corner panel.
const HINT_X := DuelistPanel.MARGIN + DuelistPanel.SIZE.x + 12.0
## Where the players' corner panels end on the left.
const MARGIN_PANELS := DuelistPanel.MARGIN + DuelistPanel.SIZE.x


## Seat player `i` (0 the player, 1 the opponent) in their corner: the avatar (an id
## from Avatars) and the name their panel shows. The panel comes up with it.
func set_duelist(i: int, avatar: String, player: String) -> void:
	_seats[i] = {"avatar": avatar, "name": player}
	duelists[i].set_player(avatar, player)
	if not duelists[i].visible:
		duelists[i].visible = true
		UiKit.appear(duelists[i], 0.1 * i, 0.4)
	# The frame counter gives up the corner while a duel is on.
	Settings.fps_at(Vector2(HINT_X, 0))


## How many cards player `i` holds, has left in the deck and has in the Ashes.
func set_counts(i: int, hand: int, deck: int, ashes: int) -> void:
	duelists[i].set_counts(hand, deck, ashes)


## Whose turn it is (-1: nobody's) and the seconds each player has left for the game
## (`times`, the player's then the opponent's; empty: no time is kept). The turn
## player's counts down while it `runs`.
func set_clock(turn: int, times: Array, runs: bool) -> void:
	for i in 2:
		duelists[i].set_turn(i == turn)
		duelists[i].set_time(float(times[i]) if i < times.size() else -1.0, runs and i == turn)


func _exit_tree() -> void:
	Settings.fps_at()


## A small tooltip beside the mouse at `at`; "" puts it away.
func set_tip(text: String, at := Vector2.ZERO) -> void:
	if _tip == null:
		if text == "":
			return
		_tip = PanelContainer.new()
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.05, 0.06, 0.1, 0.92)
		sb.border_color = Color(0.85, 0.68, 0.32, 0.9)
		sb.set_border_width_all(2)
		sb.set_corner_radius_all(8)
		sb.set_content_margin_all(8)
		sb.content_margin_left = 14
		sb.content_margin_right = 14
		_tip.add_theme_stylebox_override("panel", sb)
		_tip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_tip.z_index = 50
		_tip_lbl = _mk_label(_tip, 22, Color(0.98, 0.95, 0.88))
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
	banner_lbl.pivot_offset = banner_lbl.size * 0.5
	banner_lbl.scale = Vector2(1.6, 1.6)
	banner_lbl.modulate.a = 0.0
	_banner_tw = create_tween()
	_banner_tw.tween_property(banner_lbl, "modulate:a", 1.0, 0.18)
	_banner_tw.parallel().tween_property(banner_lbl, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_banner_tw.tween_interval(hold)
	_banner_tw.tween_property(banner_lbl, "modulate:a", 0.0, 0.3)
	_banner_tw.parallel().tween_property(banner_lbl, "scale", Vector2(0.9, 0.9), 0.3)


## How `n` coins are shared between rows of at most `most` coins: the fewest rows that
## hold them, as even as they go, the upper rows one coin shorter where they do not
## divide. Returns the number of coins in each row, top row first: 8 coins in rows of up
## to 7 are [4, 4], 9 are [4, 5], and 7 in rows of up to 6 are [3, 4].
static func coin_rows(n: int, most: int) -> Array:
	var out: Array = []
	if n <= 0:
		return out
	most = maxi(most, 1)
	var rows := ceili(float(n) / float(most))
	var low := floori(float(n) / float(rows))
	var long := n - low * rows  # rows that hold one coin more: the last ones
	for r in rows:
		out.append(low + (1 if r >= rows - long else 0))
	return out


## The coin toss window: one coin for each entry of `results` (true: heads), all
## tossed at the same time. `info` says whose coins they are and what for, top to bottom:
## "p" the seat of the player who flips (their avatar and name head the window), "card"
## and "effect" the card and its attack, ability or rule (either may be ""), and
## "purpose", what the toss decides ("Paralyze Check"), in large letters. `tags`, if
## given, says what each coin stands for. Returns when the coins have come down; they
## settle, the window stays a moment to be read and then goes by itself.
func coin_toss(results: Array, heads_tex: Texture2D, tails_tex: Texture2D, info := {}, tags: Array = []) -> void:
	if _coin_ui != null and is_instance_valid(_coin_ui):
		_coin_ui.queue_free()
	var n := results.size()
	var gold := Color(1.0, 0.88, 0.45)
	var silver := Color(0.78, 0.82, 0.92)
	var vs := get_viewport().get_visible_rect().size
	# Many coins get smaller and go onto more rows. A row holds seven at most, fewer if
	# the screen is too narrow for seven. The coins are shared out evenly between the
	# rows, and where they do not divide the upper rows hold one fewer: 8 are 4 over 4,
	# and 7 that do not fit on one row are 3 over 4.
	var d := 132.0 if n <= 3 else (104.0 if n <= 7 else 84.0)
	var cell_w := maxf(d + 24.0, 150.0 if not tags.is_empty() else 0.0)
	var gap := 10.0
	var fit := int((vs.x - 120.0 + gap) / (cell_w + gap))
	var per_row := Hud.coin_rows(n, clampi(fit, 1, 7))
	var ui := Control.new()
	ui.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(ui)
	_coin_ui = ui
	# Drawn like the player panels: dark glass with a gold rim, a cream name.
	var rim := Color(0.86, 0.72, 0.42, 0.55)
	var cream := Color(0.93, 0.89, 0.79)
	var glow_pad := 22.0
	var panel := Control.new()
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(panel)
	var back := UiKit.box({"pad": glow_pad, "radius": 16.0, "rim": rim, "rim_w": 1.8, "glow": Color(0, 0, 0, 0.5), "glow_r": 9.0,
		"top": Color(0.06, 0.075, 0.14, 0.95), "bottom": Color(0.03, 0.04, 0.085, 0.96)})
	UiKit.fill(panel, back, glow_pad)
	var margin := MarginContainer.new()
	for side: String in ["left", "right"]:
		margin.add_theme_constant_override("margin_" + side, 24)
	margin.add_theme_constant_override("margin_top", 16)
	margin.add_theme_constant_override("margin_bottom", 16)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(margin)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_child(vb)
	# Whose coins: the player's avatar and name, and under the name the card and the
	# attack, ability or rule they are flipped for.
	var seat: Dictionary = _seats[clampi(int(info.get("p", 0)), 0, 1)]
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 14)
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(head)
	var av_px := 58.0
	if seat.has("avatar"):
		var holder := Control.new()
		holder.custom_minimum_size = Vector2(av_px, av_px)
		holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
		head.add_child(holder)
		var av := UiKit.box({"pad": 6.0, "radius": 10.0, "rim": rim, "rim_w": 2.0, "glow": Color(0, 0, 0, 0.42), "glow_r": 5.0,
			"top": UiKit.NAVY, "bottom": UiKit.NAVY})
		UiKit.paint(av, {"tex": Avatars.texture(String(seat.avatar), true)})
		UiKit.fill(holder, av, 6.0)
	else:
		av_px = -14.0  # no avatar, and no gap for one
	var names := VBoxContainer.new()
	names.add_theme_constant_override("separation", 0)
	names.alignment = BoxContainer.ALIGNMENT_CENTER
	names.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	names.mouse_filter = Control.MOUSE_FILTER_IGNORE
	head.add_child(names)
	var who := UiKit.label(names, String(seat.get("name", "")), 22, cream)
	var what_parts: Array = []
	for k: String in ["card", "effect"]:
		var s := String(info.get(k, ""))
		if s != "" and not what_parts.has(s):
			what_parts.append(s)
	var what := UiKit.label(names, "  ·  ".join(what_parts), 17, UiKit.DIM, false)
	what.visible = not what_parts.is_empty()
	who.visible = who.text != ""
	head.visible = who.visible or what.visible
	for l: Label in [who, what]:
		l.clip_text = true
		l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	UiKit.divider(vb).visible = head.visible
	# What the toss decides: the line to read first.
	var title := UiKit.label(vb, String(info.get("purpose", tr("Coin Toss"))), 30, gold)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	# One box per row, each centred, so a shorter row sits in the middle over a longer one.
	var rows_box := VBoxContainer.new()
	rows_box.add_theme_constant_override("separation", 6)
	rows_box.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	rows_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(rows_box)
	var cell_row: Array = []  # the row box each coin goes into
	for k: int in per_row:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", int(gap))
		row.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		rows_box.add_child(row)
		for j in k:
			cell_row.append(row)
	var total := _mk_label(vb, 28, Color(1.0, 0.95, 0.8))
	total.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	total.text = " "
	total.visible = n > 1
	var coins: Array = []
	var shades: Array = []
	var words: Array = []
	for i in n:
		var cell := VBoxContainer.new()
		cell.add_theme_constant_override("separation", 0)
		cell.mouse_filter = Control.MOUSE_FILTER_IGNORE
		(cell_row[i] as HBoxContainer).add_child(cell)
		# The coin moves and turns inside a box of its own, clear of the layout.
		var box := Control.new()
		box.custom_minimum_size = Vector2(cell_w, d + 46.0)
		box.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cell.add_child(box)
		var coin := TextureRect.new()
		coin.texture = heads_tex
		coin.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		coin.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		coin.size = Vector2(d, d)
		coin.pivot_offset = Vector2(d, d) * 0.5
		coin.position = Vector2((cell_w - d) * 0.5, 40.0)
		coin.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var shade := Panel.new()
		var ss := StyleBoxFlat.new()
		ss.bg_color = Color(0, 0, 0, 0.5)
		ss.set_corner_radius_all(int(d))
		ss.corner_detail = 12
		shade.add_theme_stylebox_override("panel", ss)
		shade.size = Vector2(d * 0.9, d * 0.24)
		shade.pivot_offset = shade.size * 0.5
		shade.position = Vector2((cell_w - shade.size.x) * 0.5, 40.0 + d * 0.86)
		shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
		box.add_child(shade)
		shades.append(shade)
		box.add_child(coin)
		coins.append(coin)
		var word := _mk_label(cell, 24 if n <= 7 else 20, gold)
		word.text = " "
		word.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		words.append(word)
		if not tags.is_empty():
			var tag := _mk_label(cell, 15, Color(0.8, 0.85, 0.95))
			tag.text = String(tags[i]) if i < tags.size() else ""
			tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			tag.custom_minimum_size = Vector2(cell_w, 20)
			tag.clip_text = true
			tag.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	# As wide as the coins or the words need, within reason: a name too long for the
	# widest window gets smaller, then cut short.
	var words_w := 0.0
	for l: Label in [who, what]:
		if l.visible:
			words_w = maxf(words_w, l.get_theme_font("font").get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, l.get_theme_font_size("font_size")).x)
	var sides := 48.0
	# (The names are cut short, so they ask for no room of their own: what the window
	# needs at least is the coins' room.)
	var sz := margin.get_combined_minimum_size()
	sz.x = maxf(sz.x, clampf(words_w + av_px + 14.0 + sides + 4.0, 440.0, minf(680.0, vs.x - 60.0)))
	UiKit.fit(who, 22, 15, sz.x - sides - av_px - 14.0)
	UiKit.fit(what, 17, 13, sz.x - sides - av_px - 14.0)
	UiKit.fit(title, 30, 18, sz.x - sides)
	sz.y = margin.get_combined_minimum_size().y
	margin.size = sz
	panel.size = sz
	panel.position = Vector2((vs.x - sz.x) * 0.5, maxf((vs.y - sz.y) * 0.5 - 40.0, 20.0))
	panel.pivot_offset = sz * 0.5
	panel.scale = Vector2(0.8, 0.8)
	ui.modulate.a = 0.0
	var tw := ui.create_tween().set_parallel(true)
	tw.tween_property(ui, "modulate:a", 1.0, 0.12)
	tw.tween_property(panel, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	# Every coin is thrown at the same moment. Each one flies like a real coin: up under
	# gravity, well above the window, turning end over end at a steady rate and growing
	# as it comes nearer the eye; then it drops back, bounces twice and lies still.
	var longest := 0.0
	var settled := 0.0
	for i in n:
		var coin: TextureRect = coins[i]
		var shade: Panel = shades[i]
		var word: Label = words[i]
		var heads: bool = results[i]
		# No two coins are thrown quite alike: a harder throw flies longer and higher.
		var fly := 1.0 + 0.07 * float((i * 5 + 1) % 4)
		var high := 330.0 * fly * fly
		var turns := PI * (float(10 + 2 * ((i * 3) % 3)) + (0.0 if heads else 1.0))
		var lean := (0.22 if i % 2 == 0 else -0.22) * (1.0 + 0.3 * float(i % 3))
		var drift := 16.0 * (1.0 if (i * 7) % 3 == 0 else -1.0)
		var b1 := 0.26
		var b2 := 0.15
		var all := fly + b1 + b2
		var home := coin.position
		longest = maxf(longest, fly)
		settled = maxf(settled, all)
		tw.tween_callback(func() -> void: Sfx.play("coin_land")).set_delay(fly)
		tw.tween_callback(func() -> void: Sfx.play("coin_bounce")).set_delay(fly + b1)
		tw.tween_method(func(t: float) -> void:
			var up := 0.0   # height above the resting place, in pixels
			var ang := 0.0  # how far it has turned over
			var u := 0.0
			if t < fly:
				u = t / fly
				up = high * 4.0 * u * (1.0 - u)
				ang = turns * u
				coin.rotation = lean * sin(PI * u)
				coin.position.x = home.x + drift * sin(PI * u)
			elif t < fly + b1:
				# First bounce: it comes up a little, rocking on its edge.
				u = (t - fly) / b1
				up = high * 0.12 * 4.0 * u * (1.0 - u)
				ang = turns + 0.5 * sin(PI * u)
				coin.rotation = -lean * 0.35 * sin(PI * u)
				coin.position.x = home.x
			elif t < all:
				u = (t - fly - b1) / b2
				up = high * 0.035 * 4.0 * u * (1.0 - u)
				ang = turns - 0.2 * sin(PI * u)
				coin.rotation = 0.0
			else:
				ang = turns
				coin.rotation = 0.0
			var c := cos(ang)
			var near := 1.0 + 0.6 * up / high
			coin.texture = heads_tex if c >= 0.0 else tails_tex
			coin.scale = Vector2(near, near * maxf(absf(c), 0.05))
			coin.position.y = home.y - up
			# Edge-on it catches less light.
			var lit := 0.55 + 0.45 * absf(c)
			coin.modulate = Color(lit, lit, lit)
			# Its shadow stays on the window, wider and fainter the higher the coin is.
			var far := clampf(up / high, 0.0, 1.0)
			shade.scale = Vector2.ONE * (1.0 + 0.9 * far)
			shade.modulate.a = 1.0 - 0.8 * far
		, 0.0, all, all)
		# Lying still: it says what it shows.
		tw.tween_callback(func() -> void:
			word.text = tr("HEADS") if heads else tr("TAILS")
			word.add_theme_color_override("font_color", gold if heads else silver)
			coin.modulate = Color.WHITE if heads else Color(0.82, 0.84, 0.9)
		).set_delay(all)
	var h := results.count(true)
	tw.tween_callback(func() -> void: total.text = tr("%d Heads  ·  %d Tails") % [h, n - h]).set_delay(settled)
	tw.chain().tween_interval(0.75)
	tw.chain().tween_property(ui, "modulate:a", 0.0, 0.15)
	tw.chain().tween_callback(ui.queue_free)
	# Back to the game as the last coin first touches down.
	await get_tree().create_timer(longest).timeout


## `hp` is the creature's current HP, drawn over the card's HP pill (-1 for none).
## `hp` is the creature's HP as it stands on the card (-1: leave the printed number);
## `dmg` the damage on it, shown as a red counter on the art. `avoid` is where the card
## itself is on screen: a preview that would cover it goes to the right of the screen
## instead, where the card on the stack waits, turned the way that one is. `foil` is the
## card's version (Foils.key()) when it is a foil copy: the preview shows its finish.
func show_preview(tex: Texture2D, hp := -1, dmg := 0, note := "", avoid := Rect2(), foil := "", conds: Array = []) -> void:
	if _preview_note == null:
		_preview_note = _mk_label(preview, roundi(21 * preview_k), Color(1.0, 0.9, 0.6))
		_preview_note.position = Vector2(-40, 494) * preview_k
		_preview_note.size = Vector2(430, 60) * preview_k
		_preview_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_preview_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	# Going away: what lies over the card (the live HP, damage, the note) stays as it
	# is while the card fades, so the numbers printed underneath never show through.
	var leaving := tex == null
	if not leaving:
		_preview_note.text = note
		_preview_foil(tex, foil)
		_set_conds(conds)
	if _preview_hp == null:
		# Covers the HP printed on the face; the live number goes on top.
		_preview_hp_cover = ColorRect.new()
		_preview_hp_cover.color = CardFace.HP_PLATE
		# The inside of the face's HP plate, at the preview's scale.
		var k := preview.size.x / CardFace.SZ.x
		_preview_hp_cover.position = (CardFace.HP_RECT.position + Vector2(2, 2)) * k
		_preview_hp_cover.size = (CardFace.HP_RECT.size - Vector2(4, 4)) * k
		_preview_hp_cover.mouse_filter = Control.MOUSE_FILTER_IGNORE
		preview.add_child(_preview_hp_cover)
		# Drawn like the number printed under it: same font, size and place.
		var r := Rect2(CardFace.HP_RECT.position * k, CardFace.HP_RECT.size * k)
		_preview_hp = CardFace.centered_text(preview, r, "", CardFace.hp_font(), roundi(CardFace.HP_FS * k), Color.WHITE, 6, Color(0, 0, 0, 0.8))
	if not leaving:
		_preview_hp.set_meta("text", str(hp) if hp >= 0 else "")
		_preview_hp.queue_redraw()
		_preview_hp_cover.visible = hp >= 0
	if _preview_dmg == null:
		# The damage counter, drawn as on the card (Card.make_counter): the same burst in
		# the same place with the same letters, larger from three digits on.
		var per := preview.size.x / CardMesh.W
		_preview_dmg = Control.new()
		_preview_dmg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_preview_dmg.position = Vector2(CardMesh.W * 0.5 + Card.COUNTER_AT.x, CardMesh.H * 0.5 - Card.COUNTER_AT.y) * per
		_preview_dmg.set_meta("text", "")
		_preview_dmg.draw.connect(func() -> void:
			var t: String = _preview_dmg.get_meta("text")
			var side := Card.COUNTER_ART * per * (Card.COUNTER_WIDE if t.length() >= 3 else 1.0)
			_preview_dmg.draw_texture_rect(Card.counter_tex(), Rect2(-side * 0.5, -side * 0.5, side, side), false)
			var font := CardFace.card_title_font()
			var fs := roundi(Card.COUNTER_FS[clampi(t.length() - 2, 0, Card.COUNTER_FS.size() - 1)] * 0.0023 * per)
			var w := font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
			var at := Vector2(roundf(-w * 0.5), roundf(fs * CardFace.ink_h(font, "80") * 0.5))
			_preview_dmg.draw_string_outline(font, at, t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, roundi(fs * 16.0 / Card.COUNTER_FS[0]), Color(0.2, 0.0, 0.0, 0.95))
			_preview_dmg.draw_string(font, at, t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color.WHITE))
		preview.add_child(_preview_dmg)
	if not leaving:
		_preview_dmg.set_meta("text", str(dmg))
		_preview_dmg.queue_redraw()
		_preview_dmg.visible = dmg > 0
		# Its side is settled when another card comes under the mouse, not while this one
		# drifts where it lies.
		if tex != preview.texture or _preview_show.modulate.a <= 0.0 or avoid.has_area() != _preview_avoid.has_area() \
				or avoid.get_center().distance_to(_preview_avoid.get_center()) > 40.0:
			_preview_avoid = avoid
			_preview_right = avoid.has_area() and preview_box().grow(8.0).intersects(avoid)
	if tex == preview.texture and _preview_show.modulate.a > 0.0:
		return
	if _preview_tw != null and _preview_tw.is_valid():
		_preview_tw.kill()
	_preview_tw = create_tween()
	if tex == null:
		_preview_tw.tween_property(_preview_show, "modulate:a", 0.0, 0.1)
	else:
		preview.texture = tex
		_preview_tw.tween_property(_preview_show, "modulate:a", 1.0, 0.12)


## Fill the Special Conditions frame with `conds` (GameStatus.explain); none hides it.
func _set_conds(conds: Array) -> void:
	_cond_on = not conds.is_empty()
	var key := str(conds)
	if key == _cond_key:
		return
	_cond_key = key
	if _cond_box == null:
		# A bare holder: each condition is a block of its own.
		_cond_box = PanelContainer.new()
		_cond_box.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
		_cond_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_cond_box.custom_minimum_size.x = COND_W
		_cond_box.visible = false
		_cond_rows = VBoxContainer.new()
		_cond_rows.add_theme_constant_override("separation", 6)
		_cond_rows.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_cond_box.add_child(_cond_rows)
		root.add_child(_cond_box)
		root.move_child(_cond_box, _preview_show.get_index())
	for ch: Node in _cond_rows.get_children():
		ch.queue_free()
	# Each block: its name on the darkest band, what it does below on a lighter one, and
	# how it ends on the lightest, in smaller type.
	for e: Dictionary in conds:
		var col: Color = DB.STATUS_COL.get(e.id, Color.WHITE)
		var block := VBoxContainer.new()
		block.add_theme_constant_override("separation", 0)
		block.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_cond_rows.add_child(block)
		var head := _cond_zone(block, Color(0.03, 0.035, 0.06).lerp(col, 0.1), 0)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 9)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		head.add_child(row)
		var ic := UiKit.icon(UiKit.tex("icon_cond_" + String(e.id)), 22)
		ic.modulate = col
		row.add_child(ic)
		var name_lbl := UiKit.label(row, String(e.name), 17, col.lightened(0.25))
		name_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		name_lbl.size_flags_vertical = Control.SIZE_FILL
		var body := _cond_zone(block, Color(0.1, 0.11, 0.16), 1)
		_cond_text(body, String(e.text), 14, Color(0.95, 0.92, 0.85))
		var cure := _cond_zone(block, Color(0.19, 0.2, 0.26), 2)
		_cond_text(cure, String(e.cure), 12, Color(0.86, 0.84, 0.8))
	_cond_box.reset_size()


## One band of a condition's block, filled `bg`: `part` 0 is the top (rounded above),
## 1 the middle, 2 the bottom (rounded below). The block's gold edge runs round all three.
func _cond_zone(block: VBoxContainer, bg: Color, part: int) -> PanelContainer:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(bg, 0.95)
	sb.border_color = Color(0.85, 0.68, 0.32, 0.9)
	sb.border_width_left = 2
	sb.border_width_right = 2
	sb.border_width_top = 2 if part == 0 else 0
	sb.border_width_bottom = 2 if part == 2 else 0
	if part == 0:
		sb.corner_radius_top_left = 10
		sb.corner_radius_top_right = 10
	if part == 2:
		sb.corner_radius_bottom_left = 10
		sb.corner_radius_bottom_right = 10
		sb.shadow_color = Color(0, 0, 0, 0.4)
		sb.shadow_size = 14
		sb.shadow_offset = Vector2(0, 5)
	sb.content_margin_left = 12
	sb.content_margin_right = 12
	sb.content_margin_top = 5 if part == 0 else 6
	sb.content_margin_bottom = 5 if part == 0 else 6
	var z := PanelContainer.new()
	z.add_theme_stylebox_override("panel", sb)
	z.mouse_filter = Control.MOUSE_FILTER_IGNORE
	block.add_child(z)
	return z


func _cond_text(zone: PanelContainer, text: String, fsize: int, col: Color) -> void:
	var t := UiKit.label(zone, text, fsize, col, false)
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	t.custom_minimum_size.x = COND_W - 28.0


## Put the Special Conditions frame beside the preview, whose corners on screen are
## `quad`, on the side towards the middle of the screen and kept on it. It keeps off the
## card it explains: below it or above it if there is room, otherwise further along
## past it.
func _place_conds(quad: PackedVector2Array) -> void:
	var r := Rect2(quad[0], Vector2.ZERO)
	for v: Vector2 in quad:
		r = r.expand(v)
	cond_fit = Vector2(_cond_box.get_combined_minimum_size().y, r.size.y)
	var sz := _cond_box.get_combined_minimum_size()
	_cond_box.size = sz
	var vis := root.size
	var room := vis - sz - Vector2(8, 8)
	var x := clampf(r.position.x - 20.0 - sz.x if _preview_right else r.end.x + 20.0, 8.0, room.x)
	var card := _preview_avoid.grow(10.0)
	var at := Vector2(x, clampf(r.position.y, 8.0, room.y))
	if card.has_area() and Rect2(at, sz).intersects(card):
		var placed := false
		for y: float in [card.end.y + 6.0, card.position.y - 6.0 - sz.y]:
			if y >= 8.0 and y <= room.y:
				at.y = y
				placed = true
				break
		if not placed:
			at.x = clampf(card.position.x - 10.0 - sz.x if _preview_right else card.end.x + 10.0, 8.0, room.x)
	_cond_box.position = at


## The preview's face in a foil finish, or plain.
func _preview_foil(tex: Texture2D, foil: String) -> void:
	var parts := Foils.split(foil)
	if parts[1] == "":
		preview.material = null
	elif preview.get_meta("foil", "") != foil or preview.material == null or (preview.material as ShaderMaterial).get_shader_parameter("albedo_tex") != tex:
		preview.material = Foils.material(parts[0], parts[1], tex)
	preview.set_meta("foil", foil if parts[1] != "" else "")


var _foil_t := 0.0
## The foil cards in the HUD's windows and log: [material, the control showing it].
var _foils: Array = []


## Draw `tex` on `c` (a card's face in a window or the log) in the finish named by
## `foil` (Foils.key()), and keep it swaying so the finish catches the light.
func _foil_on(c: CanvasItem, tex: Texture2D, foil: String) -> void:
	var parts := Foils.split(foil)
	if parts[1] == "" or tex == null:
		return
	var m := Foils.material(parts[0], parts[1], tex)
	c.material = m
	_foils.append([m, c])


## Sway every foil card on show in a window or the log, each in its own time; the one
## under the mouse turns its face to it.
func _sway_foils() -> void:
	if _foils.is_empty():
		return
	_foils = _foils.filter(func(f: Array) -> bool: return is_instance_valid(f[1]))
	var mp := get_viewport().get_mouse_position()
	for f: Array in _foils:
		var c: Control = f[1]
		if not c.is_visible_in_tree():
			continue
		var r := c.get_global_rect()
		var want: Vector2
		if r.has_point(mp):
			var at := (mp - r.get_center()) / r.size
			want = Vector2(-at.x, at.y) * 0.9
		else:
			var ph := float(c.get_instance_id() % 97)
			want = Vector2(sin(_foil_t * 0.7 + ph) * 0.22, sin(_foil_t * 0.53 + ph * 1.3) * 0.28)
		var m: ShaderMaterial = f[0]
		var was: Vector2 = m.get_shader_parameter("look")
		m.set_shader_parameter("look", was.lerp(want, 0.15))


func _process(dt: float) -> void:
	# A window coming up while the turn's banner is still out puts the banner away at
	# once: half of it would show through the window and beside it.
	if banner_lbl.modulate.a > 0.0 and _window_up():
		if _banner_tw != null and _banner_tw.is_valid():
			_banner_tw.kill()
		banner_lbl.modulate.a = maxf(banner_lbl.modulate.a - dt * 8.0, 0.0)
	_foil_t += dt
	_sway_foils()
	var on := _preview_show.modulate.a > 0.0
	_preview_show.visible = on
	if _cond_box != null:
		_cond_box.visible = on and _cond_on
		_cond_box.modulate.a = _preview_show.modulate.a
		_cond_box.z_index = _preview_show.z_index
	_preview_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS if on else SubViewport.UPDATE_DISABLED
	if on:
		_place_preview()
		# A foil preview sways a little, so its finish catches the light.
		if preview.material != null:
			(preview.material as ShaderMaterial).set_shader_parameter("look", Vector2(sin(_foil_t * 0.8) * 0.25, 0.08 + sin(_foil_t * 0.57) * 0.22))


## Whether the preview and the card on the stack are drawn as large as fits: on a phone
## or a handheld (`--big-preview` shows it on a computer).
static func preview_large() -> bool:
	return OS.has_feature("mobile") or OS.get_cmdline_user_args().has("--big-preview")


## Settle the preview's size and its distance from the screen's edge for the screen as
## it is now. On a small screen it is as large as fits between the top of the screen and
## the main button (the card on the stack, its twin, stands over that button), its note
## under it too, and as leaves the middle of the table in view beside it; it may cover
## the players' corner panels. What is drawn over the card (HP, damage, the note) is made again at that size
## the next time it is shown.
func _preview_fit() -> void:
	var k := 1.0
	var gap := PREVIEW_GAP
	var vs := root.size
	if preview_large() and vs.x > 0.0 and vs.y > 0.0:
		k = minf((vs.x * 0.5 - PREVIEW_MID - PREVIEW_GAP_LEAST) / 350.0, (vs.y - PREVIEW_BOTTOM - PREVIEW_LEAN - PREVIEW_TOP) / 490.0)
		# With its note under it (PREVIEW_NOTED tall in all) it must fit as well.
		k = minf(k, (vs.y - PREVIEW_BOTTOM - PREVIEW_TOP) / PREVIEW_NOTED)
		# So wide that on the right it comes under the corner buttons: either short enough
		# to lie below them, or narrow enough to lie beside them, whichever is larger.
		if vs.x * 0.5 - PREVIEW_MID - 350.0 * k < PREVIEW_GAP_BUTTONS:
			var below := (vs.y - PREVIEW_BOTTOM - PREVIEW_LEAN - PREVIEW_TOP_BUTTONS) / 490.0
			var beside := (vs.x * 0.5 - PREVIEW_MID - PREVIEW_GAP_BUTTONS) / 350.0
			k = minf(k, maxf(below, beside))
		k = maxf(snappedf(k - 0.005, 0.01), 1.0)
		gap = clampf(vs.x * 0.5 - PREVIEW_MID - 350.0 * k, PREVIEW_GAP_LEAST, PREVIEW_GAP)
	preview_gap = gap
	if is_equal_approx(k, preview_k):
		return
	preview_k = k
	preview.position = PREVIEW_PAD * k
	preview.size = Vector2(350, 490) * k
	for c: Control in [_preview_note, _preview_hp, _preview_hp_cover, _preview_dmg]:
		if c != null:
			c.queue_free()
	_preview_note = null
	_preview_hp = null
	_preview_hp_cover = null
	_preview_dmg = null


## Where the preview would lie flat on screen: on the left, halfway down. It moves out
## from under the open log. Its twin on the right (the card on the stack, and the preview
## when it is shown there) lies as high. On a small screen that is where the twin stays
## above the main button and below the corner buttons; the note under the preview on the
## left may then lie over the top of the hand.
func preview_box() -> Rect2:
	_preview_fit()
	var sz := Vector2(350, 490) * preview_k
	var top := root.size.y * 0.5 - 250 * preview_k
	if preview_k > 1.0:
		var low := root.size.y - PREVIEW_BOTTOM - PREVIEW_LEAN - sz.y
		var high := PREVIEW_TOP_BUTTONS if preview_gap < PREVIEW_GAP_BUTTONS else PREVIEW_TOP
		top = clampf(top, high, maxf(high, low))
	return Rect2(LOG_W + 30.0 if log_panel != null and log_panel.visible else preview_gap, top, sz.x, sz.y)


## Size the preview's picture to the screen's real pixels, and lay it over its corners.
func _place_preview() -> void:
	var box := preview_box()
	var pad := PREVIEW_PAD * preview_k
	var base := preview.size + Vector2(pad.x * 2.0, pad.y + PREVIEW_PAD_BOTTOM * preview_k)
	var k := float(get_window().size.y) / maxf(root.size.y, 1.0)
	var want := Vector2i((base * k).ceil())
	if _preview_vp.size != want or _preview_vp.size_2d_override != Vector2i(base):
		_preview_vp.size = want
		_preview_vp.size_2d_override = Vector2i(base)
		_preview_vp.size_2d_override_stretch = true
	if _preview_right:
		# As far in from the right edge as the card on the stack, and as high.
		box.position.x = root.size.x - preview_gap - box.size.x
	var quad := _preview_corners(box)
	# Drawn tilted, its near corners reach out past the box: on the left they must stay
	# clear of the players' corner panels (or the open log).
	if not _preview_right:
		var least := quad[0].x
		for q: Vector2 in quad:
			least = minf(least, q.x)
		# (A large preview on a small screen lies over the corner panels.)
		var edge := (log_panel.offset_right if log_panel.visible else 0.0 if preview_k > 1.0 else MARGIN_PANELS) + 8.0
		if least < edge:
			box.position.x += edge - least
			quad = _preview_corners(box)
	if _cond_box != null and _cond_box.visible:
		_place_conds(quad)
	if _preview_note != null:
		# The note under it is as wide as the card and a little more. Large on the right of
		# a small screen it would reach over the main button: there it ends short of the
		# button, on two lines if it must.
		var wide := 430.0 * preview_k
		if _preview_right and preview_k > 1.0 and btn.visible and maxf(quad[2].y, quad[3].y) + 64.0 * preview_k > btn.global_position.y:
			var t := (btn.global_position.x - 24.0 - quad[3].x) / maxf(quad[2].x - quad[3].x, 1.0)
			wide = clampf(t * preview.size.x + 40.0 * preview_k, 200.0 * preview_k, wide)
		if not is_equal_approx(_preview_note.size.x, wide):
			_preview_note.size = Vector2(wide, 60.0 * preview_k)
	var card := Rect2(pad, preview.size)
	var h := _homography(quad, PackedVector2Array([card.position, card.position + Vector2(card.size.x, 0), card.end, card.position + Vector2(0, card.size.y)]))
	var m := _preview_show.material as ShaderMaterial
	m.set_shader_parameter("h0", h[0])
	m.set_shader_parameter("h1", h[1])
	m.set_shader_parameter("h2", h[2])
	m.set_shader_parameter("screen", root.size)
	m.set_shader_parameter("base", base)
	m.set_shader_parameter("card", Vector4(card.position.x, card.position.y, card.size.x, card.size.y))
	m.set_shader_parameter("radius", CardMesh.R / CardMesh.W * card.size.x)


## The four corners the preview is drawn to, for its box laid flat.
func _preview_corners(box: Rect2) -> PackedVector2Array:
	if preview_quad.is_valid():
		return preview_quad.call(box, _preview_right)
	return PackedVector2Array([box.position, box.position + Vector2(box.size.x, 0), box.end, box.position + Vector2(0, box.size.y)])


## The projective map taking the four points `a` onto the four points `b`, as its three
## rows (the last entry of the last row is 1).
static func _homography(a: PackedVector2Array, b: PackedVector2Array) -> Array:
	# Eight equations in the eight unknowns, solved by elimination.
	var rows: Array = []
	for i in 4:
		var x := a[i].x
		var y := a[i].y
		rows.append([x, y, 1.0, 0.0, 0.0, 0.0, -x * b[i].x, -y * b[i].x, b[i].x])
		rows.append([0.0, 0.0, 0.0, x, y, 1.0, -x * b[i].y, -y * b[i].y, b[i].y])
	for c in 8:
		var piv := c
		for r in range(c + 1, 8):
			if absf(rows[r][c]) > absf(rows[piv][c]):
				piv = r
		var t: Array = rows[c]
		rows[c] = rows[piv]
		rows[piv] = t
		for r in 8:
			if r != c and rows[c][c] != 0.0:
				var f: float = rows[r][c] / rows[c][c]
				for j in range(c, 9):
					rows[r][j] -= f * rows[c][j]
	var v: Array = []
	for c in 8:
		v.append(rows[c][8] / rows[c][c] if rows[c][c] != 0.0 else 0.0)
	return [Vector3(v[0], v[1], v[2]), Vector3(v[3], v[4], v[5]), Vector3(v[6], v[7], 1.0)]


## The settings the table and the deck screens ask for. They are kept by Settings.
static func sound_on() -> bool:
	return bool(Settings.get_v("audio/sound"))


static func set_sound(on: bool) -> void:
	Settings.set_v("audio/sound", on)


static func fullscreen_on() -> bool:
	return Settings.fullscreen()


static func set_fullscreen(on: bool) -> void:
	Settings.set_fullscreen(on)


## Whether cards are lit by the battleground's light (off when nothing is saved: cards
## are self-lit and show their printed colours).
static func cards_lit() -> bool:
	return bool(Settings.get_v("display/cards_lit"))


static func set_cards_lit(on: bool) -> void:
	Settings.set_v("display/cards_lit", on)


## The card back the player chose (the first back when nothing is saved).
static func card_back() -> String:
	return String(Settings.get_v("cards/back"))


static func set_card_back(id: String) -> void:
	Settings.set_v("cards/back", id)


## The Menu button in the top right corner and the window it opens: Settings (the same
## page the title screen has, laid over the battle), then Surrender, Main menu (leave the
## battle for the title screen) and Exit (close the game), which each ask once more
## before they give the game away. The menu key (Esc) opens and closes it.
func _build_settings() -> void:
	settings_btn = _corner_button("cog", 0)
	_word(settings_btn, "Menu", true) #i18n
	settings_btn.pressed.connect(toggle_settings)
	root.add_child(settings_btn)

	# The menu has a layer of its own above the rest of the HUD, so the windows, banners
	# and log a duel opens later never cover it.
	var menu_layer := CanvasLayer.new()
	menu_layer.layer = MENU_LAYER
	add_child(menu_layer)
	var menu_root := Control.new()
	menu_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	menu_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	menu_root.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	menu_layer.add_child(menu_root)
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
	menu_root.add_child(_settings_shade)

	settings = PanelContainer.new()
	settings.add_theme_stylebox_override("panel", _panel_style(Color(1.0, 0.85, 0.5)))
	settings.set_anchors_preset(Control.PRESET_CENTER)
	settings.grow_horizontal = Control.GROW_DIRECTION_BOTH
	settings.grow_vertical = Control.GROW_DIRECTION_BOTH
	settings.visible = false
	menu_root.add_child(settings)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	box.custom_minimum_size = Vector2(300, 0)
	settings.add_child(box)
	var title := _mk_label(box, 28, Color(1.0, 0.85, 0.5))
	_word(title, "Menu") #i18n
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var page_btn := _mk_button("")
	_word(page_btn, "Settings") #i18n
	_item_icon(page_btn, "cog")
	page_btn.pressed.connect(_open_settings_page)
	box.add_child(page_btn)
	_surrender_btn = _twice_button(box, "surrender", surrender_pressed, "flag")
	_leave_btn = _twice_button(box, "leave", leave_pressed, "home")
	_exit_btn = _twice_button(box, "exit", exit_pressed, "exit")
	var close := _mk_button("")
	_word(close, "Back to the game") #i18n
	_item_icon(close, "play")
	close.pressed.connect(toggle_settings)
	# Where a controller's pointer starts in the menu (Pad).
	close.set_meta("pad_first", true)
	box.add_child(close)
	_refresh_settings()


## A menu button that is clicked twice: the first click makes it ask (its words are
## written by _refresh_settings), the second closes the menu and emits `done`.
func _twice_button(box: Control, id: String, done: Signal, icon: String) -> Button:
	var b := _mk_button("")
	b.set_meta("cue", "")
	_item_icon(b, icon)
	b.pressed.connect(func() -> void:
		if _armed != id:
			Sfx.play("ui_arm")
			_armed = id
			_refresh_settings()
			return
		toggle_settings()
		done.emit())
	box.add_child(b)
	return b


## Put the small picture `icon` (a Texture2D, or a name for UiKit.item_icon) in front
## of a menu button's words. Nothing for null or "".
func _item_icon(b: Button, icon: Variant) -> void:
	var t: Texture2D = UiKit.item_icon(icon) if icon is String else icon
	if t == null:
		return
	b.icon = t
	b.add_theme_constant_override("icon_max_width", 26)
	b.add_theme_constant_override("h_separation", 10)


## Write `english` on `node` (its tooltip if `tip`) in the language in use, and again
## whenever it changes. A line that calls this ends with #i18n, so
## tools/i18n_extract.py finds the words.
func _word(node: Object, english: String, tip := false) -> void:
	var prop := &"tooltip_text" if tip else &"text"
	node.set(prop, tr(english))
	_words.append([node, prop, english])


func _notification(what: int) -> void:
	if what != NOTIFICATION_TRANSLATION_CHANGED or not is_node_ready():
		return
	for w: Array in _words:
		if is_instance_valid(w[0]):
			w[0].set(w[1], tr(w[2]))
	_refresh_settings()
	language_changed.emit()


func _refresh_settings() -> void:
	_surrender_btn.text = tr("Really surrender? Click again") if _armed == "surrender" else tr("Surrender")
	_leave_btn.text = tr("Leave the battle? Click again") if _armed == "leave" else tr("Main menu")
	_exit_btn.text = tr("Exit the game? Click again") if _armed == "exit" else tr("Exit")


func toggle_settings() -> void:
	settings.visible = not settings.visible
	Sfx.play("menu_open" if settings.visible else "menu_close")
	_settings_shade.visible = settings.visible
	_armed = ""
	_refresh_settings()


## The settings page, over the battle. Going back from it returns to the menu.
func _open_settings_page() -> void:
	if _settings_page != null:
		return
	_settings_page = SettingsScreen.new()
	_settings_page.in_game = true
	add_child(_settings_page)
	await _settings_page.closed
	_settings_page.queue_free()
	_settings_page = null


## Surrender is only offered while a game is being played.
func set_surrender_enabled(on: bool) -> void:
	UiKit.enable(_surrender_btn, on)


func _unhandled_key_input(event: InputEvent) -> void:
	if _settings_page != null:
		return
	if Settings.pressed(event, "fullscreen") or (event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ENTER and event.alt_pressed):
		set_fullscreen(not fullscreen_on())
		get_viewport().set_input_as_handled()
		return
	if Settings.pressed(event, "menu"):
		toggle_settings()
		get_viewport().set_input_as_handled()


# ── the game log ─────────────────────────────────────────────────────────────
# A panel down the left side, put away until "Log" is pressed. Each thing that
# happened is a row: the card it is about with the Energy attached to it underneath,
# and beside it what happened, the creature's HP and what it is under.

const LOG_W := 430.0
const LOG_CARD := Vector2(92, 129)
## The card picture of the log under the mouse (none: null). While there is one the log
## shows that card large, on the right of the screen, and the table leaves the preview alone.
var log_over: Control


func _build_log() -> void:
	log_btn = _corner_button("log", 1)
	_word(log_btn, "Everything that has happened in this game", true) #i18n
	log_btn.pressed.connect(toggle_log)
	root.add_child(log_btn)
	log_panel = PanelContainer.new()
	log_panel.add_theme_stylebox_override("panel", _panel_style(Color(1.0, 0.85, 0.5)))
	log_panel.set_anchors_preset(Control.PRESET_LEFT_WIDE)
	log_panel.offset_left = 10
	# Nearly the whole height of the screen: while it is open it lies over the two
	# players' corner panels (built before it, so drawn under it).
	log_panel.offset_top = 10
	log_panel.offset_right = 10 + LOG_W
	log_panel.offset_bottom = -10
	log_panel.visible = false
	root.add_child(log_panel)
	root.move_child(log_panel, settings_btn.get_index())
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	log_panel.add_child(box)
	var title := _mk_label(box, 24, Color(1.0, 0.85, 0.5))
	_word(title, "Game log") #i18n
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_log_scroll = ScrollContainer.new()
	_log_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_log_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(_log_scroll)
	_log_rows = VBoxContainer.new()
	_log_rows.add_theme_constant_override("separation", 6)
	_log_rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_log_scroll.add_child(_log_rows)


func toggle_log() -> void:
	log_panel.visible = not log_panel.visible
	Sfx.play("journal_open" if log_panel.visible else "journal_close")
	# (The large card moves out from under the panel: preview_box.)
	if not log_panel.visible and log_over != null:
		log_over = null
		show_preview(null)
	# and the frame counter from its title.
	Settings.fps_at(Vector2(log_panel.offset_right + 12.0 if log_panel.visible else HINT_X, 0))
	if log_panel.visible:
		log_panel.modulate.a = 0.0
		UiKit.tween(log_panel, "modulate:a", 1.0, 0.15)
		_log_to_end()


func _log_to_end() -> void:
	for i in 2:
		await get_tree().process_frame
	_log_scroll.scroll_vertical = int(_log_scroll.get_v_scroll_bar().max_value)


## A creature's HP and the damage on it, as a log row says it.
func _log_state_text(c: Dictionary, named: bool) -> String:
	var hurt: int = c.max_hp - c.hp
	# The card's HP stays as printed; what changes is the damage on it.
	var s := tr("HP %d") % c.max_hp
	if hurt > 0:
		s += "  ·  " + tr("%d damage") % hurt
	if c.hp <= 0:
		s += "  ·  " + tr("Defeated")
	return "%s:  %s" % [String(c.name).get_slice(" • ", 0), s] if named else s


## The creature that is card `k` of log line `i` has changed (it took the damage the
## line tells of): show it as it is now.
func log_state(i: int, k: int, c: Dictionary) -> void:
	if i < _log_states.size() and k < _log_states[i].size() and _log_states[i][k] != null:
		var st: Label = _log_states[i][k]
		st.text = _log_state_text(c, st.get_meta("many"))


## The colours of the block a name stands on in the log, [block, words], by what is
## named.
const LOG_BLOCK := {
	"card": [Color(0.03, 0.03, 0.04), Color.WHITE],
	"attack": [Color(0.8, 0.12, 0.14), Color.WHITE],
	"ability": [Color(0.97, 0.97, 0.95), Color(0.8, 0.1, 0.12)],
}


## A line of the log laid out word by word, so it wraps: plain words, and names on a
## round-cornered block. A long name wraps too: each of its words is a piece of the
## block, rounded only at the name's two ends.
func _log_words(pieces: Array) -> Control:
	var flow := HFlowContainer.new()
	flow.add_theme_constant_override("h_separation", 0)
	flow.add_theme_constant_override("v_separation", 3)
	flow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for piece: Array in pieces:
		var kind: String = piece[1]
		var parts: PackedStringArray = String(piece[0]).split(" ", false)
		for i in parts.size():
			var l := Label.new()
			l.text = parts[i]
			l.add_theme_font_override("font", CardFace.text_font())
			l.add_theme_font_size_override("font_size", 16)
			l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			l.mouse_filter = Control.MOUSE_FILTER_IGNORE
			if kind == "":
				var gap := StyleBoxEmpty.new()
				gap.content_margin_right = 5
				gap.content_margin_top = 2
				gap.content_margin_bottom = 2
				l.add_theme_stylebox_override("normal", gap)
				l.add_theme_color_override("font_color", PAPER_INK)
			else:
				var first := i == 0
				var last := i == parts.size() - 1
				var look: Array = LOG_BLOCK[kind]
				var block := StyleBoxFlat.new()
				block.bg_color = look[0]
				block.corner_radius_top_left = 7 if first else 0
				block.corner_radius_bottom_left = 7 if first else 0
				block.corner_radius_top_right = 7 if last else 0
				block.corner_radius_bottom_right = 7 if last else 0
				block.content_margin_left = 7 if first else 0
				block.content_margin_right = 7 if last else 5
				block.content_margin_top = 2
				block.content_margin_bottom = 2
				# The words of one name sit edge to edge: each reaches a pixel under the one
				# before, so no seam shows between them.
				block.expand_margin_left = 0.0 if first else 1.0
				l.add_theme_stylebox_override("normal", block)
				l.add_theme_color_override("font_color", look[1])
			flow.add_child(l)
			if kind != "" and i == parts.size() - 1:
				var space := Control.new()
				space.custom_minimum_size.x = 5
				space.mouse_filter = Control.MOUSE_FILTER_IGNORE
				flow.add_child(space)
	return flow


## Add a line to the log: {head, mine, text, cards}. `text` is the line in pieces,
## [words, kind]: see _log_words(). `head` names the turn (a heading
## is put in when it changes), `mine` says whose doing it was, and each of `cards` is
## {name, unit, energy, status, hp, max_hp} as the card was at that moment.
func log_add(e: Dictionary) -> void:
	if e.head != _log_head:
		_log_head = e.head
		var h := UiKit.label(_log_rows, e.head, 17, Color(1.0, 0.85, 0.5))
		h.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	# The paper of a card's rules box, edged light blue for the player's doing and
	# light red for the opponent's.
	var tint := Color(0.45, 0.72, 1.0) if e.mine else Color(1.0, 0.5, 0.46)
	var row := PanelContainer.new()
	row.add_theme_stylebox_override("panel", UiKit.flat(PAPER, tint, 10, 3, 9))
	row.mouse_filter = Control.MOUSE_FILTER_PASS
	_log_rows.add_child(row)
	var line := HBoxContainer.new()
	line.add_theme_constant_override("separation", 10)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(line)
	for c: Dictionary in e.cards:
		var col := VBoxContainer.new()
		col.add_theme_constant_override("separation", 3)
		col.mouse_filter = Control.MOUSE_FILTER_IGNORE
		line.add_child(col)
		var pic := TextureRect.new()
		pic.texture = face_of.call(c.get("id", c.name)) if face_of.is_valid() else null
		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		# A coin is round: it gets a square.
		pic.custom_minimum_size = Vector2(LOG_CARD.x, LOG_CARD.x) if String(c.name).begins_with("#") and not String(c.name).begins_with("#back") else LOG_CARD
		pic.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_foil_on(pic, pic.texture, String(c.get("foil", "")))
		col.add_child(pic)
		# A card (not a coin or a card's back) is read large while the mouse is on it. The
		# wheel still scrolls the log: the picture passes on what it does not use.
		if pic.texture != null and not String(c.name).begins_with("#"):
			pic.mouse_filter = Control.MOUSE_FILTER_PASS
			var tex := pic.texture
			var foil := String(c.get("foil", ""))
			pic.mouse_entered.connect(func() -> void:
				log_over = pic
				show_preview(tex, -1, 0, "", Rect2(), foil)
				# Across the screen from the log, clear of it whatever the window's width.
				_preview_right = true)
			pic.mouse_exited.connect(func() -> void:
				if log_over == pic:
					log_over = null
					show_preview(null))
		if not c.energy.is_empty():
			var flow := HFlowContainer.new()
			flow.alignment = FlowContainer.ALIGNMENT_CENTER
			flow.add_theme_constant_override("h_separation", 1)
			flow.add_theme_constant_override("v_separation", 1)
			flow.custom_minimum_size.x = LOG_CARD.x
			flow.mouse_filter = Control.MOUSE_FILTER_IGNORE
			for el: String in c.energy:
				flow.add_child(UiKit.icon(CardFace.energy_icon(el, 64), 17))
			col.add_child(flow)
	var words := VBoxContainer.new()
	words.add_theme_constant_override("separation", 5)
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.add_child(words)
	words.add_child(_log_words(e.text))
	var states: Array = []
	_log_states.append(states)
	for c: Dictionary in e.cards:
		states.append(null)
		if not c.unit:
			continue
		var st := UiKit.label(words, _log_state_text(c, e.cards.size() > 1), 14, Color(PAPER_INK, 0.75), false)
		st.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		st.custom_minimum_size.x = 60
		st.set_meta("many", e.cards.size() > 1)
		states[-1] = st
		if c.status != "":
			var under := UiKit.label(words, c.status, 14, Color(0.62, 0.3, 0.0), false)
			under.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			under.custom_minimum_size.x = 60
	if log_panel.visible:
		_log_to_end()


## A window: the menus' dark glass, with `border` as its thin edge.
func _panel_style(border: Color) -> StyleBoxFlat:
	var sb := UiKit.flat(Color(0.04, 0.055, 0.105, 0.94), Color(border, 0.55), 16, 1, 14)
	sb.shadow_color = Color(0, 0, 0, 0.55)
	sb.shadow_size = 20
	sb.shadow_offset = Vector2(0, 6)
	return sb


## A square button showing only the picture icon_<icon>, in the top right corner: the
## `row`th of a column going down (the menu's gear, then the log). Its words are its tooltip.
func _corner_button(icon: String, row: int) -> Button:
	var b := UiKit.icon_toggle(UiKit.item_icon(icon), "", 26)
	b.toggle_mode = false
	b.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	b.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	b.offset_right = -12
	b.offset_left = -12 - 46
	b.offset_top = 12 + row * (46 + 8)
	b.offset_bottom = b.offset_top + 46
	b.set_meta("cue", "")
	return b


func _mk_button(text: String) -> Button:
	var b := UiKit.button(text, 21)
	b.custom_minimum_size.y = 42
	return b


## Whether a window for looking at cards (not for picking one) is open.
## Whether `pos` (in the viewport) is over a part of the HUD that lies on the table: the
## open log, the players' corner panels, the buttons, a window or the menu. The table
## under it is not hovered: no card is picked out and no pile says its count.
func over_ui(pos: Vector2) -> bool:
	var parts: Array = [log_panel, log_btn, settings_btn, btn, settings, menu, browser, _coin_ui]
	parts.append_array(duelists)
	for c: Variant in parts:
		if c != null and is_instance_valid(c) and (c as Control).is_visible_in_tree() \
				and (c as Control).get_global_rect().has_point(pos):
			return true
	return false


## Whether a window is open over the table: cards to look at or choose from, the
## Sigils, a coin toss, the actions of a card, or the menu and its settings page.
func _window_up() -> bool:
	return (browser != null and is_instance_valid(browser) and browser.visible) \
			or (prize_ui != null and is_instance_valid(prize_ui) and prize_ui.visible) \
			or (_coin_ui != null and is_instance_valid(_coin_ui) and _coin_ui.visible) \
			or (menu != null and is_instance_valid(menu) and menu.visible) \
			or (settings != null and settings.visible) or _settings_page != null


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
	Sfx.play("window_tuck" if on else "window_untuck")
	if win == browser:
		_set_shade(not on)
	var vs := get_viewport().get_visible_rect().size
	if on:
		show_preview(null)
	if pick_hand and win == browser:
		# The cards leave the window for the hand as it fades, and fly back into it
		# before it shows again: it does not slide over them.
		_show_tuck_tab(on, vs)
		if on:
			tuck_changed.emit(true)
			var out := browser.create_tween()
			out.tween_property(browser, "modulate:a", 0.0, 0.12)
			out.tween_callback(func() -> void:
				if tucked:
					browser.visible = false)
		else:
			browser.visible = true
			if pick_refly:
				tuck_changed.emit(false)
			else:
				browser.create_tween().tween_property(browser, "modulate:a", 1.0, 0.12)
		return
	if on:
		_tuck_x = win.position.x
	_show_tuck_tab(on, vs)
	var tw := win.create_tween()
	tw.tween_property(win, "position:x", vs.x + 20.0 if on else _tuck_x, 0.22).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


## The round button on the right edge that brings a put-away choice window back: a gold
## disc with a « arrow, two lights chasing round its rim and its glow breathing, so it
## is not missed.
const TUCK_TAB := 76.0


func _show_tuck_tab(on: bool, vs: Vector2) -> void:
	if _tuck_tab == null:
		_tuck_tab = UiKit.button("«", 40, true)
		_tuck_tab.tooltip_text = tr("Back to the choice")
		_tuck_tab.custom_minimum_size = Vector2(TUCK_TAB, TUCK_TAB)
		_tuck_tab.size = _tuck_tab.custom_minimum_size
		_tuck_tab.pivot_offset = _tuck_tab.size * 0.5
		# The arrow sits a little high in the title font's line.
		var st := StyleBoxEmpty.new()
		st.content_margin_bottom = 6
		for k: String in ["normal", "hover", "pressed", "hover_pressed"]:
			_tuck_tab.add_theme_stylebox_override(k, st)
		UiKit.paint(_tuck_tab.get_meta("bg"), {"radius": TUCK_TAB * 0.5, "chase": 1.0,
				"glow": Color(1.0, 0.72, 0.25, 0.85), "glow_r": UiKit.PAD})
		_tuck_tab.set_meta("cue", "")
		_tuck_tab.pressed.connect(set_tucked.bind(false))
		root.add_child(_tuck_tab)
	_tuck_tab.position = Vector2(vs.x - TUCK_TAB - 18.0, (vs.y - TUCK_TAB) * 0.5)
	_tuck_tab.visible = on
	if on:
		UiKit.pop(_tuck_tab, 0.6, 0.3)


## Lay the dark sheet over the table under the card choice window, or lift it.
func _set_shade(on: bool) -> void:
	if _pick_shade == null:
		if not on:
			return
		_pick_shade = ColorRect.new()
		_pick_shade.set_anchors_preset(Control.PRESET_FULL_RECT)
		_pick_shade.color = Color(0.0, 0.01, 0.03, 0.6)
		_pick_shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_pick_shade.z_index = 1
		_pick_shade.modulate.a = 0.0
		_pick_shade.visible = false
		root.add_child(_pick_shade)
	# What stays over it is drawn a step higher while it is up.
	var over: Array = [btn, browser]
	over.append_array(duelists)
	for c: Variant in over:
		if c != null and is_instance_valid(c):
			(c as Control).z_index = 2 if on else 0
	if prize_ui == null:
		_preview_show.z_index = 2 if on else 0
	if _shade_tw != null and _shade_tw.is_valid():
		_shade_tw.kill()
	if on:
		_pick_shade.visible = true
	_shade_tw = _pick_shade.create_tween()
	_shade_tw.tween_property(_pick_shade, "modulate:a", 1.0 if on else 0.0, 0.18 if on else 0.14)
	if not on:
		_shade_tw.tween_callback(func() -> void: _pick_shade.visible = false)


func _tuck_reset() -> void:
	tucked = false
	if _tuck_tab != null:
		_tuck_tab.queue_free()
		_tuck_tab = null


## The button in a choice window's title bar that puts the window away.
func _mk_tuck_button() -> Button:
	var b := _mk_button(tr("Hide »"))
	b.tooltip_text = tr("Put this window aside to look at the table")
	b.set_meta("cue", "")
	# Not where a controller's pointer starts in the window (Pad).
	b.set_meta("pad_skip", true)
	b.pressed.connect(set_tucked.bind(true))
	return b


## Pop-up list of actions. `items` are {id, text, on} and may have `icon`, a small
## picture in front of the words (see _item_icon); a click emits action_chosen(id).
## With `tuck` it is a choice the game waits for, and gets a button to put it aside.
func show_menu(title: String, items: Array, at: Vector2, tuck := false) -> void:
	Sfx.play("window_open")
	hide_menu()
	menu = PanelContainer.new()
	menu.add_theme_stylebox_override("panel", _panel_style(Color(1.0, 0.85, 0.5)))
	root.add_child(menu)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 6)
	menu.add_child(vb)
	var head: Control = vb
	if tuck:
		head = HBoxContainer.new()
		head.add_theme_constant_override("separation", 16)
		vb.add_child(head)
	var t := _mk_label(head, 22, Color(1.0, 0.9, 0.7))
	t.text = title
	if tuck:
		t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		head.add_child(_mk_tuck_button())
	for it: Dictionary in items:
		var b := _mk_button(it.text)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		_item_icon(b, it.get("icon"))
		UiKit.enable(b, it.on)
		var id: String = it.id
		b.pressed.connect(func() -> void: action_chosen.emit(id))
		vb.add_child(b)
	var vs := get_viewport().get_visible_rect().size
	var sz := menu.get_combined_minimum_size()
	menu.position = Vector2(clampf(at.x, 10.0, vs.x - sz.x - 10.0), clampf(at.y, 10.0, vs.y - sz.y - 10.0))


## How wide the text of an attack is set in the action window.
const ACTION_W := 430.0
## The paper and ink of the rules box on a card face (CardFace): attacks look the same here.
const PAPER := Color(0.9, 0.87, 0.78)
const PAPER_INK := Color(0.1, 0.09, 0.08)


## The window for one of the player's creatures. `items` are its attacks and abilities
## in full, {id, kind: "attack" | "ability", name, cost, text, dmg, printed, chips, on,
## why, hot, cold}, and the plain things to do with it, {id, kind: "action",
## name, text, on}, with `icon` a small picture in front of its name. A click on one
## that is `on` emits action_chosen(id). A chip is
## {text, col} and shows a coin with `coin`. `sub` goes beside the title.
func show_actions(title: String, sub: String, items: Array, at: Vector2, tint: Color) -> void:
	hide_menu()
	menu = PanelContainer.new()
	menu.add_theme_stylebox_override("panel", _panel_style(tint.lightened(0.35)))
	root.add_child(menu)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	menu.add_child(vb)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 12)
	vb.add_child(head)
	var t := UiKit.label(head, title, 24, UiKit.GOLD)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	UiKit.label(head, sub, 17, UiKit.DIM)
	UiKit.divider(vb)
	var n := 0
	for it: Dictionary in items:
		if it.kind != "action":
			var row := _action_row(it)
			vb.add_child(row)
			UiKit.appear(row, 0.04 * n, 0.2)
			n += 1
	# The things done with the creature itself: one full-width button each, in the
	# order given (Withdraw last).
	var foot := VBoxContainer.new()
	foot.add_theme_constant_override("separation", 8)
	vb.add_child(foot)
	for it: Dictionary in items:
		if it.kind == "action":
			foot.add_child(_action_button(it))
	# The rows wrap their text, so the window's height is only known once laid out.
	var place := func() -> void:
		var vs := get_viewport().get_visible_rect().size
		var sz := menu.size
		menu.position = Vector2(clampf(at.x, 10.0, vs.x - sz.x - 10.0), clampf(at.y, 10.0, vs.y - sz.y - 10.0))
	menu.resized.connect(place)
	place.call()
	menu.pivot_offset = Vector2(0, 120)
	menu.scale = Vector2.ONE * 0.94
	menu.modulate.a = 0.0
	UiKit.tween(menu, "scale", Vector2.ONE, 0.18, Tween.TRANS_BACK)
	UiKit.tween(menu, "modulate:a", 1.0, 0.12)


## A full-width button in the action window, its name on the left and, on the right,
## small pictures of the cards it is about (`cards`) or the Aether it costs (`cost`).
func _action_button(it: Dictionary) -> Button:
	var b := UiKit.button(it.name, 17)
	b.custom_minimum_size.y = 44
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	_item_icon(b, it.get("icon"))
	b.tooltip_text = String(it.text).capitalize() if it.text != "" else ""
	UiKit.enable(b, it.on)
	var id: String = it.id
	b.pressed.connect(func() -> void: action_chosen.emit(id))
	var side := HBoxContainer.new()
	side.mouse_filter = Control.MOUSE_FILTER_IGNORE
	side.alignment = BoxContainer.ALIGNMENT_END
	side.set_anchors_preset(Control.PRESET_FULL_RECT)
	side.offset_left = 18.0
	side.offset_right = -14.0
	side.modulate.a = 1.0 if it.on else 0.55
	b.add_child(side)
	var cards: Array = it.get("cards", [])
	if not cards.is_empty():
		side.add_theme_constant_override("separation", 3)
		var ch := 32.0
		for t: Texture2D in cards:
			var pic := UiKit.icon(t, ch)
			pic.custom_minimum_size = Vector2(ch * CardMesh.W / CardMesh.H, ch)
			pic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			side.add_child(pic)
	var cost: Array = it.get("cost", [])
	if not cost.is_empty():
		side.add_theme_constant_override("separation", 1)
		for e: String in cost:
			var pip := UiKit.icon(CardFace.energy_icon(e, 44), 24)
			pip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			side.add_child(pip)
	elif it.has("cost"):
		var free := UiKit.label(side, tr("free"), 15, UiKit.DIM, false)
		free.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	# Wide enough that the name never runs under the pictures.
	var words := CardFace.title_font().get_string_size(b.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x
	b.custom_minimum_size.x = words + side.get_combined_minimum_size().x + 18.0 + 14.0 + 24.0 + (36.0 if b.icon != null else 0.0)
	return b


## One attack or ability in the action window: the Energy it costs, its name and the
## damage it would do now on the first line, then what marks it (coins, Weakness, what
## must be discarded), then what the card says. Lit, it is pressed like a button.
func _action_row(it: Dictionary) -> Control:
	var on: bool = it.on
	# The paper and ink of a card's own rules box; greyer where it cannot be used.
	var base := PAPER if on else PAPER.darkened(0.38)
	var edge := Color(0.35, 0.3, 0.22, 0.9)
	var row := PanelContainer.new()
	# A controller's pointer starts on the first attack or ability (Pad), even one that
	# cannot be used yet, unless one further down can.
	row.set_meta("pad_first", true)
	var sb := UiKit.flat(base, edge, 8, 2, 12)
	row.add_theme_stylebox_override("panel", sb)
	row.custom_minimum_size.x = ACTION_W + 26.0
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 6)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(col)
	var ink := PAPER_INK if on else Color(PAPER_INK, 0.62)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 8)
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(top)
	if it.kind == "ability":
		var tag := UiKit.label(top, tr("Ability"), 13, PAPER)
		var chip := UiKit.flat(Color(0.62, 0.12, 0.08), Color(0, 0, 0, 0), 8, 0, 2)
		chip.content_margin_left = 7
		chip.content_margin_right = 7
		tag.add_theme_stylebox_override("normal", chip)
		tag.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var pips := HBoxContainer.new()
	pips.add_theme_constant_override("separation", 1)
	pips.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pips.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	for e: String in it.get("cost", []):
		pips.add_child(UiKit.icon(CardFace.energy_icon(e, 44), 24))
	if pips.get_child_count() > 0:
		top.add_child(pips)
	else:
		pips.free()
	var nm := UiKit.label(top, it.name, 21, ink)
	nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nm.clip_text = true
	nm.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	if it.printed != "":
		var was := UiKit.label(top, it.printed, 13, Color(PAPER_INK, 0.6), false)
		was.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	if it.dmg != "":
		var dcol := Color(0.72, 0.1, 0.06) if it.hot else (Color(0.12, 0.28, 0.6) if it.cold else PAPER_INK)
		UiKit.label(top, it.dmg, 28, dcol if on else ink)
	if not (it.chips as Array).is_empty():
		var chips := HFlowContainer.new()
		chips.add_theme_constant_override("h_separation", 6)
		chips.add_theme_constant_override("v_separation", 4)
		chips.mouse_filter = Control.MOUSE_FILTER_IGNORE
		col.add_child(chips)
		for ch: Dictionary in it.chips:
			chips.add_child(_chip(ch))
	if it.text != "":
		# Game terms in bold and names in bold italic, as on the cards.
		var body := CardFace.rules_text(col, Rect2(0, 0, ACTION_W, 0), it.text, 15, Color(0.16, 0.14, 0.12, ink.a), false,
			[CardFace.text_font(), CardFace.text_bold_font(), CardFace.text_named_font()])
		body.custom_minimum_size.x = ACTION_W
		if body is RichTextLabel:
			(body as RichTextLabel).fit_content = true
	if it.why != "":
		UiKit.label(col, it.why, 15, Color(0.6, 0.08, 0.05), false)
	if not on:
		return row
	# Lit: it brightens under the mouse and is chosen with a click.
	row.mouse_filter = Control.MOUSE_FILTER_STOP
	row.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var id: String = it.id
	row.mouse_entered.connect(func() -> void:
		Sfx.play("ui_hover")
		row.create_tween().tween_property(sb, "bg_color", Color(1.0, 0.97, 0.86), 0.1)
		row.create_tween().tween_property(sb, "border_color", Color(1.0, 0.72, 0.2), 0.1))
	row.mouse_exited.connect(func() -> void:
		row.create_tween().tween_property(sb, "bg_color", base, 0.18)
		row.create_tween().tween_property(sb, "border_color", edge, 0.18))
	row.gui_input.connect(func(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and not e.pressed and row.get_global_rect().has_point(e.global_position):
			Sfx.play("action_pick")
			action_chosen.emit(id))
	return row


## A small rounded tag; with `coin` it starts with a picture of the coin.
func _chip(ch: Dictionary) -> Control:
	var col: Color = ch.col
	var pc := PanelContainer.new()
	# Dark, to stand on the paper.
	var sb := UiKit.flat(Color(0.1, 0.1, 0.15, 0.92), Color(col, 0.7), 9, 1, 2)
	sb.content_margin_left = 8
	sb.content_margin_right = 8
	pc.add_theme_stylebox_override("panel", sb)
	pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 5)
	hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pc.add_child(hb)
	if ch.get("coin", false):
		if _coin_icon == null:
			var img := DB.art_image("res://art/coin/heads.png")
			if img != null:
				img.resize(40, 40, Image.INTERPOLATE_LANCZOS)
				_coin_icon = ImageTexture.create_from_image(img)
		if _coin_icon != null:
			hb.add_child(UiKit.icon(_coin_icon, 18))
	UiKit.label(hb, ch.text, 14, col.lightened(0.25))
	return pc


func hide_menu() -> void:
	if menu != null:
		if _tuck_window() == menu:
			_tuck_reset()
		menu.queue_free()
		menu = null


## Whether the card picking window is open and holds as many cards as it asks for.
func pick_ready() -> bool:
	return picking() and pick_sel.size() >= pick_least and pick_sel.size() <= pick_need


## Whether a card picking window is open (it may be put away, or behind a viewer).
func picking() -> bool:
	return (browser != null and browser_pick) or _stash != null


## Settle the card picking window's choice, once it holds enough cards.
func confirm_pick() -> void:
	if pick_ready():
		Sfx.play("pick_confirm")
		cards_picked.emit(pick_sel.duplicate())


## Let go of every card selected in the card picking window.
func clear_pick() -> void:
	if picking() and not pick_sel.is_empty():
		Sfx.play("pick_clear")
		pick_sel.clear()
		_arr_at.fill(-1)
		_show_pick()


## A selectable card in the picking window was clicked.
func _toggle_pick(i: int) -> void:
	if pick_sel.has(i):
		pick_sel.erase(i)
		Sfx.play("pick_off")
	elif pick_need == 1:
		pick_sel = [i]
		Sfx.play("pick_on")
	elif pick_sel.size() < pick_need:
		pick_sel.append(i)
		Sfx.play("pick_on")
	else:
		Sfx.play("not_allowed")
		return
	_show_pick()


## The hexagon of a picked card's number (`opt`: of an optional pick), with its mipmaps
## for when it is drawn small.
static func pick_badge_tex(opt: bool) -> Texture2D:
	var k := 1 if opt else 0
	if _pick_tex[k] == null:
		_pick_tex[k] = DB.art_texture("res://art/ui/pick_badge_opt.png" if opt else "res://art/ui/pick_badge.png")
	return _pick_tex[k]


## Dress a picked card's mark as one the choice needs, or as an optional one (`opt`): its
## own hexagon and frame colour, so that the two are told apart at a glance.
func _pick_look(frame: Panel, opt: bool) -> void:
	(frame.get_node("badge") as TextureRect).texture = pick_badge_tex(opt)
	var num: Label = frame.get_meta("num")
	num.add_theme_color_override("font_color", Color(0.07, 0.07, 0.1) if opt else Color.WHITE)
	num.add_theme_color_override("font_outline_color", Color(1.0, 1.0, 1.0, 0.85) if opt else Color(0.04, 0.03, 0.08, 0.95))
	num.add_theme_constant_override("outline_size", 3 if opt else 5)
	var fs := frame.get_theme_stylebox("panel") as StyleBoxFlat
	var c := PICK_FRAME_OPT if opt else PICK_FRAME
	fs.border_color = c
	fs.bg_color = Color(c.r, c.g, c.b, 0.16)


## Mark the selected cards (numbered in the order selected when several are asked for).
func _show_pick() -> void:
	if not _arr_dst.is_empty():
		_arr_lay()
		pick_changed.emit()
		return
	# With as many cards selected as the choice asks for, the rest look disabled and
	# can't be picked until one is let go of. (With one card asked for, a click on
	# another moves the selection there instead.)
	var full := pick_need > 1 and pick_sel.size() >= pick_need
	for k: int in _pick_frames:
		var frame: Panel = _pick_frames[k]
		var at := pick_sel.find(k)
		frame.visible = at >= 0
		var num: Label = frame.get_meta("num")
		num.text = str(at + 1) if at >= 0 and pick_need > 1 else ""
		num.add_theme_font_size_override("font_size", PICK_FS[0 if at < 9 else 1])
		(frame.get_node("badge") as Control).visible = at >= 0 and pick_need > 1
		_pick_look(frame, at >= pick_least)
		var tb := frame.get_parent() as TextureButton
		var off := full and at < 0
		tb.disabled = off
		tb.mouse_default_cursor_shape = Control.CURSOR_ARROW if off else Control.CURSOR_POINTING_HAND
		tb.create_tween().tween_property(tb, "modulate", Color(0.36, 0.36, 0.4) if off else Color.WHITE, 0.12)
	pick_changed.emit()


## A click outside the game log puts it away (the click still does whatever it landed
## on; the Log button closes it itself). A right-click anywhere while the card picking
## window is up cancels its selection.
func _input(event: InputEvent) -> void:
	if _arr_drag >= 0 and event is InputEventMouse:
		_arr_mouse(event)
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT \
			and log_panel.visible and _settings_page == null \
			and not log_panel.get_global_rect().has_point(event.position) \
			and not log_btn.get_global_rect().has_point(event.position):
		toggle_log()
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT \
			and browser != null and browser_pick and not tucked and not settings.visible:
		clear_pick()
		get_viewport().set_input_as_handled()


## Window showing a grid of cards. `items` are {tex, on, tag, note}. With `pick` it
## asks for `need` of the enabled cards: a click selects a card or lets go of it again
## (when one card is asked for, a click on another moves the selection there, and a
## double-click settles on that card at once), a right-click lets go of them all, and
## confirm_pick() - the main button - emits cards_picked(indices) (with `least` given,
## as few as that many cards will do: an "up to" pick); there is no Close
## button. Otherwise it is a viewer the player closes.
##
## With `order` it puts every card in an order instead (see _arrange_window): the cards
## on top, numbered slots for the new order underneath, slot 1 first; the cards are
## dragged into the slots, or clicked into the next free one.
## `alert`, if given, stands out in an amber strip under the title (a search that can
## find nothing says so there).
func show_cards(title: String, items: Array, pick: bool, need := 1, least := -1, order := false, alert := "") -> void:
	Sfx.play("picker_open" if pick else "viewer_open")
	if viewing():
		hide_cards()
	# A viewer opened while the card picker is put away takes its place for now.
	if not pick and tucked and browser != null and browser_pick:
		_stash = browser
		_stash_items = browser_items
		_stash_hand = [pick_hand, _slots]
		pick_hand = false
		browser = null
	else:
		hide_cards()
	browser_items = items
	browser_pick = pick
	_slots = []
	var vs := get_viewport().get_visible_rect().size
	# To the right of the preview's place (540 at the preview's usual size).
	var left := preview_box().end.x + 40.0
	var width := vs.x - left - 40.0
	var cols := maxi(int((width - 40.0) / 158.0), 1)
	var rows := maxi(ceili(float(items.size()) / cols), 1)
	browser = PanelContainer.new()
	browser.add_theme_stylebox_override("panel", _panel_style(Color(0.45, 0.75, 1.0)))
	root.add_child(browser)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	browser.add_child(vb)
	var head := HBoxContainer.new()
	vb.add_child(head)
	var t := _mk_label(head, 24, Color(0.85, 0.93, 1.0))
	t.text = title
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	t.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	# Not counted in the window's width: _fit_head sets it to the room beside its button.
	t.clip_text = true
	_browser_head = t
	if pick:
		pick_need = need
		pick_least = need if least < 0 else mini(least, need)
		pick_sel = []
		_pick_frames = {}
		head.add_child(_mk_tuck_button())
	else:
		var cb := _mk_button(tr("Close"))
		cb.set_meta("cue", "viewer_close")
		cb.pressed.connect(hide_cards)
		head.add_child(cb)
	if alert != "":
		var strip := PanelContainer.new()
		strip.add_theme_stylebox_override("panel", UiKit.flat(Color(0.32, 0.2, 0.03, 0.9), Color(1.0, 0.72, 0.25, 0.85), 8, 2, 10))
		vb.add_child(strip)
		var nl := _mk_label(strip, 19, Color(1.0, 0.86, 0.5))
		nl.text = alert
		nl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_wrap_at(nl, cols * 158.0 - 10.0)
	if pick and order:
		_arrange_window(vb, cols)
		_place_browser(left)
		_set_shade(true)
		pick_changed.emit()
		return
	# A pick from a whole pile (a deck search) shows every card, the ones that cannot be
	# taken greyed out; a second tab shows just the ones that can.
	var n_on := items.filter(func(it: Dictionary) -> bool: return it.get("on", true)).size()
	var tabs: Array[Button] = []
	if pick and n_on > 0 and n_on < items.size():
		var tab_row := HBoxContainer.new()
		tab_row.add_theme_constant_override("separation", 8)
		vb.add_child(tab_row)
		for k in 2:
			var tb := UiKit.button((tr("All cards  ·  %d") % items.size()) if k == 0 else (tr("Can be chosen  ·  %d") % n_on), 17, false, true)
			tab_row.add_child(tb)
			tabs.append(tb)
	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.custom_minimum_size = Vector2(cols * 158.0 + 14.0, minf(rows * 240.0, vs.y - 230.0))
	vb.add_child(sc)
	var grid := GridContainer.new()
	grid.columns = cols
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	sc.add_child(grid)
	var off_cells: Array[Control] = []
	for i in items.size():
		var it: Dictionary = items[i]
		var on: bool = it.get("on", true)
		var cell := VBoxContainer.new()
		cell.add_theme_constant_override("separation", 0)
		grid.add_child(cell)
		if not on:
			off_cells.append(cell)
		var tb := TextureButton.new()
		tb.texture_normal = it.tex
		tb.ignore_texture_size = true
		tb.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
		tb.custom_minimum_size = Vector2(150, 210)
		tb.focus_mode = Control.FOCUS_NONE
		tb.modulate = Color.WHITE if on else Color(0.36, 0.36, 0.4)
		_slots.append(tb)
		var tex: Texture2D = it.tex
		var note: String = it.get("note", "")
		var foil: String = it.get("foil", "")
		_foil_on(tb, tex, foil)
		tb.mouse_entered.connect(func() -> void: show_preview(tex, -1, 0, note, Rect2(), foil))
		if pick and on:
			var frame := Panel.new()
			var fs := StyleBoxFlat.new()
			fs.bg_color = Color(PICK_FRAME.r, PICK_FRAME.g, PICK_FRAME.b, 0.16)
			fs.set_border_width_all(5)
			fs.border_color = PICK_FRAME
			fs.set_corner_radius_all(9)
			frame.add_theme_stylebox_override("panel", fs)
			frame.set_anchors_preset(Control.PRESET_FULL_RECT)
			frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
			frame.visible = false
			tb.add_child(frame)
			var num := _mk_label(frame, 30, Color(1.0, 0.95, 0.8))
			num.add_theme_color_override("font_outline_color", Color(0.1, 0.05, 0.0))
			num.add_theme_constant_override("outline_size", 8)
			# The number sits in the middle of a hexagon inside the card, at the middle of its
			# bottom edge, wherever the card's size puts that.
			var bd := TextureRect.new()
			bd.texture = pick_badge_tex(false)
			bd.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			bd.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			bd.mouse_filter = Control.MOUSE_FILTER_IGNORE
			bd.name = "badge"
			frame.add_child(bd)
			frame.move_child(bd, 0)
			for c: Control in [bd, num]:
				c.anchor_left = 0.5
				c.anchor_right = 0.5
				c.anchor_top = 1.0
				c.anchor_bottom = 1.0
				c.offset_left = -PICK_BADGE * 0.5
				c.offset_right = PICK_BADGE * 0.5
				c.offset_top = -PICK_INSET - PICK_BADGE
				c.offset_bottom = -PICK_INSET
			num.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			num.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			frame.set_meta("num", num)
			_pick_frames[i] = frame
			tb.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
			tb.pressed.connect(_toggle_pick.bind(i))
			# A double-click on the one card asked for settles the choice.
			tb.gui_input.connect(func(e: InputEvent) -> void:
				if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and Clicks.twice(e, i) and pick_need == 1:
					pick_sel = [i]
					_show_pick()
					tb.accept_event()
					confirm_pick()
			)
		cell.add_child(tb)
		var tag := _mk_label(cell, 16, Color(0.8, 0.85, 0.95))
		tag.text = it.get("tag", "")
		tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		tag.custom_minimum_size = Vector2(150, 22)
	if not tabs.is_empty():
		# The scroll area keeps the size of the whole pile, so the window does not
		# change size between the tabs. It opens on the whole pile.
		var show_all := func(all: bool) -> void:
			for cell: Control in off_cells:
				cell.visible = all
			tabs[0].button_pressed = all
			tabs[1].button_pressed = not all
			sc.scroll_vertical = 0
		tabs[0].pressed.connect(show_all.bind(true))
		tabs[1].pressed.connect(show_all.bind(false))
		show_all.call(true)
	_place_browser(left, sc)
	if pick:
		_set_shade(true)
		pick_changed.emit()


## Put the card window between the Log and Menu buttons above and the main button below
## it, which confirms a pick and must never be hidden: a window too tall for the space
## gives up height from its scrolling grid of cards.
func _place_browser(left: float, sc: ScrollContainer = null) -> void:
	const TOP := 76.0
	_fit_head()
	var vs := get_viewport().get_visible_rect().size
	var bottom := btn.position.y - 16.0
	var sz := browser.get_combined_minimum_size()
	if sc != null and sz.y > bottom - TOP:
		sc.custom_minimum_size.y = maxf(sc.custom_minimum_size.y - (sz.y - (bottom - TOP)), 240.0)
		sz = browser.get_combined_minimum_size()
	browser.position = Vector2(left, maxf(TOP, minf((vs.y - sz.y) * 0.5 - 30.0, bottom - sz.y)))


## A card window's title in the room its cards leave beside the button: a long one
## (French, Indonesian) is set smaller, and only if it still does not fit goes on to a
## second line, so it neither widens the window nor pushes the button out of it.
func _fit_head() -> void:
	var t := _browser_head
	if t == null or not is_instance_valid(t):
		return
	var head := t.get_parent() as HBoxContainer
	# The window is as wide as its cards; the title gets what the button leaves.
	var room := (head.get_parent() as Control).get_combined_minimum_size().x - head.get_combined_minimum_size().x
	var font := t.get_theme_font("font")
	var fs := 24
	while fs > 18 and font.get_string_size(t.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > room - 4.0:
		fs -= 1
	t.add_theme_font_size_override("font_size", fs)
	t.clip_text = false
	if font.get_string_size(t.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > room - 4.0:
		t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_wrap_at(t, room)
	t.custom_minimum_size.x = room


## Give a wrapping label its width before the window it is in is measured. A wrapped
## label reports the height of its text at the width it has now, and a new one has none:
## every word counted as a line of its own, the window measured far too tall, and
## _place_browser took that height from the cards (a search that found nothing showed
## one row of them, not two; so did any window whose title needed a second line).
func _wrap_at(l: Label, width: float) -> void:
	l.custom_minimum_size.x = width
	l.size = Vector2(width, 0.0)
	l.update_minimum_size()


## The arranging window's two rows: the cards to arrange, and under them a numbered slot
## for each place in the new order (1 = the new top card). A card is dragged from the
## row or from a slot to a slot (onto a filled slot: the two swap), or clicked: from the
## row it goes to the first empty slot, from a slot back to the row. The choice is ready
## once every slot holds a card; pick_sel then lists the items slot by slot.
func _arrange_window(vb: VBoxContainer, cols: int) -> void:
	var n := browser_items.size()
	_arr_src = []
	_arr_dst = []
	_arr_cards = []
	_arr_at = []
	_arr_at.resize(n)
	_arr_at.fill(-1)
	for k in 2:
		var cap := _mk_label(vb, 17, Color(1.0, 0.85, 0.55) if k == 1 else Color(0.8, 0.88, 1.0))
		cap.text = tr("Cards to arrange  ·  drag each one to a numbered slot, or click it") if k == 0 \
				else tr("New order  ·  slot 1 is the new top card")
		var box := PanelContainer.new()
		box.add_theme_stylebox_override("panel", UiKit.flat(Color(1.0, 0.7, 0.2, 0.07) if k == 1 else Color(0.5, 0.7, 1.0, 0.06), Color(0, 0, 0, 0), 10, 0, 8))
		vb.add_child(box)
		var grid := GridContainer.new()
		grid.columns = mini(cols, n)
		grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		grid.add_theme_constant_override("h_separation", 8)
		grid.add_theme_constant_override("v_separation", 8)
		box.add_child(grid)
		for i in n:
			var cell := Control.new()
			cell.custom_minimum_size = Vector2(150, 210)
			cell.mouse_filter = Control.MOUSE_FILTER_IGNORE
			grid.add_child(cell)
			if k == 0:
				_arr_src.append(cell)
				continue
			# An empty slot: a dashed-looking amber frame with its number.
			var frame := Panel.new()
			frame.add_theme_stylebox_override("panel", UiKit.flat(Color(1.0, 0.7, 0.2, 0.06), Color(1.0, 0.72, 0.25, 0.55), 10, 2, 0))
			frame.set_anchors_preset(Control.PRESET_FULL_RECT)
			frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
			cell.add_child(frame)
			var big := _mk_label(cell, 64, Color(1.0, 0.82, 0.45, 0.55))
			big.text = str(i + 1)
			big.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			big.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			big.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			if i == 0:
				var top := _mk_label(cell, 16, Color(1.0, 0.85, 0.55, 0.8))
				top.text = tr("Top")
				top.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
				top.position.y = 210.0 - 34.0
				top.size.x = 150.0
				top.position.x = 0.0
				top.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			# The number stays on a card put in the slot, small in its corner.
			var badge := _mk_label(cell, 30, Color(1.0, 0.95, 0.8))
			badge.text = str(i + 1)
			badge.position = Vector2(10, 4)
			badge.add_theme_color_override("font_outline_color", Color(0.1, 0.05, 0.0))
			badge.add_theme_constant_override("outline_size", 8)
			badge.visible = false
			badge.z_index = 1
			cell.set_meta("badge", badge)
			_arr_dst.append(cell)
	for i in n:
		var it: Dictionary = browser_items[i]
		var card := TextureRect.new()
		card.texture = it.tex
		card.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		card.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		card.size = Vector2(150, 210)
		card.pivot_offset = card.size * 0.5
		card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		var tex: Texture2D = it.tex
		var foil: String = it.get("foil", "")
		_foil_on(card, tex, foil)
		card.mouse_entered.connect(func() -> void:
			if _arr_drag < 0:
				show_preview(tex, -1, 0, "", Rect2(), foil))
		card.gui_input.connect(_arr_card_input.bind(i))
		_arr_src[i].add_child(card)
		_arr_cards.append(card)
		_slots.append(card)


## A press on card `i` of the arranging window takes hold of it.
func _arr_card_input(event: InputEvent, i: int) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and _arr_drag < 0:
		_arr_drag = i
		_arr_press = event.global_position
		_arr_grab = event.global_position - _arr_cards[i].global_position
		_arr_moved = false
		_arr_cards[i].accept_event()


## The mouse while a card of the arranging window is held: past a few pixels it is a
## drag (the card follows the mouse over everything); letting go drops it on the slot
## under it, or (barely moved) counts as a click.
func _arr_mouse(event: InputEventMouse) -> void:
	var i := _arr_drag
	var card := _arr_cards[i]
	if event is InputEventMouseMotion:
		if not _arr_moved and event.global_position.distance_to(_arr_press) > 6.0:
			_arr_moved = true
			show_preview(null)
			card.reparent(root)
			card.z_index = 20
			UiKit.tween(card, "scale", Vector2.ONE * 1.06, 0.1)
			Sfx.play("card_lift")
		if _arr_moved:
			card.global_position = event.global_position - _arr_grab
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton and not event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_arr_drag = -1
		var was := _arr_at.find(i)
		if not _arr_moved:
			# A click: from the row to the first empty slot, from a slot back to the row.
			if was >= 0:
				_arr_at[was] = -1
				Sfx.play("order_return")
			else:
				var free := _arr_at.find(-1)
				if free >= 0:
					_arr_at[free] = i
					Sfx.play("order_place")
		else:
			card.z_index = 0
			UiKit.tween(card, "scale", Vector2.ONE, 0.12)
			var mid := card.get_global_rect().get_center()
			var to := -1
			for k in _arr_dst.size():
				if _arr_dst[k].get_global_rect().grow(4.0).has_point(event.global_position) or _arr_dst[k].get_global_rect().has_point(mid):
					to = k
					break
			if to >= 0:
				var other := _arr_at[to]
				if was >= 0:
					_arr_at[was] = other if other != i else -1
				_arr_at[to] = i
				Sfx.play("order_place")
			elif was >= 0:
				# Dropped away from the slots: back to the row.
				_arr_at[was] = -1
				Sfx.play("order_return")
		get_viewport().set_input_as_handled()
		_arr_sync()


## The order made so far as pick_sel: every slot's item, once all are filled (ready),
## else the filled ones (not ready).
func _arr_sync() -> void:
	pick_sel = _arr_at.filter(func(k: int) -> bool: return k >= 0)
	_show_pick()


## Every card of the arranging window glides to where it belongs now: its slot, or its
## own place in the row.
func _arr_lay() -> void:
	for k in _arr_dst.size():
		(_arr_dst[k].get_meta("badge") as Label).visible = _arr_at[k] >= 0
	for i in _arr_cards.size():
		var card := _arr_cards[i]
		if i == _arr_drag:
			continue
		var k := _arr_at.find(i)
		var cell: Control = _arr_dst[k] if k >= 0 else _arr_src[i]
		if card.get_parent() != cell:
			card.reparent(cell)
			cell.move_child(card, cell.get_child_count() - 1)
		if k >= 0:
			var badge: Label = cell.get_meta("badge")
			cell.move_child(badge, cell.get_child_count() - 1)
		if card.position.distance_to(Vector2.ZERO) > 0.5:
			UiKit.tween(card, "position", Vector2.ZERO, ARR_GLIDE, Tween.TRANS_CUBIC)


## The arranging window closes: let go of everything it held.
func _arr_end() -> void:
	if _arr_drag >= 0 and _arr_drag < _arr_cards.size() and is_instance_valid(_arr_cards[_arr_drag]):
		_arr_cards[_arr_drag].queue_free()
	_arr_drag = -1
	_arr_src = []
	_arr_dst = []
	_arr_at = []
	_arr_cards = []


## The card picker shows cards that fly in from the table (the hand, the top of a
## deck): its places for them stay empty until each card lands (show_slot). With
## `refly`, putting the window away gives the cards back and they fly in again after.
func hold_for_hand(refly := true) -> void:
	pick_hand = true
	pick_refly = refly
	for tb: Control in _slots:
		tb.self_modulate.a = 0.0
	# The window comes up as the cards set off, its places for them empty; the cards
	# fly in over it (FlyLayer).
	browser.modulate.a = 0.0
	browser.create_tween().tween_property(browser, "modulate:a", 1.0, 0.15)


## Card `i` has landed in its place in the picker: the window's own picture of it takes
## over from the flying card.
func show_slot(i: int) -> void:
	if i < _slots.size() and is_instance_valid(_slots[i]):
		_slots[i].self_modulate.a = 1.0


## Where each card of the card picker is on screen, by item; an empty Rect2 for one
## not shown (on a tab that leaves it out).
func pick_slots() -> Array[Rect2]:
	var out: Array[Rect2] = []
	for tb: Control in _slots:
		out.append(tb.get_global_rect() if is_instance_valid(tb) and tb.is_visible_in_tree() else Rect2())
	return out


func hide_cards() -> void:
	if browser != null:
		pick_hand = false
		_slots = []
		if browser_pick:
			_tuck_reset()
			_arr_end()
			_set_shade(false)
		browser.queue_free()
		browser = null
		browser_items = []
		show_preview(null)
		if _stash != null:
			browser = _stash
			browser_items = _stash_items
			browser_pick = true
			pick_hand = _stash_hand[0]
			_slots = _stash_hand[1]
			_stash = null
			_stash_items = []


## The text and button of the Prize window (its frame is drawn in 3D behind the cards).
## `top`..`head` is the frame's title strip on screen and `foot`..`bottom` its button
## strip; everything is sized from those so it fits the frame at any window size.
## `spots` are the places on screen of the numbers under the frame's spots, the first
## Sigil's first. `note`, if any, goes under the heading in place of the count.
func show_prize_ui(heading: String, note: String, need: int, top: float, head: float, foot: float, bottom: float, spots: Array = []) -> void:
	hide_prize_ui()
	_prize_note = note
	var vs := get_viewport().get_visible_rect().size
	prize_ui = Control.new()
	prize_ui.set_anchors_preset(Control.PRESET_FULL_RECT)
	prize_ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(prize_ui)
	var gold := Color(1.0, 0.86, 0.5)
	var h := head - top
	var title := _mk_label(prize_ui, int(h * 0.36), gold)
	title.text = heading
	title.position = Vector2(0, top + h * 0.14)
	title.size = Vector2(vs.x, h * 0.5)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	prize_sub = _mk_label(prize_ui, int(h * 0.19), Color(0.78, 0.84, 0.96))
	prize_sub.position = Vector2(0, top + h * 0.64)
	prize_sub.size = Vector2(vs.x, h * 0.28)
	prize_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prize_sub.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	for i in spots.size():
		var num := _mk_label(prize_ui, int(h * 0.3), Color(gold, 0.8))
		num.text = str(i + 1)
		num.size = Vector2(h * 1.2, h * 0.44)
		num.position = (spots[i] as Vector2) - num.size * 0.5
		num.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		num.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var bh := (bottom - foot) * 0.56
	prize_btn = UiKit.button(tr("Confirm"), int(bh * 0.46), true)
	prize_btn.custom_minimum_size = Vector2.ZERO
	prize_btn.size = Vector2(bh * 4.6, bh)
	prize_btn.position = Vector2((vs.x - bh * 4.6) * 0.5, (foot + bottom) * 0.5 - bh * 0.5)
	prize_btn.pressed.connect(func() -> void: prize_pressed.emit())
	prize_ui.add_child(prize_btn)
	prize_ui.modulate.a = 0.0
	create_tween().tween_property(prize_ui, "modulate:a", 1.0, 0.25)
	set_prize_count(0, need)


## Update the Prize window: the button only lights up once `need` cards are chosen.
func set_prize_count(chosen: int, need: int) -> void:
	if prize_ui == null:
		return
	prize_sub.text = _prize_note if _prize_note != "" else tr("%d of %d chosen") % [chosen, need]
	if chosen == need and prize_btn.disabled:
		Sfx.play("sigil_ready")
	UiKit.enable(prize_btn, chosen == need)


## A Sigil in the Prize window has been turned over to be looked at: nothing is left to
## choose, and the button closes the window. The hover preview of that Sigil is drawn
## over the window.
func prize_looking() -> void:
	if prize_ui == null:
		return
	prize_sub.visible = false
	prize_btn.text = tr("Close")
	_preview_show.z_index = 1


func hide_prize_ui() -> void:
	if prize_ui != null:
		_preview_show.z_index = 0
		prize_ui.queue_free()
		prize_ui = null
		prize_sub = null
		prize_btn = null
