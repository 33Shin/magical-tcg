class_name I18n
extends RefCounted
## The languages the interface can be shown in.
##
## English is what the code is written in: every word the player reads is an English
## string in the scripts, wrapped as tr("...") in a node, or I18n.t("...") where there is
## no node to ask (static functions, RefCounted classes). Those strings are the keys of
## data/locale/<code>.json, one file per other language: {"English": "translation"}.
## A string with values in it is translated first and filled in after:
##     tr("%d cards left") % n          never   tr("%d cards left" % n)
## A key a file leaves out (or leaves "") is shown in English.
##
## Card text is translated separately (card(), from data/locale/cards/<code>.json, built
## by tools/l10n/build.py). Card, attack and ability names and deck names stay English
## in every language: they are the cards' own names.
##
## tools/i18n_extract.py collects every key from the scripts and brings the files up
## to date: it adds the new keys (empty, to be translated) and drops the ones no longer
## used.

## [code, the language's own name for itself]. The first is the language of the keys.
## A code is a Godot locale; the file of its translations is data/locale/<code>.json.
const LANGS := [
	["en", "English"],
	["ja", "日本語"],
	["fr", "Français"],
	["de", "Deutsch"],
	["it", "Italiano"],
	["es", "Español (España)"],
	["es_419", "Español (Latinoamérica)"],
	["pt_BR", "Português (Brasil)"],
	["ko", "한국어"],
	["zh_CN", "简体中文"],
	["zh_TW", "繁體中文"],
	["th", "ไทย"],
	["id", "Bahasa Indonesia"],
	["vi", "Tiếng Việt"],
]
const DIR := "res://data/locale/"
## Glyphs the game's own fonts lack, drawn in a matching serif: for each script, a subset
## of a Noto Serif font holding just the characters its translation uses
## (tools/i18n_font.py). Han characters are drawn differently in Japanese and in
## Simplified and Traditional Chinese, so the language in use puts its own font first.
const FALLBACK := {
	"ja": "res://art/fonts/NotoSerifJP-Sub-%s.otf",
	"ko": "res://art/fonts/NotoSerifKR-Sub-%s.otf",
	"zh_CN": "res://art/fonts/NotoSerifSC-Sub-%s.otf",
	"zh_TW": "res://art/fonts/NotoSerifTC-Sub-%s.otf",
	"th": "res://art/fonts/NotoSerifThai-Sub-%s.ttf",
}

static var _started := false
static var _lang := "en"
## code -> Translation, for every language that has a file.
static var _tr: Dictionary = {}
## code -> {English card text: its translation}, for every language that has a file.
static var _cards: Dictionary = {}
## The fonts given fallbacks by with_fallbacks(): [WeakRef to the font, bold, the
## fallbacks it had of its own].
static var _fonts: Array = []


## Load every language and switch to the one in the settings. Called once, by
## Settings.start().
static func start() -> void:
	if _started:
		return
	_started = true
	for l: Array in LANGS:
		if l[0] == "en":
			continue
		var f := FileAccess.open(DIR + String(l[0]) + ".json", FileAccess.READ)
		if f == null:
			continue
		var d: Variant = JSON.parse_string(f.get_as_text())
		if not d is Dictionary:
			push_error("I18n: %s.json is not a JSON object" % l[0])
			continue
		var tr_ := Translation.new()
		tr_.locale = l[0]
		for k: String in d:
			var v := String(d[k])
			if v != "":
				tr_.add_message(k, v)
		_tr[l[0]] = tr_
		var cf := FileAccess.open(DIR + "cards/" + String(l[0]) + ".json", FileAccess.READ)
		if cf != null:
			var cd: Variant = JSON.parse_string(cf.get_as_text())
			if cd is Dictionary:
				_cards[l[0]] = cd
			else:
				push_error("I18n: cards/%s.json is not a JSON object" % l[0])
	# Text drawn in Godot's own default font (anything not given one of the game's).
	if ThemeDB.fallback_font != null:
		with_fallbacks(ThemeDB.fallback_font, false)
	set_lang(String(Settings.get_v("ui/language")))


## The code of the language in use.
static func lang() -> String:
	return _lang


## Switch to language `code`; "" picks the system's language if it is one of ours, or
## else English.
static func set_lang(code: String) -> void:
	if not codes().has(code):
		code = system_lang()
	# Only the chosen language is loaded, so Godot never falls back on a neighbour
	# (es_419 for es, zh_TW for zh_CN) for a key it lacks: that shows the English.
	for c: String in _tr:
		TranslationServer.remove_translation(_tr[c])
	if _tr.has(code):
		TranslationServer.add_translation(_tr[code])
	_lang = code
	TranslationServer.set_locale(code)
	_refresh_fonts()


## The system's language if it is one of ours, or else "en".
static func system_lang() -> String:
	var loc := OS.get_locale()
	var lang_ := OS.get_locale_language()
	var country := loc.get_slice("_", loc.get_slice_count("_") - 1) if loc.contains("_") else ""
	match lang_:
		"zh":
			return "zh_TW" if loc.contains("Hant") or country in ["TW", "HK", "MO"] else "zh_CN"
		"es":
			return "es" if country in ["", "ES"] else "es_419"
		"pt":
			return "pt_BR"
	return lang_ if codes().has(lang_) else "en"


static func codes() -> Array:
	return LANGS.map(func(l: Array) -> String: return l[0])


## Translate `s` where there is no node to call tr() on.
static func t(s: String) -> String:
	return TranslationServer.translate(s)


## A card's rules or flavour text in the language in use; the English where it has no
## translation.
static func card(s: String) -> String:
	if s == "" or not _cards.has(_lang):
		return s
	var v: String = _cards[_lang].get(s, "")
	return v if v != "" else s


## Give font `f` the fallback fonts for the scripts it lacks, the language in use first,
## and keep them in that order when the language changes.
static func with_fallbacks(f: Font, bold: bool) -> void:
	_fonts.append([weakref(f), bold, f.fallbacks.duplicate()])
	f.fallbacks = _fallbacks(bold, f.fallbacks)


static func _refresh_fonts() -> void:
	var alive: Array = []
	for e: Array in _fonts:
		var f: Font = e[0].get_ref()
		if f == null:
			continue
		f.fallbacks = _fallbacks(e[1], e[2])
		alive.append(e)
	_fonts = alive


static func _fallbacks(bold: bool, own: Array) -> Array[Font]:
	var out: Array[Font] = []
	for f: Variant in own:
		out.append(f)
	var order: Array = FALLBACK.keys()
	if order.has(_lang):
		order.erase(_lang)
		order.push_front(_lang)
	for c: String in order:
		var path := String(FALLBACK[c]) % ("Bold" if bold else "Regular")
		if ResourceLoader.exists(path):
			out.append(load(path))
	return out
