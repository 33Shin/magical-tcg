class_name DB
## Card catalogue for the sandbox. Everything here is original placeholder content.
##
## Card types
##   unit    A creature. Fights from the Active spot, waits on the Bench and evolves up
##           its line: stage 0 (Basic) -> 1 -> 2. Has one or two `attacks` and maybe an
##           `ability`. How many Sigils its defeat breaks comes from its type, never its
##           name: see sigils().
##   energy  Attached once per turn to pay for attacks and retreating. `provides` lists
##           what a special Energy counts as ("any" = colourless, "wild" = any element).
##   tactic  One-shot effect. `kind` is "normal" (any number per turn) or "divine" (one
##           per turn). `fx` names the effect, `n` its size.
##   gear    Stays attached to a creature (one each) and grants the passive `op`.
##   field   Stays in play for both players until another Field replaces it.
##
## Every effect a card names is a script in scripts/effects/ (see effect.gd there):
## attack ops in attack/, tactic `fx` in tactic/, active and enter abilities in
## ability/, passive abilities and Gear in passive/, Fields in field/.
##
## Attack `fx` is a list of ops. An op with "flip": "heads"/"tails" only happens on
## that coin result.
##
## Ability `kind`: "active" (once per turn, from the creature's menu), "passive"
## (always on) or "enter" (when the card is played from the hand). An active or enter
## ability with "flip": true only works on heads.

const ELEM := {
	"ember": Color(1.0, 0.42, 0.12),
	"tide": Color(0.2, 0.62, 1.0),
	"grove": Color(0.38, 0.85, 0.3),
	"storm": Color(1.0, 0.84, 0.25),
	"void": Color(0.72, 0.38, 1.0),
	# Stone, the element of rock and earth: grey and orange. Its id is still "neutral".
	"neutral": Color(0.86, 0.6, 0.38),
	# Native: creatures with no element, no magic of their own. They wear the silver of
	# Raw Aether, which most of them pay their attacks with.
	"native": Color(0.82, 0.82, 0.86),
}

## Raw Aether: a cost any Crystal pays.
const ANY_COL := Color(0.82, 0.82, 0.86)
## What has no element at all (a Tactic): parchment, not an element's colour.
const NONE_COL := Color(0.84, 0.74, 0.55)


## The colour of element `elem`; parchment for a card with none ("", a Tactic).
## Whether card data `d` is played by binding it to a creature, other than a Crystal:
## Gear, and the Tactics that stay bound for a while (Ruby Spur, Aegis Brooch ...).
static func binds(d: Dictionary) -> bool:
	return d.type == "gear" or (d.type == "tactic" and d.get("fx", "") == "expiring_gear")


## Creature types whose defeat breaks more than 1 Sigil: the card flag that marks the
## type -> how many Sigils. Empty for now (every creature breaks 1); a new type goes
## in here, e.g. "colossus": 2 for cards marked "colossus": true.
const SIGIL_TYPES := {}


## How many Sigils the defeat of creature `d` breaks: 0 for a token, else the count of
## its type in SIGIL_TYPES, else 1. Counted by type, never by the card's name.
static func sigils(d: Dictionary) -> int:
	if d.get("token", false):
		return 0
	var n := 1
	for t: String in SIGIL_TYPES:
		if d.get(t, false):
			n = maxi(n, int(SIGIL_TYPES[t]))
	return n


## Whether card data `d`, held over the table, turns into a round seal of its art: the
## cards that go onto a creature, other than Crystals (bound cards and Ascended creatures).
static func seals(d: Dictionary) -> bool:
	return binds(d) or (d.type == "unit" and int(d.get("stage", 0)) > 0)


static func col(elem: String) -> Color:
	return ELEM.get(elem, NONE_COL)


## Whether `elem` is an element a creature can share, match or take: not Stone or Native,
## which effects treat as having no type to match (their texts say "other than Stone"),
## and not "" (a Tactic).
static func typed(elem: String) -> bool:
	return elem != "" and elem != "neutral" and elem != "native"

## The elements' names, in English (each name a translation key, #i18n).
const ELEM_NAME := {
	"ember":
		"Ember", #i18n
	"tide":
		"Tide", #i18n
	"grove":
		"Grove", #i18n
	"storm":
		"Storm", #i18n
	"void":
		"Void", #i18n
	"neutral":
		"Stone", #i18n
	"native":
		"Native", #i18n
}

## What the player reads for an element: its id with a capital, except "neutral", which is
## the Stone element, and "native", the creatures with none. English, as the card faces print it: the interface shows
## tr(DB.elem_name(e)).
static func elem_name(elem: String) -> String:
	return String(ELEM_NAME.get(elem, elem.capitalize()))

## elem -> the element whose attacks deal double damage to it.
const WEAK := {"ember": "tide", "tide": "grove", "grove": "ember", "storm": "void", "void": "storm"}
## elem -> the element whose attacks deal 20 less damage to it.
const RESIST := {"ember": "grove", "tide": "ember", "grove": "tide"}

## Each element's basic Crystal, by card id (Ember Crystal, Tide Crystal, ...).
const ENERGY := {"ember": "cor-223", "tide": "cor-224", "grove": "cor-222", "storm": "cor-225", "void": "cor-227", "neutral": "cor-226"}

const STATUS_COL := {
	"poison": Color(0.75, 0.4, 1.0), "burn": Color(1.0, 0.5, 0.15), "asleep": Color(0.6, 0.75, 1.0),
	"paralyzed": Color(1.0, 0.9, 0.3), "confused": Color(1.0, 0.5, 0.8),
}
## Shown translated where used: tr(DB.STATUS_NAME[s]).
const STATUS_NAME := {
	"poison":
		"Poisoned", #i18n
	"burn":
		"Burned", #i18n
	"asleep":
		"Asleep", #i18n
	"paralyzed":
		"Paralyzed", #i18n
	"confused":
		"Confused", #i18n
}

## The catalogue lives in JSON, read once when the game starts:
##   data/cards/<expansion>/*.json   every card, one folder per expansion; each file is
##                       a list (how they are split up does not matter, a new file is
##                       picked up by itself). Every card has an `id` ("cor-007",
##                       "din-150"), and everything that points at a card (decks,
##                       `evolves`, foils, the code) uses that id, never the name
##   data/decks.json     how decks are put together:
##     sets      each element's creature sets, one of which a deck is built from. A set
##               has a name (`set`), a three-stage line, a two-stage line, a lone
##               Basic, a Prime, and (optionally) its Field
##     staples   tactics every deck runs, with how many
##     extras    the pool the rest are drawn from, extra_n of them per deck
##     twin      the colourless special Energy (name) and twin_n, how many per deck
##   data/expansions.json   the releases in order (id, name, code, cards); a card's
##               collector number is its place in its expansion's list. Every card
##               must be in exactly one. Kept by tools/expansions.py, which also
##               writes the readable list, docs/expansions.md
## Mistakes in those files (bad JSON, a name used twice, a deck naming a card that does
## not exist) are reported as errors at start-up.
const CARD_DIR := "res://data/cards"
const DECK_FILE := "res://data/decks.json"
const EXPANSION_FILE := "res://data/expansions.json"
const LAB_DIR := "res://data/lab"

## The kinds of picture file art comes in, in the order they are looked for.
const ART_EXTS := [".png", ".jpg", ".webp"]


## The picture at `path` ("res://art/ui/gear.png"), or null when there is none. Art is
## imported by Godot like any other resource (lossless, with mipmaps: see
## [importer_defaults] in project.godot), so a picture that was added or changed is only
## seen once the project has been imported again; run.bat does that by itself.
static func art_texture(path: String) -> Texture2D:
	return load(path) as Texture2D if path != "" and ResourceLoader.exists(path) else null


## The picture `base` names without its extension (.png, .jpg or .webp), or null.
static func art_texture_any(base: String) -> Texture2D:
	for ext: String in ART_EXTS:
		var t := art_texture(base + ext)
		if t != null:
			return t
	return null


## A picture's pixels, to resample or to read: a copy of its own, without mipmaps. Null
## when there is no such picture.
static func art_image(path: String) -> Image:
	var t := art_texture(path)
	var img := t.get_image() if t != null else null
	if img == null:
		return null
	if img.is_compressed():
		img.decompress()
	img.clear_mipmaps()
	return img


## The releases, oldest first, as data/expansions.json has them. _load_cards() fills it
## and gives every card its `expansion` (id) and `number` (from 1).
static var EXPANSIONS: Array = []
static var CARDS: Array = _load_cards()
static var _by_id: Dictionary = _index(CARDS)
static var _decks: Dictionary = _load_decks()
static var SETS: Dictionary = _decks.get("sets", {})
static var STAPLES: Dictionary = _decks.get("staples", {})
static var EXTRAS: Array = _decks.get("extras", [])
static var EXTRA_N: int = _decks.get("extra_n", 0)
## The colourless special Energy every deck carries (`twin`), and how many (`twin_n`).
static var TWIN: String = _decks.get("twin", "")
static var TWIN_N: int = _decks.get("twin_n", 0)
## Name of the only set decks are built from ("" = any). `--set=<name>` sets it.
static var only_set := ""


## Parse a JSON file. Whole numbers come back as ints, the way the rules expect them.
static func _read(path: String) -> Variant:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		push_error("Cannot open %s" % path)
		return null
	var json := JSON.new()
	if json.parse(f.get_as_text()) != OK:
		push_error("%s, line %d: %s" % [path, json.get_error_line(), json.get_error_message()])
		return null
	return _ints(json.data)


static func _ints(v: Variant) -> Variant:
	if v is float and v == floorf(v):
		return int(v)
	if v is Array:
		for i: int in v.size():
			v[i] = _ints(v[i])
	elif v is Dictionary:
		for k: Variant in v:
			v[k] = _ints(v[k])
	return v


static func _load_cards() -> Array:
	var out: Array = []
	var paths: Array = []
	for sub: String in DirAccess.get_directories_at(CARD_DIR):
		for n: String in DirAccess.get_files_at(CARD_DIR + "/" + sub):
			if n.ends_with(".json"):
				paths.append(CARD_DIR + "/" + sub + "/" + n)
	paths.sort()
	for path: String in paths:
		var list: Variant = _read(path)
		if not list is Array:
			push_error("%s must hold a list of cards" % path)
			continue
		for c: Variant in list:
			if not (c is Dictionary and c.has("id") and c.has("name") and c.has("type")):
				push_error("%s: a card needs at least an id, a name and a type: %s" % [path, c])
			elif c.type == "tactic" and c.has("elem"):
				push_error("%s: %s is a Tactic, which has no element: drop its elem" % [path, c.id])
			elif c.type != "tactic" and not ELEM.has(c.get("elem", "")):
				push_error("%s: %s needs an elem, one of %s" % [path, c.id, ", ".join(ELEM.keys())])
			else:
				_fill(c)
				out.append(c)
	if out.is_empty():
		push_error("No cards found in %s" % CARD_DIR)
	_tag_expansions(out)
	# `--lab` adds the mechanics lab: plain test cards, one per effect, that are not
	# part of the game's card pool.
	if OS.get_cmdline_user_args().has("--lab"):
		for n: String in DirAccess.get_files_at(LAB_DIR):
			if n.ends_with(".json") and n != "decks.json":
				var list: Variant = _read(LAB_DIR + "/" + n)
				if list is Array:
					for c: Variant in list:
						_fill(c)
						c["expansion"] = "lab"
						out.append(c)
	return out


## Give each card its expansion and collector number from data/expansions.json.
static func _tag_expansions(cards: Array) -> void:
	var list: Variant = _read(EXPANSION_FILE)
	if not list is Array:
		push_error("%s must hold a list of expansions" % EXPANSION_FILE)
		return
	EXPANSIONS = list
	var by_id := {}
	for c: Dictionary in cards:
		by_id[c.id] = c
	for x: Dictionary in EXPANSIONS:
		for i: int in x.cards.size():
			var n: String = x.cards[i]
			if not by_id.has(n):
				push_error("%s: expansion %s lists %s, which is not a card" % [EXPANSION_FILE, x.id, n])
			elif by_id[n].has("expansion"):
				push_error("%s: %s is in both %s and %s" % [EXPANSION_FILE, n, by_id[n].expansion, x.id])
			else:
				by_id[n]["expansion"] = x.id
				by_id[n]["number"] = i + 1
	for c: Dictionary in cards:
		if not c.has("expansion"):
			push_error("%s (%s) is in no expansion: add it with python tools/expansions.py --add=<id>" % [c.id, c.name])


## The fields every card has once read: a Tactic's element is "" (it has none), and a
## card without rules text has "".
static func _fill(c: Dictionary) -> void:
	if c.type == "tactic":
		c["elem"] = ""
	if not c.has("text"):
		c["text"] = ""


static func _index(cards: Array) -> Dictionary:
	var out := {}
	for c: Dictionary in cards:
		if out.has(c.id):
			push_error("Two cards have the id %s" % c.id)
		out[c.id] = c
		if c.type == "unit" and c.get("stage", 0) > 0 and not c.has("evolves"):
			push_error("%s is an Evolution but has no `evolves`" % c.id)
	for c: Dictionary in cards:
		if c.has("evolves") and not out.has(c.evolves):
			push_error("%s evolves from %s, which is not a card id" % [c.id, c.evolves])
	return out


static func _load_decks() -> Dictionary:
	var d: Variant = _read(DECK_FILE)
	if not d is Dictionary:
		push_error("%s must hold sets, staples, extras and extra_n" % DECK_FILE)
		return {}
	var names: Array = []
	for e: String in d.get("sets", {}):
		for s: Dictionary in d.sets[e]:
			var core: Array = s.line3 + s.line2 + [s.solo, s.prime]
			if s.has("field"):
				core.append(s.field)
			names.append_array(core)
		if not ENERGY.has(e):
			push_error("%s: set %s is not an element with a basic Energy" % [DECK_FILE, e])
	names.append_array(d.get("staples", {}).keys())
	names.append_array(d.get("extras", []))
	for n: String in names:
		if not _by_id.has(n):
			push_error("%s names %s, which is not a card id" % [DECK_FILE, n])
	return d


## The card with id `id` ("cor-007"), or {} if there is none.
static func card(id: String) -> Dictionary:
	return _by_id.get(id, {})


static var _name_ids := {}

## The id of the card printed with name `n`, or "" if none. Only for reading old saved
## data (decks saved before cards had ids, files from older versions); everything else
## goes by id.
static func id_of_name(n: String) -> String:
	if _name_ids.is_empty():
		for c: Dictionary in CARDS:
			_name_ids[c.name] = c.id
	return String(_name_ids.get(n, ""))


## A card's name without its " • Lv. 16" or " • Echo" tags: the creature it is. Rules go
## by this (a card that ascends from a Spark Kit can be played onto any Spark Kit, a deck
## holds four cards of one creature whatever their level), as the printed names do.
static func species(n: String) -> String:
	return n.get_slice(" • ", 0)


## The creature card data `d` is, by its printed name (see species()).
static func species_of(d: Dictionary) -> String:
	return species(String(d.get("name", "")))


## The creature the card with id `id` ascends from, by name ("" if it is a Basic).
static func evolves_species(d: Dictionary) -> String:
	return species_of(card(String(d.get("evolves", ""))))


## A name as a file name: lower case, spaces and " • " as underscores, apostrophes and
## full stops dropped ("Spark Kit • Lv. 16" -> spark_kit_lv_16). For files written out.
static func slug(n: String) -> String:
	return n.to_lower().replace(" • ", "_").replace(" ", "_").replace("'", "").replace("’", "").replace(".", "")


## Where card data `d`'s picture is, without the extension: its `art` field names the
## file under art/cards (and art/cards_wide), "core/kiln_newt". "" if it has none.
static func art_path(d: Dictionary, wide := false) -> String:
	var a := String(d.get("art", ""))
	return "" if a == "" else "res://art/%s/%s" % ["cards_wide" if wide else "cards", a]


static func weak_of(d: Dictionary) -> String:
	return d.get("weak", WEAK.get(d.elem, ""))


static func resist_of(d: Dictionary) -> String:
	return d.get("resist", RESIST.get(d.elem, ""))


## What an Energy card counts as when paying costs.
static func provides(d: Dictionary) -> Array:
	return d.get("provides", [d.elem])


## Whether card data `d` is the kind of card a search or recover effect looks for.
static func matches(d: Dictionary, what: String) -> bool:
	match what:
		"basic":
			return d.type == "unit" and d.stage == 0
		"evolve":
			return d.type == "unit" and d.stage > 0
		"unit":
			return d.type == "unit"
		"energy":
			return d.type == "energy" and not d.has("provides")
		"anyenergy":
			return d.type == "energy"
		"tactic":
			return d.type == "tactic"
		"normal":
			return d.type == "tactic" and d.kind == "normal"
		"divine":
			return d.type == "tactic" and d.kind == "divine"
		"any":
			return true
	return false


## Two different elements for a deck.
static func random_elems() -> Array:
	var e: Array = SETS.keys()
	e.shuffle()
	return [e[0], e[1]]


## One of element `e`'s sets: a random one, or the one named by `only_set`.
static func pick_set(e: String) -> Dictionary:
	var named: Array = SETS[e].filter(func(s: Dictionary) -> bool: return s.get("set", "") == only_set)
	return named[0] if not named.is_empty() else SETS[e].pick_random()


## A shuffled 60-card deck built around two elements (last element = top card). The
## opening hand is seeded with a Basic and an Energy of each element, so nobody starts
## without a creature to put down.
static func deck(elems: Array) -> Array:
	var list := {}
	if TWIN != "":
		list[TWIN] = TWIN_N
	for n: String in STAPLES:
		list[n] = STAPLES[n]
	var sets := {}
	for e: String in elems:
		var s := pick_set(e)
		sets[e] = s
		list[s.line3[0]] = 3
		list[s.line3[1]] = 2
		list[s.line3[2]] = 2
		list[s.line2[0]] = 2
		list[s.line2[1]] = 1
		list[s.solo] = 1
		list[s.prime] = 1
		list[ENERGY[e]] = 9
		if s.has("field"):
			list[s.field] = 1
	var pool: Array = EXTRAS.duplicate()
	pool.shuffle()
	for i in EXTRA_N:
		list[pool[i]] = 1
	var out: Array = []
	for n: String in list:
		for i: int in list[n]:
			out.append(card(n))
	out.shuffle()
	var top: Array = []
	for e: String in elems:
		for want: String in [sets[e].line3[0], ENERGY[e]]:
			for i in range(out.size() - 1, -1, -1):
				if out[i].id == want:
					top.append(out[i])
					out.remove_at(i)
					break
	top.shuffle()
	out.append_array(top)
	return out
