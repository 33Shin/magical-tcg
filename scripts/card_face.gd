class_name CardFace
## Builds a card face as a 2D control tree inside a SubViewport. The game renders it
## once and bakes it into a mip-mapped texture.

const SZ := Vector2i(512, 716)
## What did not fit on the faces built since it was last cleared: text cut off or
## overrunning its box (tools/card_fit_check.gd reads it). One line per problem.
static var fit_notes: Array = []
static var _title_font: Font
static var _body_font: Font
static var _text_font: Font
static var _text_named_font: Font


## The card faces' own fonts (tools/card_font.py; SIL OFL): a fantasy face for the titles
## and the frame, and a plain serif that reads easily at card size for the rules. The
## interface keeps title_font() / text_font() / body_font() below.
const CARD_TITLE := "res://art/fonts/Almendra-Bold.ttf"
const CARD_TEXT := "res://art/fonts/NotoSerif-Card-Regular.ttf"
const CARD_STRONG := "res://art/fonts/NotoSerif-Card-SemiBold.ttf"
const CARD_FLAVOR := "res://art/fonts/NotoSerif-Card-Italic.ttf"
const CARD_NAMED := "res://art/fonts/NotoSerif-Card-SemiBoldItalic.ttf"
static var _card_fonts: Dictionary = {}


## Card name, stage, HP, type line and footer.
static func card_title_font() -> Font:
	return _card_font(CARD_TITLE, true)


## The translated words on a card's frame: the stage badge, the type line and the
## footer. Almendra has no Vietnamese letters, so Vietnamese sets them in Noto Serif
## SemiBold rather than mixing two fonts within a word.
static func card_word_font() -> Font:
	return card_strong_font() if I18n.lang() == "vi" else card_title_font()


## Rules text: abilities, attacks and support cards.
static func card_text_font() -> Font:
	return _card_font(CARD_TEXT, false)


## Attack and ability names and attack damage.
static func card_strong_font() -> Font:
	return _card_font(CARD_STRONG, true)


## A creature's flavour line.
static func card_flavor_font() -> Font:
	return _card_font(CARD_FLAVOR, false)


## Card, attack and ability names inside rules text (game terms there are in
## card_strong_font(); see Keywords).
static func card_named_font() -> Font:
	return _card_font(CARD_NAMED, true)


static func _card_font(path: String, bold: bool) -> Font:
	if not _card_fonts.has(path):
		var f: Font = load(path) if ResourceLoader.exists(path) else (title_font() if bold else text_font())
		if f is FontFile:
			# Our own copy, so the fallbacks given here stay with the card faces.
			f = f.duplicate()
			_with_fallbacks(f, bold)
		_card_fonts[path] = f
	return _card_fonts[path]


static func title_font() -> Font:
	if _title_font == null:
		var f := SystemFont.new()
		f.font_names = PackedStringArray(["Palatino Linotype", "Book Antiqua", "Georgia", "serif"])
		f.font_weight = 700
		_with_fallbacks(f, true)
		_title_font = f
	return _title_font


## The interface's text_font() in bold, and in bold italic: game terms and names in
## rules text shown in the interface (see Keywords).
static func text_bold_font() -> Font:
	return title_font()


static func text_named_font() -> Font:
	if _text_named_font == null:
		var f := SystemFont.new()
		f.font_names = PackedStringArray(["Palatino Linotype", "Book Antiqua", "Georgia", "serif"])
		f.font_weight = 700
		f.font_italic = true
		_with_fallbacks(f, true)
		_text_named_font = f
	return _text_named_font


static func body_font() -> Font:
	if _body_font == null:
		var f := SystemFont.new()
		f.font_names = PackedStringArray(["Palatino Linotype", "Book Antiqua", "Georgia", "serif"])
		f.font_italic = true
		_with_fallbacks(f, false)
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


## Heights in a font, as a share of its size: [capital, lowercase x, digit]. Almendra's
## digits are old-style (0, 1 and 2 only as tall as an x, others dip below the line), so
## they are centred like lowercase; Noto Serif and Palatino have capital-height digits.
const ALMENDRA_K := [0.666, 0.505, 0.505]
const SERIF_K := [0.714, 0.536, 0.714]


## How tall the letters of `text` stand above the line in `font`, as a share of its size.
static func ink_h(font: Font, text: String) -> float:
	var k: Array = ALMENDRA_K if font is FontFile and (font as FontFile).font_name.begins_with("Almendra") else SERIF_K
	if text.to_upper() != text:
		return (k[0] + k[1]) * 0.5
	if text.strip_edges().is_valid_int():
		return k[2]
	return k[0]


## A short line drawn centred on `r` by its own letters: its baseline put where they
## stand in the middle. Unlike a Label, which lines text up by a line box that counts the
## fallback fonts too (the CJK ones are much taller), so a line as tall as its plate
## comes out low. The text can be changed later: set_meta("text", ...) and queue_redraw().
static func centered_text(parent: Node, r: Rect2, text: String, font: Font, fsize: int, col: Color, outline := 0, outline_col := Color.BLACK) -> Control:
	var c := Control.new()
	c.position = r.position
	c.size = r.size
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.set_meta("text", text)
	c.draw.connect(func() -> void:
		var t: String = c.get_meta("text")
		if t == "":
			return
		var w := font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize).x
		var at := Vector2(roundf((c.size.x - w) * 0.5), roundf((c.size.y + fsize * ink_h(font, t)) * 0.5))
		if outline > 0:
			c.draw_string_outline(font, at, t, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize, outline, outline_col)
		c.draw_string(font, at, t, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize, col))
	parent.add_child(c)
	return c


## How far to move a vertically centred line of `text` so that the letters it is made of
## are centred, not the font's whole box (whose room above and below differs from font
## to font): capitals or digits when that is all there is, else midway between the
## capitals and the lowercase, where the eye puts the middle of a line of words.
static func center_shift(font: Font, fsize: int, text: String) -> float:
	var h := ink_h(font, text)
	return (font.get_descent(fsize) - font.get_ascent(fsize) + fsize * h) * 0.5


static func _label(parent: Node, r: Rect2, text: String, font: Font, fsize: int, col: Color, center := false) -> Label:
	var l := Label.new()
	# Card faces stay English (see build()), even before the label reaches the face's tree.
	l.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	# A line is centred by its whole box (the font's ascent and descent), which differs
	# from font to font; moved by half of (descent - ascent + capital height), the
	# capitals and digits sit in the middle of the plate whatever the font.
	l.position = r.position + Vector2(0, roundf(center_shift(font, fsize, text)))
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


## The largest font size up to `fsize` at which `text` fits in `w` pixels on one line.
static func _fit(font: Font, text: String, fsize: int, w: float) -> int:
	while fsize > 10 and font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize).x > w:
		fsize -= 1
	return fsize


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


## The file card `d`'s picture is in: the square one in art/cards, or with `wide` the
## 16:10 one in art/cards_wide. "" when it has none.
static func art_file(d: Dictionary, wide := false) -> String:
	var base := DB.art_path(d, wide)
	if base != "":
		for ext: String in DB.ART_EXTS:
			if ResourceLoader.exists(base + ext):
				return base + ext
	return ""


## `wide` asks for the 16:10 version first; the square picture stands in where none exists.
static func load_art(d: Dictionary, wide := false) -> Texture2D:
	for w: bool in ([true, false] if wide else [false]):
		var t := DB.art_texture(art_file(d, w))
		if t != null:
			return t
	return null


## Every picture build() may put on card `d`'s face: its wide and its square one (which
## of the two it takes is only known once its text is laid out) and, on an Ascension,
## the square one of the creature it ascends from. For reading them ahead of time.
static func art_files(d: Dictionary) -> Array:
	var out: Array = []
	for p: String in [art_file(d, true), art_file(d, false), art_file(DB.card(String(d.get("evolves", ""))))]:
		if p != "" and not out.has(p):
			out.append(p)
	return out


static func text_font() -> Font:
	if _text_font == null:
		var f := SystemFont.new()
		f.font_names = PackedStringArray(["Palatino Linotype", "Book Antiqua", "Georgia", "serif"])
		_with_fallbacks(f, false)
		_text_font = f
	return _text_font


## Give font `f` the serifs to fall back on for the scripts it lacks (Japanese, Korean,
## Chinese, Thai), the language in use first.
static func _with_fallbacks(f: Font, bold: bool) -> void:
	I18n.with_fallbacks(f, bold)


## Word-wrapped rules text. Returns the height it is given: what its lines need.
static func _para(parent: Node, x: float, y: float, w: float, text: String, font: Font, fsize: int, col: Color, per_line: int) -> float:
	text = _wrap(text, font, fsize, w)
	var h := _measure(text, font, w, fsize)
	var r := Rect2(x, y, w, h)
	r.position.y += roundf(center_shift(font, fsize, text))
	rules_text(parent, r, text, fsize, col, false, [font, card_strong_font(), card_named_font()])
	return h


## Wrapped rules text in `r` with its game terms in bold and the names in it in bold
## italic (Keywords). `fonts` are the plain, bold and name fonts. Text with nothing to
## set apart is an ordinary Label.
## With `middle` the lines sit in the middle of `r` rather than at its top.
static func rules_text(parent: Node, r: Rect2, text: String, fsize: int, col: Color, center: bool, fonts: Array, middle := false) -> Control:
	var runs := Keywords.runs(text)
	if runs.size() <= 1 and (runs.is_empty() or runs[0][1] == Keywords.NONE):
		var l := Label.new()
		l.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		l.position = r.position
		l.size = r.size
		l.text = text
		l.add_theme_font_override("font", fonts[0])
		l.add_theme_font_size_override("font_size", fsize)
		l.add_theme_color_override("font_color", col)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER if middle else VERTICAL_ALIGNMENT_TOP
		if center:
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		parent.add_child(l)
		return l
	var t := RichTextLabel.new()
	t.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	t.position = r.position
	t.size = r.size
	t.scroll_active = false
	t.vertical_alignment = VERTICAL_ALIGNMENT_CENTER if middle else VERTICAL_ALIGNMENT_TOP
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	t.add_theme_font_override("normal_font", fonts[0])
	t.add_theme_font_size_override("normal_font_size", fsize)
	t.add_theme_color_override("default_color", col)
	# The gap a Label leaves between its lines, so both kinds of text measure alike.
	t.add_theme_constant_override("line_separation", 3)
	if center:
		t.push_paragraph(HORIZONTAL_ALIGNMENT_CENTER)
	for run: Array in runs:
		if run[1] == Keywords.NONE:
			t.add_text(run[0])
		else:
			t.push_font(fonts[2] if run[1] == Keywords.NAME else fonts[1], fsize)
			t.add_text(run[0])
			t.pop()
	if center:
		t.pop()
	parent.add_child(t)
	return t


## Whether `d` is a special Crystal whose rules do not fit on its type line: its face
## then has a rules box under a shorter art window, as a Tactic's has.
static func long_crystal(d: Dictionary) -> bool:
	if d.type != "energy" or not d.has("provides"):
		return false
	var line := I18n.t("Crystal  ·  %s") % I18n.card(d.text)
	return card_word_font().get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x > 442.0


static func type_line(d: Dictionary) -> String:
	var el := I18n.t(DB.elem_name(d.elem))
	match d.type:
		"unit":
			# The stage itself is on the badge in the card's top left corner.
			var t := el if int(d.stage) == 0 else (I18n.t("%s  ·  ascends from %s") % [el, DB.evolves_species(d)])
			return t
		"energy":
			if long_crystal(d):
				return I18n.t("Crystal  ·  Special")
			return I18n.t("Crystal  ·  %s") % (I18n.card(d.text) if d.has("provides") else el)
		"tactic":
			# That the card is a Tactic is on the badge in its top left corner; this line
			# names its kind and how many of that kind a turn allows.
			if d.get("kind", "") == "divine":
				return I18n.t("Divine  ·  Play only 1 Divine per turn")
			return I18n.t("Cantrip  ·  Play any number per turn")
		"gear":
			return I18n.t("Relic  ·  bind to a creature")
		"field":
			return I18n.t("Domain  ·  stays in play")
	return el


## Width on the card face of the emblem a Divine Tactic carries (art/emblem/divine.png).
const DIVINE_W := 216

static var _divine: Texture2D

## The emblem, already at the size it is drawn on the face. The file is several times
## larger, and a picture shrunk that far while it is drawn loses pixels and looks
## broken, so it is resampled once here and then drawn pixel for pixel.
static func divine_emblem() -> Texture2D:
	if _divine == null:
		var img := DB.art_image("res://art/emblem/divine.png")
		if img != null:
			img.resize(DIVINE_W, roundi(float(DIVINE_W) * img.get_height() / img.get_width()), Image.INTERPOLATE_LANCZOS)
			_divine = ImageTexture.create_from_image(img)
	return _divine


## The dark plate the HP number stands on.
const HP_PLATE := Color(0.07, 0.075, 0.1)
## Where that plate is on the face, and the size of the HP number on it, in the attack
## damage's font: as big as three digits go inside the plate's 2px rim (each digit is
## 0.565 of the size wide and 0.714 tall: 50 makes "120" 85 x 36 in the 94 x 44 inside).
const HP_RECT := Rect2(394, 18, 98, 48)
const HP_FS := 50


## The HP number's font: the one attack damage is printed in.
static func hp_font() -> Font:
	return card_strong_font()


## A creature card's body is its element's colour darkened by this much where it has no
## picture, and the lines round its plates and art are this pale colour.
const UNIT_BODY_DARK := 0.42
## The body of every Energy card.
const ENERGY_BODY := Color(0.07, 0.075, 0.09)
const UNIT_TRIM := Color(0.9, 0.88, 0.82)

static var _frames := {}
## Card id -> where the parts of its face sit, in face pixels (art_rect, name_rect, inset_rect,
## text_rect, dark_ink: the metas build() puts on the face), kept from the faces built so
## far, for looks laid over one part of a baked face (Foils).
static var layouts := {}

## The painted material of an element's card body ("tactic": of every Tactic's), or null
## where there is none.
static func frame_texture(elem: String) -> Texture2D:
	if not _frames.has(elem):
		_frames[elem] = DB.art_texture("res://art/frame/%s.png" % elem)
	return _frames[elem]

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
	# Nothing on a card face is looked up as a translation key by its node: what is
	# translated is translated here, while it is built (I18n.t for the frame's words,
	# I18n.card for the rules and flavour text). Names stay English.
	vp.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	var col: Color = DB.col(d.elem)
	var epic: bool = d.get("epic", false)
	var trim: Color = Color(1.0, 0.82, 0.4) if epic else col.lerp(Color(0.75, 0.75, 0.8), 0.35)
	var is_shard: bool = d.type == "energy"
	var is_unit: bool = d.type == "unit"
	# A card with a rules box under its art: Tactics, Relics, Domains and special Crystals
	# with long rules.
	var boxed: bool = d.type == "tactic" or d.type == "gear" or d.type == "field" or long_crystal(d)

	var is_tactic: bool = d.type == "tactic"
	var plate := TACTIC_PLATE if is_tactic else PLATE
	var root := _panel(vp, Rect2(0, 0, SZ.x, SZ.y), _box(Color(0.035, 0.04, 0.06), 0))
	root.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	# A creature's whole card body is its element's material (art/frame/<element>.png; its
	# plain colour where there is no picture), with pale lines round its parts (gold on an
	# epic). Other cards have a near-black body and coloured lines.
	var fill := col.darkened(0.78)
	var body_r := Rect2(9, 9, 494, 698)
	if is_shard:
		# An Energy card's body is plain dark whatever its element; its lines keep the colour.
		fill = ENERGY_BODY
	if is_unit:
		fill = col.darkened(UNIT_BODY_DARK)
		if not epic:
			trim = UNIT_TRIM
	var body_p := _panel(root, body_r, _box(fill, 24))
	var ftex: Texture2D = frame_texture(d.elem) if is_unit else (frame_texture("tactic") if is_tactic else null)
	if ftex != null:
		# The rounded panel clips the picture laid inside it to its own shape.
		body_p.clip_children = CanvasItem.CLIP_CHILDREN_ONLY
		var fr := TextureRect.new()
		fr.texture = ftex
		fr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		fr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		fr.size = body_r.size
		body_p.add_child(fr)
	_panel(root, body_r, _box(Color(0, 0, 0, 0), 24, 3, trim.darkened(0.15)))

	# A creature's rules are laid out first, so its art can take all the room they leave.
	var body := Control.new()
	var by := 6.0
	if is_unit:
		# The rules text steps down in size (17 to 12) until it fits under the smallest
		# art window; the very longest, with their terms in bold, may go to 11.
		var rules_fs := 17
		by = _rules(body, d, trim, rules_fs)
		while by > 280.0 and rules_fs > 11:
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
	# the full art window; text too long even then makes the art window shorter instead,
	# and text that does not fit under the shortest window steps down further (to 14).
	var text_fs := 25
	if boxed:
		while text_fs > 18 and _text_h(I18n.card(d.text), text_fs) > 136.0:
			text_fs -= 1
		art_r.size.y = clampf(410.0 - maxf(_text_h(I18n.card(d.text), text_fs) - 136.0, 0.0), 230.0, 410.0)
		while text_fs > 14 and _text_h(I18n.card(d.text), text_fs) > 136.0 + 410.0 - art_r.size.y:
			text_fs -= 1
	if is_shard and not boxed:
		art_r = Rect2(24, 74, 464, 550)
	elif is_unit:
		art_r = Rect2(24, 74, 464, clampf(636.0 - 74.0 - 48.0 - by - 2.0, 230.0, 464.0))
	var tex := load_art(d, art_r.size.x / art_r.size.y > WIDE_FROM)
	if tex == null:
		tex = placeholder_art(col)
	_art(root, art_r, tex, float(d.get("art_y", -1.0)))
	_panel(root, art_r.grow(2), _box(Color(0, 0, 0, 0), 6, 3, trim))
	# Where the art, name plate and text box sit on the face, for looks laid over one part
	# of it (foils; see `layouts`).
	vp.set_meta("art_rect", art_r)
	# A Divine Tactic (one per turn) carries the Divine emblem in the bottom left of its art.
	if d.type == "tactic" and d.get("kind", "") == "divine":
		var em := divine_emblem()
		if em != null:
			var er := TextureRect.new()
			er.texture = em
			er.position = Vector2(art_r.position.x + 2.0, roundf(art_r.end.y - em.get_height()))
			root.add_child(er)

	# Name plate, plus the HP pill on creatures. The pill shows the printed HP on a dark
	# plate; for a creature in play the game covers that plate with the live number
	# (Card.hp_cover and the HUD's preview).
	# A creature's plate starts right of its stage badge and stops short of the HP pill.
	# A Tactic's starts right of its TACTIC badge and runs to the card's right edge.
	var name_x := 20.0 + STAGE_W + 6.0 if is_unit or is_tactic else 20.0
	var name_w := 472.0
	if is_unit:
		name_w = 388.0 - name_x
	elif is_tactic:
		name_w = 492.0 - name_x
	_panel(root, Rect2(name_x, 18, name_w, 48), _box(plate, 12, 2, trim))
	vp.set_meta("name_rect", Rect2(name_x, 18, name_w, 48))
	vp.set_meta("dark_ink", is_tactic)
	# Long names step down in size until they fit the plate.
	var name_fs := 26
	while name_fs > 12 and card_title_font().get_string_size(d.name, HORIZONTAL_ALIGNMENT_LEFT, -1, name_fs).x > name_w - 24.0:
		name_fs -= 1
	_label(root, Rect2(name_x + 12.0, 18, name_w - 20.0, 48), d.name, card_title_font(), name_fs, TACTIC_INK if is_tactic else Color(0.97, 0.93, 0.84))
	if is_unit:
		# The HP plate matches the name plate beside it: same height, corners and line.
		_panel(root, HP_RECT, _box(HP_PLATE, 12, 2, trim))
		var hp_s := str(int(d.get("hp", 0)))
		centered_text(root, HP_RECT, hp_s, hp_font(), _fit(hp_font(), hp_s, HP_FS, HP_RECT.size.x - 8.0), Color.WHITE)
		_stage(root, d, col, trim)
		if int(d.stage) > 0:
			vp.set_meta("inset_rect", EVO_PIC.grow(3))
	elif is_tactic:
		# The badge a creature has for its stage, in the Tactic's own pale plate.
		_panel(root, Rect2(20, 18, STAGE_W, 48), _box(plate, 12, 2, trim))
		var tactic_w := I18n.t("Tactic").to_upper()
		_label(root, Rect2(20, 18, STAGE_W, 48), tactic_w, card_word_font(), _fit(card_word_font(), tactic_w, 17, STAGE_W - 10.0), TACTIC_INK, true)

	# Type line
	var type_y := art_r.end.y + 6.0 if not is_shard or boxed else 634.0
	_panel(root, Rect2(20, type_y, 472, 36), _box(plate, 10, 2, trim))
	# A Tactic's line is a short rule the player has to read, so it is set larger.
	# A creature's and an Energy's line opens with the icon of its element.
	var type_x := 34.0
	if is_unit or (is_shard and not d.has("provides")):
		_pip(root, Vector2(27, type_y + 6.0), d.elem, 24.0)
		type_x = 62.0
	var line := type_line(d)
	_label(root, Rect2(type_x, type_y, 480.0 - type_x, 36), line, card_word_font(), _fit(card_word_font(), line, 23 if is_tactic else 19, 476.0 - type_x), TACTIC_INK if is_tactic else trim.lightened(0.4))

	var ink := Color(0.1, 0.09, 0.08)
	if boxed:
		var text_top := type_y + 44.0
		_panel(root, Rect2(24, text_top, 464, 690.0 - text_top), _box(Color(0.9, 0.87, 0.78), 8, 2, trim.darkened(0.3)))
		vp.set_meta("text_rect", Rect2(24, text_top, 464, 690.0 - text_top))
		var tt := _wrap(I18n.card(d.text), card_text_font(), text_fs, 432.0)
		var box := Rect2(40, text_top + 6.0, 432, 678.0 - text_top)
		box.position.y += roundf(center_shift(card_text_font(), text_fs, tt))
		rules_text(root, box, tt, text_fs, ink, true, [card_text_font(), card_strong_font(), card_named_font()], true)
		var over := _text_h(I18n.card(d.text), text_fs) - (678.0 - text_top)
		if over > 0.0:
			fit_notes.append("text runs %dpx past its box (size %d)" % [ceili(over), text_fs])

	if is_unit:
		var box_top := type_y + 42.0
		_panel(root, Rect2(24, box_top, 464, 636.0 - box_top), _box(Color(0.9, 0.87, 0.78), 8, 2, trim.darkened(0.3)))
		vp.set_meta("text_rect", Rect2(24, box_top, 464, 636.0 - box_top))
		body.position = Vector2(0, box_top)
		root.add_child(body)
		var y := box_top + by
		# The rules end with a 5px gap after the last attack; the text must end above the
		# box's 2px edge.
		if y - 5.0 > 634.0:
			fit_notes.append("rules run %dpx past the box (smallest size)" % ceili(y - 5.0 - 634.0))
		if y + 46.0 <= 632.0:
			_panel(root, Rect2(38, y, 436, 2), _box(trim.darkened(0.45), 0))
			var fl := _label(root, Rect2(38, y + 4.0, 436, 630.0 - y - 4.0), _wrap(I18n.card(d.text), card_flavor_font(), 17, 436.0), card_flavor_font(), 17, Color(0.3, 0.27, 0.24))
			fl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			fl.clip_text = true
			fl.vertical_alignment = VERTICAL_ALIGNMENT_TOP
			if _measure(I18n.card(d.text), card_flavor_font(), 436.0, 17) > fl.size.y + 2.0:
				fit_notes.append("flavour line cut off")

		# Footer: weakness, resistance and retreat cost.
		_panel(root, Rect2(20, 642, 472, 58), _box(Color(0.07, 0.075, 0.1), 12, 2, trim))
		var pale := Color(0.86, 0.87, 0.92)
		_footer(root, d, pale)
	var kept := {}
	for k: String in ["art_rect", "name_rect", "text_rect", "inset_rect", "dark_ink"]:
		if vp.has_meta(k):
			kept[k] = vp.get_meta(k)
	layouts[d.id] = kept
	return vp


## A creature's footer: Weak, Resist and Withdraw, each a word and then its pips and
## value. The three are laid out by their real widths (the words differ in length from
## language to language): all three words step down in size together until everything
## fits, and the room left over goes evenly between the groups.
static func _footer(root: Control, d: Dictionary, pale: Color) -> void:
	var f := card_word_font()
	var weak := DB.weak_of(d)
	var res := DB.resist_of(d)
	var rc: int = d.retreat
	# Each group: [word, pip element or "", value text, pip count].
	var groups := [
		[I18n.t("Weak"), weak, "×2" if weak != "" else "—", 1 if weak != "" else 0],
		[I18n.t("Resist"), res, "−20" if res != "" else "—", 1 if res != "" else 0],
		[I18n.t("Withdraw"), "any", I18n.t("free") if rc == 0 else "", rc],
	]
	const LEFT := 32.0
	const RIGHT := 480.0
	const PIP := 25.0
	var vfs := 19
	var wfs := 18
	var widths: Array = []
	while true:
		widths.clear()
		var total := 0.0
		for g: Array in groups:
			var w := f.get_string_size(g[0], HORIZONTAL_ALIGNMENT_LEFT, -1, wfs).x + 6.0
			w += int(g[3]) * PIP
			if g[2] != "":
				w += 4.0 + f.get_string_size(g[2], HORIZONTAL_ALIGNMENT_LEFT, -1, vfs).x
			widths.append(w)
			total += w
		if total + 2 * 10.0 <= RIGHT - LEFT or wfs <= 11:
			break
		wfs -= 1
	var total_w := 0.0
	for w: float in widths:
		total_w += w
	var gap := maxf((RIGHT - LEFT - total_w) / 2.0, 6.0)
	var x := LEFT
	for gi in groups.size():
		var g: Array = groups[gi]
		var ww := f.get_string_size(g[0], HORIZONTAL_ALIGNMENT_LEFT, -1, wfs).x
		_label(root, Rect2(x, 642, ww + 4.0, 58), g[0], f, wfs, pale)
		var px := x + ww + 6.0
		for i in int(g[3]):
			_pip(root, Vector2(px + i * PIP, 659 if gi < 2 else 660), g[1], 24.0 if gi < 2 else 22.0)
		px += int(g[3]) * PIP
		if g[2] != "":
			var vw := f.get_string_size(g[2], HORIZONTAL_ALIGNMENT_LEFT, -1, vfs).x
			_label(root, Rect2(px + 4.0, 642, vw + 4.0, 58), g[2], f, vfs, pale)
		x += widths[gi] + gap


## Width of the stage badge in a creature's top left corner.
const STAGE_W := 92.0
## The picture of the creature an Ascended one ascends from, over the top left of its art.
const EVO_PIC := Rect2(20, 72, STAGE_W, STAGE_W)

## A creature's top left corner: a badge naming its stage (Base, Ascended, Exalted) and,
## on an Ascension, a small window under it with the picture of the creature it ascends from.
static func _stage(root: Control, d: Dictionary, col: Color, trim: Color) -> void:
	var stage: int = d.stage
	var evo := stage > 0
	# Ascensions get a bright badge, Base creatures a quiet one.
	var bg := trim.darkened(0.1) if evo else Color(0.07, 0.075, 0.1)
	var fg := Color(0.06, 0.06, 0.08) if evo else trim.lightened(0.4)
	_panel(root, Rect2(20, 18, STAGE_W, 48), _box(bg, 12, 2, trim.lightened(0.25) if evo else trim))
	var badge: String = I18n.t(["Base", "Ascended", "Exalted"][clampi(stage, 0, 2)]).to_upper()
	_label(root, Rect2(20, 18, STAGE_W, 48), badge, card_word_font(), _fit(card_word_font(), badge, 17, STAGE_W - 10.0), fg, true)
	if not evo:
		return
	var r := EVO_PIC
	_panel(root, r.grow(3), _box(Color(0.035, 0.04, 0.06), 9))
	var prev: Dictionary = DB.card(d.evolves)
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
		_label(root, Rect2(38, y, 436, 26), I18n.t("Ability") + "  ·  " + ab.name, card_strong_font(), 20, Color(0.62, 0.12, 0.08))
		y += 27.0
		y += _para(root, 38, y, 436, I18n.card(ab.text), card_text_font(), fs, ink, 52) + 3.0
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
		var nw := 476.0 - ax - (card_strong_font().get_string_size(show, HORIZONTAL_ALIGNMENT_LEFT, -1, 28).x + 10.0 if show != "" else 0.0)
		var nfs := 23
		while nfs > 14 and card_strong_font().get_string_size(atk.name, HORIZONTAL_ALIGNMENT_LEFT, -1, nfs).x > nw:
			nfs -= 1
		_label(root, Rect2(ax, y, nw, 34), atk.name, card_strong_font(), nfs, ink)
		var dl := _label(root, Rect2(384, y, 92, 34), show, card_strong_font(), 28, ink)
		dl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		y += 35.0
		var at: String = I18n.card(atk.get("text", ""))
		if at != "":
			y += _para(root, 38, y, 436, at, card_text_font(), fs, Color(0.16, 0.14, 0.12), 52)
		y += 5.0
	return y


## Where a picture is cropped when its window is wider than it is: this far down the
## part that is cut off (0 cuts only the bottom, 1 only the top). Heads are near the top
## of a picture, so most of the cut comes off the bottom.
const ART_Y := 0.0

## The height the rules text of a support card takes at font size `fs`, wrapped to the
## width of its text box.
static func _text_h(text: String, fs: int) -> float:
	return _measure(text, card_text_font(), 432.0, fs)


## The height a Label needs to show `text` wrapped to width `w`: its lines, broken the
## way a Label with AUTOWRAP_WORD_SMART breaks them, plus the gap a Label leaves between
## lines. (Font.get_multiline_string_size breaks some texts into a line fewer, which let
## long rules run into the next attack.)
static func _measure(text: String, font: Font, w: float, fs: int) -> float:
	text = _wrap(text, font, fs, w)
	var para := TextParagraph.new()
	para.width = w
	para.break_flags = TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE
	# Rules text is drawn with its terms and names in heavier fonts (rules_text), which
	# take more room: measure it the same way.
	if font == card_text_font():
		for run: Array in Keywords.runs(text):
			para.add_string(run[0], font if run[1] == Keywords.NONE else (card_named_font() if run[1] == Keywords.NAME else card_strong_font()), fs)
	else:
		para.add_string(text, font, fs)
	var lines := maxi(para.get_line_count(), 1)
	# A line holding a word from a taller fallback font (Thai terms in bold) is taller
	# than the plain font's line: the paragraph's own height counts it.
	return ceilf(maxf(lines * font.get_height(fs), para.get_size().y) + (lines - 1) * 3.0 + 2.0)


## Thai writes no spaces between words, and Godot's guess at where its words end splits
## some of the game's own (อี|เธอร์, พื้น|ฐาน). So Thai card text is broken into lines here:
## only where Godot sees a word end, never inside one of the words below or the
## interface's element and Affliction words, and never before closing punctuation or ๆ. The
## lines it returns each fit `w`, so a Label shows them as they are. Other text is
## returned unchanged.
const TH_KEEP := [
	"อีเธอร์", "คริสตัล", "ปริซึม", "พื้นฐาน", "ยกระดับ", "สูงสุด", "สัตว์วิญญาณ",
	"ตราอาคม", "กองเถ้าถ่าน", "แนวหน้า", "กองหนุน", "ความเสียหาย", "ความสามารถ",
	"การโจมตี", "กลยุทธ์", "กลเม็ด", "เครื่องราง", "อาณาเขต", "ศักดิ์สิทธิ์",
	"อาการผิดปกติ", "จุดอ่อน", "ความต้านทาน", "ถอนตัว", "ตัวนับความเสียหาย",
	"กองการ์ด", "คู่แข่ง", "ลดระดับ", "ถูกปราบ",
]
const TH_WORDS_UI := ["Ember", "Tide", "Grove", "Storm", "Void", "Stone",
	"Asleep", "Burned", "Confused", "Paralyzed", "Poisoned"]
const NO_LINE_START := ")]}.,:;!?%ๆ"
static var _th_keep: Array = []
static var _th_keep_lang := ""


static func _wrap(text: String, font: Font, fs: int, w: float) -> String:
	var thai := false
	for i in text.length():
		var c := text.unicode_at(i)
		if c >= 0x0E00 and c <= 0x0E7F:
			thai = true
			break
	if not thai:
		return text
	if _th_keep_lang != I18n.lang():
		_th_keep_lang = I18n.lang()
		_th_keep = TH_KEEP.duplicate()
		for k: String in TH_WORDS_UI:
			_th_keep.append(I18n.t(k))
	var n := text.length()
	# No cut inside a kept word.
	var inside := PackedByteArray()
	inside.resize(n + 1)
	for k: String in _th_keep:
		if k == "":
			continue
		var at := text.find(k)
		while at != -1:
			for i in range(at + 1, at + k.length()):
				inside[i] = 1
			at = text.find(k, at + 1)
	var cuts := {}
	var wb := TextServerManager.get_primary_interface().string_get_word_breaks(text, "th")
	for b in wb:
		if b > 0 and b < n and inside[b] == 0 and not NO_LINE_START.contains(text[b]) and text[b - 1] != "(":
			cuts[b] = true
	var keys := cuts.keys()
	keys.sort()
	var lines: Array = []
	var line := ""
	var from := 0
	keys.append(n)
	for b: int in keys:
		var tok := text.substr(from, b - from)
		from = b
		var cand := line + tok
		if line.strip_edges() != "" and font.get_string_size(cand.strip_edges(), HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > w - 2.0:
			lines.append(line.strip_edges())
			line = tok.strip_edges(true, false)
		else:
			line = cand
	if line.strip_edges() != "":
		lines.append(line.strip_edges())
	return "\n".join(lines)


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


static var _icons := {}

## The crystal icon of an element's Energy (art/emblem/energy_<element>.png; "any" shows
## the colourless one), resampled once to the size it is drawn at. Null without a picture.
static func energy_icon(elem: String, px: int) -> Texture2D:
	# Native creatures wear the Raw Aether crystal: they have no element's own.
	var e := elem if DB.ELEM.has(elem) and elem != "native" else "any"
	var key := "%s %d" % [e, px]
	if not _icons.has(key):
		var tex: Texture2D = null
		var img := DB.art_image("res://art/emblem/energy_%s.png" % e)
		if img != null:
			img.resize(px, px, Image.INTERPOLATE_LANCZOS)
			tex = ImageTexture.create_from_image(img)
		_icons[key] = tex
	return _icons[key]


## Energy symbol: the element's crystal icon, a little larger than the disc it replaces
## and centred on it. Without a picture, a disc in the element's colour.
static func _pip(parent: Node, pos: Vector2, elem: String, d: float) -> void:
	var px := int(d) + 8
	var icon := energy_icon(elem, px)
	if icon != null:
		var ir := TextureRect.new()
		ir.texture = icon
		ir.position = Vector2(roundf(pos.x + d * 0.5 - px * 0.5), roundf(pos.y + d * 0.5 - px * 0.5))
		parent.add_child(ir)
		return
	var col: Color = DB.ANY_COL if elem == "native" else DB.ELEM.get(elem, DB.ANY_COL)
	_panel(parent, Rect2(pos.x, pos.y, d, d), _box(col, int(d * 0.5), 3, Color(0.05, 0.04, 0.03)))
