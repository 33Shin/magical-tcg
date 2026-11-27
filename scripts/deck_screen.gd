class_name DeckScreen
extends CanvasLayer
## The deck editor, opened from the deck selection screen (DeckSelect): look through
## every deck card by card, and build and change your own. All the rules live in
## Decks; this only draws.
##
## Laid out the way digital card games do it. The collection takes most of the screen:
## a grid of cards under a bar of filters (search, kind of card, element). The deck is
## a narrow list down the right side, one strip per card with how many copies, under
## its name and above the Done button.
##
## A left click on a card in the collection puts a copy into the deck and a right click
## takes one out; in the list it is the other way round, a click takes a copy out. The
## card under the pointer is shown large beside it. Your own decks are saved as you
## change them.

## Done was pressed. `id` is the deck that was being shown.
signal done(id: String)

const TYPE_TABS := [["", "All"], ["unit", "Creatures"], ["tactic", "Tactics"], ["gear", "Gear"], ["field", "Fields"], ["energy", "Energy"]]
const CELL := Vector2(150, 210)
const PREVIEW := Vector2(350, 490)
## The part of a card's face that is always picture, cut out for the strips of the list.
const ART_STRIP := Rect2(70, 124, 372, 112)

## Card name -> baked face texture, from the game.
var faces := {}
## The deck to open on.
var start_id := ""

var deck := {}
var tab := "pool"
var f_type := ""
var f_elem := ""
var f_text := ""

var root: Control
var deck_pick: OptionButton
var name_edit: LineEdit
var about_edit: LineEdit
var about_lbl: Label
var count_lbl: Label
var details_btn: Button
var problems_lbl: Label
var rows_scroll: ScrollContainer
var rows_box: VBoxContainer
var tab_btns := {}
var type_btns := {}
var elem_btns := {}
var search: LineEdit
var grid_scroll: ScrollContainer
var grid: GridContainer
var hint_lbl: Label
var preview: TextureRect
var stats_lbl: Label
var play_btn: Button
var copy_btn: Button
var del_btn: Button
var _badges := {}
var _del_armed := false
## What the large card is being shown for; it goes away when this does.
var _hover: Control
## Card name -> its strip in the list.
var _rows := {}
## Set once the screen has been built; from then on, changes move things.
var _open := false


# ── building blocks ──────────────────────────────────────────────────────────

func _clear(box: Node) -> void:
	for c: Node in box.get_children():
		box.remove_child(c)
		c.queue_free()


func _spacer(parent: Node) -> void:
	var s := Control.new()
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(s)


# ── layout ───────────────────────────────────────────────────────────────────

func _ready() -> void:
	layer = 5
	root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(root)
	root.add_child(UIBackdrop.new())
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side: String in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 30)
	root.add_child(margin)
	var cols := HBoxContainer.new()
	cols.add_theme_constant_override("separation", 46)
	margin.add_child(cols)

	# The collection: filters across the top, cards under them.
	var shelf := UI.panel(UI.dark(20.0))
	shelf.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cols.add_child(shelf)
	UI.enter(shelf, Vector2(-700, 0), 0.1)
	var c1 := VBoxContainer.new()
	c1.add_theme_constant_override("separation", 10)
	shelf.add_child(c1)
	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation", 10)
	c1.add_child(bar)
	for t: Array in [["pool", "All cards"], ["deck", "In this deck"]]:
		var b := UI.button(t[1], 19, "chip")
		b.toggle_mode = true
		var id: String = t[0]
		b.pressed.connect(func() -> void: _set_tab(id))
		bar.add_child(b)
		tab_btns[id] = b
	search = UI.edit("Search name or rules text", 17, true)
	search.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	search.clear_button_enabled = true
	search.text_changed.connect(func(t: String) -> void:
		f_text = t
		_fill_grid()
	)
	bar.add_child(search)
	var filters := HBoxContainer.new()
	filters.add_theme_constant_override("separation", 6)
	c1.add_child(filters)
	for t: Array in TYPE_TABS:
		var b := UI.button(t[1], 14, "chip")
		b.toggle_mode = true
		var id: String = t[0]
		b.pressed.connect(func() -> void:
			f_type = id
			_fill_grid()
		)
		filters.add_child(b)
		type_btns[id] = b
	_spacer(filters)
	for e: String in Decks.ELEM_ORDER:
		var col: Color = DB.ELEM[e]
		var b := UI.button(e.capitalize(), 14, "chip", col.darkened(0.2))
		b.toggle_mode = true
		b.add_theme_color_override("font_color", col.lightened(0.35))
		b.pressed.connect(func() -> void:
			f_elem = "" if f_elem == e else e
			_fill_grid()
		)
		filters.add_child(b)
		elem_btns[e] = b
	grid_scroll = UI.scroll(c1, true)
	grid = GridContainer.new()
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 4)
	grid_scroll.add_child(grid)
	grid_scroll.resized.connect(_fit_grid)
	hint_lbl = UI.para(c1, "", 15, UI.DIM_LIGHT)

	# The deck: which one, its name, its cards as a list of strips, Done.
	var sheet := UI.panel(UI.paper(22.0))
	sheet.custom_minimum_size.x = 410
	cols.add_child(sheet)
	UI.enter(sheet, Vector2(460, 0), 0.18)
	var c2 := VBoxContainer.new()
	c2.add_theme_constant_override("separation", 8)
	sheet.add_child(c2)
	deck_pick = OptionButton.new()
	UI.option(deck_pick, 17)
	deck_pick.tooltip_text = "Look at another deck"
	deck_pick.item_selected.connect(func(i: int) -> void: _select(Decks.find(deck_pick.get_item_metadata(i))))
	c2.add_child(deck_pick)
	var acts := HBoxContainer.new()
	acts.add_theme_constant_override("separation", 8)
	c2.add_child(acts)
	var new_btn := UI.button("New", 16)
	new_btn.tooltip_text = "Start an empty deck of your own"
	new_btn.pressed.connect(_on_new)
	copy_btn = UI.button("Copy", 16)
	copy_btn.tooltip_text = "Make your own copy of this deck, which you can change"
	copy_btn.pressed.connect(_on_copy)
	del_btn = UI.button("Delete", 16, "ink", UI.BAD)
	del_btn.pressed.connect(_on_delete)
	for b: Button in [new_btn, copy_btn, del_btn]:
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		acts.add_child(b)
	name_edit = UI.edit("Deck name", 19)
	name_edit.add_theme_font_override("font", UI.display())
	name_edit.max_length = 40
	name_edit.text_changed.connect(func(_t: String) -> void: _on_renamed())
	c2.add_child(name_edit)
	about_edit = UI.edit("What is this deck about?", 14)
	about_edit.add_theme_font_override("font", UI.text())
	about_edit.max_length = 160
	about_edit.text_changed.connect(func(_t: String) -> void: _on_renamed())
	c2.add_child(about_edit)
	about_lbl = UI.para(c2, "", 14, UI.DIM)
	var tally := HBoxContainer.new()
	tally.add_theme_constant_override("separation", 8)
	c2.add_child(tally)
	count_lbl = UI.label(tally, "", 22)
	_spacer(tally)
	details_btn = UI.button("Details", 15)
	details_btn.toggle_mode = true
	details_btn.tooltip_text = "The deck's numbers: kinds of card, and the Energy its attacks ask for"
	details_btn.toggled.connect(func(on: bool) -> void:
		stats_lbl.visible = on
		rows_scroll.visible = not on
	)
	tally.add_child(details_btn)
	problems_lbl = UI.para(c2, "", 14, UI.BAD)
	rows_scroll = UI.scroll(c2)
	rows_box = VBoxContainer.new()
	rows_box.add_theme_constant_override("separation", 5)
	rows_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rows_scroll.add_child(rows_box)
	stats_lbl = UI.para(c2, "", 15)
	stats_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	stats_lbl.visible = false
	play_btn = UI.button("Done", 28, "primary")
	play_btn.tooltip_text = "Back to deck selection"
	play_btn.custom_minimum_size.y = 62
	play_btn.pressed.connect(_on_play)
	c2.add_child(play_btn)

	# The card under the pointer, large, over everything.
	preview = TextureRect.new()
	preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	preview.size = PREVIEW
	preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
	preview.visible = false
	root.add_child(preview)
	var shade := Panel.new()
	var ss := StyleBoxFlat.new()
	ss.bg_color = Color(UI.INK, 0.55)
	ss.set_corner_radius_all(16)
	shade.add_theme_stylebox_override("panel", ss)
	shade.position = Vector2(12, 12)
	shade.size = PREVIEW
	shade.show_behind_parent = true
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	preview.add_child(shade)

	var start := Decks.find(start_id)
	_select(start if not start.is_empty() else Decks.all()[0])
	_open = true


func _fit_grid() -> void:
	grid.columns = maxi(int((grid_scroll.size.x - 14.0) / (CELL.x + 10.0)), 1)


# ── filling in ───────────────────────────────────────────────────────────────

## Show `d`. Ready-made decks open on their own cards, yours on the pool to build from.
func _select(d: Dictionary, to_pool := false) -> void:
	deck = d
	_del_armed = false
	tab = "pool" if to_pool or deck.user else "deck"
	name_edit.text = deck.name
	about_edit.text = deck.about
	name_edit.editable = deck.user
	about_edit.editable = deck.user
	about_edit.visible = deck.user
	about_lbl.text = deck.about
	about_lbl.visible = not deck.user and deck.about != ""
	_fill_list()
	_fill_deck(true)
	_fill_grid()
	if _open:
		UI.kick(name_edit, 1.05)


## The list of decks to switch between, yours first.
func _fill_list() -> void:
	deck_pick.clear()
	var shown_mine := false
	var shown_made := false
	for d: Dictionary in Decks.all():
		if d.user and not shown_mine:
			shown_mine = true
			deck_pick.add_separator("Your decks")
		elif not d.user and not shown_made:
			shown_made = true
			deck_pick.add_separator("Ready-made")
		deck_pick.add_item(d.name if Decks.legal(d) else d.name + "  (not finished)")
		deck_pick.set_item_metadata(deck_pick.item_count - 1, d.id)
		if d.id == deck.id:
			deck_pick.select(deck_pick.item_count - 1)
	copy_btn.disabled = deck.is_empty()
	del_btn.disabled = not deck.get("user", false)
	del_btn.text = "Really?" if _del_armed else "Delete"


## The list on the right and everything that depends on what is in the deck.
## With `arrive`, the strips come in from the right one after another (a deck was
## opened); without, they are simply there (a card was put in or taken out).
func _fill_deck(arrive := false) -> void:
	var keep := rows_scroll.scroll_vertical
	_clear(rows_box)
	_rows = {}
	for sec: Dictionary in Decks.sections(deck):
		UI.kicker(rows_box, "%s  ·  %d" % [sec.title, sec.n], 14)
		for r: Dictionary in sec.rows:
			var row := _row(r.card, r.n)
			rows_box.add_child(row)
			if arrive:
				UI.enter(row, Vector2(90, 0), 0.1 + mini(_rows.size(), 16) * 0.025)
	# Cards the catalogue no longer has still need a way out of the deck.
	for k: String in deck.cards:
		if DB.by_name(k).is_empty():
			rows_box.add_child(_row({"name": k, "elem": "neutral", "type": "?"}, deck.cards[k]))
	if deck.cards.is_empty():
		UI.para(rows_box, "This deck is empty. Click cards in the collection to put them in.", 15, UI.DIM)
	rows_scroll.set_deferred("scroll_vertical", keep)

	var n := Decks.count(deck)
	var probs := Decks.problems(deck)
	count_lbl.text = "%d / %d cards" % [n, Decks.SIZE]
	count_lbl.add_theme_color_override("font_color", UI.GOOD if probs.is_empty() else (UI.BAD if n > Decks.SIZE else UI.INK))
	problems_lbl.text = "\n".join(probs.slice(0, 3)) + ("\n… and %d more" % (probs.size() - 3) if probs.size() > 3 else "")
	problems_lbl.visible = not probs.is_empty()

	var s := Decks.stats(deck)
	var lines: Array = []
	var types: Array = []
	for t: String in Decks.TYPE_ORDER:
		if s.types.has(t):
			types.append("%s %d" % [Decks.TYPE_TITLE[t], s.types[t]])
	lines.append("  ·  ".join(types))
	lines.append("Basic creatures: %d" % s.basics)
	lines.append("")
	lines.append("Energy the attacks ask for, and the Lanterns for it:")
	for e: String in Decks.ELEM_ORDER:
		var need := int(s.costs.get(e, 0))
		var have := int(s.energy.get(e, 0))
		if need > 0 or have > 0:
			lines.append("   %s: %d in costs, %d Lanterns%s" % [e.capitalize(), need, have, "   (none!)" if need > 0 and have == 0 and s.special == 0 else ""])
	if int(s.costs.get("any", 0)) > 0:
		lines.append("   Any: %d in costs" % s.costs["any"])
	if s.special > 0:
		lines.append("   Special Energy: %d" % s.special)
	stats_lbl.text = "\n".join(lines)


## One card of the deck: a strip of ink in its element's colour, with how many copies,
## its name, and a cut of its picture at the end.
func _row(d: Dictionary, n: int) -> Control:
	var card_name: String = d.name
	var col: Color = DB.ELEM[d.elem]
	var row := Button.new()
	row.focus_mode = Control.FOCUS_NONE
	row.custom_minimum_size.y = 38
	row.clip_contents = true
	for st: String in ["normal", "hover", "pressed"]:
		var sb := UI.slab(UI.INK if st == "normal" else UI.INK.lightened(0.16), Color(0, 0, 0, 0), Vector2.ZERO, 6.0, Vector2.ZERO)
		sb.bar = col
		sb.bar_w = 8.0
		if st == "hover":
			sb.under = UI.INK
			UI.sweep(row, sb)
		row.add_theme_stylebox_override(st, sb)
	row.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	if faces.has(card_name) and d.type != "?":
		var cut := AtlasTexture.new()
		cut.atlas = faces[card_name]
		cut.region = ART_STRIP
		var art := TextureRect.new()
		art.texture = cut
		art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		art.set_anchors_preset(Control.PRESET_RIGHT_WIDE)
		art.offset_left = -112.0
		art.offset_right = -8.0
		art.modulate = Color(1, 1, 1, 0.8)
		art.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(art)
	var line := HBoxContainer.new()
	line.set_anchors_preset(Control.PRESET_FULL_RECT)
	line.offset_left = 20.0
	line.offset_right = -120.0
	line.add_theme_constant_override("separation", 8)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(line)
	var cnt := UI.label(line, "%d×" % n, 17, UI.GOLD)
	cnt.custom_minimum_size.x = 30
	var nm := UI.label(line, card_name, 16, UI.PAPER if d.type != "?" else UI.SAKURA, UI.heavy())
	nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nm.clip_text = true
	var info := ""
	if d.type == "unit":
		info = ("Basic" if d.stage == 0 else "Stage %d" % d.stage) + ("  Prime" if int(d.get("prize", 1)) > 1 else "")
	elif d.type == "tactic":
		info = "Divine" if d.kind == "divine" else ""
	UI.label(line, info, 12, UI.DIM_LIGHT, UI.heavy())
	_rows[card_name] = row
	row.mouse_entered.connect(func() -> void: _show(card_name, row))
	row.mouse_exited.connect(func() -> void: _unshow(row))
	row.gui_input.connect(func(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed:
			if e.button_index == MOUSE_BUTTON_LEFT:
				_take(card_name)
			elif e.button_index == MOUSE_BUTTON_RIGHT:
				_put(card_name)
	)
	return row


## With `deal`, the cards are dealt onto the shelf one after another.
func _fill_grid(deal := true) -> void:
	for id: String in tab_btns:
		tab_btns[id].button_pressed = id == tab
	for id: String in type_btns:
		type_btns[id].button_pressed = id == f_type
	for id: String in elem_btns:
		elem_btns[id].button_pressed = id == f_elem
	var keep := grid_scroll.scroll_vertical
	_clear(grid)
	_badges = {}
	var filter := {"text": f_text}
	if f_type != "":
		filter["type"] = f_type
	if f_elem != "":
		filter["elem"] = f_elem
	var cards: Array = Decks.pool(filter)
	if tab == "deck":
		cards = cards.filter(func(d: Dictionary) -> bool: return deck.cards.has(d.name))
	for d: Dictionary in cards:
		var cell := _cell(d)
		grid.add_child(cell)
		if deal:
			UI.card_in(cell, mini(grid.get_child_count(), 30) * 0.014)
	_fit_grid()
	_badge_all()
	grid_scroll.set_deferred("scroll_vertical", keep)
	_tidy_preview.call_deferred()
	hint_lbl.add_theme_color_override("font_color", UI.DIM_LIGHT)
	if cards.is_empty():
		hint_lbl.text = "No cards match." if tab == "pool" or not deck.cards.is_empty() else "Nothing in this deck yet."
	elif deck.user:
		hint_lbl.text = "Left click a card to put a copy in the deck, right click to take one out. In the list on the right, a click takes a copy out. Changes are saved as you go."
	else:
		hint_lbl.text = "Ready-made decks cannot be changed. Press Copy to make one of your own from this deck."


func _cell(d: Dictionary) -> Control:
	var cell := VBoxContainer.new()
	cell.add_theme_constant_override("separation", 0)
	var tb := TextureButton.new()
	tb.texture_normal = faces.get(d.name)
	tb.ignore_texture_size = true
	tb.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	tb.custom_minimum_size = CELL
	tb.focus_mode = Control.FOCUS_NONE
	var card_name: String = d.name
	tb.mouse_entered.connect(func() -> void: _show(card_name, tb))
	tb.mouse_exited.connect(func() -> void: _unshow(tb))
	tb.gui_input.connect(func(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed:
			if e.button_index == MOUSE_BUTTON_LEFT:
				_put(card_name)
			elif e.button_index == MOUSE_BUTTON_RIGHT:
				_take(card_name)
	)
	cell.add_child(tb)
	var badge := UI.label(cell, "", 15, UI.GOLD, UI.display())
	badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	badge.custom_minimum_size = Vector2(CELL.x, 24)
	_badges[card_name] = [tb, badge]
	return cell


## The count under every card in the grid; in the pool, cards not in the deck are dim.
func _badge_all() -> void:
	for k: String in _badges:
		var tb: TextureButton = _badges[k][0]
		var badge: Label = _badges[k][1]
		var n := Decks.copies(deck, k)
		var most := Decks.limit(k)
		if tab == "deck":
			badge.text = "× %d" % n
		else:
			# What is left of the name's four copies once its other levels are counted.
			var room := most - (Decks.named(deck, k) - n)
			badge.text = ("%d" % n if most > Decks.COPIES else "%d / %d" % [n, room]) if n > 0 else ""
		tb.modulate = Color.WHITE if tab == "deck" or n > 0 or not deck.user else Color(0.7, 0.7, 0.76)


## Show `card` large beside `from`, the thing the pointer is on: to its right when
## there is room, otherwise to its left.
func _show(card: String, from: Control) -> void:
	if not faces.has(card):
		return
	var fresh := _hover != from
	_hover = from
	preview.texture = faces[card]
	var vs := root.size
	var r := from.get_global_rect()
	var x := r.end.x + 16.0
	if x + PREVIEW.x > vs.x - 14.0 or from is Button:
		x = r.position.x - PREVIEW.x - 26.0
	preview.position = Vector2(x, clampf(r.get_center().y - PREVIEW.y * 0.5, 12.0, vs.y - PREVIEW.y - 20.0))
	preview.visible = true
	if fresh:
		UI.kick(preview, 0.9)


func _unshow(from: Control) -> void:
	if _hover == from:
		_hover = null
		preview.visible = false


## After a list was rebuilt: if what the large card was shown for is gone, so is it.
func _tidy_preview() -> void:
	if _hover != null and (not is_instance_valid(_hover) or _hover.is_queued_for_deletion() or not _hover.is_inside_tree()):
		_hover = null
		preview.visible = false


func _set_tab(t: String) -> void:
	tab = t
	_fill_grid()


# ── changing the deck ────────────────────────────────────────────────────────

func _put(card: String) -> void:
	var why := Decks.why_not(deck, card)
	if why != "":
		_say(why)
		return
	Decks.add(deck, card)
	_changed(card)


func _take(card: String) -> void:
	if not deck.user:
		_say(Decks.why_not(deck, card))
		return
	if Decks.remove(deck, card):
		_changed(card)


## Save the deck and redraw what depends on its cards. `card` is the one that was
## put in or taken out: its strip in the list, its picture on the shelf and the count
## all jump, so the eye finds what the click did.
func _changed(card := "") -> void:
	var err := Decks.save(deck)
	_fill_deck()
	if tab == "deck":
		_fill_grid(false)
	else:
		_badge_all()
		_tidy_preview.call_deferred()
	_jolt.call_deferred(card)
	if err != "":
		_say(err)


func _jolt(card: String) -> void:
	UI.kick(count_lbl, 1.25)
	if _rows.has(card) and is_instance_valid(_rows[card]):
		UI.kick(_rows[card], 1.08)
	if _badges.has(card):
		UI.kick(_badges[card][0], 1.07)
		UI.kick(_badges[card][1], 1.5)


func _say(msg: String) -> void:
	hint_lbl.text = msg
	hint_lbl.add_theme_color_override("font_color", UI.SAKURA)
	UI.kick(hint_lbl, 1.04)
	var tw := create_tween()
	tw.tween_interval(1.6)
	tw.tween_callback(func() -> void: hint_lbl.add_theme_color_override("font_color", UI.DIM_LIGHT))


func _on_renamed() -> void:
	if not deck.user or name_edit.text.strip_edges() == "":
		return
	Decks.rename(deck, name_edit.text, about_edit.text)
	Decks.save(deck)
	_fill_list()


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
	_select(d, true)


func _on_copy() -> void:
	var d := Decks.copy_of(deck, _free_name(deck.name + " (copy)"))
	Decks.save(d)
	_select(d, true)


## Asks once more before it deletes: the second press does it.
func _on_delete() -> void:
	if not deck.user:
		return
	if not _del_armed:
		_del_armed = true
		_fill_list()
		return
	Decks.delete(deck)
	_select(Decks.all()[0])


func _on_play() -> void:
	done.emit(deck.id)


# ── scripted run-through ─────────────────────────────────────────────────────

## `--test`: walk through the screen the way a player would, then press Done.
func demo() -> void:
	var pause := func(t: float) -> void: await get_tree().create_timer(t).timeout
	await pause.call(1.0)
	var made := Decks.all().filter(func(d: Dictionary) -> bool: return not d.user)
	_select(made[mini(1, made.size() - 1)])
	await pause.call(1.5)
	_on_copy()
	await pause.call(1.0)
	f_elem = Decks.elems(deck)[0]
	_fill_grid()
	await pause.call(1.0)
	# Take a few cards out, then put others in from the collection.
	var mine: Array = deck.cards.keys()
	for k: String in mine.slice(0, 3):
		_take(k)
	var shown: Array = _badges.keys()
	for k: String in shown.slice(0, 6):
		_put(k)
	if not shown.is_empty():
		_show(shown[0], _badges[shown[0]][0])
	await pause.call(1.5)
	_unshow(_hover)
	_set_tab("deck")
	await pause.call(1.5)
	details_btn.button_pressed = true
	await pause.call(1.0)
	details_btn.button_pressed = false
	f_elem = ""
	_on_delete()
	await pause.call(0.5)
	_on_delete()
	await pause.call(0.5)
	_select(made[0])
	await pause.call(1.0)
	_on_play()
