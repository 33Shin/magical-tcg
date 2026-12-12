class_name OnlineScreen
extends CanvasLayer
## The Online Multiplayer screen, reached from the title screen: the deck to bring, and
## the two ways into a game against another person. One player hosts, on a battleground
## of their choosing; the other joins at the host's address.
##
## It is painted (art/ui/online, made in ChatGPT; the sheets they were cut from with
## tools/slice_ui.py are in art/sheets/ui_online, kept out of git): three adventurers' guild cards
## (card_deck.png, card_host.png, card_join.png) pinned on the guild hall's quest board
## (board.jpg). The cards' words are the game's own; the address field, the frames and
## the divider are pictures too, and the buttons and the drop-down are the settings
## page's (art/ui/settings).
##
## In the top right corner is the player's avatar, the one the opponent will see: a
## click on it opens the window to choose another (AvatarPicker).

## "host", "join", "decks" (open the deck viewer to choose the active deck) or "back".
## `deck` is the chosen deck's id and `addr` the address typed in for "join". The
## battleground to host on is read from `ground_id`.
signal chosen(action: String, deck: String, addr: String)

const ART := "online/"
## Everything is placed on a stage of this size in the middle of the screen; board.jpg
## is 16:9 like it.
const STAGE := Vector2(1600, 900)
## A guild card, and where the first one is pinned; the others follow along the board.
const CARD := Vector2(411, 650)
const CARD_AT := Vector2(133, 140)
const CARD_GAP := 50.0
## Inside a card: the words go between the navy header and the gold divider near the
## foot (card_*.png has them at 27% and 82% of its height).
const BODY := Rect2(34, 230, 343, 300)
const INK := Color(0.12, 0.14, 0.27)
const INK_SOFT := Color(0.33, 0.3, 0.28)
const BRONZE := Color(0.5, 0.32, 0.08)
const CREAM := Color(0.98, 0.94, 0.84)
const HEAD_GOLD := Color(0.95, 0.8, 0.46)
## What a card says in its header corners and at its foot: [rank, guild number, issue].
const STAMPS := [["III", "0472", "AG-0472-DECK"], ["II", "0473", "AG-0473-HOST"], ["II", "0474", "AG-0474-JOIN"]]

## Card name -> baked face texture, from the game.
var faces := {}
## The battleground to host on ("" = a random one, "?" = the one chosen last time).
var ground_id := "?"

var deck := {}
var _root: Control
var _art_box: TextureRect
var _kind_lbl: Label
var _cards_row: HBoxContainer
var _addr: LineEdit
var _preview: TextureRect
var _legal: Array = []
var _deck_btn: Button
## The avatar button in the header: its portrait and the avatar's name.
var _avatar_box: ColorRect
var _avatar_name: Label
var _picker: AvatarPicker
## Open with the avatar window up (`--show=avatars`, to look at it).
var show_avatars := false
## Where the avatar button lies on the stage: between the board's crest and the banner.
const AVATAR_AT := Rect2(1026, 20, 296, 80)


func _ready() -> void:
	layer = 5
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_root)
	var board := TextureRect.new()
	board.texture = UiKit.tex(ART + "board")
	board.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	board.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	board.set_anchors_preset(Control.PRESET_FULL_RECT)
	board.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(board)
	var st := Control.new()
	st.set_anchors_preset(Control.PRESET_CENTER)
	st.offset_left = -STAGE.x * 0.5
	st.offset_right = STAGE.x * 0.5
	st.offset_top = -STAGE.y * 0.5
	st.offset_bottom = STAGE.y * 0.5
	st.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(st)

	# Back in the top left corner, the screen's name beside it.
	var back := UiKit.painted_back(func() -> void: chosen.emit("back", "", ""), tr("Back to the title screen"))
	back.position = Vector2(30, 24)
	st.add_child(back)
	var title := UiKit.label(st, tr("Online Multiplayer"), 44, UiKit.GOLD)
	title.position = Vector2(200, 18)
	title.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.75))
	title.add_theme_constant_override("shadow_offset_y", 3)

	_build_avatar(st)

	# The deck to bring: the active one is shown, and a click on it opens the deck viewer
	# to choose another.
	_legal = Decks.all().filter(func(d: Dictionary) -> bool: return Decks.legal(d))
	var mine := _card(st, 0, "card_deck", tr("Your deck"))
	_deck_btn = UiKit.plate_button("", "settings/button", "", Vector2(300, 52), 22, CREAM, CREAM)
	_deck_btn.tooltip_text = tr("Choose another deck")
	_deck_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_deck_btn.pressed.connect(_open_decks)
	mine.add_child(_deck_btn)
	var art_btn := Button.new()
	UiKit.sound(art_btn)
	art_btn.focus_mode = Control.FOCUS_NONE
	art_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	art_btn.tooltip_text = tr("Choose another deck")
	art_btn.custom_minimum_size = Vector2(BODY.size.x, 100)
	for s: String in ["normal", "hover", "pressed", "hover_pressed", "focus", "disabled"]:
		art_btn.add_theme_stylebox_override(s, StyleBoxEmpty.new())
	art_btn.pressed.connect(_open_decks)
	mine.add_child(art_btn)
	var clip := Control.new()
	clip.clip_contents = true
	clip.position = Vector2(6, 6)
	clip.size = art_btn.custom_minimum_size - Vector2(12, 12)
	clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	art_btn.add_child(clip)
	_art_box = TextureRect.new()
	_art_box.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_art_box.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_art_box.size = clip.size
	_art_box.pivot_offset = clip.size * 0.5
	_art_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip.add_child(_art_box)
	UiKit.picture(art_btn, ART + "art_frame", Vector2.ZERO, art_btn.custom_minimum_size)
	art_btn.mouse_entered.connect(func() -> void: UiKit.tween(art_btn, "modulate", Color(1.12, 1.1, 1.04), 0.12))
	art_btn.mouse_exited.connect(func() -> void: UiKit.tween(art_btn, "modulate", Color.WHITE, 0.2))
	_kind_lbl = _words(mine, "", 15, INK_SOFT)
	_kind_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_cards_row = HBoxContainer.new()
	_cards_row.add_theme_constant_override("separation", 14)
	_cards_row.alignment = BoxContainer.ALIGNMENT_CENTER
	mine.add_child(_cards_row)

	# Host.
	var host := _card(st, 1, "card_host", tr("Host a game"))
	_words(host, tr("Open a game on this computer and wait for your friend to join it."), 15, INK_SOFT)
	var where: Array = Net.local_addresses()
	var told := tr("This computer has no network address yet.") if where.is_empty() else tr("On your network, your friend joins at %s") % tr("  or  ").join(where)
	_words(host, told, 16, INK, true)
	_words(host, tr("Over the internet they need your public address, and your router must send UDP port %d to this computer.") % Net.PORT, 13, INK_SOFT)
	_spring(host)
	_words(host, tr("Battleground"), 16, BRONZE, true)
	if ground_id == "?":
		ground_id = FileAccess.get_file_as_string(DeckSelect.LAST_GROUND).strip_edges() if FileAccess.file_exists(DeckSelect.LAST_GROUND) else ""
	var ground_pick := UiKit.painted_picker(BODY.size.x)
	ground_pick.add_item(tr("Random"))
	ground_pick.set_item_metadata(0, "")
	for g: String in Ground.ids():
		ground_pick.add_item(Ground.title(g))
		ground_pick.set_item_metadata(ground_pick.item_count - 1, g)
		if g == ground_id:
			ground_pick.select(ground_pick.item_count - 1)
	if ground_pick.selected <= 0:
		ground_id = ""
	ground_pick.item_selected.connect(func(i: int) -> void: ground_id = ground_pick.get_item_metadata(i))
	host.add_child(ground_pick)
	var host_btn := _main_button(tr("Host"))
	host_btn.set_meta("cue", "online_host")
	host_btn.pressed.connect(func() -> void: _go("host"))
	host.add_child(host_btn)

	# Join.
	var join := _card(st, 2, "card_join", tr("Join a game"))
	_words(join, tr("Join the game your friend is hosting. The host chooses the battleground."), 15, INK_SOFT)
	_words(join, tr("Ask the host for the address their game shows, such as 192.168.1.20, and type it below."), 16, INK, true)
	_spring(join)
	_words(join, tr("Host's address"), 16, BRONZE, true)
	_addr = LineEdit.new()
	_addr.placeholder_text = "192.168.1.20"
	_addr.custom_minimum_size = Vector2(BODY.size.x, 46)
	_addr.add_theme_font_override("font", CardFace.title_font())
	_addr.add_theme_font_size_override("font_size", 19)
	_addr.add_theme_color_override("font_color", INK)
	_addr.add_theme_color_override("caret_color", INK)
	_addr.add_theme_color_override("font_placeholder_color", Color(INK_SOFT, 0.55))
	_addr.add_theme_color_override("selection_color", Color(0.93, 0.76, 0.38, 0.5))
	var field := StyleBoxTexture.new()
	field.texture = UiKit.tex(ART + "field", 700)
	field.content_margin_left = 16
	field.content_margin_right = 16
	var lit: StyleBoxTexture = field.duplicate()
	lit.modulate_color = Color(1.08, 1.04, 0.9)
	_addr.add_theme_stylebox_override("normal", field)
	_addr.add_theme_stylebox_override("focus", lit)
	if FileAccess.file_exists(DeckSelect.LAST_HOST):
		_addr.text = FileAccess.get_file_as_string(DeckSelect.LAST_HOST).strip_edges()
	_addr.text_changed.connect(func(_t: String) -> void: Sfx.play("ui_type"))
	_addr.text_submitted.connect(func(_t: String) -> void: _go("join"))
	join.add_child(_addr)
	var join_btn := _main_button(tr("Join"))
	join_btn.set_meta("cue", "online_join")
	join_btn.pressed.connect(func() -> void: _go("join"))
	join.add_child(join_btn)

	_preview = UiKit.make_preview(_root)

	if _legal.is_empty():
		for b: Button in [host_btn, join_btn]:
			b.disabled = true
			b.modulate = Color(1, 1, 1, 0.5)
			b.mouse_default_cursor_shape = Control.CURSOR_ARROW
		_deck_btn.text = tr("Choose a deck")
		_kind_lbl.text = tr("You have no deck that can be played yet.")
	else:
		# The active deck, set in the deck viewer; with none that can be played, the first
		# deck becomes the active one.
		var active: Dictionary = _legal[0]
		var want := DeckSelect.active_id()
		for d: Dictionary in _legal:
			if d.id == want:
				active = d
		if active.id != want:
			DeckSelect.set_active(active.id)
		_select(active)
	if show_avatars:
		_open_avatars()


## The avatar button: a navy plate with the player's portrait, "Your avatar" and the
## avatar's name. A click opens the window to choose another.
func _build_avatar(st: Control) -> void:
	var b := UiKit.plate_button("", "settings/button", "", AVATAR_AT.size, 20, CREAM, CREAM)
	b.position = AVATAR_AT.position
	b.tooltip_text = tr("Choose your avatar")
	b.pressed.connect(_open_avatars)
	st.add_child(b)
	var face := 62.0
	var hold := Control.new()
	hold.position = Vector2(12, (AVATAR_AT.size.y - face) * 0.5)
	hold.size = Vector2(face, face)
	hold.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(hold)
	_avatar_box = UiKit.box({"radius": 9.0, "rim": Color(0.95, 0.8, 0.46), "rim_w": 2.0, "top": UiKit.NAVY, "bottom": UiKit.NAVY})
	UiKit.fill(hold, _avatar_box)
	var x := 12.0 + face + 14.0
	var w := AVATAR_AT.size.x - x - 16.0
	var word := UiKit.label(b, tr("Your avatar"), 13, HEAD_GOLD)
	word.position = Vector2(x, 13)
	word.size = Vector2(w, 18)
	_avatar_name = UiKit.label(b, "", 20, CREAM)
	_avatar_name.position = Vector2(x, 31)
	_avatar_name.size = Vector2(w, 34)
	_avatar_name.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_avatar_name.clip_text = true
	_avatar_name.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_show_avatar()
	UiKit.appear(b, 0.1, 0.3)


func _show_avatar() -> void:
	var id := Avatars.chosen()
	UiKit.paint(_avatar_box, {"tex": Avatars.texture(id, true)})
	_avatar_name.text = Avatars.title(id)
	UiKit.fit(_avatar_name, 20, 13, _avatar_name.size.x)


## The window to choose an avatar, over this screen. The choice is kept at once.
func _open_avatars() -> void:
	if _picker != null:
		return
	_picker = AvatarPicker.new()
	_root.add_child(_picker)
	var id: String = await _picker.done
	_picker.queue_free()
	_picker = null
	if id != "" and Avatars.choose(id):
		Sfx.play("ui_select")
		_show_avatar()
		UiKit.pop(_avatar_box.get_parent() as Control, 1.12, 0.3)


## Guild card `i`: its picture, the stamps in its header and at its foot, its title, and
## the column its contents go in (returned).
func _card(parent: Control, i: int, pic: String, title: String) -> VBoxContainer:
	var c := Control.new()
	c.position = CARD_AT + Vector2(i * (CARD.x + CARD_GAP), 0)
	c.size = CARD
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(c)
	UiKit.picture(c, ART + pic, Vector2.ZERO, CARD)
	var stamp: Array = STAMPS[i]
	_stamp(c, tr("RANK"), stamp[0], Vector2(26, 82))
	_stamp(c, tr("GUILD No."), stamp[1], Vector2(CARD.x - 26 - 84, 82))
	var t := UiKit.label(c, title, 31, INK)
	t.position = Vector2(BODY.position.x, 182)
	t.size = Vector2(BODY.size.x, 42)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var guild := UiKit.label(c, tr("AETHERFALL  ADVENTURERS'  GUILD"), 12, BRONZE)
	guild.position = Vector2(0, 552)
	guild.size = Vector2(CARD.x, 18)
	guild.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var issue := UiKit.label(c, tr("ISSUE No. %s") % stamp[2], 11, Color(BRONZE, 0.8))
	issue.position = Vector2(0, 572)
	issue.size = Vector2(CARD.x, 16)
	issue.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var vb := VBoxContainer.new()
	vb.position = BODY.position
	vb.size = BODY.size
	vb.add_theme_constant_override("separation", 7)
	c.add_child(vb)
	# The cards are pinned one after another.
	UiKit.rise(c, 0.08 * i, 26.0, 0.4)
	UiKit.appear(c, 0.08 * i, 0.3)
	return vb


## A stamp in a header corner: a small word over a larger one, in gold on the navy.
func _stamp(card: Control, word: String, value: String, at: Vector2) -> void:
	var w := UiKit.label(card, word, 11, Color(HEAD_GOLD, 0.8))
	w.position = at
	w.size = Vector2(84, 14)
	w.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var v := UiKit.label(card, value, 20, HEAD_GOLD)
	v.position = at + Vector2(0, 14)
	v.size = Vector2(84, 24)
	v.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER


## A line of words on a card, wrapped to its width.
func _words(parent: Node, text: String, fsize: int, col: Color, title := false) -> Label:
	var l := UiKit.label(parent, text, fsize, col, title)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = BODY.size.x
	return l


## Host and Join: the gold plate.
func _main_button(text: String) -> Button:
	var b := UiKit.plate_button(text, "settings/button_gold", "", Vector2(BODY.size.x, 54), 27, Color(0.27, 0.13, 0.02), Color(0.27, 0.13, 0.02))
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	return b


func _spring(parent: Node) -> void:
	var c := Control.new()
	c.size_flags_vertical = Control.SIZE_EXPAND_FILL
	parent.add_child(c)


func _open_decks() -> void:
	chosen.emit("decks", deck.get("id", ""), "")


func _select(d: Dictionary) -> void:
	deck = d
	_deck_btn.text = d.name
	var font := _deck_btn.get_theme_font("font")
	var fsize := 22
	while fsize > 14 and font.get_string_size(d.name, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize).x > 260.0:
		fsize -= 1
	_deck_btn.add_theme_font_size_override("font_size", fsize)
	_art_box.texture = UiKit.art(Decks.cover(d))
	_art_box.scale = Vector2.ONE * 1.08
	UiKit.tween(_art_box, "scale", Vector2.ONE, 0.6)
	_kind_lbl.text = "%s  ·  %s" % [Decks.elem_text(d), tr("your deck") if d.user else tr("ready-made")]
	for c: Node in _cards_row.get_children():
		_cards_row.remove_child(c)
		c.queue_free()
	var size := Vector2(62, 87)
	for k: String in Decks.key_cards(d, 3):
		var hold := Control.new()
		hold.custom_minimum_size = size
		hold.mouse_filter = Control.MOUSE_FILTER_STOP
		var face := UiKit.icon(faces.get(k), 0)
		face.position = Vector2(3, 3)
		face.size = size - Vector2(6, 6)
		hold.add_child(face)
		UiKit.picture(hold, ART + "card_frame", Vector2.ZERO, size)
		var card := k
		hold.mouse_entered.connect(func() -> void: UiKit.show_preview(_preview, faces.get(card), hold))
		hold.mouse_exited.connect(func() -> void: _preview.visible = false)
		_cards_row.add_child(hold)
		UiKit.appear(hold, 0.05 * _cards_row.get_child_count(), 0.2)


func _go(action: String) -> void:
	if deck.is_empty():
		return
	var addr := _addr.text.strip_edges()
	if action == "join":
		if addr == "":
			Sfx.play("ui_error")
			_addr.grab_focus()
			return
		var hf := FileAccess.open(DeckSelect.LAST_HOST, FileAccess.WRITE)
		if hf != null:
			hf.store_string(addr)
	chosen.emit(action, deck.id, addr if action == "join" else "")


func _unhandled_key_input(event: InputEvent) -> void:
	# With the avatar window up, the menu key closes that (it sees to it itself).
	if Settings.pressed(event, "menu") and _picker == null:
		get_viewport().set_input_as_handled()
		chosen.emit("back", "", "")
