class_name DuelistPanel
extends Control
## One player's corner of the table during a duel: four small frames in a column, the
## width of one frame, held together by one frame around them all.
##     avatar   the player's portrait
##     name     what the player is called
##     cards    how many cards they hold, have left in the deck and have in the Ashes
##     time     how long they have left for the game
## The HUD keeps two: the opponent's in the top left corner, the player's own in the
## bottom left, both clear of the piles and the hands. While it is a player's turn their
## frames are rimmed in bright gold, the outer one is thicker, glows and breathes, two
## lights run round it, and their time runs.

## The width of every frame, which is also the height of the avatar's.
const W := 134.0
const NAME_H := 31.0
const CARDS_H := 67.0
const TIME_H := 41.0
## How large the icons are drawn: over each count, and beside the time.
const ICON := 34.0
const CLOCK := 31.0
## The sizes of the words: the name, the counts and the time.
const NAME_FS := 18
const COUNT_FS := 20
const TIME_FS := 23
## How far a line of figures is moved down to sit level with an icon beside it, as a
## share of the font's size: the title font's figures stand high in their line
## (measured on a screenshot: 2.5 px at size 19).
const FIG_DROP := 0.13
const GAP := 5.0
## How far the outer frame stands off the four inside it.
const FRAME := 7.0
## The whole panel, outer frame and all.
const SIZE := Vector2(W + FRAME * 2.0, W + NAME_H + CARDS_H + TIME_H + GAP * 3.0 + FRAME * 2.0)
## How far from the screen's edges it sits.
const MARGIN := 8.0
## Room around each frame for its soft shadow.
const PAD := 7.0
## And around the outer frame, for its shadow and the glow of the turn.
const BACK_PAD := 22.0
## With this many seconds left, the time turns red.
const HURRY := 60.0

const CREAM := Color(0.93, 0.89, 0.79)
const CREAM_LOW := Color(0.84, 0.78, 0.64)
const CREAM_INK := Color(0.11, 0.12, 0.2)
const GLASS := {"top": Color(0.14, 0.17, 0.29, 0.96), "bottom": Color(0.075, 0.095, 0.17, 0.96)}
const BACK := {"top": Color(0.06, 0.075, 0.14, 0.93), "bottom": Color(0.03, 0.04, 0.085, 0.95)}
const RIM := Color(0.86, 0.72, 0.42, 0.55)
const RIM_ON := Color(1.0, 0.86, 0.5, 1.0)
const SHADOW := Color(0.0, 0.0, 0.0, 0.42)
const BACK_SHADOW := Color(0.0, 0.0, 0.0, 0.5)
const GLOW_ON := Color(1.0, 0.72, 0.28, 0.55)

## The frame around the whole panel, and the four inside it.
var _back: ColorRect
var _boxes: Array[ColorRect] = []
var _avatar: ColorRect
var _name: Label
## hand, deck, ashes
var _counts: Array[Label] = []
var _shown: Array[int] = [-1, -1, -1]
var _time: Label
var _time_icon: TextureRect
var _time_text := ""
var _time_look := -1
var _on := false
## What the HUD hangs a tooltip on: the three counts (hand, deck, Ashes), then the time.
var tips: Array[Control] = []


func _init() -> void:
	size = SIZE
	custom_minimum_size = SIZE
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_back = UiKit.box({"pad": BACK_PAD, "radius": 16.0, "rim": RIM, "rim_w": 1.8, "glow": BACK_SHADOW, "glow_r": 9.0})
	UiKit.paint(_back, BACK)
	UiKit.fill(self, _back, BACK_PAD)
	var y := FRAME
	_avatar = _frame(y, W, {"top": UiKit.NAVY, "bottom": UiKit.NAVY, "rim_w": 2.4, "radius": 12.0})
	y += W + GAP

	var plate := _frame(y, NAME_H, {"top": CREAM, "bottom": CREAM_LOW})
	_name = UiKit.label(plate.get_parent(), "", NAME_FS, CREAM_INK)
	_name.set_anchors_preset(Control.PRESET_FULL_RECT)
	_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_name.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_name.clip_text = true
	_name.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	y += NAME_H + GAP

	# The counts: three columns, each a large icon with its number centred under it.
	var cards := _frame(y, CARDS_H, GLASS)
	var side := 6.0
	var cw := (W - side * 2.0) / 3.0
	var fs := COUNT_FS
	var names := ["icon_hand", "icon_deck", "icon_ashes"]
	for i in 3:
		var cell := Control.new()
		cell.position = Vector2(side + cw * i, 0)
		cell.size = Vector2(cw, CARDS_H)
		cell.mouse_filter = Control.MOUSE_FILTER_PASS
		cards.get_parent().add_child(cell)
		var ic := UiKit.icon(UiKit.tex(names[i]), ICON)
		ic.position = Vector2(roundf((cw - ICON) * 0.5), 6)
		ic.size = Vector2(ICON, ICON)
		ic.modulate = UiKit.GOLD
		cell.add_child(ic)
		var n := UiKit.label(cell, "0", fs, UiKit.INK)
		n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		n.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		# As much room under the figures as over the icon.
		n.position = Vector2(0, 39)
		n.size = Vector2(cw, 24)
		_counts.append(n)
		tips.append(cell)
	y += CARDS_H + GAP

	# The time: the clock and the figures side by side, centred together and level.
	var clock := _frame(y, TIME_H, GLASS)
	var face := clock.get_parent() as Control
	face.mouse_filter = Control.MOUSE_FILTER_PASS
	var tfs := TIME_FS
	# Every time is laid out as wide as the widest, so it does not shuffle as it counts.
	var tw := ceilf(CardFace.title_font().get_string_size("00:00", HORIZONTAL_ALIGNMENT_LEFT, -1, tfs).x) + 2.0
	var gap := 6.0
	var x0 := roundf((W - CLOCK - gap - tw) * 0.5)
	_time_icon = UiKit.icon(UiKit.tex("icon_clock"), CLOCK)
	_time_icon.position = Vector2(x0, (TIME_H - CLOCK) * 0.5)
	_time_icon.size = Vector2(CLOCK, CLOCK)
	face.add_child(_time_icon)
	_time = UiKit.label(face, "", tfs, UiKit.DIM)
	_time.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_time.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_time.position = Vector2(x0 + CLOCK + gap, roundf(tfs * FIG_DROP))
	_time.size = Vector2(tw, TIME_H)
	set_time(-1.0, false)
	tips.append(face)


## One frame of the column, `h` tall at `y`: returns its box, which lies in a holder of
## the frame's own size (what goes in the frame is added to the holder).
func _frame(y: float, h: float, look: Dictionary) -> ColorRect:
	var holder := Control.new()
	holder.position = Vector2(FRAME, y)
	holder.size = Vector2(W, h)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(holder)
	var all := {"pad": PAD, "radius": 10.0, "rim": RIM, "rim_w": 1.8, "glow": SHADOW, "glow_r": 5.0}
	all.merge(look, true)
	var b := UiKit.box(all)
	UiKit.fill(holder, b, PAD)
	_boxes.append(b)
	return b


## Who this is: their avatar (an id from Avatars) and the name shown under it.
func set_player(avatar: String, player: String) -> void:
	UiKit.paint(_avatar, {"tex": Avatars.texture(avatar, true)})
	_name.text = player
	UiKit.fit(_name, NAME_FS, 12, W - 14.0)


## How many cards they hold, have left in the deck and have in the Ashes. A number that
## changed shows gold for a moment.
func set_counts(hand: int, deck: int, ashes: int) -> void:
	var now: Array[int] = [hand, deck, ashes]
	for i in 3:
		if now[i] == _shown[i]:
			continue
		var first := _shown[i] < 0
		_shown[i] = now[i]
		var l := _counts[i]
		l.text = str(now[i])
		if not first and is_inside_tree():
			l.modulate = Color(1.6, 1.3, 0.7)
			UiKit.tween(l, "modulate", Color.WHITE, 0.5)


## Whether it is their turn: the frames are rimmed in bright gold, and the outer one
## grows thicker, glows and breathes while two lights run round it ("chase" in the
## box's shader). Nothing moves from its place.
func set_turn(on: bool) -> void:
	if on == _on:
		return
	_on = on
	for b: ColorRect in _boxes + [_back]:
		UiKit.glide(b, {"rim": RIM_ON if on else RIM}, 0.25)
	UiKit.glide(_back, {"glow": GLOW_ON if on else BACK_SHADOW, "glow_r": 12.0 if on else 9.0, "rim_w": 3.2 if on else 1.8, "chase": 1.0 if on else 0.0}, 0.35)


## The time they have left for the game, in seconds (below zero: no time is kept). It
## is bright while it `runs`, and red for the last minute.
func set_time(left: float, runs: bool) -> void:
	var text := "–:––"
	if left >= 0.0:
		var s := ceili(left)
		text = "%d:%02d" % [s / 60, s % 60]
	if text != _time_text:
		_time_text = text
		_time.text = text
	var look := 0 if not runs or left < 0.0 else (2 if left <= HURRY else 1)
	if look != _time_look:
		_time_look = look
		var col: Color = [UiKit.DIM, UiKit.INK, UiKit.BAD][look]
		_time.add_theme_color_override("font_color", col)
		_time_icon.modulate = [UiKit.DIM, UiKit.GOLD, UiKit.BAD][look]
