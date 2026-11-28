class_name CardFace
## Builds a card face as a 2D control tree inside a SubViewport. The game renders it
## once and bakes it into a mip-mapped texture.

const SZ := Vector2i(512, 716)
static var _title_font: Font
static var _body_font: Font
static var _text_font: Font


static func title_font() -> Font:
	if _title_font == null:
		var f := SystemFont.new()
		f.font_names = PackedStringArray(["Palatino Linotype", "Book Antiqua", "Georgia", "serif"])
		f.font_weight = 700
		_title_font = f
	return _title_font


static func body_font() -> Font:
	if _body_font == null:
		var f := SystemFont.new()
		f.font_names = PackedStringArray(["Palatino Linotype", "Book Antiqua", "Georgia", "serif"])
		f.font_italic = true
		_body_font = f
	return _body_font


static func _box(bg: Color, radius: int, border := 0, border_col := Color.BLACK) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.set_corner_radius_all(radius)
	s.set_border_width_all(border)
	s.border_color = border_col
	s.anti_aliasing = true
	return s


static func _panel(parent: Node, r: Rect2, style: StyleBox) -> Panel:
	var p := Panel.new()
	p.position = r.position
	p.size = r.size
	p.add_theme_stylebox_override("panel", style)
	parent.add_child(p)
	return p


static func _label(parent: Node, r: Rect2, text: String, font: Font, fsize: int, col: Color, center := false) -> Label:
	var l := Label.new()
	l.position = r.position
	l.size = r.size
	l.text = text
	l.add_theme_font_override("font", font)
	l.add_theme_font_size_override("font_size", fsize)
	l.add_theme_color_override("font_color", col)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if center:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.clip_text = true
	parent.add_child(l)
	return l


static func placeholder_art(col: Color) -> Texture2D:
	var g := Gradient.new()
	g.set_color(0, col.lightened(0.45))
	g.set_color(1, col.darkened(0.85))
	g.add_point(0.45, col.darkened(0.15))
	var t := GradientTexture2D.new()
	t.gradient = g
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.42)
	t.fill_to = Vector2(1.05, 0.9)
	t.width = 256
	t.height = 256
	return t


## An art window wider than this (width over height) takes the card's 16:10 picture from
## art/cards_wide, the same art with more background at the sides, where there is one.
const WIDE_FROM := 1.1


## `wide` asks for the 16:10 version first; the square picture stands in where none exists.
static func load_art(d: Dictionary, wide := false) -> Texture2D:
	for n: String in DB.art_names(d.name):
		for dir: String in (["cards_wide", "cards"] if wide else ["cards"]):
			var base := "res://art/%s/%s" % [dir, DB.slug(n)]
			for ext in [".png", ".jpg", ".webp"]:
				var gp := DB.disk_path(base + ext)
				if FileAccess.file_exists(gp):
					var img := Image.load_from_file(gp)
					if img != null:
						img.generate_mipmaps()
						return ImageTexture.create_from_image(img)
	return null


static func text_font() -> Font:
	if _text_font == null:
		var f := SystemFont.new()
		f.font_names = PackedStringArray(["Palatino Linotype", "Book Antiqua", "Georgia", "serif"])
		_text_font = f
	return _text_font


## Word-wrapped rules text. Returns the height it is given, from an estimate of how
## many lines the text needs at `per_line` characters each.
static func _para(parent: Node, x: float, y: float, w: float, text: String, font: Font, fsize: int, col: Color, per_line: int) -> float:
	var h := _measure(text, font, w, fsize)
	var l := _label(parent, Rect2(x, y, w, h), text, font, fsize, col)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.clip_text = false
	l.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	return h


static func type_line(d: Dictionary) -> String:
	var el := String(d.elem).capitalize()
	match d.type:
		"unit":
			# The stage itself is on the badge in the card's top left corner.
			var t := el if int(d.stage) == 0 else ("%s  ·  evolves from %s" % [el, DB.species(d.evolves)])
			if int(d.get("prize", 1)) > 1:
				t += "  ·  %d Prizes" % int(d.prize)
			return t
		"energy":
			return ("Special Energy  ·  %s" % d.text) if d.has("provides") else ("Energy  ·  %s" % el)
		"tactic":
			# A Divine Tactic says so on a badge over its art (see build).
			return "Tactic"
		"gear":
			return "Gear  ·  attach to a creature"
		"field":
			return "Field  ·  stays in play"
	return el


## The dark plate the HP number stands on.
const HP_PLATE := Color(0.07, 0.075, 0.1)


## The plate behind a card's name and type line, and the lettering on it. Every card has
## a dark plate except a Tactic, which is told apart at a glance by a pale one.
const PLATE := Color(0.07, 0.075, 0.1)
const TACTIC_PLATE := Color(0.9, 0.87, 0.78)
const TACTIC_INK := Color(0.1, 0.09, 0.08)


static func build(d: Dictionary) -> SubViewport:
	var vp := SubViewport.new()
	vp.size = SZ
	vp.disable_3d = true
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var col: Color = DB.ELEM[d.elem]
	var epic: bool = d.get("epic", false)
	var trim: Color = Color(1.0, 0.82, 0.4) if epic else col.lerp(Color(0.75, 0.75, 0.8), 0.35)
	var is_shard: bool = d.type == "energy"
	var is_unit: bool = d.type == "unit"

	var is_tactic: bool = d.type == "tactic"
	var plate := TACTIC_PLATE if is_tactic else PLATE
	var root := _panel(vp, Rect2(0, 0, SZ.x, SZ.y), _box(Color(0.035, 0.04, 0.06), 0))
	_panel(root, Rect2(9, 9, 494, 698), _box(col.darkened(0.78), 24, 3, trim.darkened(0.15)))

	# A creature's rules are laid out first, so its art can take all the room they leave.
	var body := Control.new()
	var by := 6.0
	if is_unit:
		# The rules text steps down in size (17 to 12) until it fits under the smallest
		# art window.
		var rules_fs := 17
		by = _rules(body, d, trim, rules_fs)
		while by > 280.0 and rules_fs > 12:
			rules_fs -= 1
			body.free()
			body = Control.new()
			by = _rules(body, d, trim, rules_fs)
	else:
		body.free()

	# Art window, as tall as the card can spare. The picture always fills it: what does
	# not fit is cropped, at the sides where the window is narrower than the picture and
	# at the top and bottom where it is wider (see _art).
	var art_r := Rect2(24, 74, 464, 410)
	# A support card's text takes the largest size (25 down to 18) at which it fits under
	# the full art window; text too long even then makes the art window shorter instead.
	var text_fs := 25
	if d.type == "tactic" or d.type == "gear" or d.type == "field":
		while text_fs > 18 and _text_h(d.text, text_fs) > 136.0:
			text_fs -= 1
		art_r.size.y = clampf(410.0 - maxf(_text_h(d.text, text_fs) - 136.0, 0.0), 230.0, 410.0)
	if is_shard:
		art_r = Rect2(24, 74, 464, 550)
	elif is_unit:
		art_r = Rect2(24, 74, 464, clampf(636.0 - 74.0 - 48.0 - by - 2.0, 230.0, 464.0))
	var tex := load_art(d, art_r.size.x / art_r.size.y > WIDE_FROM)
	if tex == null:
		tex = placeholder_art(col)
	_art(root, art_r, tex, float(d.get("art_y", -1.0)))
	_panel(root, art_r.grow(2), _box(Color(0, 0, 0, 0), 6, 3, trim))
	# A Divine Tactic (one per turn) carries a gold badge in the bottom left of its art.
	if d.type == "tactic" and d.get("kind", "") == "divine":
		var gold := Color(1.0, 0.82, 0.4)
		var br := Rect2(art_r.position.x + 10.0, art_r.end.y - 48.0, 128.0, 38.0)
		_panel(root, br, _box(Color(0.07, 0.06, 0.03, 0.94), 10, 3, gold))
		_label(root, br, "DIVINE", title_font(), 21, gold.lightened(0.25), true)

	# Name plate, plus the HP pill on creatures. The pill shows the printed HP on a dark
	# plate; for a creature in play the game covers that plate with the live number
	# (Card.hp_cover and the HUD's preview).
	# A creature's plate starts right of its stage badge and stops short of the HP pill.
	var name_x := 20.0 + STAGE_W + 6.0 if is_unit else 20.0
	var name_w := 388.0 - name_x if is_unit else 472.0
	_panel(root, Rect2(name_x, 18, name_w, 48), _box(plate, 12, 2, trim))
	# Long names step down in size until they fit the plate.
	var name_fs := 26
	while name_fs > 14 and title_font().get_string_size(d.name, HORIZONTAL_ALIGNMENT_LEFT, -1, name_fs).x > name_w - 24.0:
		name_fs -= 1
	_label(root, Rect2(name_x + 12.0, 18, name_w - 20.0, 48), d.name, title_font(), name_fs, TACTIC_INK if is_tactic else Color(0.97, 0.93, 0.84))
	if is_unit:
		_panel(root, Rect2(394, 13, 102, 58), _box(col.darkened(0.25), 29, 4, Color(1, 1, 1, 0.85)))
		_panel(root, Rect2(409, 21, 72, 42), _box(HP_PLATE, 12))
		_label(root, Rect2(409, 21, 72, 42), str(int(d.get("hp", 0))), title_font(), 30, Color.WHITE, true)
		_stage(root, d, col, trim)

	# Type line
	var type_y := art_r.end.y + 6.0 if not is_shard else 634.0
	_panel(root, Rect2(20, type_y, 472, 36), _box(plate, 10, 2, trim))
	_label(root, Rect2(34, type_y, 446, 36), type_line(d), title_font(), 19, TACTIC_INK if is_tactic else trim.lightened(0.4))

	var ink := Color(0.1, 0.09, 0.08)
	if d.type == "tactic" or d.type == "gear" or d.type == "field":
		var text_top := type_y + 44.0
		_panel(root, Rect2(24, text_top, 464, 690.0 - text_top), _box(Color(0.9, 0.87, 0.78), 8, 2, trim.darkened(0.3)))
		var tl := _label(root, Rect2(40, text_top + 6.0, 432, 678.0 - text_top), d.text, title_font(), text_fs, ink)
		tl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		tl.clip_text = false
		tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	if is_unit:
		var box_top := type_y + 42.0
		_panel(root, Rect2(24, box_top, 464, 636.0 - box_top), _box(Color(0.9, 0.87, 0.78), 8, 2, trim.darkened(0.3)))
		body.position = Vector2(0, box_top)
		root.add_child(body)
		var y := box_top + by
		if y + 46.0 <= 632.0:
			_panel(root, Rect2(38, y, 436, 2), _box(trim.darkened(0.45), 0))
			var fl := _label(root, Rect2(38, y + 4.0, 436, 630.0 - y - 4.0), d.text, body_font(), 17, Color(0.3, 0.27, 0.24))
			fl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			fl.clip_text = true
			fl.vertical_alignment = VERTICAL_ALIGNMENT_TOP

		# Footer: weakness, resistance and retreat cost.
		_panel(root, Rect2(20, 642, 472, 58), _box(Color(0.07, 0.075, 0.1), 12, 2, trim))
		var pale := Color(0.86, 0.87, 0.92)
		_label(root, Rect2(32, 642, 56, 58), "Weak", title_font(), 18, pale)
		var weak := DB.weak_of(d)
		if weak != "":
			_pip(root, Vector2(84, 659), weak, 24.0)
			_label(root, Rect2(112, 642, 40, 58), "×2", title_font(), 19, pale)
		else:
			_label(root, Rect2(84, 642, 40, 58), "—", title_font(), 19, pale)
		_label(root, Rect2(160, 642, 66, 58), "Resist", title_font(), 18, pale)
		var res := DB.resist_of(d)
		if res != "":
			_pip(root, Vector2(222, 659), res, 24.0)
			_label(root, Rect2(250, 642, 50, 58), "−20", title_font(), 19, pale)
		else:
			_label(root, Rect2(222, 642, 40, 58), "—", title_font(), 19, pale)
		var rc: int = d.retreat
		_label(root, Rect2(310, 642, 76, 58), "Retreat", title_font(), 18, pale)
		if rc == 0:
			_label(root, Rect2(384, 642, 90, 58), "free", title_font(), 19, pale)
		for i in rc:
			_pip(root, Vector2(384 + i * 25, 660), "any", 22.0)
	return vp


## Width of the stage badge in a creature's top left corner.
const STAGE_W := 92.0

## A creature's top left corner: a badge naming its stage and, on an Evolution, a small
## window under it with the picture of the creature it evolves from.
static func _stage(root: Control, d: Dictionary, col: Color, trim: Color) -> void:
	var stage: int = d.stage
	var evo := stage > 0
	# Evolutions get a bright badge, Basics a quiet one.
	var bg := trim.darkened(0.1) if evo else Color(0.07, 0.075, 0.1)
	var fg := Color(0.06, 0.06, 0.08) if evo else trim.lightened(0.4)
	_panel(root, Rect2(20, 18, STAGE_W, 48), _box(bg, 12, 2, trim.lightened(0.25) if evo else trim))
	_label(root, Rect2(20, 18, STAGE_W, 48), "STAGE %d" % stage if evo else "BASIC", title_font(), 17, fg, true)
	if not evo:
		return
	var r := Rect2(20, 72, STAGE_W, STAGE_W)
	_panel(root, r.grow(3), _box(Color(0.035, 0.04, 0.06), 9))
	var prev: Dictionary = DB.by_name(d.evolves)
	var tex: Texture2D = load_art(prev) if not prev.is_empty() else null
	if tex == null:
		tex = placeholder_art(col)
	var pic := TextureRect.new()
	pic.position = r.position
	pic.size = r.size
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	pic.clip_contents = true
	pic.texture = tex
	root.add_child(pic)
	_panel(root, r.grow(1), _box(Color(0, 0, 0, 0), 7, 3, trim.lightened(0.25)))


## Lays a creature's Ability and attacks out in `into`, from the top of its rules box.
## Returns the height they take.
static func _rules(root: Control, d: Dictionary, trim: Color, fs := 17) -> float:
	var ink := Color(0.1, 0.09, 0.08)
	var y := 6.0
	var ab: Dictionary = d.get("ability", {})
	if not ab.is_empty():
		_label(root, Rect2(38, y, 436, 26), "Ability  ·  %s" % ab.name, title_font(), 20, Color(0.62, 0.12, 0.08))
		y += 27.0
		y += _para(root, 38, y, 436, ab.text, text_font(), fs, ink, 52) + 3.0
		_panel(root, Rect2(38, y, 436, 2), _box(trim.darkened(0.45), 0))
		y += 5.0
	for atk: Dictionary in d.attacks:
		# Attack row: energy cost, name, damage.
		var cost: Array = atk.cost
		for i in cost.size():
			_pip(root, Vector2(38 + i * 29, y + 4), cost[i], 26.0)
		var ax := 38.0 + cost.size() * 29.0 + 8.0
		var show: String = atk.get("show", str(atk.dmg) if int(atk.dmg) > 0 else "")
		# A long attack name steps down in size until it fits beside the damage.
		var nw := 476.0 - ax - (title_font().get_string_size(show, HORIZONTAL_ALIGNMENT_LEFT, -1, 28).x + 10.0 if show != "" else 0.0)
		var nfs := 23
		while nfs > 14 and title_font().get_string_size(atk.name, HORIZONTAL_ALIGNMENT_LEFT, -1, nfs).x > nw:
			nfs -= 1
		_label(root, Rect2(ax, y, nw, 34), atk.name, title_font(), nfs, ink)
		var dl := _label(root, Rect2(384, y, 92, 34), show, title_font(), 28, ink)
		dl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		y += 35.0
		var at: String = atk.get("text", "")
		if at != "":
			y += _para(root, 38, y, 436, at, text_font(), fs, Color(0.16, 0.14, 0.12), 52)
		y += 5.0
	return y


## Where a picture is cropped when its window is wider than it is: this far down the
## part that is cut off (0 cuts only the bottom, 1 only the top). Heads are near the top
## of a picture, so most of the cut comes off the bottom.
const ART_Y := 0.0

## The height the rules text of a support card takes at font size `fs`, wrapped to the
## width of its text box.
static func _text_h(text: String, fs: int) -> float:
	return _measure(text, title_font(), 432.0, fs)


## The height a Label needs to show `text` wrapped to width `w`: the lines themselves
## plus the gap a Label leaves between lines.
static func _measure(text: String, font: Font, w: float, fs: int) -> float:
	var h := font.get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, w, fs).y
	var lines := maxi(roundi(h / font.get_height(fs)), 1)
	return ceilf(h + (lines - 1) * 3.0 + 2.0)


## Fills `r` with a picture, scaled to cover it and cropped where it does not fit: evenly
## at the sides, and only at the bottom (ART_Y) where the picture is too tall: the art is
## drawn from its top edge down, so a card with many rules loses the bottom of its picture.
## `fixed` overrides that, from 0 (keep the top of the picture) to 1 (keep the bottom);
## a card sets it with `art_y`.
static func _art(root: Control, r: Rect2, tex: Texture2D, fixed := -1.0) -> void:
	var clip := Control.new()
	clip.position = r.position
	clip.size = r.size
	clip.clip_contents = true
	root.add_child(clip)
	var ts := Vector2(tex.get_width(), tex.get_height())
	var size := ts * maxf(r.size.x / ts.x, r.size.y / ts.y)
	var pic := TextureRect.new()
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_SCALE
	pic.texture = tex
	pic.size = size
	pic.position = (r.size - size) * Vector2(0.5, clampf(fixed, 0.0, 1.0) if fixed >= 0.0 else ART_Y)
	clip.add_child(pic)


## Energy symbol: a disc in the element's colour ("any" is pale grey).
static func _pip(parent: Node, pos: Vector2, elem: String, d: float) -> void:
	var col: Color = DB.ELEM.get(elem, DB.ANY_COL)
	_panel(parent, Rect2(pos.x, pos.y, d, d), _box(col, int(d * 0.5), 3, Color(0.05, 0.04, 0.03)))
