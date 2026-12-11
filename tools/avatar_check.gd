extends SceneTree
## Self-test for scripts/avatars.gd: every listed avatar has both its pictures at the
## right size, the default is one of them, and picking one is kept. Run from the
## project folder:
##   Godot --path . --headless -s tools/avatar_check.gd

var failed := 0


func check(ok: bool, what: String) -> void:
	if not ok:
		failed += 1
	print("%s  %s" % ["ok  " if ok else "FAIL", what])


func _init() -> void:
	var ids := Avatars.ids()
	var listed: Variant = DB._read(Avatars.LIST)
	check(ids.size() > 0 and ids.size() == (listed.avatars as Array).size(), "%d avatars listed, all with their pictures" % ids.size())
	var bad: Array = []
	var names := {}
	for id: String in ids:
		var big := Avatars.texture(id)
		var small := Avatars.texture(id, true)
		if big == null or big.get_size() != Vector2(512, 512) or small == null or small.get_size() != Vector2(192, 192):
			bad.append(id)
		names[Avatars.title(id)] = true
	check(bad.is_empty(), "every avatar has a 512 and a 192 picture %s" % [bad])
	check(names.size() == ids.size() and not names.has(""), "every avatar has a name of its own")
	check(Avatars.has(Avatars.default_id()), "the default avatar is %s" % Avatars.default_id())
	check(Avatars.texture("no_such_avatar") == Avatars.texture(Avatars.default_id()) and Avatars.title("no_such_avatar") == Avatars.title(Avatars.default_id()), "an unknown id shows the default avatar")
	check(not Avatars.choose("no_such_avatar"), "an unknown id cannot be picked")
	var other := Avatars.random(Avatars.chosen())
	check(Avatars.has(other) and other != Avatars.chosen(), "random() gives another avatar than one's own")

	# Picking is kept. The player's own pick (or having none) is put back afterwards.
	var before := Avatars.chosen()
	var had := Settings._file().has_section_key("player", "avatar")
	check(Avatars.choose(other) and Avatars.chosen() == other, "choose() is kept")
	check(String(Settings.get_v(Avatars.KEY)) == other, "the setting holds the id")
	if had:
		Avatars.choose(before)
	else:
		Settings._file().erase_section_key("player", "avatar")
		Settings._file().save(Settings.FILE)
	check(Avatars.chosen() == before, "the player's own avatar is put back (%s)" % before)

	print("%d failed" % failed)
	quit(1 if failed > 0 else 0)
