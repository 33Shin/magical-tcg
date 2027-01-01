class_name LoadingScreen
extends CanvasLayer
## The screen shown while the game loads: a card being painted on an artist's desk, the
## paint front crossing its picture as loading goes on (the painting is the progress: there
## is no bar), and a tip note beside it. Built from separate pieces in art/ui/loading (the design is
## art/preview/concepts/loading/tips/tip_A_note_on_desk_1.png without its logo and bar; the
## sources and the script that cut them are in art/sheets/ui_loading).
##
## It lives under the tree's root, not in the game scene, so it stays up while the scene
## is loaded again after a game:
##     LoadingScreen.open(get_tree())          show it (at once, or fading in with `fade`)
##     LoadingScreen.progress(0.4)             how far loading has got, 0..1
##     await LoadingScreen.close()             finish the painting; returns when it is
##                                             done, and the screen fades out a frame later,
##                                             over whatever was put up in that frame

## Emitted when the screen covers everything (at once, or after fading in).
signal shown
## Emitted when, after close(), the painting is finished; the fade out starts a frame later.
signal painted

## The size the design is laid out in; the whole screen is scaled to cover the window.
const SIZE := Vector2(1672, 941)
const LAYER := 120
## Each piece: its centre in the design, its width there and its tilt in degrees.
const CARD_AT := [Vector2(606, 465), 585.0, -9.12]
const NOTE_AT := [Vector2(1282, 470), 681.0, 3.25]
## Where a shadow falls from its piece, in design pixels, and how dark it is.
const SHADOW_OFF := Vector2(7, 13)
const SHADOW_A := 0.6
## The shadow pictures are this many pixels larger than their piece on every side.
const SHADOW_PAD := 57.0
## In the pieces' own pixels: the card's art window, the note's title strip and text box.
const ART_BOX := Rect2(43, 40, 775, 681)
const STRIP_BOX := Rect2(320, 33, 1025, 147)
const TEXT_BOX := Rect2(150, 232, 1277, 590)
## How much of the title strip the title's ink may fill, across and up.
const HEAD_FILL := Vector2(0.8, 0.78)
const GOLD := Color(0.96, 0.82, 0.47)
const INK := Color(0.14, 0.11, 0.09)
## The tip's font size: as large as fits the text box, between these two.
const TIP_BIG := 90
const TIP_LEAST := 40
## The gold the tip's words must not be written over, as boxes in the note's own pixels
## (measured from the picture): the sprays in its lower corners, each a stair of boxes,
## and the border line down the left, which the text box starts on. The text box
## reaches into the sprays, so a long last line could run over one: the words keep
## TIP_CLEAR pixels away from all of it.
const GOLD_AT := [
	Rect2(100, 690, 90, 60), Rect2(100, 750, 130, 40), Rect2(100, 790, 210, 60),
	Rect2(1365, 790, 210, 60), Rect2(1445, 750, 130, 40), Rect2(1490, 690, 90, 60),
	Rect2(100, 197, 51, 643),
]
const TIP_CLEAR := 10.0
## How fast the shown progress may catch up with the real one, per second: a whole
## painting takes at least this long to fill.
const CATCH_UP := 1.6
const FADE := 0.35

## The tips, one shown at random each time.
const TIPS := [
	"Once per turn, you may swap your Vanguard with a Reserve creature by paying its withdraw cost.", #i18n
	"You may bind one Crystal each turn. It stays with that creature and gives it Aether.", #i18n
	"Attacking ends your turn, so play your Tactics and bind your Crystal first.", #i18n
	"Play as many Cantrips as you like, but only one Divine each turn.", #i18n
	"No Duelist can play a Divine on their own first turn.", #i18n
	"Each creature you defeat breaks a Sigil. Break your last one to win.", #i18n
	"A creature takes double damage from the element it is weak to.", #i18n
	"A creature cannot ascend on the turn it was summoned.", #i18n
	"The Duelist who goes first cannot attack on their first turn.", #i18n
	"If you have no creatures left in play, you lose. Keep one or two in your Reserve.", #i18n
	"An ascended creature keeps its damage, its Crystals and its Relic.", #i18n
	"If you must draw at the start of your turn and your deck is empty, you lose.", #i18n
	"Native creatures have no element: most pay for their attacks with Raw Aether, which any Crystal gives.", #i18n
	"Anyone may look through the Ashes, where spent and defeated cards go.", #i18n
]

static var _live: LoadingScreen = null
## Tests only: the number of the tip every screen opened from now on shows (-1: one at random).
static var tip_pick := -1

var _root: Control
var _stage: Control
## The card and the tip note: they lie on the stage, made smaller there by as much as the
## stage outgrows the screen, so that a screen that is not 16:9 shows them whole (see _fit).
var _front: Control
var _art_mat: ShaderMaterial
## The card's picture and the tip's text (tools/loading_shot.gd sets them for its pictures).
var art_rect: TextureRect
var tip_label: Label
## The real progress, and the one shown (which follows it at CATCH_UP).
var _target := 0.0
var _shown := 0.0
var _closing := false
var _fading := false
## Whether it has come to cover the whole screen (`shown` has been emitted).
var _covers := false
var _last_ms := 0


## Show the loading screen (or keep the one already up). With `fade` it fades in over
## what is on screen; otherwise it covers the screen from its first frame.
static func open(tree: SceneTree, fade := false) -> LoadingScreen:
	if is_instance_valid(_live) and not _live._fading:
		_live._closing = false
		return _live
	if is_instance_valid(_live):
		_live.queue_free()
	var ls := LoadingScreen.new()
	ls.set_meta("fade", fade)
	_live = ls
	# The game scene may be setting itself up under the root right now: join it after.
	tree.root.add_child.call_deferred(ls)
	return ls


## Fade the loading screen in over what is showing (or keep the one up) and return once
## it covers everything.
static func cover(tree: SceneTree) -> void:
	var ls := open(tree, true)
	if not ls._covers:
		await ls.shown


static func progress(f: float) -> void:
	if is_instance_valid(_live):
		_live._target = maxf(_live._target, clampf(f, 0.0, 1.0))


## Loading is done: the painting finishes (await the signal returned to know when), then
## the screen fades away. Only while is_up().
static func close() -> Signal:
	_live._target = 1.0
	_live._closing = true
	return _live.painted


static func is_up() -> bool:
	return is_instance_valid(_live)


func _ready() -> void:
	layer = LAYER
	process_mode = Node.PROCESS_MODE_ALWAYS
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_root)
	var under := ColorRect.new()
	under.color = Color(0.1, 0.05, 0.02)
	under.set_anchors_preset(Control.PRESET_FULL_RECT)
	under.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(under)
	_stage = Control.new()
	_stage.size = SIZE
	_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_stage)
	get_viewport().size_changed.connect(_fit)
	_fit()
	_build()
	_last_ms = Time.get_ticks_msec()
	if get_meta("fade", false):
		_root.modulate.a = 0.0
		Sfx.play("loading_in")
		var tw := create_tween()
		tw.tween_property(_root, "modulate:a", 1.0, FADE)
		tw.finished.connect(_now_covers)
	else:
		_now_covers.call_deferred()


func _now_covers() -> void:
	_covers = true
	shown.emit()


func _exit_tree() -> void:
	if _live == self:
		_live = null


## Scale the design to cover the window, centred, whatever the window's shape. On a
## screen that is not 16:9 the desk then runs off two of its sides; the card and the note
## are made smaller in its middle so that they still fit.
func _fit() -> void:
	var vs := get_viewport().get_visible_rect().size
	var s := maxf(vs.x / SIZE.x, vs.y / SIZE.y)
	_stage.scale = Vector2(s, s)
	_stage.position = (vs - SIZE * s) / 2.0
	if _front != null:
		var whole := minf(vs.x / SIZE.x, vs.y / SIZE.y) / s
		_front.pivot_offset = SIZE / 2.0
		_front.scale = Vector2(whole, whole)


func _build() -> void:
	var desk := _picture(_stage, "loading/desk", Vector2.ZERO)
	desk.size = SIZE
	_front = Control.new()
	_front.size = SIZE
	_front.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.add_child(_front)
	_fit()
	_shadow("loading/card_shadow", CARD_AT)
	_shadow("loading/note_shadow", NOTE_AT)
	# The card: a creature's own picture, half painted, under the frame.
	var card := _piece("loading/card", CARD_AT)
	var art := TextureRect.new()
	art.texture = _some_art()
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	art.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	art.position = ART_BOX.position
	art.size = ART_BOX.size
	art.clip_contents = true
	_art_mat = ShaderMaterial.new()
	_art_mat.shader = load("res://shaders/sketch_reveal.gdshader")
	art.material = _art_mat
	card.add_child(art)
	art_rect = art
	_picture(card, "loading/card", Vector2.ZERO)
	# The tip note.
	var note := _piece("loading/note", NOTE_AT)
	_picture(note, "loading/note", Vector2.ZERO)
	note.add_child(_head(tr("Tip")))
	var body := Label.new()
	body.text = tr(TIPS[tip_pick] if tip_pick >= 0 else TIPS.pick_random())
	body.position = TEXT_BOX.position
	body.size = TEXT_BOX.size
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	body.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var f := CardFace.card_strong_font()
	body.add_theme_font_override("font", f)
	body.add_theme_constant_override("line_spacing", -6)
	body.set_meta("ui_frame", TEXT_BOX)
	body.add_theme_color_override("font_color", INK)
	note.add_child(body)
	tip_label = body
	# Only now: a label outside the tree has not wrapped its text, so it cannot be fitted.
	_fit_label(body, TIP_BIG, TIP_LEAST)
	_show(0.0)


## The note's title: its inked letters, marks above and below included (Vietnamese
## "Mẹo", Thai), centred in the navy strip, at up to 120 and smaller only if they would
## not fit it. A label is never shorter than its font's line, which is taller than the
## strip: so the label is placed by where its baseline must go, not by the strip's box.
func _head(text: String) -> Label:
	var f := CardFace.card_word_font()
	var sz := 120
	var ink := UiKit.ink_rect(f, text, sz)
	while sz > 56 and (ink.size.y > STRIP_BOX.size.y * HEAD_FILL.y or ink.size.x > STRIP_BOX.size.x * HEAD_FILL.x):
		sz -= 4
		ink = UiKit.ink_rect(f, text, sz)
	var head := Label.new()
	head.text = text
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	head.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	head.add_theme_font_override("font", f)
	head.add_theme_font_size_override("font_size", sz)
	head.add_theme_color_override("font_color", GOLD)
	head.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	head.set_meta("ui_frame", STRIP_BOX.grow_individual(-24, -12, -24, -12))
	var mid := STRIP_BOX.get_center()
	var baseline := mid.y - (ink.position.y + ink.size.y / 2.0)
	head.position = Vector2(STRIP_BOX.position.x, baseline - f.get_ascent(sz))
	head.size = Vector2(STRIP_BOX.size.x, f.get_height(sz))
	# Centred by its inked width, not its advance (a trailing mark or space would shift it).
	head.position.x += (STRIP_BOX.size.x - ink.size.x) / 2.0 - ink.position.x - (STRIP_BOX.size.x - f.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x) / 2.0
	return head


## Show tip `text` (already translated), at the largest size that fits the note.
func set_tip(text: String) -> void:
	tip_label.text = text
	_fit_label(tip_label, TIP_BIG, TIP_LEAST)


## The largest font size from `big` down to `least` at which label `l`'s text fits the
## text box. Measured by the label itself: its lines are taller than the font's own
## line height (a font it falls back on for a glyph can be taller), so a size the font
## alone says fits could still grow the label past the note's edge. The label has to be
## in the tree: outside it a label counts one line whatever its text.
func _fit_label(l: Label, big: int, least: int) -> void:
	assert(l.is_inside_tree(), "a tip is fitted once its label is in the tree")
	var sz := big
	while true:
		l.add_theme_font_size_override("font_size", sz)
		# A label that had grown to hold larger text goes back to the box before it is measured.
		l.position = TEXT_BOX.position
		l.size = TEXT_BOX.size
		if sz <= least or (tip_height(l) <= TEXT_BOX.size.y and tip_clear(l)):
			break
		sz -= 2
	l.position = TEXT_BOX.position
	l.size = TEXT_BOX.size


## The height the lines of label `l` take, at its font size and width as they are now.
static func tip_height(l: Label) -> float:
	var n := l.get_line_count()
	return n * l.get_line_height() + maxi(n - 1, 0) * l.get_theme_constant("line_spacing")


## The box the ink of each word of label `l` takes, in the note's pixels (the label's
## parent's): across, from the word's first letter to its last; up and down, its
## letters' own ink, marks above and below included. A word is what stands between two
## spaces on one line (in a script written without spaces, the whole line).
static func tip_words(l: Label) -> Array[Rect2]:
	var out: Array[Rect2] = []
	var font: Font = l.get_theme_font("font")
	var sz: int = l.get_theme_font_size("font_size")
	var text := l.text
	var from := -1
	var box := Rect2()
	for i in text.length() + 1:
		var blank := i == text.length() or text[i] == " " or text[i] == "\n"
		var r := l.get_character_bounds(i) if not blank else Rect2()
		if not blank and r.size.x <= 0.0:
			continue
		# A space, the end, or a letter on the next line: the word is complete.
		if from >= 0 and (blank or r.position.y > box.position.y + box.size.y * 0.5):
			var ink := UiKit.ink_rect(font, text.substr(from, i - from), sz)
			# A label puts each line's baseline at its font's ascent below the line's top.
			var base := box.position.y + font.get_ascent(sz)
			out.append(Rect2(l.position + Vector2(box.position.x, base + ink.position.y), Vector2(box.size.x, ink.size.y)))
			from = -1
		if blank:
			continue
		if from < 0:
			from = i
			box = r
		else:
			box = box.merge(r)
	return out


## Whether every word of label `l` stays inside the text box and TIP_CLEAR away from the
## gold on the note: the sprays in its corners and the border line.
static func tip_clear(l: Label) -> bool:
	for r: Rect2 in tip_words(l):
		if not TEXT_BOX.grow(1.0).encloses(r):
			return false
		for k: Rect2 in GOLD_AT:
			if k.grow(TIP_CLEAR).intersects(r):
				return false
	return true


## How tip label `l` sits in the note, as it is now: its font size and lines, the height
## its lines take (`height`), its own box (`label`: a label grows past the box it was
## given if its words need more), how much of the text box's height the lines fill
## (`fill`), whether its words keep clear of the note's gold (`clear`), and whether
## it all stays inside the text box and clear (`fits`).
static func measure(l: Label) -> Dictionary:
	var h := tip_height(l)
	var box := Rect2(l.position, l.size)
	var clear := tip_clear(l)
	return {
		"font_size": l.get_theme_font_size("font_size"), "lines": l.get_line_count(),
		"height": h, "label": box, "fill": h / TEXT_BOX.size.y, "clear": clear,
		"fits": clear and h <= TEXT_BOX.size.y + 0.5 and TEXT_BOX.grow(0.5).encloses(box),
	}


## A picture from art/ui at its own size, added to `parent` at `at`.
func _picture(parent: Control, name: String, at: Vector2) -> TextureRect:
	var t := TextureRect.new()
	t.texture = UiKit.tex(name)
	t.position = at
	if t.texture != null:
		t.size = t.texture.get_size()
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(t)
	return t


## A holder for a piece, in that piece's own pixels, placed and tilted as the design has it.
func _piece(name: String, at: Array) -> Control:
	var t := UiKit.tex(name)
	var sz := t.get_size() if t != null else Vector2(100, 100)
	var c := Control.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.size = sz
	c.pivot_offset = sz / 2.0
	var s: float = at[1] / sz.x
	c.scale = Vector2(s, s)
	c.position = (at[0] as Vector2) - sz / 2.0
	c.rotation_degrees = at[2]
	_front.add_child(c)
	return c


## A soft shadow under a piece, from its shadow picture (SHADOW_PAD larger on every side).
func _shadow(name: String, at: Array) -> void:
	var t := UiKit.tex(name)
	if t == null:
		return
	var piece := UiKit.tex(name.trim_suffix("_shadow"))
	var s: float = at[1] / piece.get_width()
	var c := _piece(name, [at[0] + SHADOW_OFF, t.get_width() * s, at[2]])
	c.modulate.a = SHADOW_A
	_picture(c, name, Vector2.ZERO)


## The picture of a creature that has one: a different one each time.
func _some_art() -> Texture2D:
	var pool := DB.CARDS.filter(func(d: Dictionary) -> bool: return d.get("type", "") == "unit")
	pool.shuffle()
	for d: Dictionary in pool.slice(0, 12):
		var t := UiKit.art(d)
		if t != null:
			return t
	return CardFace.placeholder_art(Color(0.3, 0.55, 1.0))


func _process(_dt: float) -> void:
	# Real time: the battle speed setting changes the engine's time scale.
	var now := Time.get_ticks_msec()
	var dt := minf((now - _last_ms) / 1000.0, 0.1)
	_last_ms = now
	if _shown < _target:
		_show(minf(_target, _shown + CATCH_UP * dt))
	if _closing and not _fading and _shown >= 1.0:
		_fading = true
		# While it fades, what is under it can already be used.
		_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
		Sfx.play("loading_done")
		painted.emit()
		# A frame for what is put up when `painted` comes to be drawn under the screen.
		await get_tree().process_frame
		var tw := create_tween()
		tw.tween_property(_root, "modulate:a", 0.0, FADE)
		tw.finished.connect(queue_free)


func _show(f: float) -> void:
	_shown = f
	if _art_mat != null:
		_art_mat.set_shader_parameter("reveal", f)
