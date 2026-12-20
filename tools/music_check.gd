extends SceneTree
## Self-test for scripts/music.gd: every listed track is there and long enough, a set
## starts, asking for it again changes nothing, another set takes over, a track that ends
## is followed by a different one of its set, and a result's music plays once. Run from
## the project folder (the Dummy driver keeps it silent):
##   Godot --path . --headless --audio-driver Dummy -s tools/music_check.gd

var failed := 0


func check(ok: bool, what: String) -> void:
	if not ok:
		failed += 1
	print("%s  %s" % ["ok  " if ok else "FAIL", what])


func _initialize() -> void:
	_run()


func _voice() -> AudioStreamPlayer:
	return root.get_meta("music_player")._voice if root.has_meta("music_player") else null


func _track() -> String:
	var v := _voice()
	return v.stream.resource_path.get_file().get_basename() if v != null and v.playing else ""


func _wait(t: float) -> void:
	await create_timer(t, true, false, true).timeout


func _run() -> void:
	Settings._buses()
	var bad: Array = []
	var n := 0
	for set_name: String in Music.SETS:
		for t: String in Music.SETS[set_name][0]:
			n += 1
			var path := Music.DIR + t + ".ogg"
			var s: AudioStream = load(path) if ResourceLoader.exists(path) else null
			if s == null or s.get_length() < 15.0:
				bad.append(t)
	check(bad.is_empty(), "%d tracks, every one there and at least 15 s long %s" % [n, bad])

	Music.play("title")
	await _wait(0.4)
	var first := _voice()
	check(Music.now() == "title" and _track() in Music.SETS.title[0], "the title set plays (%s)" % _track())
	check(first != null and first.bus == Settings.BUS_MUSIC, "on the Music bus")
	Music.play("title")
	await _wait(0.2)
	check(_voice() == first, "asking for the set that plays changes nothing")

	Music.play("tense", 0.2)
	await _wait(1.2)
	check(Music.now() == "tense" and _track() in Music.SETS.tense[0], "another set takes over (%s)" % _track())
	check(not is_instance_valid(first), "the old set's track is gone")
	check(is_equal_approx(_voice().volume_db, Music.SETS.tense[1]), "faded in to the set's volume")

	# Let the track end: after the set's silence, its other track plays (the same one again
	# when the set has only one).
	var was := _track()
	_voice().seek(_voice().stream.get_length() - 0.3)
	await _wait(0.8)
	check(_voice() == null, "silence after a track ends")
	await _wait(float(Music.SETS.tense[2]) + 0.6)
	var alone: bool = Music.SETS.tense[0].size() == 1
	check(_track() != "" and (_track() != was or alone) and _track() in Music.SETS.tense[0], "then %s (%s after %s)" % ["the set's one track again" if alone else "a different track of the set", _track(), was])

	Music.play("victory", 0.2)
	await _wait(1.0)
	check(_track() in Music.SETS.victory[0], "the victory music plays (%s)" % _track())
	_voice().seek(_voice().stream.get_length() - 0.3)
	await _wait(1.5)
	check(_voice() == null and Music.now() == "victory", "and plays once only")

	Music.play("menu")
	await _wait(0.6)
	check(_track() in Music.SETS.menu[0], "a set starts from silence (%s)" % _track())
	Music.play("", 0.2)
	await _wait(0.6)
	check(_voice() == null and Music.now() == "", "play(\"\") is silence")
	Music.play("no_such_set")
	check(Music.now() == "", "an unknown set is refused")
	print("music check: %s" % ("passed" if failed == 0 else "%d FAILED" % failed))
	quit(1 if failed > 0 else 0)
