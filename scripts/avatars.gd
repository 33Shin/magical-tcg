class_name Avatars
extends RefCounted
## The player avatars: the portraits a player picks one of to be known by.
##
## data/avatars.json lists them in the order they are shown:
##     default   the id of the avatar a new player has until they pick one
##     avatars   one {id, name, n} each: `id` names its pictures, `name` is what it is
##               called on screen (English in every language, like a card's name), and
##               `n` is its number on the concept gallery (the list is not in that order:
##               it was shuffled, to mix the gallery's groups)
## Every avatar has two square pictures, read as plain files like the rest of the art:
##     art/avatars/<id>.jpg         512 x 512, for a portrait shown large
##     art/avatars/small/<id>.jpg   192 x 192, for a grid of many, or a corner of the table
## tools/make_avatars.py writes the pictures and the list.
##
## The player's own avatar is kept with the settings ("player/avatar"), and stays when
## the settings are put back to their defaults. An id is what to send another player to
## tell them which avatar one has: texture() and title() answer for an id this copy of
## the game does not have with the default avatar's.

const DIR := "res://art/avatars"
const LIST := "res://data/avatars.json"
## The setting the player's avatar is kept in.
const KEY := "player/avatar"

static var _loaded := false
## [{id, name, n}], as listed, without those whose pictures are missing.
static var _list: Array = []
static var _by_id: Dictionary = {}
static var _default := ""
## "id" or "id small" -> its picture, kept after the first read.
static var _tex: Dictionary = {}


static func _load() -> void:
	if _loaded:
		return
	_loaded = true
	var data: Variant = DB._read(LIST)
	if not data is Dictionary or not data.get("avatars") is Array:
		push_error("%s: expected {\"default\": id, \"avatars\": [...]}" % LIST)
		return
	for a: Variant in data.avatars:
		if not a is Dictionary or String(a.get("id", "")) == "":
			push_error("%s: an avatar without an id" % LIST)
			continue
		var id := String(a.id)
		if _by_id.has(id):
			push_error("%s: the id %s is used twice" % [LIST, id])
			continue
		if not FileAccess.file_exists(_path(id, false)) or not FileAccess.file_exists(_path(id, true)):
			push_error("%s: no picture for %s in %s" % [LIST, id, DIR])
			continue
		var row := {"id": id, "name": String(a.get("name", id.capitalize())), "n": int(a.get("n", 0))}
		_list.append(row)
		_by_id[id] = row
	_default = String(data.get("default", ""))
	if not _by_id.has(_default):
		if _default != "":
			push_error("%s: the default avatar %s is not in the list" % [LIST, _default])
		_default = String(_list[0].id) if not _list.is_empty() else ""


static func _path(id: String, small: bool) -> String:
	return DB.disk_path("%s/%s%s.jpg" % [DIR, "small/" if small else "", id])


## Every avatar's id, in the order they are shown.
static func ids() -> Array:
	_load()
	return _list.map(func(a: Dictionary) -> String: return a.id)


## Every avatar as {id, name, n}, in the order they are shown.
static func all() -> Array:
	_load()
	return _list.duplicate(true)


static func count() -> int:
	_load()
	return _list.size()


## Whether there is an avatar with this id.
static func has(id: String) -> bool:
	_load()
	return _by_id.has(id)


## The avatar a new player has until they pick one ("" when there are no avatars at all).
static func default_id() -> String:
	_load()
	return _default


## What an avatar is called on screen.
static func title(id: String) -> String:
	_load()
	if not _by_id.has(id):
		id = _default
	return String(_by_id[id].name) if _by_id.has(id) else ""


## An avatar's picture: 512 x 512, or with `small` 192 x 192. Null only when there are
## no avatars at all.
static func texture(id: String, small := false) -> Texture2D:
	_load()
	if not _by_id.has(id):
		id = _default
	if id == "":
		return null
	var key := id + (" small" if small else "")
	if not _tex.has(key):
		var t: Texture2D = null
		var img := Image.load_from_file(_path(id, small))
		if img != null:
			img.generate_mipmaps()
			t = ImageTexture.create_from_image(img)
		_tex[key] = t
	return _tex[key]


## The avatar the player has picked (the default one when nothing is saved, or what
## was saved is no longer there).
static func chosen() -> String:
	_load()
	# `--avatar=<id>` plays as that avatar for this run, without saving it: two copies of
	# the game on one computer share their settings, and so would wear the same one.
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--avatar=") and _by_id.has(arg.substr(9)):
			return arg.substr(9)
	var id := String(Settings.get_v(KEY))
	return id if _by_id.has(id) else _default


## Pick an avatar for the player: it is saved at once. False when there is no such avatar.
static func choose(id: String) -> bool:
	_load()
	if not _by_id.has(id):
		return false
	Settings.set_v(KEY, id)
	return true


## An avatar picked at random, never `not_id` (the player's own, say, for an opponent
## the computer plays).
static func random(not_id := "") -> String:
	_load()
	var pool: Array = ids().filter(func(id: String) -> bool: return id != not_id)
	return String(pool.pick_random()) if not pool.is_empty() else _default
