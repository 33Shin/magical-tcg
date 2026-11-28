class_name DeckScreen
extends CanvasLayer
## The deck editor, opened from the deck selection screen (DeckSelect): look through
## every deck card by card, and build and change your own. All the rules live in
## Decks; this only draws.
##
## Four columns: the list of decks, the chosen deck's card list, a grid of cards (the
## deck's own, or the whole pool to build from), and a large view of the card under
## the mouse with the deck's numbers and the Done button.
##
## In the grid, a left click puts a copy of the card into the deck and a right click
## takes one out. Your own decks are saved as you change them.

## Done was pressed. `id` is the deck that was being shown.
signal done(id: String)

const GOLD := Color(1.0, 0.85, 0.5)
const INK := Color(0.85, 0.88, 0.95)
const DIM := Color(0.6, 0.64, 0.72)
const BAD := Color(1.0, 0.5, 0.42)
const GOOD := Color(0.6, 0.95, 0.65)
const TYPE_TABS := [["", "All"], ["unit", "Creatures"], ["tactic", "Tactics"], ["gear", "Gear"], ["field", "Fields"], ["energy", "Energy"]]

## Card name -> baked face texture, from the game.
var faces := {}
## The deck to open on.
var start_id := ""

var deck := {}
var tab := "deck"
var f_type := ""
var f_elem := ""
var f_text := ""

var list_box: VBoxContainer
var name_edit: LineEdit
var about_edit: LineEdit
var about_lbl: Label
var count_lbl: Label
var problems_lbl: Label
var rows_scroll: ScrollContainer
var rows_box: VBoxContainer
var tab_btns := {}
var filter_row: HBoxContainer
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


# ── building blocks ──────────────────────────────────────────────────────────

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


## A button. `accent` is its colour when lit: hovered, or held down as a tab.
func _button(text: String, fsize := 19, accent := Color(0.85, 0.5, 0.08)) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_override("font", CardFace.title_font())
	b.add_theme_font_size_override("font_size", fsize)
	b.add_theme_color_override("font_disabled_color", Color(0.42, 0.44, 0.5))
	for st: String in ["normal", "hover", "pressed", "disabled", "hover_pressed"]:
		var sb := _style(Color(0.14, 0.16, 0.22), Color(0.26, 0.29, 0.38), 8, 1, 7)
		sb.content_margin_left = 12
		sb.content_margin_right = 12
		match st:
			"hover":
				sb.bg_color = Color(0.2, 0.23, 0.32)
				sb.border_color = accent
			"pressed", "hover_pressed":
				sb.bg_color = accent.darkened(0.25)
				sb.border_color = accent.lightened(0.3)
			"disabled":
				sb.bg_color = Color(0.09, 0.1, 0.13)
		b.add_theme_stylebox_override(st, sb)
	return b


func _edit(placeholder: String, fsize: int) -> LineEdit:
	var e := LineEdit.new()
	e.placeholder_text = placeholder
	e.add_theme_font_override("font", CardFace.title_font())
	e.add_theme_font_size_override("font_size", fsize)
	e.add_theme_color_override("font_uneditable_color", GOLD)
	e.add_theme_stylebox_override("normal", _style(Color(0.09, 0.1, 0.14), Color(0.26, 0.29, 0.38), 8, 1, 6))
	e.add_theme_stylebox_override("focus", _style(Color(0.09, 0.1, 0.14), GOLD, 8, 1, 6))
	e.add_theme_stylebox_override("read_only", _style(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 8, 0, 6))
	return e


func _column(parent: Node, width: float, grow: bool) -> VBoxContainer:
	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", _style(Color(0.05, 0.06, 0.09, 0.97), Color(0.2, 0.23, 0.31)))
	pc.custom_minimum_size.x = width
	if grow:
		pc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(pc)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	pc.add_child(vb)
	return vb


func _scroll(parent: Node) -> ScrollContainer:
	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	parent.add_child(sc)
	return sc


func _clear(box: Node) -> void:
	for c: Node in box.get_children():
		box.remove_child(c)
		c.queue_free()


# ── layout ───────────────────────────────────────────────────────────────────

func _ready() -> void:
	layer = 5
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(root)
	var bg := ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.02, 0.025, 0.04, 0.93)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(bg)
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side: String in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 20)
	root.add_child(margin)
	var cols := HBoxContainer.new()
	cols.add_theme_constant_override("separation", 14)
	margin.add_child(cols)

	# 1: the decks.
	var c1 := _column(cols, 250, false)
	_label(c1, "Decks", 28, GOLD)
	list_box = VBoxContainer.new()
	list_box.add_theme_constant_override("separation", 5)
	list_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll(c1).add_child(list_box)
	var acts := HBoxContainer.new()
	acts.add_theme_constant_override("separation", 6)
	c1.add_child(acts)
	var new_btn := _button("New")
	new_btn.tooltip_text = "Start an empty deck of your own"
	new_btn.pressed.connect(_on_new)
	copy_btn = _button("Copy")
	copy_btn.tooltip_text = "Make your own copy of this deck, which you can change"
	copy_btn.pressed.connect(_on_copy)
	del_btn = _button("Delete", 19, Color(0.85, 0.25, 0.2))
	del_btn.pressed.connect(_on_delete)
	for b: Button in [new_btn, copy_btn, del_btn]:
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		acts.add_child(b)

	# 2: the chosen deck.
	var c2 := _column(cols, 360, false)
	name_edit = _edit("Deck name", 25)
	name_edit.max_length = 40
	name_edit.text_changed.connect(func(_t: String) -> void: _on_renamed())
	c2.add_child(name_edit)
	about_edit = _edit("What is this deck about?", 15)
	about_edit.max_length = 160
	about_edit.add_theme_font_override("font", CardFace.text_font())
	about_edit.text_changed.connect(func(_t: String) -> void: _on_renamed())
	c2.add_child(about_edit)
	about_lbl = _label(c2, "", 15, INK, false)
	about_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	count_lbl = _label(c2, "", 20, INK)
	problems_lbl = _label(c2, "", 15, BAD, false)
	problems_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rows_scroll = _scroll(c2)
	rows_box = VBoxContainer.new()
	rows_box.add_theme_constant_override("separation", 2)
	rows_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rows_scroll.add_child(rows_box)

	# 3: cards.
	var c3 := _column(cols, 460, true)
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 6)
	c3.add_child(tabs)
	for t: Array in [["deck", "This deck"], ["pool", "All cards"]]:
		var b := _button(t[1], 21)
		b.toggle_mode = true
		var id: String = t[0]
		b.pressed.connect(func() -> void: _set_tab(id))
		tabs.add_child(b)
		tab_btns[id] = b
	search = _edit("Search name or rules text", 17)
	search.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	search.clear_button_enabled = true
	search.text_changed.connect(func(t: String) -> void:
		f_text = t
		_fill_grid()
	)
	tabs.add_child(search)
	filter_row = HBoxContainer.new()
	filter_row.add_theme_constant_override("separation", 4)
	c3.add_child(filter_row)
	for t: Array in TYPE_TABS:
		var b := _button(t[1], 15)
		b.toggle_mode = true
		var id: String = t[0]
		b.pressed.connect(func() -> void:
			f_type = id
			_fill_grid()
		)
		filter_row.add_child(b)
		type_btns[id] = b
	var elem_row := HBoxContainer.new()
	elem_row.add_theme_constant_override("separation", 4)
	c3.add_child(elem_row)
	for e: String in Decks.ELEM_ORDER:
		var b := _button(e.capitalize(), 15, DB.ELEM[e])
		b.toggle_mode = true
		b.add_theme_color_override("font_color", (DB.ELEM[e] as Color).lightened(0.35))
		b.pressed.connect(func() -> void:
			f_elem = "" if f_elem == e else e
			_fill_grid()
		)
		elem_row.add_child(b)
		elem_btns[e] = b
	grid_scroll = _scroll(c3)
	grid = GridContainer.new()
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 6)
	grid_scroll.add_child(grid)
	grid_scroll.resized.connect(_fit_grid)
	hint_lbl = _label(c3, "", 16, DIM, false)
	hint_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	# 4: the card under the mouse, the deck's numbers, Play.
	var c4 := _column(cols, 300, false)
	preview = TextureRect.new()
	preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	preview.custom_minimum_size = Vector2(276, 386)
	preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c4.add_child(preview)
	stats_lbl = _label(c4, "", 16, INK, false)
	stats_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stats_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	play_btn = _button("Done", 28)
	play_btn.tooltip_text = "Back to deck selection"
	play_btn.custom_minimum_size.y = 64
	play_btn.add_theme_stylebox_override("normal", _style(Color(0.85, 0.5, 0.08), Color(1.0, 0.85, 0.5), 12, 3, 8))
	play_btn.add_theme_stylebox_override("hover", _style(Color(1.0, 0.62, 0.12), Color(1.0, 0.95, 0.75), 12, 3, 8))
	play_btn.pressed.connect(_on_play)
	c4.add_child(play_btn)

	var start := Decks.find(start_id)
	_select(start if not start.is_empty() else Decks.all()[0])


func _fit_grid() -> void:
	grid.columns = maxi(int((grid_scroll.size.x - 10.0) / 148.0), 1)


# ── filling in ───────────────────────────────────────────────────────────────

## Show `d`. Ready-made decks open on their own cards, yours on the pool to build from.
func _select(d: Dictionary, to_pool := false) -> void:
	deck = d
	_del_armed = false
	tab = "pool" if to_pool else "deck"
	name_edit.text = deck.name
	about_edit.text = deck.about
	name_edit.editable = deck.user
	about_edit.editable = deck.user
	about_edit.visible = deck.user
	about_lbl.text = deck.about
	about_lbl.visible = not deck.user and deck.about != ""
	_fill_list()
	_fill_deck()
	_fill_grid()
	# Until the mouse is over a card, show the deck's first one.
	var first := Decks.rows(deck)
	preview.texture = faces.get(first[0].card.name) if not first.is_empty() else null


func _fill_list() -> void:
	_clear(list_box)
	var all := Decks.all()
	var shown_mine := false
	var shown_made := false
	for d: Dictionary in all:
		if d.user and not shown_mine:
			shown_mine = true
			_label(list_box, "Your decks", 15, DIM)
		elif not d.user and not shown_made:
			shown_made = true
			_label(list_box, "Ready-made", 15, DIM)
		var el := Decks.elems(d)
		var col: Color = DB.ELEM[el[0]] if not el.is_empty() else Color(0.5, 0.5, 0.55)
		var b := _button(d.name, 18, col)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		b.toggle_mode = true
		b.button_pressed = d.id == deck.id
		b.tooltip_text = d.about
		if not Decks.legal(d):
			b.add_theme_color_override("font_color", BAD)
			b.add_theme_color_override("font_pressed_color", BAD)
		# A strip in the deck's colours down the left edge.
		for st: String in ["normal", "hover", "pressed", "hover_pressed"]:
			var sb: StyleBoxFlat = b.get_theme_stylebox(st)
			sb.border_width_left = 7
			sb.border_color = col if st != "normal" else col.darkened(0.25)
		var picked := d
		b.pressed.connect(func() -> void: _select(picked))
		list_box.add_child(b)
	copy_btn.disabled = deck.is_empty()
	del_btn.disabled = not deck.get("user", false)
	del_btn.text = "Really?" if _del_armed else "Delete"


## The middle column and everything that depends on what is in the deck.
func _fill_deck() -> void:
	var keep := rows_scroll.scroll_vertical
	_clear(rows_box)
	for sec: Dictionary in Decks.sections(deck):
		var head := _label(rows_box, "%s  ·  %d" % [sec.title, sec.n], 17, GOLD)
		head.custom_minimum_size.y = 30
		head.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
		for r: Dictionary in sec.rows:
			rows_box.add_child(_row(r.card, r.n))
	# Cards the catalogue no longer has still need a way out of the deck.
	for k: String in deck.cards:
		if DB.by_name(k).is_empty():
			rows_box.add_child(_row({"name": k, "elem": "neutral", "type": "?"}, deck.cards[k]))
	if deck.cards.is_empty():
		var l := _label(rows_box, "This deck is empty. Click cards under All cards to put them in.", 16, DIM, false)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rows_scroll.set_deferred("scroll_vertical", keep)

	var n := Decks.count(deck)
	var probs := Decks.problems(deck)
	count_lbl.text = "%d / %d cards" % [n, Decks.SIZE]
	count_lbl.add_theme_color_override("font_color", GOOD if probs.is_empty() else (BAD if n > Decks.SIZE else INK))
	problems_lbl.text = "\n".join(probs.slice(0, 4)) + ("\n… and %d more" % (probs.size() - 4) if probs.size() > 4 else "")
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


func _row(d: Dictionary, n: int) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	row.mouse_filter = Control.MOUSE_FILTER_STOP
	var card_name: String = d.name
	row.mouse_entered.connect(func() -> void: _show(card_name))
	var chip := ColorRect.new()
	chip.color = DB.ELEM[d.elem]
	chip.custom_minimum_size = Vector2(6, 24)
	chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(chip)
	var cnt := _label(row, "%d" % n, 18, GOLD)
	cnt.custom_minimum_size.x = 24
	cnt.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var nm := _label(row, card_name, 17, INK if d.type != "?" else BAD, false)
	nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nm.clip_text = true
	var info := ""
	if d.type == "unit":
		info = ("Basic" if d.stage == 0 else "Stage %d" % d.stage) + ("  Prime" if int(d.get("prize", 1)) > 1 else "")
	elif d.type == "tactic":
		info = "Tactic  Divine" if d.kind == "divine" else "Tactic  Cantrip"
	_label(row, info, 14, DIM, false)
	if deck.user:
		var minus := _button("−", 16)
		minus.custom_minimum_size.x = 30
		minus.pressed.connect(func() -> void: _take(card_name))
		row.add_child(minus)
		var plus := _button("+", 16)
		plus.custom_minimum_size.x = 30
		plus.disabled = not Decks.can_add(deck, card_name)
		plus.pressed.connect(func() -> void: _put(card_name))
		row.add_child(plus)
	return row


func _fill_grid() -> void:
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
		grid.add_child(_cell(d))
	_fit_grid()
	_badge_all()
	grid_scroll.set_deferred("scroll_vertical", keep)
	if cards.is_empty():
		hint_lbl.text = "No cards match." if tab == "pool" or not deck.cards.is_empty() else "Nothing in this deck yet."
	elif deck.user:
		hint_lbl.text = "Left click a card to put a copy in the deck, right click to take one out. Changes are saved as you go."
	else:
		hint_lbl.text = "Ready-made decks cannot be changed. Press Copy to make one of your own from this deck."


func _cell(d: Dictionary) -> Control:
	var cell := VBoxContainer.new()
	cell.add_theme_constant_override("separation", 0)
	var tb := TextureButton.new()
	tb.texture_normal = faces.get(d.name)
	tb.ignore_texture_size = true
	tb.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	tb.custom_minimum_size = Vector2(140, 196)
	tb.focus_mode = Control.FOCUS_NONE
	var card_name: String = d.name
	tb.mouse_entered.connect(func() -> void: _show(card_name))
	tb.gui_input.connect(func(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed:
			if e.button_index == MOUSE_BUTTON_LEFT:
				_put(card_name)
			elif e.button_index == MOUSE_BUTTON_RIGHT:
				_take(card_name)
	)
	cell.add_child(tb)
	var badge := _label(cell, "", 16, INK)
	badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	badge.custom_minimum_size = Vector2(140, 22)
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
		badge.add_theme_color_override("font_color", GOLD if n > 0 else DIM)
		tb.modulate = Color.WHITE if tab == "deck" or n > 0 or not deck.user else Color(0.72, 0.72, 0.78)


func _show(card: String) -> void:
	if faces.has(card):
		preview.texture = faces[card]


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
	_changed()


func _take(card: String) -> void:
	if not deck.user:
		_say(Decks.why_not(deck, card))
		return
	if Decks.remove(deck, card):
		_changed()


## Save the deck and redraw what depends on its cards.
func _changed() -> void:
	var err := Decks.save(deck)
	_fill_deck()
	if tab == "deck":
		_fill_grid()
	else:
		_badge_all()
	if err != "":
		_say(err)


func _say(msg: String) -> void:
	hint_lbl.text = msg
	hint_lbl.add_theme_color_override("font_color", BAD)
	var tw := create_tween()
	tw.tween_interval(1.6)
	tw.tween_callback(func() -> void: hint_lbl.add_theme_color_override("font_color", DIM))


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
	_select(Decks.find("fever-dream"))
	await pause.call(1.5)
	_on_copy()
	await pause.call(1.0)
	f_elem = "void"
	_fill_grid()
	await pause.call(1.0)
	_put("Mirror Cat")
	for i in 3:
		_take("Coalback Pup")
	_take("Starless Loft")
	for i in 3:
		_put("Mirror Cat")
	await pause.call(1.5)
	_take("Candle Novice")
	_take("Candle Novice")
	_take("Candle Novice")
	_set_tab("deck")
	await pause.call(1.5)
	f_elem = ""
	_on_delete()
	await pause.call(0.5)
	_on_delete()
	await pause.call(0.5)
	_select(Decks.find("wide-net"))
	await pause.call(1.0)
	_on_play()
