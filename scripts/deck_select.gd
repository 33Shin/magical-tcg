class_name DeckSelect
extends CanvasLayer
## The screen before a battle. On the left every deck lies as a small stack of cards,
## its key card's picture on top; the bar above filters them and the bar below copies,
## deletes and opens one. The panel on the right describes the deck chosen and holds
## what a battle needs: the opponent's deck, the battleground, the card back, and Battle.
## Changing a deck's cards happens in the deck editor (DeckScreen), reached from here.
## One deck is the active one, marked on its tile: the deck brought to an online game.
## Opened from the Online screen (`for_online`), the panel only chooses that deck.

## A button was pressed: `action` is "battle", "edit", or "back" for the title screen.
## `mine` is the chosen deck's id; `foe` the opponent's, "" for a random one.
signal chosen(action: String, mine: String, foe: String)

## The active deck's id.
const LAST_FILE := "user://last_deck.txt"
const LAST_GROUND := "user://last_ground.txt"
const LAST_HOST := "user://last_host.txt"
## A deck on screen is a small stack of cards: the room the stack has, and the tile
## with the strip under it for the deck's name.
const BOX := Vector2(176, 268)
const TILE := Vector2(176, 318)
## The card on top of a tile's stack, and how far the two under it are turned, in degrees.
const CARD := Vector2(150, 210)
const CARD_AT := Vector2(13, 44)
const FAN := [-6.0, 5.0]

## Card name -> baked face texture, from the game.
var faces := {}
## The deck to open on ("" = the one played last) and the opponent's deck.
var start_id := ""
var foe_id := ""
## The battleground to play on ("" = a random one). The game reads it back when a
## button is pressed. Asked for with "?", it starts on the one chosen last time.
var ground_id := "?"
## Opened from the Online screen: no battle here, the main button makes the chosen deck
## the active one and goes back.
var for_online := false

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
var edit_btn: Button
var copy_btn: Button
var del_btn: Button
var active_btn: Button
var _active_id := ""
var preview: TextureRect
var _del_armed := false
var _root: Control
var _leaving := false
## The card back in use, and every box on screen that shows it.
var _back_tex: Texture2D
var _backs: Array = []
## The banner's picture, and which deck the panel on the right was last filled for.
var _banner_box: ColorRect
var _shown_id := ""
var _swipe: DragScroll


func _ready() -> void:
	layer = 5
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(root)
	_root = root
	_back_tex = Card.load_back(Hud.card_back())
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
	top.add_child(UiKit.back_button(_back, tr("Back to the Online screen") if for_online else tr("Back to the title screen")))
	var title_gap := Control.new()
	title_gap.custom_minimum_size.x = 10
	top.add_child(title_gap)
	var title := UiKit.label(top, tr("Decks"), 44, UiKit.GOLD)
	title.custom_minimum_size.x = 130
	for k: Array in [["", tr("All")], ["mine", tr("Yours")], ["made", tr("Ready-made")]]:
		var b := UiKit.button(k[1], 18, false, true)
		b.set_meta("cue", "ui_tab")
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
		var b := UiKit.icon_toggle(CardFace.energy_icon(e, 64), tr("Only decks with %s creatures") % tr(DB.elem_name(e)))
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
	edit_btn = UiKit.button(tr("Edit deck"), 20)
	edit_btn.icon = UiKit.tex("icon_edit")
	edit_btn.custom_minimum_size.x = 190
	edit_btn.set_meta("cue", "deck_open")
	edit_btn.pressed.connect(func() -> void: chosen.emit("edit", deck.id, foe_id))
	acts.add_child(edit_btn)
	copy_btn = UiKit.button(tr("Copy"), 20)
	copy_btn.icon = UiKit.tex("icon_copy")
	copy_btn.custom_minimum_size.x = 140
	copy_btn.tooltip_text = tr("Make your own copy of this deck, which you can change")
	copy_btn.set_meta("cue", "deck_copy")
	copy_btn.pressed.connect(_on_copy)
	acts.add_child(copy_btn)
	del_btn = UiKit.button(tr("Delete"), 20)
	del_btn.icon = UiKit.tex("icon_trash")
	del_btn.custom_minimum_size.x = 150
	del_btn.set_meta("cue", "")
	del_btn.pressed.connect(_on_delete)
	acts.add_child(del_btn)
	active_btn = UiKit.button(tr("Set active"), 20)
	active_btn.custom_minimum_size.x = 170
	active_btn.set_meta("cue", "deck_set_active")
	active_btn.pressed.connect(func() -> void: _make_active(deck))
	active_btn.visible = not for_online
	acts.add_child(active_btn)

	# The chosen deck, and the battle.
	var right := UiKit.panel(cols, 456, false, 26)
	right.add_theme_constant_override("separation", 8)
	banner = Control.new()
	banner.custom_minimum_size = Vector2(0, 132)
	banner.clip_contents = true
	banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	right.add_child(banner)
	_banner_box = UiKit.box({"radius": 12.0, "rim": Color(1, 1, 1, 0.22), "shade": Color(0.03, 0.04, 0.08, 0.95), "shade_from": 0.25})
	UiKit.fill(banner, _banner_box)
	name_lbl = UiKit.label(banner, "", 30, UiKit.GOLD)
	name_lbl.position = Vector2(14, 84)
	name_lbl.size = Vector2(384, 42)
	name_lbl.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	name_lbl.clip_text = true
	name_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	name_lbl.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.85))
	name_lbl.add_theme_constant_override("shadow_offset_y", 2)
	kind_lbl = UiKit.label(right, "", 16, UiKit.DIM)
	about_lbl = UiKit.label(right, "", 16, UiKit.INK, false)
	about_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	about_lbl.max_lines_visible = 3
	cards_row = HBoxContainer.new()
	cards_row.add_theme_constant_override("separation", 10)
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
	# An online game's opponent and battleground are not chosen here.
	var foe_lbl := UiKit.label(opts, tr("Opponent"), 17, UiKit.DIM)
	foe_pick = UiKit.picker()
	foe_pick.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	foe_pick.item_selected.connect(func(i: int) -> void: foe_id = foe_pick.get_item_metadata(i))
	opts.add_child(foe_pick)
	var ground_lbl := UiKit.label(opts, tr("Battleground"), 17, UiKit.DIM)
	ground_pick = UiKit.picker()
	ground_pick.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ground_pick.item_selected.connect(func(i: int) -> void: ground_id = ground_pick.get_item_metadata(i))
	opts.add_child(ground_pick)
	for c: Control in [foe_lbl, foe_pick, ground_lbl, ground_pick]:
		c.visible = not for_online
	# The back of every card on the table, with a small picture of the one chosen.
	UiKit.label(opts, tr("Card back"), 17, UiKit.DIM)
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
	back_view.texture = _back_tex
	back_pick.item_selected.connect(func(i: int) -> void:
		Hud.set_card_back(back_pick.get_item_metadata(i))
		_back_tex = Card.load_back(back_pick.get_item_metadata(i))
		back_view.texture = _back_tex
		UiKit.pop(back_view, 1.3)
		# Every stack on screen shows the new back.
		for bx: ColorRect in _backs:
			UiKit.paint(bx, {"tex": _back_tex}))
	# A picker would be as wide as its longest item, and with a long label beside it (in
	# French, say) push the panel off the screen: it shortens its words instead.
	for pick: OptionButton in [foe_pick, ground_pick, back_pick]:
		pick.fit_to_longest_item = false
		pick.clip_text = true
		pick.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		pick.custom_minimum_size.x = 120
	battle_btn = UiKit.button(tr("Use this deck") if for_online else tr("Battle"), 32 if for_online else 36, true)
	battle_btn.custom_minimum_size.y = 76
	battle_btn.set_meta("cue", "deck_confirm" if for_online else "battle_start")
	battle_btn.pressed.connect(func() -> void:
		if for_online:
			if Decks.legal(deck):
				_make_active(deck)
				_back()
		else:
			_go("battle"))
	right.add_child(battle_btn)
	# Battle breathes: its glow swells and fades.
	var breath := battle_btn.create_tween().set_loops()
	var bbg: ColorRect = battle_btn.get_meta("bg")
	breath.tween_property(bbg.material, "shader_parameter/glow", Color(1.0, 0.7, 0.25, 0.75), 1.2).set_trans(Tween.TRANS_SINE)
	breath.tween_property(bbg.material, "shader_parameter/glow", Color(1.0, 0.68, 0.22, 0.3), 1.2).set_trans(Tween.TRANS_SINE)
	preview = UiKit.make_preview(root)

	var all := Decks.all()
	foe_pick.add_item(tr("A random deck"))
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
	ground_pick.add_item(tr("Random"))
	ground_pick.set_item_metadata(0, "")
	for g: String in Ground.ids():
		ground_pick.add_item(Ground.title(g))
		ground_pick.set_item_metadata(ground_pick.item_count - 1, g)
		if g == ground_id:
			ground_pick.select(ground_pick.item_count - 1)
	if ground_pick.selected <= 0:
		ground_id = ""
	_active_id = active_id()
	if start_id == "" or for_online:
		start_id = _active_id
	var start := Decks.find(start_id)
	deck = start if not start.is_empty() else all[0]
	_fill_tiles()
	# The screen arrives: the bars fade in and the panel on the right follows.
	UiKit.appear(top, 0.0, 0.3)
	UiKit.appear(acts, 0.15, 0.3)
	UiKit.appear(right.get_parent(), 0.08, 0.35)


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
	_backs = []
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
	# They are dealt in one after another.
	Sfx.play("deck_deal")
	var i := 0
	for t: Button in tile_grid.get_children():
		UiKit.rise(t.get_meta("body"), minf(i, 16.0) * 0.03)
		i += 1
	if not tiles.has(deck.get("id", "")) and not shown.is_empty():
		deck = shown[0]
	_select(deck)


## A tile's stack of cards: the card on top, drawn with `look`, and the two under it
## fanned out, showing the card back in use. Returns the top card.
func _stack(b: Button, look: Dictionary) -> ColorRect:
	var body := Control.new()
	body.size = TILE
	body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(body)
	var stack := Control.new()
	stack.size = BOX
	stack.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# The stack hangs from a plain 2D node, which is what floats: a Control is put on
	# whole pixels, so one that drifts slowly moves in jumps.
	var lift := Node2D.new()
	body.add_child(lift)
	lift.add_child(stack)
	var at := CARD_AT - Vector2.ONE * UiKit.PAD
	var full := CARD + Vector2.ONE * UiKit.PAD * 2.0
	var backs: Array = []
	for k in 2:
		var back := UiKit.box({"tex": _back_tex, "pad": UiKit.PAD, "radius": 9.0, "rim": Color(1, 1, 1, 0.25), "glow": Color(0, 0, 0, 0.45), "glow_r": 7.0})
		back.position = at
		back.size = full
		back.pivot_offset = Vector2(full.x * 0.5, full.y - UiKit.PAD)
		back.rotation = deg_to_rad(FAN[k])
		stack.add_child(back)
		backs.append(back)
		_backs.append(back)
	var top_look := {"pad": UiKit.PAD, "radius": 9.0, "rim": Color(1, 1, 1, 0.34), "glow": Color(0, 0, 0, 0.55), "glow_r": 8.0, "sheen_every": 2.6}
	top_look.merge(look, true)
	var top := UiKit.box(top_look)
	top.position = at
	top.size = full
	top.pivot_offset = full * 0.5
	stack.add_child(top)
	b.set_meta("body", body)
	b.set_meta("lift", lift)
	b.set_meta("top", top)
	b.set_meta("backs", backs)
	b.set_meta("hov", false)
	b.mouse_entered.connect(func() -> void:
		b.set_meta("hov", true)
		_tile_state(b))
	b.mouse_exited.connect(func() -> void:
		b.set_meta("hov", false)
		_tile_state(b))
	b.toggled.connect(func(_on: bool) -> void: _tile_state(b))
	b.button_down.connect(func() -> void: UiKit.tween(top, "scale", Vector2.ONE * 0.95, 0.07))
	b.button_up.connect(func() -> void: UiKit.tween(top, "scale", Vector2.ONE, 0.3, Tween.TRANS_BACK))
	return top


## A tile as it is now: its stack fans out and its top card lifts under the mouse; the
## chosen deck's top card has a gold rim with a light running round it, and floats.
func _tile_state(b: Button) -> void:
	var on := b.button_pressed
	var hov: bool = b.get_meta("hov")
	var top: ColorRect = b.get_meta("top")
	var backs: Array = b.get_meta("backs")
	UiKit.glide(top, {
		"rim": Color(1.0, 0.86, 0.5, 1.0) if on else Color(1, 1, 1, 0.7 if hov else 0.34),
		"rim_w": 2.6 if on else 1.5,
		"spin": 1.0 if on else 0.0,
		"sheen": 0.7 if on else 0.0,
		"glow": Color(1.0, 0.72, 0.28, 0.6) if on else Color(0, 0, 0, 0.55),
		"lit": 1.0 if hov else 0.0,
	}, 0.2)
	var open := on or hov
	UiKit.tween(top, "position:y", CARD_AT.y - UiKit.PAD - (10.0 if hov else (4.0 if on else 0.0)), 0.22, Tween.TRANS_BACK)
	for k in 2:
		UiKit.tween(backs[k], "rotation", deg_to_rad(FAN[k] * (2.1 if open else 1.0)), 0.26, Tween.TRANS_BACK)
		UiKit.tween(backs[k], "position:x", CARD_AT.x - UiKit.PAD + signf(FAN[k]) * (9.0 if open else 0.0), 0.26, Tween.TRANS_BACK)
	# The chosen deck floats.
	var lift: Node2D = b.get_meta("lift")
	var floating := lift.has_meta("float") and is_instance_valid(lift.get_meta("float"))
	if on and not floating:
		var tw := lift.create_tween().set_loops()
		tw.tween_property(lift, "position:y", -5.0, 1.1).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tw.tween_property(lift, "position:y", 0.0, 1.1).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		lift.set_meta("float", tw)
	elif not on and floating:
		(lift.get_meta("float") as Tween).kill()
		lift.remove_meta("float")
		UiKit.tween(lift, "position:y", 0.0, 0.2)


## A tile's button: it draws nothing itself, its stack of cards shows what it is doing.
func _tile_button(tip: String) -> Button:
	var b := Button.new()
	b.toggle_mode = true
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = TILE
	UiKit.sound(b, "deck_pick")
	b.tooltip_text = tip
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	for st: String in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
		b.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	return b


func _tile_name(b: Button, text: String, col: Color) -> void:
	var nm := UiKit.label(b.get_meta("body"), text, 16, col)
	nm.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	nm.max_lines_visible = 2
	nm.add_theme_constant_override("line_spacing", -2)
	nm.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	nm.add_theme_constant_override("shadow_offset_y", 1)
	nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nm.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	nm.custom_minimum_size = Vector2(TILE.x + 8, TILE.y - BOX.y - 2)
	nm.position = Vector2(-4, BOX.y + 2)
	nm.size = nm.custom_minimum_size
	# 4 px past the card on each side on purpose (less wraps onto a second line); the
	# gap between tiles is wider. --ui-audit is told so.
	nm.set_meta("ui_overhang", 4.0)


func _tile(d: Dictionary) -> Button:
	var b := _tile_button(d.about + ("\n" if d.about != "" else "") + (tr("Double click to edit it") if d.user else tr("Double click to view it")))
	var legal := Decks.legal(d)
	var top := _stack(b, {"tex": UiKit.art(Decks.cover(d)), "shade": Color(0.02, 0.03, 0.07, 0.92), "shade_from": 0.6, "dull": 0.0 if legal else 0.85})
	# The deck's elements along the foot of the card.
	var icons := HBoxContainer.new()
	icons.alignment = BoxContainer.ALIGNMENT_CENTER
	icons.add_theme_constant_override("separation", 3)
	icons.position = Vector2(UiKit.PAD, UiKit.PAD + CARD.y - 34.0)
	icons.size = Vector2(CARD.x, 28.0)
	icons.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for e: String in Decks.elems(d).slice(0, 5):
		icons.add_child(UiKit.icon(CardFace.energy_icon(e, 44), 22))
	top.add_child(icons)
	if d.user or not legal:
		var tag := UiKit.label(top, tr("Yours") if legal else "%d / %d" % [Decks.count(d), Decks.SIZE], 13, UiKit.NAVY if legal else Color.WHITE)
		var chip := UiKit.flat(UiKit.GOLD if legal else Color(0.78, 0.22, 0.17), Color(0, 0, 0, 0), 9, 0, 3)
		chip.content_margin_left = 8
		chip.content_margin_right = 8
		tag.add_theme_stylebox_override("normal", chip)
		tag.position = Vector2(UiKit.PAD + 7, UiKit.PAD + 7)
	_tile_name(b, d.name, Color(0.98, 0.95, 0.88) if legal else UiKit.BAD)
	var on := UiKit.label(top, tr("Active"), 13, UiKit.NAVY)
	var on_chip := UiKit.flat(Color(0.55, 0.9, 0.6), Color(0, 0, 0, 0), 9, 0, 3)
	on_chip.content_margin_left = 8
	on_chip.content_margin_right = 8
	on.add_theme_stylebox_override("normal", on_chip)
	on.position = Vector2(UiKit.PAD + CARD.x - 64, UiKit.PAD + 7)
	on.visible = d.id == _active_id
	b.set_meta("active", on)
	var picked := d
	# Letting go at the end of a swipe is not a click on the tile under the mouse.
	b.pressed.connect(func() -> void: _select(deck if _swipe.dragging else picked))
	# A double click opens the deck: to change it if it is yours, to look through it if not.
	b.gui_input.connect(func(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and e.pressed and Clicks.twice(e, picked.id) and not _swipe.dragging:
			_select(picked)
			Sfx.play("deck_open")
			chosen.emit("edit", picked.id, foe_id))
	return b


## The first tile: start an empty deck of your own and open it in the editor.
func _new_tile() -> Button:
	var b := _tile_button(tr("Start an empty deck of your own"))
	b.set_meta("cue", "deck_new")
	b.toggle_mode = false
	var top := _stack(b, {"top": Color(0.13, 0.16, 0.27, 0.82), "bottom": Color(0.06, 0.08, 0.14, 0.82), "rim": Color(1.0, 0.86, 0.5, 0.55)})
	var plus := UiKit.icon(UiKit.tex("icon_plus"), 64)
	plus.modulate = Color(1.0, 0.86, 0.5, 0.9)
	plus.size = Vector2(64, 64)
	plus.position = (top.size - plus.size) * 0.5
	plus.pivot_offset = plus.size * 0.5
	top.add_child(plus)
	b.mouse_entered.connect(func() -> void:
		UiKit.tween(plus, "rotation", PI * 0.5, 0.35, Tween.TRANS_BACK)
		UiKit.tween(plus, "scale", Vector2.ONE * 1.2, 0.25, Tween.TRANS_BACK))
	b.mouse_exited.connect(func() -> void:
		UiKit.tween(plus, "rotation", 0.0, 0.3)
		UiKit.tween(plus, "scale", Vector2.ONE, 0.25))
	_tile_name(b, tr("New deck"), UiKit.GOLD)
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
	# What follows moves only when another deck is chosen, not when this one is redrawn.
	var fresh: bool = d.id != _shown_id
	_shown_id = d.id
	# The banner: the key card's picture with the deck's name over its darkened foot.
	UiKit.paint(_banner_box, {"tex": UiKit.art(Decks.cover(d))})
	name_lbl.text = d.name
	UiKit.fit(name_lbl, 30, 18, 384)
	kind_lbl.text = "%s  ·  %s" % [Decks.elem_text(d), tr("your deck") if d.user else tr("ready-made")]
	about_lbl.text = d.about
	about_lbl.visible = d.about != ""
	if fresh:
		# The picture settles from a little closer, the words fade in after it.
		UiKit.paint(_banner_box, {"tex_zoom": 1.14})
		UiKit.glide(_banner_box, {"tex_zoom": 1.0}, 0.7)
		UiKit.appear(_banner_box, 0.0, 0.22)
		name_lbl.position = Vector2(14, 84)
		UiKit.rise(name_lbl, 0.05, 12.0, 0.3)
		UiKit.appear(kind_lbl, 0.1)
		UiKit.appear(about_lbl, 0.14)
		UiKit.appear(stats_lbl, 0.3)
	for c: Node in cards_row.get_children():
		cards_row.remove_child(c)
		c.queue_free()
	var n := 0
	for k: String in Decks.key_cards(d, 3):
		cards_row.add_child(_key_card(k, n, fresh))
		n += 1
	var s := Decks.stats(d)
	var parts: Array = []
	for t: String in Decks.TYPE_ORDER:
		if s.types.has(t):
			parts.append("%s %d" % [tr(Decks.TYPE_TITLE[t]), s.types[t]])
	stats_lbl.text = "  ·  ".join(parts)
	var probs := Decks.problems(d)
	problems_lbl.text = tr("This deck cannot be played yet.") + " " + " ".join(probs.slice(0, 2)) if not probs.is_empty() else ""
	problems_lbl.visible = not probs.is_empty()
	UiKit.enable(battle_btn, probs.is_empty())
	edit_btn.text = tr("Edit deck") if d.user else tr("View deck")
	edit_btn.tooltip_text = tr("Change this deck's cards") if d.user else tr("Look through this deck card by card")
	UiKit.enable(del_btn, d.user)
	var is_active: bool = d.id == _active_id
	active_btn.text = tr("Active deck") if is_active else tr("Set active")
	UiKit.enable(active_btn, not is_active and probs.is_empty())
	active_btn.tooltip_text = tr("The deck you bring to an online game") if is_active else (tr("Bring this deck to online games") if probs.is_empty() else tr("This deck cannot be played yet"))
	del_btn.text = tr("Really?") if _del_armed else tr("Delete")
	if _del_armed:
		UiKit.shake(del_btn)
	del_btn.tooltip_text = tr("Delete this deck") if d.user else tr("Ready-made decks cannot be deleted")


## One of the deck's key cards in the panel: dealt in, it tips and grows under the mouse
## and the large card appears beside it.
func _key_card(card: String, i: int, fresh: bool) -> Control:
	var hold := Control.new()
	hold.custom_minimum_size = Vector2(126, 176)
	hold.mouse_filter = Control.MOUSE_FILTER_STOP
	var face := UiKit.icon(faces.get(card), 0)
	face.size = hold.custom_minimum_size
	face.pivot_offset = face.size * 0.5
	hold.add_child(face)
	if fresh:
		face.rotation = deg_to_rad(-8.0 + 8.0 * i)
		UiKit.tween(face, "rotation", 0.0, 0.4, Tween.TRANS_BACK, Tween.EASE_OUT, 0.12 + 0.07 * i)
		UiKit.rise(face, 0.12 + 0.07 * i, 26.0)
	hold.mouse_entered.connect(func() -> void:
		hold.z_index = 2
		UiKit.tween(face, "scale", Vector2.ONE * 1.1, 0.16, Tween.TRANS_BACK)
		UiKit.tween(face, "rotation", deg_to_rad(-3.0 + 3.0 * i), 0.16)
		UiKit.show_preview(preview, faces.get(card), hold))
	hold.mouse_exited.connect(func() -> void:
		hold.z_index = 0
		UiKit.tween(face, "scale", Vector2.ONE, 0.2)
		UiKit.tween(face, "rotation", 0.0, 0.2)
		preview.visible = false)
	return hold


## The active deck's id, "" if none was set.
static func active_id() -> String:
	return FileAccess.get_file_as_string(LAST_FILE).strip_edges() if FileAccess.file_exists(LAST_FILE) else ""


static func set_active(id: String) -> void:
	var f := FileAccess.open(LAST_FILE, FileAccess.WRITE)
	if f != null:
		f.store_string(id)


## Make `d` the active deck and move the mark to its tile.
func _make_active(d: Dictionary) -> void:
	if not Decks.legal(d):
		return
	_active_id = d.id
	set_active(d.id)
	for id: String in tiles:
		var chip: Label = tiles[id].get_meta("active")
		chip.visible = id == d.id
		if chip.visible:
			UiKit.pop(chip, 1.4)
	_select(deck)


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
	var d := Decks.blank(_free_name(tr("New Deck")))
	Decks.save(d)
	chosen.emit("edit", d.id, foe_id)


func _on_copy() -> void:
	var d := Decks.copy_of(deck, _free_name(tr("%s (copy)") % deck.name))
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
	Sfx.play("deck_delete")
	Decks.delete(deck)
	deck = {}
	_fill_tiles()


## Leave for a battle against the computer with the chosen deck.
func _go(action: String) -> void:
	if not Decks.legal(deck):
		return
	var gf := FileAccess.open(LAST_GROUND, FileAccess.WRITE)
	if gf != null:
		gf.store_string(ground_id)
	# The screen stays as it is: the loading screen fades in over it, and it goes
	# once covered (fading it here showed the bare table for a moment).
	if _leaving:
		return
	_leaving = true
	chosen.emit(action, deck.id, foe_id)


## Back to the title screen.
func _back() -> void:
	if not _leaving:
		chosen.emit("back", deck.get("id", ""), foe_id)


func _unhandled_key_input(event: InputEvent) -> void:
	if Settings.pressed(event, "menu"):
		get_viewport().set_input_as_handled()
		_back()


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
