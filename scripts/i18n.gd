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
## Card names, card text and deck names are not translated yet: they are the cards'
## own words (data/cards), and the card faces keep them in English.
##
## tools/i18n_extract.py collects every key from the scripts and brings the files up
## to date: it adds the new keys (empty, to be translated) and drops the ones no longer
## used.

## [code, the language's own name for itself]. The first is the language of the keys.
const LANGS := [
	["en", "English"],
	["ja", "日本語"],
	["fr", "Français"],
	["de", "Deutsch"],
	["it", "Italiano"],
	["es", "Español"],
]
const DIR := "res://data/locale/"
## Glyphs the game's own fonts lack (Japanese), drawn in a matching serif: a subset of
## Noto Serif JP holding just the characters the translations use (tools/i18n_font.py).
const JP_FONT := "res://art/fonts/NotoSerifJP-Sub-Regular.otf"
const JP_FONT_BOLD := "res://art/fonts/NotoSerifJP-Sub-Bold.otf"

static var _started := false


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
		TranslationServer.add_translation(tr_)
	# Text drawn in Godot's own default font (anything not given one of the game's).
	var jp := font(false)
	if jp != null:
		var fb := ThemeDB.fallback_font
		if fb != null:
			var list := fb.fallbacks.duplicate()
			list.append(jp)
			fb.fallbacks = list
	set_lang(String(Settings.get_v("ui/language")))


## The code of the language in use.
static func lang() -> String:
	return TranslationServer.get_locale().substr(0, 2)


## Switch to language `code`; "" picks the system's language if it is one of ours, or
## else English.
static func set_lang(code: String) -> void:
	if not codes().has(code):
		code = OS.get_locale_language()
		if not codes().has(code):
			code = "en"
	TranslationServer.set_locale(code)


static func codes() -> Array:
	return LANGS.map(func(l: Array) -> String: return l[0])


## Translate `s` where there is no node to call tr() on.
static func t(s: String) -> String:
	return TranslationServer.translate(s)


## The fallback font for the glyphs the game's fonts lack, or null if it is missing.
static func font(bold: bool) -> Font:
	var path := JP_FONT_BOLD if bold else JP_FONT
	if not ResourceLoader.exists(path):
		return null
	return load(path)
