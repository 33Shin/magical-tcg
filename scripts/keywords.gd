class_name Keywords
extends RefCounted
## Where rules text names a card or uses one of the game's terms, so card faces and the
## attack window can set them apart: names (cards, attacks, abilities; English in every
## language) in bold italic, terms (Vanguard, Crystal, bind, Weakness ...) in bold.
## The terms of each language are regex fragments in data/locale/keywords.json:
## "bound" languages (words between spaces) only match whole words.

const NONE := 0
const BOLD := 1
const NAME := 2
const PATH := "res://data/locale/keywords.json"
## Letters that may not touch a match in a language that spaces its words, nor a name
## in any language (names are written in Latin letters).
const LETTER := "A-Za-z0-9\\x{00C0}-\\x{024F}\\x{1E00}-\\x{1EFF}"

static var _data := {}
static var _names: RegEx
static var _terms: RegEx
static var _lang := "-"
static var _cache := {}


## The marked stretches of `text`, in order and never overlapping: [from, to, BOLD or NAME].
static func spans(text: String) -> Array:
	if text == "":
		return []
	_ready_for(I18n.lang())
	if _cache.has(text):
		return _cache[text]
	var out: Array = []
	var taken := PackedByteArray()
	taken.resize(text.length())
	if _names != null:
		for m: RegExMatch in _names.search_all(text):
			out.append([m.get_start(), m.get_end(), NAME])
			for i in range(m.get_start(), m.get_end()):
				taken[i] = 1
	if _terms != null:
		for m: RegExMatch in _terms.search_all(text):
			var free := true
			for i in range(m.get_start(), m.get_end()):
				if taken[i] != 0:
					free = false
					break
			if free and m.get_end() > m.get_start():
				out.append([m.get_start(), m.get_end(), BOLD])
	out.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	if _cache.size() > 4000:
		_cache.clear()
	_cache[text] = out
	return out


## `text` cut into runs: [[piece, NONE / BOLD / NAME], ...], covering all of it.
static func runs(text: String) -> Array:
	var out: Array = []
	var at := 0
	for s: Array in spans(text):
		if s[0] > at:
			out.append([text.substr(at, s[0] - at), NONE])
		out.append([text.substr(s[0], s[1] - s[0]), s[2]])
		at = s[1]
	if at < text.length():
		out.append([text.substr(at), NONE])
	return out


static func _ready_for(code: String) -> void:
	if _lang == code:
		return
	_lang = code
	_cache.clear()
	if _names == null:
		_names = _build_names()
	if _data.is_empty():
		var f := FileAccess.open(PATH, FileAccess.READ)
		if f != null:
			var v: Variant = JSON.parse_string(f.get_as_text())
			if v is Dictionary:
				_data = v
	_terms = null
	var entry: Dictionary = _data.get(code, _data.get("en", {}))
	var terms: Array = entry.get("terms", [])
	if terms.is_empty():
		return
	# Longest first, so "Ascension" wins over "Ascend".
	terms = terms.duplicate()
	terms.sort_custom(func(a: String, b: String) -> bool: return a.length() > b.length())
	var body := "(?:%s)" % "|".join(terms)
	if entry.get("bound", true):
		body = "(?<![%s])%s(?![%s])" % [LETTER, body, LETTER]
	_terms = RegEx.new()
	if _terms.compile("(?i)" + body) != OK:
		push_warning("Keywords: the terms for %s do not compile" % code)
		_terms = null


## Every card, attack and ability name, as one pattern (longest first, whole words).
static func _build_names() -> RegEx:
	var seen := {}
	for d: Dictionary in DB.CARDS:
		# "Discard an Ember Crystal" names any crystal of that element, not the card:
		# its words are terms, so crystals read the same in every language.
		if d.type != "energy":
			seen[String(d.name)] = true
			# Rules text names a creature without its level: "Ember Prism Familiar".
			seen[DB.species(d.name)] = true
		var ab: Dictionary = d.get("ability", {})
		if ab.has("name"):
			seen[String(ab.name)] = true
		for atk: Dictionary in d.get("attacks", []):
			seen[String(atk.name)] = true
	var names: Array = seen.keys().filter(func(n: String) -> bool: return n.length() >= 3)
	if names.is_empty():
		return null
	names.sort_custom(func(a: String, b: String) -> bool: return a.length() > b.length())
	var parts: Array = names.map(func(n: String) -> String: return _escape(n))
	var re := RegEx.new()
	if re.compile("(?<![%s])(?:%s)(?![%s])" % [LETTER, "|".join(parts), LETTER]) != OK:
		push_warning("Keywords: the card names do not compile")
		return null
	return re


static func _escape(s: String) -> String:
	var out := ""
	for ch in s:
		out += ("\\" + ch) if "\\^$.|?*+()[]{}-/".contains(ch) else ch
	return out
