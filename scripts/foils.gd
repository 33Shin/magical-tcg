class_name Foils
## Foil versions of cards: the finishes there are and which cards come in which. A deck
## holds a card's foil copies beside its plain ones (Decks: deck.foils); a foil copy plays
## as the plain card does and only looks different, so it counts towards the same limit.
##
## The finishes are FINISHES below, each a mix of the layers of shaders/foil.gdshaderinc
## (tried out in the concept lab: concepts.bat, Foils). Which cards have them is
## data/foils.json, a list of entries, each giving one finish to some cards:
##   {"finish": "sigil", "cards": ["Rite of Coronation", ...]}   by name
##   {"finish": "sigil", "where": {"type": "tactic", "kind": "divine"}}
##       every card whose fields hold those values
##
## Deck editor: of(), has(), title(), material(), key(), split().
## Game: tagged() marks a foil copy's card data (Decks.build); Card draws it with
## card_material() and the HUD's preview with material().

const FILE := "res://data/foils.json"
const SHADER := preload("res://shaders/foil_ui.gdshader")
const CARD_SHADER := preload("res://shaders/card_foil.gdshader")

## Every layer of a look, off. A finish's look names only what it turns on.
const PLAIN := {foil = 0, mask = 1, name_foil = 0, emboss = 0.0, emboss_where = 0, watermark = false, strength = 1.0,
		metal = 0.0, depth = 0.0, sweep = false, sparkle = false, aurora = false, live_frame = false, rim = false,
		circle = false, circle_hidden = false, elem_crest = false, rune_band = false, rune_float = false,
		crest_spin = false, crest_colour = 0}
## The switches among the layers, passed to the shader as they are.
const SWITCHES := ["sweep", "sparkle", "aurora", "live_frame", "rim", "circle", "circle_hidden", "elem_crest",
		"rune_band", "rune_float", "crest_spin", "watermark"]
## finish id -> its name (shown as tr(name)) and its look, from the plainest up. A card with
## no finish is the Common print. The looks are the concept lab's rarity ladder
## (tools/concept_lab/foil_concept.gd: RARITIES).
const FINISHES := {
	"uncommon": {
		"name":
			"Uncommon", #i18n
		# Only the name in silver foil.
		"look": {name_foil = 1},
	},
	"rare": {
		"name":
			"Rare", #i18n
		# Holo art on metal foil, a silver name.
		"look": {foil = 1, metal = 0.5, name_foil = 1},
	},
	"relic": {
		"name":
			"Relic", #i18n
		# Raised art with a soft sheen, a gold name.
		"look": {foil = 7, strength = 0.6, metal = 0.5, emboss = 1.0, name_foil = 2},
	},
	"starfall": {
		"name":
			"Starfall", #i18n
		# Starlight over all but the text box on full metal foil, the art set back at full
		# depth, a rainbow name.
		"look": {foil = 8, mask = 4, metal = 1.0, depth = 1.0, name_foil = 3},
	},
	"phantom": {
		"name":
			"Phantom", #i18n
		# Ghost art, raised and set back, a silver name.
		"look": {foil = 13, emboss = 0.6, depth = 0.5, name_foil = 1},
	},
	"gilt": {
		"name":
			"Gilt", #i18n
		# Cold foil: only the frame's lines in gold, and a gold name.
		"look": {foil = 3, mask = 5, metal = 0.6, name_foil = 2},
	},
	"sigil": {
		"name":
			"Sigil", #i18n
		# A hidden sigil behind the creature, seen only when the card is tilted, in rainbow
		# foil; prism-line art set back at full depth; the card's crest in its text box.
		"look": {foil = 6, metal = 0.6, depth = 1.0, name_foil = 3, circle = true, circle_hidden = true,
				elem_crest = true, crest_colour = 3},
	},
}
## The crests' colours, by a look's crest_colour: the card's own (its element's), gold,
## arcane blue, rainbow foil (white here; the shader colours it) and silver.
const CREST_COLS := [Color.TRANSPARENT, Color(1.0, 0.8, 0.4), Color(0.45, 0.72, 1.0), Color.WHITE, Color(0.86, 0.89, 0.96)]
## The magic circle's star for each element: how many points, and how many each line skips.
const STAR := {"ember": [5, 2], "tide": [6, 2], "grove": [7, 3], "storm": [8, 3], "void": [9, 4]}
## The colour of the living frame and crests on a card with no element (a Tactic): gold.
const NO_ELEM_COL := Color(1.0, 0.8, 0.4)

## card name -> its finishes, in the order of FINISHES. Read on first use.
static var _by_card: Dictionary = {}
static var _loaded := false


static func _load() -> void:
	_loaded = true
	_by_card = {}
	if not FileAccess.file_exists(FILE):
		return
	var list: Variant = DB._read(FILE)
	if not list is Array:
		push_error("%s must hold a list of entries" % FILE)
		return
	var got := {}
	for e: Variant in list:
		if not e is Dictionary or not FINISHES.has(String(e.get("finish", ""))):
			push_error("%s: every entry needs a finish, one of %s: %s" % [FILE, FINISHES.keys(), e])
			continue
		var f := String(e.finish)
		for n: Variant in e.get("cards", []):
			if DB.by_name(String(n)).is_empty():
				push_error("%s: %s is not a card" % [FILE, n])
			else:
				got[String(n)] = got.get(String(n), {}).merged({f: true})
		var where: Variant = e.get("where")
		if where is Dictionary and not where.is_empty():
			for d: Dictionary in DB.CARDS:
				var ok := true
				for k: Variant in where:
					if not d.has(k) or str(d[k]) != str(where[k]):
						ok = false
						break
				if ok:
					got[d.name] = got.get(d.name, {}).merged({f: true})
	for n: String in got:
		_by_card[n] = FINISHES.keys().filter(func(f: String) -> bool: return got[n].has(f))


## The finishes `card` comes in, besides its plain print.
static func of(card: String) -> Array:
	if not _loaded:
		_load()
	return _by_card.get(card, [])


static func has(card: String, finish: String) -> bool:
	return of(card).has(finish)


## A finish's name, translated.
static func title(finish: String) -> String:
	return I18n.t(FINISHES[finish].name) if FINISHES.has(finish) else finish


## One version of a card as a single word, for keying lists by version: the plain card is
## its name.
static func key(card: String, finish: String) -> String:
	return card if finish == "" else "%s#%s" % [card, finish]


## key() taken apart: [card name, finish].
static func split(k: String) -> Array:
	var i := k.rfind("#")
	return [k, ""] if i < 0 else [k.left(i), k.substr(i + 1)]


## Card data `d` as a copy in `finish`: the same card, with "foil" naming its finish
## ("" leaves `d` as it is). The game reads it when the card is made (GameRules.make_card).
static func tagged(d: Dictionary, finish: String) -> Dictionary:
	if finish == "":
		return d
	var t := d.duplicate()
	t.foil = finish
	return t


## A material that draws `face` (the card's baked face) in `finish`, for a TextureRect or
## TextureButton showing that face. Set its "look" to where the eye is (see
## shaders/foil_ui.gdshader) to tilt it.
static func material(card: String, finish: String, face: Texture2D) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = SHADER
	m.set_shader_parameter("look", Vector2.ZERO)
	m.set_shader_parameter("flat_view", true)
	# A softer glare than on the table: flat, it has no tone curve to take the edge off.
	m.set_shader_parameter("glare", 0.35)
	apply(m, card, finish, face)
	return m


## A material for the face of a card on the table in `finish` (shaders/card_foil.gdshader).
static func card_material(card: String, finish: String, face: Texture2D) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = CARD_SHADER
	apply(m, card, finish, face)
	return m


## Set up foil material `m` for card `card`'s face `face` in `finish`: the finish's layers,
## and where the parts of that card's face are. Call it again when the card changes face.
static func apply(m: ShaderMaterial, card: String, finish: String, face: Texture2D) -> void:
	var look: Dictionary = PLAIN.merged(FINISHES.get(finish, {}).get("look", {}), true)
	var d := DB.by_name(card)
	var elem := String(d.get("elem", ""))
	var col: Color = DB.col(elem) if elem != "" else NO_ELEM_COL
	m.set_shader_parameter("albedo_tex", face)
	m.set_shader_parameter("noise_tex", Card.noise())
	# Where the art, name and text sit on this card's face, in UV.
	var lay: Dictionary = CardFace.layouts.get(card, {})
	var sz := Vector2(CardFace.SZ)
	for k: String in ["art_rect", "name_rect", "text_rect", "inset_rect"]:
		# No inset_rect: none, so a material set up again for another card loses the old one.
		if lay.has(k) or k == "inset_rect":
			var r: Rect2 = lay.get(k, Rect2())
			m.set_shader_parameter(k, Vector4(r.position.x / sz.x, r.position.y / sz.y, r.size.x / sz.x, r.size.y / sz.y))
	m.set_shader_parameter("dark_ink", lay.get("dark_ink", d.get("type", "") == "tactic"))
	m.set_shader_parameter("elem_col", col)
	# The crest: the element's emblem, or on a Divine Tactic the Tactic icon (art/ui/icon_tactic.png).
	var crest: Texture2D = CardFace.energy_icon(elem, 160) if elem != "" else (UiKit.tex("icon_tactic") if d.get("kind", "") == "divine" else null)
	m.set_shader_parameter("crest_tex", crest)
	m.set_shader_parameter("elem_crest", look.elem_crest and crest != null)
	var star: Array = STAR.get(elem, [6, 2])
	m.set_shader_parameter("crest_points", star[0])
	m.set_shader_parameter("crest_step", star[1])
	m.set_shader_parameter("foil", look.foil)
	m.set_shader_parameter("mask", look.mask)
	m.set_shader_parameter("name_foil", look.name_foil)
	m.set_shader_parameter("emboss", look.emboss)
	m.set_shader_parameter("emboss_where", look.emboss_where)
	m.set_shader_parameter("foil_metal", look.metal)
	m.set_shader_parameter("depth", look.depth)
	m.set_shader_parameter("strength", look.strength)
	for k: String in SWITCHES:
		if k != "elem_crest":
			m.set_shader_parameter(k, look[k])
	# The card's own colour, lifted so its lines glow rather than sink into the art.
	var cc: Color = col.lerp(Color.WHITE, 0.3) if look.crest_colour == 0 else CREST_COLS[look.crest_colour]
	m.set_shader_parameter("crest_col", cc)
	m.set_shader_parameter("crest_rainbow", look.crest_colour == 3)
