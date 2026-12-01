class_name DeckScreen
extends CanvasLayer
## The deck editor, opened from the deck selection screen (DeckSelect) on one deck. All
## the rules live in Decks; this only draws.
##
## On the left, under a bar of filters, is the grid of cards: the whole pool, or only
## the deck's own. On the right is the deck itself as a list of strips, one for each
## card, with its name, numbers and the Done button. The card under the mouse is shown
## large beside it.
##
## Things move to show what happened: the cards are dealt into the grid, a card grows
## under the mouse, a copy put into the deck flies across to its strip in the list, the
## strip and the numbers that changed flash and swell, and what cannot be done shakes.
##
## Both lists can be swiped: hold the left button and move up or down (DragScroll).
## In the grid, a left click puts a copy of the card into the deck and a right click
## takes one out. In the list it is the other way round: a left click takes one out and
## a right click adds one. Your own decks are saved as you change them; a ready-made
## deck can only be looked at, or copied into one of your own.

## Done was pressed. `id` is the deck that was being shown.
signal done(id: String)

const TYPE_TABS := [
	["unit",
		"Creatures", #i18n
		"icon_creature"],
	["tactic",
		"Tactics", #i18n
		"icon_tactic"],
	["gear",
		"Relics", #i18n
		"icon_gear"],
	["field",
		"Domains", #i18n
		"icon_field"],
	["energy",
		"Crystals", #i18n
		"icon_energy"],
]
## A card in the grid, and a strip in the deck list.
## A creature's stage as the card list names it: shown as tr(STAGE_NAME[stage]).
const STAGE_NAME := [
	"Base", #i18n
	"Ascended", #i18n
	"Exalted", #i18n
]

const CELL := Vector2(164, 229)
const PILL_H := 36.0

## Card name -> baked face texture, from the game.
var faces := {}
## The deck to open on.
var start_id := ""

var deck := {}
## Whether the grid shows only the deck's own cards.
var only_deck := false
var f_type := ""
var f_elem := ""
var f_text := ""

var banner: Control
var name_edit: LineEdit
var about_edit: LineEdit
var about_lbl: Label
var count_lbl: Label
var count_bar: ProgressBar
var problems_lbl: Label
var rows_scroll: ScrollContainer
var rows_box: VBoxContainer
var types_row: HBoxContainer
var stats_lbl: Label
## The switch over the grid: the deck's own cards, or the whole Library.
var only_btn: Button
var lib_btn: Button
var all_btn: Button
var type_btns := {}
var elem_btns := {}
var search: LineEdit
var grid_scroll: ScrollContainer
var grid: GridContainer
var hint_lbl: Label
var preview: TextureRect
var copy_btn: Button
var play_btn: Button
## Card name -> [picture, the pips under it, the count beside them].
var _cells := {}
## Card name -> how many copies its pips last showed, to see which one changed.
var _shown := {}
## Card name -> its strip in the deck list.
var _pills := {}
var _root: Control
var _count := -1
var _grid_swipe: DragScroll
var _list_swipe: DragScroll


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
	_root = root
	UiKit.background(root, 0.55)
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side: String in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 22)
	root.add_child(margin)
	var cols := HBoxContainer.new()
	cols.add_theme_constant_override("separation", 18)
	margin.add_child(cols)

	# The cards: filters above, the grid, a line of help below.
	var left := VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.add_theme_constant_override("separation", 10)
	cols.add_child(left)
	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation", 6)
	left.add_child(bar)
	var glass := UiKit.icon(UiKit.tex("icon_search"), 26)
	glass.modulate = UiKit.DIM
	bar.add_child(glass)
	search = UiKit.edit(tr("Search name or rules text"), 18, false)
	# The search box takes the room the buttons leave, so the bar fits in every language
	# and the deck list beside it stays on screen.
	search.custom_minimum_size = Vector2(220, 46)
	search.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	search.clear_button_enabled = true
	search.text_changed.connect(func(t: String) -> void:
		f_text = t
		_fill_grid())
	bar.add_child(search)
	var gap1 := Control.new()
	gap1.custom_minimum_size.x = 10
	bar.add_child(gap1)
	all_btn = UiKit.button(tr("All"), 17, false, true)
	all_btn.tooltip_text = tr("Every kind of card")
	all_btn.pressed.connect(func() -> void:
		f_type = ""
		_fill_grid(true))
	bar.add_child(all_btn)
	for t: Array in TYPE_TABS:
		var b := UiKit.icon_toggle(UiKit.tex(t[2]), tr(t[1]))
		var id: String = t[0]
		b.pressed.connect(func() -> void:
			f_type = "" if f_type == id else id
			_fill_grid(true))
		bar.add_child(b)
		type_btns[id] = b
	var gap2 := Control.new()
	gap2.custom_minimum_size.x = 10
	bar.add_child(gap2)
	for e: String in Decks.ELEM_ORDER:
		var b := UiKit.icon_toggle(CardFace.energy_icon(e, 64), tr(DB.elem_name(e)))
		b.pressed.connect(func() -> void:
			f_elem = "" if f_elem == e else e
			_fill_grid(true))
		bar.add_child(b)
		elem_btns[e] = b
	var gap3 := Control.new()
	gap3.custom_minimum_size.x = 10
	bar.add_child(gap3)
	# Two sides of one switch, one of them always lit: pressing the lit one keeps it.
	# It has a row of its own over the filters: the filter bar has no room left for it
	# in the longer languages, and it changes what the whole grid shows.
	var pair := HBoxContainer.new()
	pair.add_theme_constant_override("separation", 2)
	left.add_child(pair)
	left.move_child(pair, bar.get_index())
	only_btn = UiKit.button(tr("Your Deck"), 17, false, true)
	only_btn.tooltip_text = tr("Show only the cards this deck has")
	only_btn.pressed.connect(func() -> void: _set_only(true))
	pair.add_child(only_btn)
	lib_btn = UiKit.button(tr("Library"), 17, false, true)
	lib_btn.tooltip_text = tr("Show every card, to choose what goes in the deck")
	lib_btn.pressed.connect(func() -> void: _set_only(false))
	pair.add_child(lib_btn)
	UiKit.divider(left)
	grid_scroll = ScrollContainer.new()
	grid_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	grid_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left.add_child(grid_scroll)
	grid = GridContainer.new()
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 8)
	grid_scroll.add_child(grid)
	grid_scroll.resized.connect(_fit_grid)
	_grid_swipe = DragScroll.on(grid_scroll)
	hint_lbl = UiKit.label(left, "", 16, UiKit.DIM, false)
	hint_lbl.clip_text = true

	# The deck.
	var right := UiKit.panel(cols, 420, false, 24)
	right.add_theme_constant_override("separation", 6)
	banner = Control.new()
	banner.custom_minimum_size = Vector2(0, 104)
	banner.clip_contents = true
	right.add_child(banner)
	about_edit = UiKit.edit(tr("What is this deck about?"), 15, false)
	about_edit.max_length = 160
	about_edit.text_changed.connect(func(_t: String) -> void: _on_renamed())
	right.add_child(about_edit)
	about_lbl = UiKit.label(right, "", 15, UiKit.INK, false)
	about_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	about_lbl.max_lines_visible = 2
	var count_row := HBoxContainer.new()
	count_row.add_theme_constant_override("separation", 10)
	right.add_child(count_row)
	count_lbl = UiKit.label(count_row, "", 22, UiKit.INK)
	count_lbl.custom_minimum_size.x = 86
	count_bar = ProgressBar.new()
	count_bar.max_value = Decks.SIZE
	count_bar.show_percentage = false
	count_bar.custom_minimum_size.y = 12
	count_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	count_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	count_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	count_bar.add_theme_stylebox_override("background", UiKit.flat(Color(0.02, 0.03, 0.06, 0.8), Color(0.72, 0.82, 1.0, 0.2), 6, 1, 0))
	count_row.add_child(count_bar)
	problems_lbl = UiKit.label(right, "", 14, UiKit.BAD, false)
	problems_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	problems_lbl.max_lines_visible = 3
	rows_scroll = ScrollContainer.new()
	rows_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	rows_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right.add_child(rows_scroll)
	_list_swipe = DragScroll.on(rows_scroll)
	rows_box = VBoxContainer.new()
	rows_box.add_theme_constant_override("separation", 3)
	rows_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rows_scroll.add_child(rows_box)
	UiKit.divider(right)
	types_row = HBoxContainer.new()
	types_row.alignment = BoxContainer.ALIGNMENT_CENTER
	types_row.add_theme_constant_override("separation", 4)
	right.add_child(types_row)
	stats_lbl = UiKit.label(right, "", 13, UiKit.DIM, false)
	stats_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stats_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var ends := HBoxContainer.new()
	ends.add_theme_constant_override("separation", 8)
	right.add_child(ends)
	copy_btn = UiKit.button(tr("Copy"), 19)
	copy_btn.icon = UiKit.tex("icon_copy")
	copy_btn.custom_minimum_size = Vector2(124, 60)
	copy_btn.tooltip_text = tr("Make your own copy of this deck, which you can change")
	copy_btn.pressed.connect(_on_copy)
	ends.add_child(copy_btn)
	play_btn = UiKit.button(tr("Done"), 28, true)
	play_btn.tooltip_text = tr("Back to the decks")
	play_btn.custom_minimum_size.y = 60
	play_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	play_btn.pressed.connect(_on_play)
	ends.add_child(play_btn)
	preview = UiKit.make_preview(root)

	var start := Decks.find(start_id)
	_select(start if not start.is_empty() else Decks.all()[0])
	# The screen arrives: the bar fades in and the deck's panel follows.
	UiKit.appear(bar, 0.0, 0.3)
	UiKit.appear(right.get_parent(), 0.08, 0.35)


func _fit_grid() -> void:
	grid.columns = maxi(int((grid_scroll.size.x - 14.0 + 12.0) / (CELL.x + 12.0)), 1)


# ── filling in ───────────────────────────────────────────────────────────────

## Show `d`. A ready-made deck, or one with cards in it, opens on its own cards; an
## empty deck of yours opens on the pool to build from.
func _select(d: Dictionary) -> void:
	deck = d
	only_deck = not deck.user or not deck.cards.is_empty()
	preview.visible = false
	about_edit.text = deck.about
	about_edit.visible = deck.user
	about_lbl.text = deck.about
	about_lbl.visible = not deck.user and deck.about != ""
	_shown = {}
	_count = -1
	_fill_banner()
	_fill_deck()
	_fill_grid(true)


## The head of the deck panel: the key card's picture with the deck's name over it.
func _fill_banner() -> void:
	_clear(banner)
	var art := UiKit.box({"tex": UiKit.art(Decks.cover(deck)), "radius": 12.0, "rim": Color(1, 1, 1, 0.22), "shade": Color(0.03, 0.04, 0.08, 0.95), "shade_from": 0.2, "tex_zoom": 1.14})
	UiKit.fill(banner, art)
	UiKit.glide(art, {"tex_zoom": 1.0}, 0.7)
	UiKit.appear(art, 0.0, 0.25)
	name_edit = UiKit.edit(tr("Deck name"), 26)
	name_edit.max_length = 40
	name_edit.text = deck.name
	name_edit.editable = deck.user
	name_edit.add_theme_color_override("font_color", UiKit.GOLD)
	name_edit.add_theme_stylebox_override("normal", UiKit.flat(Color(0, 0, 0, 0.25), Color(1.0, 0.85, 0.5, 0.3), 10, 1, 8))
	name_edit.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	name_edit.offset_left = 6
	name_edit.offset_right = -6
	name_edit.offset_top = -52
	name_edit.offset_bottom = -6
	name_edit.text_changed.connect(func(_t: String) -> void:
		_fit_name()
		_on_renamed())
	banner.add_child(name_edit)
	_fit_name()


## A long deck name is written smaller, so all of it shows.
func _fit_name() -> void:
	var fsize := 26
	while fsize > 15 and CardFace.title_font().get_string_size(name_edit.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize).x > 336.0:
		fsize -= 1
	name_edit.add_theme_font_size_override("font_size", fsize)


## The deck list and everything that depends on what is in the deck. `changed` is the
## card that was just put in or taken out: its strip flashes.
func _fill_deck(changed := "", added := true) -> void:
	var keep := rows_scroll.scroll_vertical
	_clear(rows_box)
	_pills = {}
	for sec: Dictionary in Decks.sections(deck):
		var head := UiKit.label(rows_box, "%s  ·  %d" % [sec.title, sec.n], 16, UiKit.GOLD)
		head.custom_minimum_size.y = 28
		head.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
		for r: Dictionary in sec.rows:
			rows_box.add_child(_pill(r.card, r.n))
	# Cards the catalogue no longer has still need a way out of the deck.
	for k: String in deck.cards:
		if DB.by_name(k).is_empty():
			rows_box.add_child(_pill({"name": k, "elem": "neutral", "type": "?"}, deck.cards[k]))
	if deck.cards.is_empty():
		var l := UiKit.label(rows_box, tr("This deck is empty. Click cards on the left to put them in."), 16, UiKit.DIM, false)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rows_scroll.set_deferred("scroll_vertical", keep)

	var n := Decks.count(deck)
	var probs := Decks.problems(deck)
	var col := UiKit.GOOD if probs.is_empty() else (UiKit.BAD if n > Decks.SIZE else UiKit.GOLD)
	count_lbl.text = "%d / %d" % [n, Decks.SIZE]
	count_lbl.add_theme_color_override("font_color", col)
	if _count < 0:
		count_bar.value = 0
		UiKit.tween(count_bar, "value", float(mini(n, Decks.SIZE)), 0.6, Tween.TRANS_CUBIC, Tween.EASE_OUT, 0.15)
	elif n != _count:
		UiKit.tween(count_bar, "value", float(mini(n, Decks.SIZE)), 0.25, Tween.TRANS_CUBIC)
		UiKit.pop(count_lbl, 1.18, 0.28)
	_count = n
	if changed != "" and _pills.has(changed):
		_flash(_pills[changed], added)
	count_bar.add_theme_stylebox_override("fill", UiKit.flat(col.darkened(0.15), Color(0, 0, 0, 0), 6, 0, 0))
	problems_lbl.text = "\n".join(probs.slice(0, 2)) + ("\n" + tr("… and %d more") % (probs.size() - 2) if probs.size() > 2 else "")
	problems_lbl.tooltip_text = "\n".join(probs)
	problems_lbl.visible = not probs.is_empty()

	var s := Decks.stats(deck)
	_clear(types_row)
	for t: Array in TYPE_TABS:
		if s.types.has(t[0]):
			var ic := UiKit.icon(UiKit.tex(t[2]), 22)
			ic.tooltip_text = tr(t[1])
			types_row.add_child(ic)
			ic.modulate = UiKit.GOLD
			var c := UiKit.label(types_row, "%d" % s.types[t[0]], 17, UiKit.INK)
			c.custom_minimum_size.x = 30
	# Energy the attacks ask for against the Energy cards that pay for it.
	var parts: Array = []
	for e: String in Decks.ELEM_ORDER:
		var need := int(s.costs.get(e, 0))
		var have := int(s.energy.get(e, 0))
		if need > 0 or have > 0:
			parts.append(tr("%s %d of %d%s") % [tr(DB.elem_name(e)), have, need, " " + tr("(none!)") if need > 0 and have == 0 and s.special == 0 else ""])
	stats_lbl.text = tr("Base creatures %d.  Crystals against costs: %s.") % [s.basics, ", ".join(parts)] if not parts.is_empty() else ""
	stats_lbl.visible = stats_lbl.text != ""
	copy_btn.visible = not deck.user


## One strip of the deck list: how many, the element, the name, and a slice of the
## card's picture fading in from the right.
func _pill(d: Dictionary, n: int) -> Control:
	var col: Color = DB.col(d.elem)
	var row := Control.new()
	row.custom_minimum_size = Vector2(0, PILL_H)
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.clip_contents = true
	row.mouse_filter = Control.MOUSE_FILTER_STOP
	var card_name: String = d.name
	var base := Color(0.07, 0.085, 0.14)
	var art: Control = null
	var bg := Panel.new()
	var sb := UiKit.flat(base, col.darkened(0.1), 8, 0, 0)
	sb.border_width_left = 4
	bg.add_theme_stylebox_override("panel", sb)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(bg)
	if d.type != "?":
		art = UiKit.cover(UiKit.art(d), Vector2.ZERO, Vector2.ONE)
		art.set_anchors_preset(Control.PRESET_RIGHT_WIDE)
		art.offset_left = -170
		art.offset_right = 0
		row.add_child(art)
		var veil := UiKit.fade(base, Color(base, 0.1))
		veil.set_anchors_preset(Control.PRESET_RIGHT_WIDE)
		veil.offset_left = -171
		veil.offset_right = 0
		row.add_child(veil)
	var line := HBoxContainer.new()
	line.set_anchors_preset(Control.PRESET_FULL_RECT)
	line.offset_left = 12
	line.offset_right = -16
	line.add_theme_constant_override("separation", 6)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(line)
	var cnt := UiKit.label(line, "%d×" % n, 18, UiKit.GOLD)
	cnt.custom_minimum_size.x = 30
	# A Tactic has no element: it shows the Tactic mark, not an element's crystal.
	line.add_child(UiKit.icon(UiKit.tex("icon_tactic"), 22) if d.type == "tactic" else UiKit.icon(CardFace.energy_icon(d.elem, 44), 22))
	var nm := UiKit.label(line, card_name, 17, UiKit.INK if d.type != "?" else UiKit.BAD)
	nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nm.clip_text = true
	nm.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	nm.add_theme_constant_override("shadow_offset_x", 1)
	nm.add_theme_constant_override("shadow_offset_y", 1)
	var info := ""
	if d.type == "unit":
		info = tr("Prime") if int(d.get("prize", 1)) > 1 else tr(STAGE_NAME[clampi(int(d.stage), 0, 2)])
	elif d.type == "tactic":
		info = tr("Divine") if d.kind == "divine" else ""
	if info != "":
		var tag := UiKit.label(line, info, 13, Color.WHITE)
		tag.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 1))
		tag.add_theme_constant_override("shadow_offset_x", 1)
		tag.add_theme_constant_override("shadow_offset_y", 1)
	# Under the mouse the strip lightens and its picture slides out a little further.
	var glow := ColorRect.new()
	glow.color = Color(col.lightened(0.3), 0.0)
	glow.set_anchors_preset(Control.PRESET_FULL_RECT)
	glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(glow)
	row.set_meta("glow", glow)
	row.set_meta("count", cnt)
	if d.type == "?":
		row.tooltip_text = tr("%s is not a card. Click to take it out of the deck.") % card_name
	row.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	row.mouse_entered.connect(func() -> void:
		row.create_tween().tween_property(sb, "bg_color", base.lightened(0.14), 0.12)
		UiKit.tween(line, "offset_left", 18.0, 0.16, Tween.TRANS_BACK)
		if art != null:
			UiKit.tween(art, "offset_left", -200.0, 0.2)
		UiKit.show_preview(preview, faces.get(card_name), rows_scroll))
	row.mouse_exited.connect(func() -> void:
		row.create_tween().tween_property(sb, "bg_color", base, 0.2)
		UiKit.tween(line, "offset_left", 12.0, 0.2)
		if art != null:
			UiKit.tween(art, "offset_left", -170.0, 0.25)
		preview.visible = false)
	_pills[card_name] = row
	row.gui_input.connect(func(e: InputEvent) -> void:
		if e is InputEventMouseButton and not _list_swipe.dragging:
			if e.button_index == MOUSE_BUTTON_LEFT and not e.pressed:
				_take(card_name)
			elif e.button_index == MOUSE_BUTTON_RIGHT and e.pressed:
				_put(card_name))
	return row


## `deal` deals the cards in one after another: when the screen opens or the filters
## change, not when a card was only put in or taken out.
func _fill_grid(deal := false) -> void:
	only_btn.button_pressed = only_deck
	lib_btn.button_pressed = not only_deck
	all_btn.button_pressed = f_type == ""
	for id: String in type_btns:
		type_btns[id].button_pressed = id == f_type
	for id: String in elem_btns:
		elem_btns[id].button_pressed = id == f_elem
	var keep := grid_scroll.scroll_vertical
	_clear(grid)
	_cells = {}
	var filter := {"text": f_text}
	if f_type != "":
		filter["type"] = f_type
	if f_elem != "":
		filter["elem"] = f_elem
	var cards: Array = Decks.pool(filter)
	if only_deck:
		cards = cards.filter(func(d: Dictionary) -> bool: return deck.cards.has(d.name))
	var i := 0
	for d: Dictionary in cards:
		grid.add_child(_cell(d))
		# Only the ones that can be on screen: the rest are far down the list.
		if deal and i < 28:
			UiKit.rise(_cells[d.name][0], i * 0.018, 20.0, 0.3)
		i += 1
	_fit_grid()
	_badge_all()
	grid_scroll.set_deferred("scroll_vertical", 0 if deal else keep)
	hint_lbl.add_theme_color_override("font_color", UiKit.DIM)
	if cards.is_empty():
		hint_lbl.text = tr("No cards match.") if not only_deck or not deck.cards.is_empty() else tr("Nothing in this deck yet. Open the Library to see every card.")
	elif deck.user:
		hint_lbl.text = tr("Left click a card to put a copy in the deck, right click to take one out. Changes are saved as you go.")
	else:
		hint_lbl.text = tr("Ready-made decks cannot be changed. Press Copy to make one of your own from this deck.")


## A card in the grid: its face, and under it one pip for each copy the deck may hold,
## lit for the copies it has.
func _cell(d: Dictionary) -> Control:
	var cell := VBoxContainer.new()
	cell.add_theme_constant_override("separation", 2)
	# The card sits in a holder the grid places, so that it is free to grow and move.
	var hold := Control.new()
	hold.custom_minimum_size = CELL
	hold.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cell.add_child(hold)
	var tb := TextureButton.new()
	tb.texture_normal = faces.get(d.name)
	tb.ignore_texture_size = true
	tb.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	tb.size = CELL
	tb.pivot_offset = CELL * 0.5
	tb.focus_mode = Control.FOCUS_NONE
	tb.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var card_name: String = d.name
	tb.mouse_entered.connect(func() -> void:
		cell.z_index = 2
		UiKit.tween(tb, "scale", Vector2.ONE * 1.07, 0.14, Tween.TRANS_BACK)
		UiKit.show_preview(preview, faces.get(card_name), tb))
	tb.mouse_exited.connect(func() -> void:
		cell.z_index = 0
		UiKit.tween(tb, "scale", Vector2.ONE, 0.18)
		preview.visible = false)
	tb.gui_input.connect(func(e: InputEvent) -> void:
		if e is InputEventMouseButton and not _grid_swipe.dragging:
			if e.button_index == MOUSE_BUTTON_LEFT and not e.pressed:
				_put(card_name, tb)
			elif e.button_index == MOUSE_BUTTON_RIGHT and e.pressed:
				_take(card_name, tb))
	hold.add_child(tb)
	var under := HBoxContainer.new()
	under.alignment = BoxContainer.ALIGNMENT_CENTER
	under.add_theme_constant_override("separation", 5)
	under.custom_minimum_size.y = 20
	cell.add_child(under)
	var pips: Array = []
	for i in Decks.COPIES:
		var pip := Panel.new()
		pip.custom_minimum_size = Vector2(22, 6)
		pip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		pip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pip.add_theme_stylebox_override("panel", UiKit.flat(Color.WHITE, Color(0, 0, 0, 0), 3, 0, 0))
		under.add_child(pip)
		pips.append(pip)
	var num := UiKit.label(under, "", 16, UiKit.GOLD)
	_cells[card_name] = [tb, pips, num]
	return cell


## The pips under every card in the grid; cards the deck does not have are dimmed.
func _badge_all() -> void:
	for k: String in _cells:
		var tb: TextureButton = _cells[k][0]
		var pips: Array = _cells[k][1]
		var num: Label = _cells[k][2]
		var n := Decks.copies(deck, k)
		var most := Decks.limit(k)
		# Basic Energy has no limit: a number stands in for the pips.
		var counted := most > Decks.COPIES
		# What is left of the name's four copies once its other levels are counted.
		var room := most - (Decks.named(deck, k) - n)
		var was: int = _shown.get(k, n)
		for i in pips.size():
			var pip: Panel = pips[i]
			pip.visible = not counted and i < maxi(room, n)
			UiKit.tween(pip, "modulate", UiKit.GOLD if i < n else Color(0.5, 0.56, 0.75, 0.3), 0.15)
			# The pip that just lit, or just went out.
			if i == maxi(n, was) - 1 and n != was:
				UiKit.pop(pip, 1.8, 0.3)
		num.visible = counted
		num.text = "× %d" % n if n > 0 else "—"
		num.add_theme_color_override("font_color", UiKit.GOLD if n > 0 else UiKit.DIM)
		if counted and n != was:
			UiKit.pop(num, 1.4, 0.3)
		_shown[k] = n
		# The picture alone is dimmed: the whole card's fade is left to its animations.
		tb.self_modulate = Color.WHITE if only_deck or n > 0 or not deck.user else Color(0.62, 0.64, 0.74)


func _set_only(on: bool) -> void:
	only_deck = on
	_fill_grid(true)


# ── changing the deck ────────────────────────────────────────────────────────

## `from` is what was clicked: a card in the grid sends a copy flying to the deck list,
## and shakes if it may not go in.
func _put(card: String, from: Control = null) -> void:
	var why := Decks.why_not(deck, card)
	if why != "":
		_say(why, from)
		return
	Decks.add(deck, card)
	_changed(card, true)
	if from != null:
		_fly(card, from)


func _take(card: String, from: Control = null) -> void:
	if not deck.user:
		_say(Decks.why_not(deck, card), from)
		return
	# A card the catalogue does not have can never be played: it goes all at once.
	var gone := Decks.drop(deck, card) if DB.by_name(card).is_empty() else Decks.remove(deck, card)
	if gone:
		_changed(card, false)
	elif from != null:
		UiKit.shake(from)


## Save the deck and redraw what depends on its cards.
func _changed(card := "", added := true) -> void:
	var err := Decks.save(deck)
	preview.visible = false
	_fill_deck(card, added)
	if only_deck:
		_fill_grid()
	else:
		_badge_all()
	if err != "":
		_say(err)


## A strip of the deck list whose card was just put in (gold) or taken from (red): it
## lights up and fades back, and its count swells.
func _flash(row: Control, added: bool) -> void:
	var glow: ColorRect = row.get_meta("glow")
	var col := Color(1.0, 0.86, 0.5) if added else Color(1.0, 0.4, 0.32)
	glow.color = Color(col, 0.55)
	UiKit.tween(glow, "color", Color(col, 0.0), 0.5)
	UiKit.pop(row.get_meta("count"), 1.5, 0.35)


## A copy of the card leaves the grid and flies into the deck list, shrinking as it goes.
func _fly(card: String, from: Control) -> void:
	var face: Texture2D = faces.get(card)
	if face == null:
		return
	var ghost := TextureRect.new()
	ghost.texture = face
	ghost.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ghost.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ghost.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ghost.z_index = 30
	var r := from.get_global_rect()
	ghost.size = r.size
	ghost.position = r.position
	ghost.pivot_offset = r.size * 0.5
	_root.add_child(ghost)
	# The strips are laid out a frame after the list is filled.
	await get_tree().process_frame
	var list := rows_scroll.get_global_rect()
	var to := list.get_center()
	if _pills.has(card) and is_instance_valid(_pills[card]):
		var pr: Rect2 = (_pills[card] as Control).get_global_rect()
		to = Vector2(pr.get_center().x, clampf(pr.get_center().y, list.position.y, list.end.y))
	var tw := ghost.create_tween().set_parallel()
	tw.tween_property(ghost, "position", to - r.size * 0.5, 0.38).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(ghost, "scale", Vector2.ONE * 0.22, 0.38).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tw.tween_property(ghost, "rotation", 0.25, 0.38)
	tw.tween_property(ghost, "modulate:a", 0.0, 0.14).set_delay(0.26)
	tw.chain().tween_callback(ghost.queue_free)


## Say why something cannot be done: the line of help turns red and shakes, and so does
## the card that was clicked.
func _say(msg: String, from: Control = null) -> void:
	hint_lbl.text = msg
	hint_lbl.add_theme_color_override("font_color", UiKit.BAD)
	UiKit.pop(hint_lbl, 1.06, 0.25)
	if from != null:
		UiKit.shake(from)
	var tw := create_tween()
	tw.tween_interval(1.6)
	tw.tween_callback(func() -> void: hint_lbl.add_theme_color_override("font_color", UiKit.DIM))


func _on_renamed() -> void:
	if not deck.user or name_edit.text.strip_edges() == "":
		return
	Decks.rename(deck, name_edit.text, about_edit.text)
	Decks.save(deck)


## A name no deck has yet.
func _free_name(base: String) -> String:
	var names: Array = Decks.all().map(func(d: Dictionary) -> String: return d.name)
	var out := base
	var i := 2
	while names.has(out):
		out = "%s %d" % [base, i]
		i += 1
	return out


## Carry on with your own copy of the deck on screen.
func _on_copy() -> void:
	var d := Decks.copy_of(deck, _free_name(tr("%s (copy)") % deck.name))
	Decks.save(d)
	_select(d)


func _on_play() -> void:
	done.emit(deck.id)


# ── scripted run-through ─────────────────────────────────────────────────────

## `--test`: walk through the screen the way a player would, then press Done. It works
## on a copy, which it deletes again, so no deck is left behind.
func demo() -> void:
	var pause := func(t: float) -> void: await get_tree().create_timer(t).timeout
	await pause.call(1.0)
	if not deck.user:
		_on_copy()
		await pause.call(1.0)
	var mine := deck
	var first: Array = deck.cards.keys()
	_set_only(false)
	f_elem = "void"
	_fill_grid(true)
	await pause.call(1.0)
	if not first.is_empty():
		_take(first[0])
		_put(first[0])
	await pause.call(1.0)
	f_elem = ""
	_set_only(true)
	await pause.call(1.0)
	var back: Dictionary = Decks.premade()[0]
	_select(back)
	Decks.delete(mine)
	await pause.call(0.8)
	_on_play()
