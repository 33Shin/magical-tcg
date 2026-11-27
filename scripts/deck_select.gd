class_name DeckSelect
extends CanvasLayer
## The screen before a battle: pick the deck you play, the one you face and the
## battleground. Decks are
## shown as tiles; the sheet on the right describes the one chosen. Building and
## changing decks happens on the deck editor (DeckScreen), reached from here.

## A button was pressed: `action` is "battle", "edit", or "host" / "join" for a game
## against another person. `mine` is the chosen deck's id; `foe` the opponent's, "" for
## a random one. For "host" and "join" it is the address typed in instead.
signal chosen(action: String, mine: String, foe: String)

const LAST_FILE := "user://last_deck.txt"
const LAST_GROUND := "user://last_ground.txt"
const LAST_HOST := "user://last_host.txt"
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
var battle_btn: Button
var addr_edit: LineEdit
var host_btn: Button
var join_btn: Button
var _sheet_box: VBoxContainer
## Set once the screen has been built; from then on, choosing a deck moves things.
var _open := false


func _ready() -> void:
	layer = 5
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(root)
	root.add_child(UIBackdrop.new())
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side: String in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 34)
	root.add_child(margin)
	var cols := HBoxContainer.new()
	cols.add_theme_constant_override("separation", 44)
	margin.add_child(cols)

	# The decks, straight on the painting under a crooked heading.
	var left := VBoxContainer.new()
	left.add_theme_constant_override("separation", 14)
	left.custom_minimum_size.x = 700
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cols.add_child(left)
	var head := Control.new()
	head.custom_minimum_size.y = 104
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	left.add_child(head)
	var title := UITitle.new("Choose your deck", 62, true)
	title.position = Vector2(8, 22)
	title.rotation = deg_to_rad(-3.5)
	head.add_child(title)
	tile_scroll = UI.scroll(left, true)
	tile_grid = GridContainer.new()
	tile_grid.add_theme_constant_override("h_separation", 16)
	tile_grid.add_theme_constant_override("v_separation", 16)
	tile_scroll.add_child(tile_grid)
	tile_scroll.resized.connect(func() -> void:
		tile_grid.columns = maxi(int((tile_scroll.size.x - 18.0) / (TILE.x + 16.0)), 1)
	)

	# The chosen deck, on a sheet of paper.
	var sheet := UI.panel(UI.paper(28.0))
	sheet.custom_minimum_size.x = 490
	cols.add_child(sheet)
	var right := VBoxContainer.new()
	right.add_theme_constant_override("separation", 9)
	sheet.add_child(right)
	_sheet_box = right
	# The sheet comes in from the right while the tiles come in from the left.
	UI.enter(sheet, Vector2(420, 0), 0.12)
	name_lbl = UI.label(right, "", 30)
	name_lbl.clip_text = true
	kind_lbl = UI.kicker(right, "", 15)
	about_lbl = UI.para(right, "", 16)
	cards_row = HBoxContainer.new()
	cards_row.add_theme_constant_override("separation", 8)
	cards_row.alignment = BoxContainer.ALIGNMENT_CENTER
	right.add_child(cards_row)
	stats_lbl = UI.para(right, "", 16, UI.DIM)
	stats_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	problems_lbl = UI.para(right, "", 15, UI.BAD)
	var gap := Control.new()
	gap.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right.add_child(gap)
	UI.kicker(right, "Your opponent plays", 14)
	foe_pick = OptionButton.new()
	UI.option(foe_pick)
	foe_pick.item_selected.connect(func(i: int) -> void: foe_id = foe_pick.get_item_metadata(i))
	right.add_child(foe_pick)
	UI.kicker(right, "Battleground", 14)
	ground_pick = OptionButton.new()
	UI.option(ground_pick)
	ground_pick.item_selected.connect(func(i: int) -> void: ground_id = ground_pick.get_item_metadata(i))
	right.add_child(ground_pick)
	var breath := Control.new()
	breath.custom_minimum_size.y = 4
	right.add_child(breath)
	battle_btn = UI.button("Battle", 34, "primary")
	battle_btn.custom_minimum_size.y = 74
	battle_btn.pressed.connect(func() -> void: _go("battle"))
	right.add_child(battle_btn)
	# A game against another person: one hosts, the other joins at the host's address.
	UI.kicker(right, "Play a friend online", 14)
	var online := HBoxContainer.new()
	online.add_theme_constant_override("separation", 10)
	right.add_child(online)
	host_btn = UI.button("Host", 20)
	host_btn.custom_minimum_size.x = 96
	host_btn.tooltip_text = "Open a game on this computer and wait for a friend to join it"
	host_btn.pressed.connect(func() -> void: _go("host"))
	online.add_child(host_btn)
	addr_edit = UI.edit("Host's address", 18)
	addr_edit.tooltip_text = "The address the host's game shows, such as 192.168.1.20"
	addr_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if FileAccess.file_exists(LAST_HOST):
		addr_edit.text = FileAccess.get_file_as_string(LAST_HOST).strip_edges()
	addr_edit.text_submitted.connect(func(_t: String) -> void: _go("join"))
	online.add_child(addr_edit)
	join_btn = UI.button("Join", 20)
	join_btn.custom_minimum_size.x = 96
	join_btn.tooltip_text = "Join the game hosted at this address"
	join_btn.pressed.connect(func() -> void: _go("join"))
	online.add_child(join_btn)
	var edit_btn := UI.button("Deck editor", 21)
	edit_btn.custom_minimum_size.y = 46
	edit_btn.tooltip_text = "Look through this deck card by card, or build one of your own"
	edit_btn.pressed.connect(func() -> void: chosen.emit("edit", deck.id, foe_id))
	right.add_child(edit_btn)

	var all := Decks.all()
	for d: Dictionary in all:
		var t := _tile(d)
		tile_grid.add_child(t)
		tiles[d.id] = t
		# One after another, each a beat behind the last.
		UI.enter(t, Vector2(-520, 0), 0.08 + mini(tiles.size(), 14) * 0.04)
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
	_open = true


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


## A deck's tile: a strip of ink with the deck's colours down its edge. The chosen
## one turns to paper (see _paint).
func _tile(d: Dictionary) -> Button:
	var el := Decks.elems(d)
	var col: Color = DB.ELEM[el[0]] if not el.is_empty() else Color(0.5, 0.5, 0.55)
	var col2: Color = DB.ELEM[el[1]] if el.size() > 1 else col
	var b := Button.new()
	b.toggle_mode = true
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = TILE
	for st: String in ["normal", "hover", "pressed", "hover_pressed"]:
		var sb := UI.slab(UI.INK, col2.darkened(0.15), Vector2(5, 5), 14.0, Vector2.ZERO)
		sb.bar = col
		sb.bar_w = 12.0
		match st:
			"hover":
				# The lighter ink sweeps across the tile when the pointer arrives.
				sb.fill = UI.INK.lightened(0.14)
				sb.under = UI.INK
				sb.shadow = UI.ACCENT
				UI.sweep(b, sb)
			"pressed", "hover_pressed":
				sb.fill = UI.PAPER
				sb.shadow = UI.ACCENT
				sb.shadow_off = Vector2(8, 8)
		b.add_theme_stylebox_override(st, sb)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	var vb := VBoxContainer.new()
	vb.position = Vector2(34, 10)
	vb.size = TILE - Vector2(56, 20)
	vb.add_theme_constant_override("separation", 1)
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(vb)
	var nm := UI.label(vb, d.name, 21, UI.PAPER)
	nm.clip_text = true
	_fit(nm, 21, 14, vb.size.x)
	var legal := Decks.legal(d)
	var sub_text := _elem_text(d) + ("  ·  yours" if d.user else "")
	var sub := UI.label(vb, sub_text if legal else "Not finished  ·  %d / %d cards" % [Decks.count(d), Decks.SIZE], 14, col, UI.heavy())
	var about := UI.para(vb, d.about, 13, UI.DIM_LIGHT)
	about.max_lines_visible = 3
	about.size_flags_vertical = Control.SIZE_EXPAND_FILL
	about.clip_text = true
	b.set_meta("labels", [nm, sub, about])
	b.set_meta("tint", col if legal else UI.BAD)
	var picked := d
	b.pressed.connect(func() -> void: _select(picked))
	return b


## The words on a tile, in the colours of the surface under them.
func _paint(b: Button, on: bool) -> void:
	var labels: Array = b.get_meta("labels")
	var tint: Color = b.get_meta("tint")
	(labels[0] as Label).add_theme_color_override("font_color", UI.INK if on else UI.PAPER)
	(labels[1] as Label).add_theme_color_override("font_color", tint.darkened(0.35) if on else tint.lightened(0.25))
	(labels[2] as Label).add_theme_color_override("font_color", UI.DIM if on else UI.DIM_LIGHT)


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
		_paint(tiles[id], id == d.id)
	name_lbl.text = d.name
	_fit(name_lbl, 30, 18, 420.0)
	if _open:
		# The chosen tile jolts, and the sheet's contents flick over to the new deck.
		UI.kick(tiles[d.id], 1.07)
		UI.swap(_sheet_box)
		UI.kick(battle_btn, 1.06)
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
		tr.custom_minimum_size = Vector2(132, 185)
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
	var ready := Decks.all().filter(func(d: Dictionary) -> bool: return Decks.legal(d))
	if visit == 0:
		_select(ready[mini(1, ready.size() - 1)])
		await pause.call(1.2)
		chosen.emit("edit", deck.id, foe_id)
	else:
		_select(ready[mini(2, ready.size() - 1)])
		await pause.call(1.2)
		_go("battle")
