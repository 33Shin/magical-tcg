class_name DeckSelect
extends CanvasLayer
## The screen before a battle. On the left every deck stands as a deck box showing the
## picture of its key card; the bar above filters them and the bar below makes, copies,
## deletes and opens one. The panel on the right describes the deck chosen and holds
## what a battle needs: the opponent's deck, the battleground, the card back, and Battle.
## Changing a deck's cards happens in the deck editor (DeckScreen), reached from here.

## A button was pressed: `action` is "battle", "edit", or "host" / "join" for a game
## against another person. `mine` is the chosen deck's id; `foe` the opponent's, "" for
## a random one. For "host" and "join" it is the address typed in instead.
signal chosen(action: String, mine: String, foe: String)

const LAST_FILE := "user://last_deck.txt"
const LAST_GROUND := "user://last_ground.txt"
const LAST_HOST := "user://last_host.txt"
## A deck box on screen, and the strip under it for the deck's name.
const BOX := Vector2(176, 268)
const TILE := Vector2(176, 318)
## Where the box picture's window and name plate are, as fractions of the picture.
const WINDOW := Rect2(0.080, 0.126, 0.839, 0.692)
const PLATE := Rect2(0.10, 0.853, 0.80, 0.095)

## Card name -> baked face texture, from the game.
var faces := {}
## The deck to open on ("" = the one played last) and the opponent's deck.
var start_id := ""
var foe_id := ""
## The battleground to play on ("" = a random one). The game reads it back when a
## button is pressed. Asked for with "?", it starts on the one chosen last time.
var ground_id := "?"

var deck := {}
var f_kind := ""
var f_elem := ""
var tiles := {}
var tile_scroll: ScrollContainer
var tile_grid: GridContainer
var kind_btns := {}
var elem_btns := {}
var banner: Control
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
var edit_btn: Button
var copy_btn: Button
var del_btn: Button
var preview: TextureRect
var _del_armed := false
var _swipe: DragScroll


func _ready() -> void:
	layer = 5
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(root)
	UiKit.background(root, 0.25)
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side: String in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 26)
	root.add_child(margin)
	var cols := HBoxContainer.new()
	cols.add_theme_constant_override("separation", 22)
	margin.add_child(cols)

	# The decks: a heading with its filters, the boxes, and what can be done with one.
	var left := VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.add_theme_constant_override("separation", 10)
	cols.add_child(left)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 8)
	left.add_child(top)
	var title := UiKit.label(top, "Decks", 44, UiKit.GOLD)
	title.custom_minimum_size.x = 170
	for k: Array in [["", "All"], ["mine", "Yours"], ["made", "Ready-made"]]:
		var b := UiKit.button(k[1], 18, false, true)
		var id: String = k[0]
		b.pressed.connect(func() -> void:
			f_kind = id
			_fill_tiles())
		top.add_child(b)
		kind_btns[id] = b
	var gap := Control.new()
	gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(gap)
	for e: String in Decks.ELEM_ORDER:
		var b := UiKit.icon_toggle(CardFace.energy_icon(e, 64), "Only decks with %s creatures" % DB.elem_name(e))
		b.pressed.connect(func() -> void:
			f_elem = "" if f_elem == e else e
			_fill_tiles())
		top.add_child(b)
		elem_btns[e] = b
	UiKit.divider(left)
	tile_scroll = ScrollContainer.new()
	tile_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	tile_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left.add_child(tile_scroll)
	tile_grid = GridContainer.new()
	tile_grid.add_theme_constant_override("h_separation", 18)
	tile_grid.add_theme_constant_override("v_separation", 14)
	tile_scroll.add_child(tile_grid)
	tile_scroll.resized.connect(_fit_grid)
	_swipe = DragScroll.on(tile_scroll)
	var acts := HBoxContainer.new()
	acts.add_theme_constant_override("separation", 10)
	left.add_child(acts)
	edit_btn = UiKit.button("Edit deck", 20)
	edit_btn.icon = UiKit.tex("icon_edit")
	edit_btn.custom_minimum_size.x = 190
	edit_btn.pressed.connect(func() -> void: chosen.emit("edit", deck.id, foe_id))
	acts.add_child(edit_btn)
	copy_btn = UiKit.button("Copy", 20)
	copy_btn.icon = UiKit.tex("icon_copy")
	copy_btn.custom_minimum_size.x = 140
	copy_btn.tooltip_text = "Make your own copy of this deck, which you can change"
	copy_btn.pressed.connect(_on_copy)
	acts.add_child(copy_btn)
	del_btn = UiKit.button("Delete", 20)
	del_btn.icon = UiKit.tex("icon_trash")
	del_btn.custom_minimum_size.x = 150
	del_btn.pressed.connect(_on_delete)
	acts.add_child(del_btn)

	# The chosen deck, and the battle.
	var right := UiKit.panel(cols, 456, false, 26)
	right.add_theme_constant_override("separation", 8)
	banner = Control.new()
	banner.custom_minimum_size = Vector2(0, 132)
	banner.clip_contents = true
	banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	right.add_child(banner)
	kind_lbl = UiKit.label(right, "", 16, UiKit.DIM)
	about_lbl = UiKit.label(right, "", 16, UiKit.INK, false)
	about_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	about_lbl.max_lines_visible = 3
	cards_row = HBoxContainer.new()
	cards_row.add_theme_constant_override("separation", 8)
	cards_row.alignment = BoxContainer.ALIGNMENT_CENTER
	right.add_child(cards_row)
	stats_lbl = UiKit.label(right, "", 16, UiKit.INK, false)
	stats_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	problems_lbl = UiKit.label(right, "", 15, UiKit.BAD, false)
	problems_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var fill := Control.new()
	fill.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right.add_child(fill)
	UiKit.divider(right)
	var opts := GridContainer.new()
	opts.columns = 2
	opts.add_theme_constant_override("h_separation", 12)
	opts.add_theme_constant_override("v_separation", 8)
	right.add_child(opts)
	UiKit.label(opts, "Opponent", 17, UiKit.DIM)
	foe_pick = UiKit.picker()
	foe_pick.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	foe_pick.item_selected.connect(func(i: int) -> void: foe_id = foe_pick.get_item_metadata(i))
	opts.add_child(foe_pick)
	UiKit.label(opts, "Battleground", 17, UiKit.DIM)
	ground_pick = UiKit.picker()
	ground_pick.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ground_pick.item_selected.connect(func(i: int) -> void: ground_id = ground_pick.get_item_metadata(i))
	opts.add_child(ground_pick)
	# The back of every card on the table, with a small picture of the one chosen.
	UiKit.label(opts, "Card back", 17, UiKit.DIM)
	var back_row := HBoxContainer.new()
	back_row.add_theme_constant_override("separation", 10)
	back_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	opts.add_child(back_row)
	back_view = UiKit.icon(null, 0)
	back_view.custom_minimum_size = Vector2(44, 62)
	back_row.add_child(back_view)
	back_pick = UiKit.picker()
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
	battle_btn = UiKit.button("Battle", 36, true)
	battle_btn.custom_minimum_size.y = 76
	battle_btn.pressed.connect(func() -> void: _go("battle"))
	right.add_child(battle_btn)
	# A game against another person: one hosts, the other joins at the host's address.
	var online := HBoxContainer.new()
	online.add_theme_constant_override("separation", 8)
	right.add_child(online)
	host_btn = UiKit.button("Host", 19)
	host_btn.custom_minimum_size.x = 92
	host_btn.tooltip_text = "Play a friend online: open a game on this computer and wait for them to join it"
	host_btn.pressed.connect(func() -> void: _go("host"))
	online.add_child(host_btn)
	addr_edit = UiKit.edit("Friend's address", 17, false)
	addr_edit.tooltip_text = "The address the host's game shows, such as 192.168.1.20"
	addr_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if FileAccess.file_exists(LAST_HOST):
		addr_edit.text = FileAccess.get_file_as_string(LAST_HOST).strip_edges()
	addr_edit.text_submitted.connect(func(_t: String) -> void: _go("join"))
	online.add_child(addr_edit)
	join_btn = UiKit.button("Join", 19)
	join_btn.custom_minimum_size.x = 92
	join_btn.tooltip_text = "Play a friend online: join the game hosted at this address"
	join_btn.pressed.connect(func() -> void: _go("join"))
	online.add_child(join_btn)
	preview = UiKit.make_preview(root)

	var all := Decks.all()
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
	deck = start if not start.is_empty() else all[0]
	_fill_tiles()


func _fit_grid() -> void:
	tile_grid.columns = maxi(int((tile_scroll.size.x - 14.0 + 18.0) / (TILE.x + 18.0)), 1)


## The deck boxes that pass the filters, the "New deck" box first. The chosen deck stays
## chosen while it is shown; otherwise the first one shown is.
func _fill_tiles() -> void:
	for id: String in kind_btns:
		kind_btns[id].button_pressed = id == f_kind
	for e: String in elem_btns:
		elem_btns[e].button_pressed = e == f_elem
	for c: Node in tile_grid.get_children():
		tile_grid.remove_child(c)
		c.queue_free()
	tiles = {}
	if f_kind != "made":
		tile_grid.add_child(_new_tile())
	var shown: Array = []
	for d: Dictionary in Decks.all():
		if (f_kind == "mine" and not d.user) or (f_kind == "made" and d.user):
			continue
		if f_elem != "" and not Decks.elems(d).has(f_elem):
			continue
		var t := _tile(d)
		tile_grid.add_child(t)
		tiles[d.id] = t
		shown.append(d)
	_fit_grid()
	if not tiles.has(deck.get("id", "")) and not shown.is_empty():
		deck = shown[0]
	_select(deck)


## The painted box with `inside` showing through its window.
func _box(inside: Control) -> Control:
	var holder := Control.new()
	holder.size = BOX
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var back := ColorRect.new()
	back.color = UiKit.NAVY
	back.position = WINDOW.position * BOX - Vector2(2, 2)
	back.size = WINDOW.size * BOX + Vector2(4, 4)
	back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(back)
	if inside != null:
		inside.position = back.position
		inside.size = back.size
		holder.add_child(inside)
	var box := TextureRect.new()
	box.texture = UiKit.tex("deck_box", 352)
	box.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	box.stretch_mode = TextureRect.STRETCH_SCALE
	box.size = BOX
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(box)
	return holder


## A tile's button: nothing drawn at rest, a gold glow when it is the chosen deck.
func _tile_button(tip: String) -> Button:
	var b := Button.new()
	b.toggle_mode = true
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = TILE
	b.tooltip_text = tip
	b.add_theme_stylebox_override("normal", UiKit.flat(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 12, 0, 0))
	b.add_theme_stylebox_override("hover", UiKit.flat(Color(1.0, 0.85, 0.5, 0.07), Color(1.0, 0.85, 0.5, 0.35), 12, 1, 0))
	for st: String in ["pressed", "hover_pressed"]:
		var sb := UiKit.flat(Color(1.0, 0.85, 0.5, 0.13), UiKit.GOLD, 12, 2, 0)
		sb.shadow_color = Color(1.0, 0.8, 0.35, 0.35)
		sb.shadow_size = 10
		sb.expand_margin_left = 6
		sb.expand_margin_right = 6
		sb.expand_margin_top = 4
		b.add_theme_stylebox_override(st, sb)
	return b


func _tile_name(b: Button, text: String, col: Color) -> void:
	var nm := UiKit.label(b, text, 16, col)
	nm.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	nm.max_lines_visible = 2
	nm.add_theme_constant_override("line_spacing", -2)
	nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nm.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	nm.custom_minimum_size = Vector2(TILE.x + 8, TILE.y - BOX.y - 2)
	nm.position = Vector2(-4, BOX.y + 2)
	nm.size = nm.custom_minimum_size


func _tile(d: Dictionary) -> Button:
	var b := _tile_button(d.about)
	var legal := Decks.legal(d)
	var art := UiKit.cover(UiKit.art(Decks.cover(d)), Vector2.ZERO, Vector2.ONE)
	if not legal:
		art.modulate = Color(0.55, 0.55, 0.62)
	var box := _box(art)
	b.add_child(box)
	# The deck's elements on the box's name plate.
	var icons := HBoxContainer.new()
	icons.alignment = BoxContainer.ALIGNMENT_CENTER
	icons.add_theme_constant_override("separation", 3)
	icons.position = PLATE.position * BOX
	icons.size = PLATE.size * BOX
	icons.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for e: String in Decks.elems(d).slice(0, 5):
		icons.add_child(UiKit.icon(CardFace.energy_icon(e, 44), 21))
	box.add_child(icons)
	if d.user or not legal:
		var tag := UiKit.label(box, "Yours" if legal else "%d / %d" % [Decks.count(d), Decks.SIZE], 13, UiKit.NAVY if legal else Color.WHITE)
		tag.add_theme_stylebox_override("normal", UiKit.flat(UiKit.GOLD if legal else Color(0.75, 0.2, 0.15), Color(0, 0, 0, 0), 6, 0, 3))
		tag.position = WINDOW.position * BOX + Vector2(6, 6)
	_tile_name(b, d.name, Color(0.98, 0.95, 0.88) if legal else UiKit.BAD)
	var picked := d
	# Letting go at the end of a swipe is not a click on the box under the mouse.
	b.pressed.connect(func() -> void: _select(deck if _swipe.dragging else picked))
	return b


## The first box: start an empty deck of your own and open it in the editor.
func _new_tile() -> Button:
	var b := _tile_button("Start an empty deck of your own")
	b.toggle_mode = false
	var mid := CenterContainer.new()
	mid.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var plus := UiKit.icon(UiKit.tex("icon_plus"), 60)
	plus.modulate = Color(1, 1, 1, 0.8)
	mid.add_child(plus)
	b.add_child(_box(mid))
	_tile_name(b, "New deck", UiKit.GOLD)
	b.pressed.connect(func() -> void:
		if not _swipe.dragging:
			_on_new())
	return b


func _select(d: Dictionary) -> void:
	if d.is_empty():
		return
	if d.get("id", "") != deck.get("id", ""):
		_del_armed = false
	deck = d
	for id: String in tiles:
		tiles[id].button_pressed = id == d.id
	# The banner: the key card's picture with the deck's name over its darkened foot.
	for c: Node in banner.get_children():
		banner.remove_child(c)
		c.queue_free()
	var art := UiKit.cover(UiKit.art(Decks.cover(d)), Vector2.ZERO, Vector2.ONE)
	art.set_anchors_preset(Control.PRESET_FULL_RECT)
	banner.add_child(art)
	var shade := UiKit.fade(Color(0.03, 0.04, 0.08, 0.15), Color(0.03, 0.04, 0.08, 0.95), true)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	banner.add_child(shade)
	name_lbl = UiKit.label(banner, d.name, 30, UiKit.GOLD)
	name_lbl.set_anchors_preset(Control.PRESET_FULL_RECT)
	name_lbl.offset_left = 12
	name_lbl.offset_right = -12
	name_lbl.offset_bottom = -6
	name_lbl.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	name_lbl.clip_text = true
	UiKit.fit(name_lbl, 30, 18, 384)
	kind_lbl.text = "%s  ·  %s" % [Decks.elem_text(d), "your deck" if d.user else "ready-made"]
	about_lbl.text = d.about
	about_lbl.visible = d.about != ""
	for c: Node in cards_row.get_children():
		cards_row.remove_child(c)
		c.queue_free()
	for k: String in Decks.key_cards(d, 3):
		var tr := UiKit.icon(faces.get(k), 0)
		tr.custom_minimum_size = Vector2(126, 176)
		tr.mouse_filter = Control.MOUSE_FILTER_STOP
		tr.mouse_entered.connect(func() -> void: UiKit.show_preview(preview, faces.get(k), tr))
		tr.mouse_exited.connect(func() -> void: preview.visible = false)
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
	edit_btn.text = "Edit deck" if d.user else "View deck"
	edit_btn.tooltip_text = "Change this deck's cards" if d.user else "Look through this deck card by card"
	del_btn.disabled = not d.user
	del_btn.text = "Really?" if _del_armed else "Delete"
	del_btn.tooltip_text = "Delete this deck" if d.user else "Ready-made decks cannot be deleted"


## A name no deck has yet.
func _free_name(base: String) -> String:
	var names: Array = Decks.all().map(func(d: Dictionary) -> String: return d.name)
	var out := base
	var i := 2
	while names.has(out):
		out = "%s %d" % [base, i]
		i += 1
	return out


func _on_new() -> void:
	var d := Decks.blank(_free_name("New Deck"))
	Decks.save(d)
	chosen.emit("edit", d.id, foe_id)


func _on_copy() -> void:
	var d := Decks.copy_of(deck, _free_name(deck.name + " (copy)"))
	Decks.save(d)
	chosen.emit("edit", d.id, foe_id)


## Asks once more before it deletes: the second press does it.
func _on_delete() -> void:
	if not deck.get("user", false):
		return
	if not _del_armed:
		_del_armed = true
		_select(deck)
		return
	_del_armed = false
	Decks.delete(deck)
	deck = {}
	_fill_tiles()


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


## `--test`: the first visit looks at a deck and copies it into the editor; the second
## picks a deck and starts the battle.
func demo(visit: int) -> void:
	var pause := func(t: float) -> void: await get_tree().create_timer(t).timeout
	var made := Decks.premade()
	await pause.call(1.2)
	if visit == 0:
		_select(made[mini(3, made.size() - 1)])
		await pause.call(1.2)
		_on_copy()
	else:
		_select(made[0])
		await pause.call(1.2)
		_go("battle")
