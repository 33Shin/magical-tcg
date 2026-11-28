class_name DeckSelect
extends CanvasLayer
## The screen before a battle: pick the deck you play, the one you face and the
## battleground. Decks are
## shown as tiles; the panel on the right describes the one chosen. Building and
## changing decks happens on the deck editor (DeckScreen), reached from here.

## A button was pressed: `action` is "battle", "edit", or "host" / "join" for a game
## against another person. `mine` is the chosen deck's id; `foe` the opponent's, "" for
## a random one. For "host" and "join" it is the address typed in instead.
signal chosen(action: String, mine: String, foe: String)

const LAST_FILE := "user://last_deck.txt"
const LAST_GROUND := "user://last_ground.txt"
const LAST_HOST := "user://last_host.txt"
const GOLD := Color(1.0, 0.85, 0.5)
const INK := Color(0.85, 0.88, 0.95)
const DIM := Color(0.6, 0.64, 0.72)
const BAD := Color(1.0, 0.5, 0.42)
const TILE := Vector2(330, 132)

## Card name -> baked face texture, from the game.
var faces := {}
## The deck to open on ("" = the one played last) and the opponent's deck.
var start_id := ""
var foe_id := ""
## The battleground to play on ("" = a random one). The game reads it back when a
## button is pressed. Asked for with "?", it starts on the one chosen last time.
var ground_id := "?"

var deck := {}
var tiles := {}
var tile_scroll: ScrollContainer
var tile_grid: GridContainer
var name_lbl: Label
var kind_lbl: Label
var about_lbl: Label
var cards_row: HBoxContainer
var stats_lbl: Label
var problems_lbl: Label
var foe_pick: OptionButton
var ground_pick: OptionButton
var back_pick: OptionButton
var back_view: TextureRect
var battle_btn: Button
var addr_edit: LineEdit
var host_btn: Button
var join_btn: Button


func _style(bg: Color, border: Color, radius := 10, width := 2, margin := 12) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.set_corner_radius_all(radius)
	sb.set_border_width_all(width)
	sb.border_color = border
	sb.set_content_margin_all(margin)
	return sb


func _label(parent: Node, text: String, fsize: int, col: Color, title := true) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", CardFace.title_font() if title else CardFace.text_font())
	l.add_theme_font_size_override("font_size", fsize)
	l.add_theme_color_override("font_color", col)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	return l


func _panel(parent: Node, width: float, grow: bool) -> VBoxContainer:
	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", _style(Color(0.05, 0.06, 0.09, 0.97), Color(0.2, 0.23, 0.31), 10, 2, 16))
	pc.custom_minimum_size.x = width
	if grow:
		pc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(pc)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	pc.add_child(vb)
	return vb


func _ready() -> void:
	layer = 5
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(root)
	var bg := ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.02, 0.025, 0.04, 0.9)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(bg)
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side: String in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 24)
	root.add_child(margin)
	var cols := HBoxContainer.new()
	cols.add_theme_constant_override("separation", 16)
	margin.add_child(cols)

	# The decks.
	var left := _panel(cols, 700, true)
	_label(left, "Choose your deck", 34, GOLD)
	tile_scroll = ScrollContainer.new()
	tile_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	tile_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left.add_child(tile_scroll)
	tile_grid = GridContainer.new()
	tile_grid.add_theme_constant_override("h_separation", 10)
	tile_grid.add_theme_constant_override("v_separation", 10)
	tile_scroll.add_child(tile_grid)
	tile_scroll.resized.connect(func() -> void:
		tile_grid.columns = maxi(int((tile_scroll.size.x - 12.0) / (TILE.x + 10.0)), 1)
	)

	# The chosen deck.
	var right := _panel(cols, 470, false)
	name_lbl = _label(right, "", 30, GOLD)
	name_lbl.clip_text = true
	kind_lbl = _label(right, "", 16, DIM)
	about_lbl = _label(right, "", 17, INK, false)
	about_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	cards_row = HBoxContainer.new()
	cards_row.add_theme_constant_override("separation", 8)
	cards_row.alignment = BoxContainer.ALIGNMENT_CENTER
	right.add_child(cards_row)
	stats_lbl = _label(right, "", 17, INK, false)
	stats_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	problems_lbl = _label(right, "", 16, BAD, false)
	problems_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var gap := Control.new()
	gap.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right.add_child(gap)
	_label(right, "Your opponent plays", 17, DIM)
	foe_pick = OptionButton.new()
	foe_pick.focus_mode = Control.FOCUS_NONE
	foe_pick.add_theme_font_override("font", CardFace.title_font())
	foe_pick.add_theme_font_size_override("font_size", 20)
	foe_pick.item_selected.connect(func(i: int) -> void: foe_id = foe_pick.get_item_metadata(i))
	right.add_child(foe_pick)
	_label(right, "Battleground", 17, DIM)
	ground_pick = OptionButton.new()
	ground_pick.focus_mode = Control.FOCUS_NONE
	ground_pick.add_theme_font_override("font", CardFace.title_font())
	ground_pick.add_theme_font_size_override("font_size", 20)
	ground_pick.item_selected.connect(func(i: int) -> void: ground_id = ground_pick.get_item_metadata(i))
	right.add_child(ground_pick)
	# The back of every card on the table, with a small picture of the one chosen.
	_label(right, "Card back", 17, DIM)
	var back_row := HBoxContainer.new()
	back_row.add_theme_constant_override("separation", 12)
	right.add_child(back_row)
	back_view = TextureRect.new()
	back_view.custom_minimum_size = Vector2(66, 92)
	back_view.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	back_view.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	back_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	back_row.add_child(back_view)
	back_pick = OptionButton.new()
	back_pick.focus_mode = Control.FOCUS_NONE
	back_pick.add_theme_font_override("font", CardFace.title_font())
	back_pick.add_theme_font_size_override("font_size", 20)
	back_pick.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	back_pick.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	back_row.add_child(back_pick)
	var back_now := Hud.card_back()
	for b: String in Card.back_ids():
		back_pick.add_item(Card.back_title(b))
		back_pick.set_item_metadata(back_pick.item_count - 1, b)
		if b == back_now:
			back_pick.select(back_pick.item_count - 1)
	back_view.texture = Card.load_back(back_pick.get_item_metadata(back_pick.selected))
	back_pick.item_selected.connect(func(i: int) -> void:
		Hud.set_card_back(back_pick.get_item_metadata(i))
		back_view.texture = Card.load_back(back_pick.get_item_metadata(i)))
	battle_btn = _big_button("Battle", 34, true)
	battle_btn.pressed.connect(func() -> void: _go("battle"))
	right.add_child(battle_btn)
	# A game against another person: one hosts, the other joins at the host's address.
	_label(right, "Play a friend online", 17, DIM)
	var online := HBoxContainer.new()
	online.add_theme_constant_override("separation", 8)
	right.add_child(online)
	host_btn = _big_button("Host", 22, false)
	host_btn.custom_minimum_size.x = 96
	host_btn.tooltip_text = "Open a game on this computer and wait for a friend to join it"
	host_btn.pressed.connect(func() -> void: _go("host"))
	online.add_child(host_btn)
	addr_edit = LineEdit.new()
	addr_edit.placeholder_text = "Host's address"
	addr_edit.tooltip_text = "The address the host's game shows, such as 192.168.1.20"
	addr_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	addr_edit.add_theme_font_override("font", CardFace.text_font())
	addr_edit.add_theme_font_size_override("font_size", 19)
	if FileAccess.file_exists(LAST_HOST):
		addr_edit.text = FileAccess.get_file_as_string(LAST_HOST).strip_edges()
	addr_edit.text_submitted.connect(func(_t: String) -> void: _go("join"))
	online.add_child(addr_edit)
	join_btn = _big_button("Join", 22, false)
	join_btn.custom_minimum_size.x = 96
	join_btn.tooltip_text = "Join the game hosted at this address"
	join_btn.pressed.connect(func() -> void: _go("join"))
	online.add_child(join_btn)
	var edit_btn := _big_button("Deck editor", 22, false)
	edit_btn.tooltip_text = "Look through this deck card by card, or build one of your own"
	edit_btn.pressed.connect(func() -> void: chosen.emit("edit", deck.id, foe_id))
	right.add_child(edit_btn)

	var all := Decks.all()
	for d: Dictionary in all:
		var t := _tile(d)
		tile_grid.add_child(t)
		tiles[d.id] = t
	foe_pick.add_item("A random deck")
	foe_pick.set_item_metadata(0, "")
	for d: Dictionary in all:
		if Decks.legal(d):
			foe_pick.add_item(d.name)
			foe_pick.set_item_metadata(foe_pick.item_count - 1, d.id)
			if d.id == foe_id:
				foe_pick.select(foe_pick.item_count - 1)
	if foe_pick.selected <= 0:
		foe_id = ""
	if ground_id == "?":
		ground_id = FileAccess.get_file_as_string(LAST_GROUND).strip_edges() if FileAccess.file_exists(LAST_GROUND) else ""
	ground_pick.add_item("Random")
	ground_pick.set_item_metadata(0, "")
	for g: String in Ground.ids():
		ground_pick.add_item(Ground.title(g))
		ground_pick.set_item_metadata(ground_pick.item_count - 1, g)
		if g == ground_id:
			ground_pick.select(ground_pick.item_count - 1)
	if ground_pick.selected <= 0:
		ground_id = ""
	if start_id == "" and FileAccess.file_exists(LAST_FILE):
		start_id = FileAccess.get_file_as_string(LAST_FILE).strip_edges()
	var start := Decks.find(start_id)
	_select(start if not start.is_empty() else all[0])


func _big_button(text: String, fsize: int, primary: bool) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size.y = 70 if primary else 48
	b.add_theme_font_override("font", CardFace.title_font())
	b.add_theme_font_size_override("font_size", fsize)
	b.add_theme_color_override("font_disabled_color", Color(0.42, 0.44, 0.5))
	var base := Color(0.85, 0.5, 0.08) if primary else Color(0.14, 0.16, 0.22)
	var edge := Color(1.0, 0.85, 0.5) if primary else Color(0.3, 0.33, 0.42)
	b.add_theme_stylebox_override("normal", _style(base, edge, 12, 3 if primary else 1, 8))
	b.add_theme_stylebox_override("hover", _style(base.lightened(0.15), Color(1.0, 0.95, 0.75), 12, 3 if primary else 1, 8))
	b.add_theme_stylebox_override("pressed", _style(base.darkened(0.2), edge, 12, 3 if primary else 1, 8))
	b.add_theme_stylebox_override("disabled", _style(Color(0.09, 0.1, 0.13), Color(0.2, 0.22, 0.27), 12, 1, 8))
	return b


## The elements of a deck in words: "Ember and Void".
func _elem_text(d: Dictionary) -> String:
	var names: Array = Decks.elems(d).map(func(e: String) -> String: return e.capitalize())
	return " and ".join(names) if names.size() <= 2 else ", ".join(names)


## Make a one-line label's text smaller, down to `least`, until it is no wider than `width`.
func _fit(l: Label, fsize: int, least: int, width: float) -> void:
	var font := l.get_theme_font("font")
	while fsize > least and font.get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize).x > width:
		fsize -= 1
	l.add_theme_font_size_override("font_size", fsize)


func _tile(d: Dictionary) -> Button:
	var el := Decks.elems(d)
	var col: Color = DB.ELEM[el[0]] if not el.is_empty() else Color(0.5, 0.5, 0.55)
	var col2: Color = DB.ELEM[el[1]] if el.size() > 1 else col
	var b := Button.new()
	b.toggle_mode = true
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = TILE
	b.clip_contents = true
	for st: String in ["normal", "hover", "pressed", "hover_pressed"]:
		var lit := st != "normal"
		var sb := _style(col.darkened(0.82 if st == "normal" else 0.7), col if lit else col.darkened(0.45), 12, 3 if st.contains("pressed") else 2, 0)
		sb.border_width_left = 10
		b.add_theme_stylebox_override(st, sb)
	# A second strip for the deck's other element.
	var strip := ColorRect.new()
	strip.color = col2
	strip.position = Vector2(10, 3)
	strip.size = Vector2(5, TILE.y - 6)
	strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	strip.visible = el.size() > 1
	b.add_child(strip)
	var vb := VBoxContainer.new()
	vb.position = Vector2(26, 10)
	vb.size = TILE - Vector2(38, 20)
	vb.add_theme_constant_override("separation", 2)
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(vb)
	var nm := _label(vb, d.name, 22, Color(0.98, 0.95, 0.88))
	nm.clip_text = true
	_fit(nm, 22, 15, vb.size.x)
	var legal := Decks.legal(d)
	var sub := _elem_text(d) + ("  ·  yours" if d.user else "")
	_label(vb, sub if legal else "Not finished  ·  %d / %d cards" % [Decks.count(d), Decks.SIZE], 15, col.lightened(0.4) if legal else BAD)
	var about := _label(vb, d.about, 14, DIM, false)
	about.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	about.max_lines_visible = 3
	about.size_flags_vertical = Control.SIZE_EXPAND_FILL
	about.clip_text = true
	var picked := d
	b.pressed.connect(func() -> void: _select(picked))
	return b


## The cards that show what a deck is about: its Primes and its highest evolutions.
func _key_cards(d: Dictionary, n: int) -> Array:
	var rows := Decks.rows(d).filter(func(r: Dictionary) -> bool: return r.card.type == "unit")
	rows.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var ka := int(a.card.stage) * 10 + (15 if int(a.card.get("prize", 1)) > 1 else 0) + int(a.n)
		var kb := int(b.card.stage) * 10 + (15 if int(b.card.get("prize", 1)) > 1 else 0) + int(b.n)
		return ka > kb
	)
	return rows.slice(0, n).map(func(r: Dictionary) -> String: return r.card.name)


func _select(d: Dictionary) -> void:
	deck = d
	for id: String in tiles:
		tiles[id].button_pressed = id == d.id
	name_lbl.text = d.name
	kind_lbl.text = "%s  ·  %s" % [_elem_text(d), "your deck" if d.user else "ready-made"]
	about_lbl.text = d.about
	about_lbl.visible = d.about != ""
	for c: Node in cards_row.get_children():
		cards_row.remove_child(c)
		c.queue_free()
	for k: String in _key_cards(d, 3):
		var tr := TextureRect.new()
		tr.texture = faces.get(k)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.custom_minimum_size = Vector2(136, 190)
		tr.tooltip_text = k
		cards_row.add_child(tr)
	var s := Decks.stats(d)
	var parts: Array = []
	for t: String in Decks.TYPE_ORDER:
		if s.types.has(t):
			parts.append("%s %d" % [Decks.TYPE_TITLE[t], s.types[t]])
	stats_lbl.text = "  ·  ".join(parts)
	var probs := Decks.problems(d)
	problems_lbl.text = "This deck cannot be played yet. " + " ".join(probs.slice(0, 2)) if not probs.is_empty() else ""
	problems_lbl.visible = not probs.is_empty()
	battle_btn.disabled = not probs.is_empty()
	host_btn.disabled = battle_btn.disabled
	join_btn.disabled = battle_btn.disabled


## Leave with the chosen deck: "battle" against the AI, or "host" / "join" online.
func _go(action: String) -> void:
	if not Decks.legal(deck):
		return
	var addr := addr_edit.text.strip_edges()
	if action == "join":
		if addr == "":
			addr_edit.grab_focus()
			return
		var hf := FileAccess.open(LAST_HOST, FileAccess.WRITE)
		if hf != null:
			hf.store_string(addr)
	var f := FileAccess.open(LAST_FILE, FileAccess.WRITE)
	if f != null:
		f.store_string(deck.id)
	var gf := FileAccess.open(LAST_GROUND, FileAccess.WRITE)
	if gf != null:
		gf.store_string(ground_id)
	chosen.emit(action, deck.id, foe_id if action == "battle" else addr)


## `--test`: the first visit looks at a deck and opens the editor; the second picks a
## deck and starts the battle.
func demo(visit: int) -> void:
	var pause := func(t: float) -> void: await get_tree().create_timer(t).timeout
	await pause.call(1.2)
	if visit == 0:
		_select(Decks.find("fever-dream"))
		await pause.call(1.2)
		chosen.emit("edit", deck.id, foe_id)
	else:
		_select(Decks.find("wide-net"))
		await pause.call(1.2)
		_go("battle")
