class_name Music
extends RefCounted
## The game's music: a set of tracks for each place (the title, the menus, a duel, a duel
## near its end, the result). `Music.play("battle")` fades the playing set out and the new
## one in; asking for the set already playing changes nothing, so every screen just says
## where it is. A set plays its tracks one after another, never the same one twice in a
## row, with a breath of silence between them (a set of one track plays it again). The tracks end by themselves, so nothing is
## looped: res://music/<track>.ogg, made by tools/music_el.py.

const DIR := "res://music/"
## set: [tracks, volume dB, seconds of silence between tracks, play only one track]
const SETS := {
	"title": [["title_2"], -3.0, 2.5, false],
	"menu": [["menu_2"], -5.0, 2.5, false],
	"battle": [["battle_1"], -7.0, 4.0, false],
	"tense": [["tense_2"], -6.0, 2.0, false],
	"victory": [["victory_1"], -2.0, 0.0, true],
	"defeat": [["defeat_1"], -2.0, 0.0, true],
}
const FADE_OUT := 1.2
const FADE_IN := 0.6
const SILENT := -60.0


## Play a set ("" for silence). `fade` is how long the set playing now takes to go.
static func play(set_name: String, fade := FADE_OUT) -> void:
	var p := _player()
	if p != null:
		p.want(set_name, fade)


## The set playing now ("" when there is none).
static func now() -> String:
	var p := _player()
	return p.set_name if p != null else ""


static func _player() -> Player:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or tree.root == null:
		return null
	# On the tree's root, above every scene: the music plays on while a scene is loaded anew.
	if not tree.root.has_meta("music_player"):
		var p := Player.new()
		p.name = "Music"
		tree.root.set_meta("music_player", p)
		tree.root.add_child.call_deferred(p)
	return tree.root.get_meta("music_player")


class Player extends Node:
	var set_name := ""
	var _voice: AudioStreamPlayer
	var _last := {}
	var _gap := -1.0
	var _turn := 0

	func _ready() -> void:
		process_mode = Node.PROCESS_MODE_ALWAYS
		set_process(false)

	func want(wanted: String, fade: float) -> void:
		if wanted == set_name:
			return
		if wanted != "" and not Music.SETS.has(wanted):
			push_warning("Music: no set %s" % wanted)
			return
		set_name = wanted
		_turn += 1
		var turn := _turn
		_gap = -1.0
		set_process(false)
		if not is_inside_tree():
			# Asked for in the frame this player was made: it joins the tree at its end.
			await ready
			if turn != _turn:
				return
		var wait := 0.0
		if _voice != null:
			_drop(_voice, fade)
			_voice = null
			# The new set starts as the old one is nearly gone.
			wait = fade * 0.6
		if wanted == "":
			return
		if wait > 0.0:
			await get_tree().create_timer(wait, true, false, true).timeout
			if turn != _turn:
				return
		_next(Music.FADE_IN)

	## Start the set's next track: any but the one it played last.
	func _next(fade_in: float) -> void:
		var s: Array = Music.SETS[set_name]
		var tracks: Array = s[0].duplicate()
		if tracks.size() > 1:
			tracks.erase(_last.get(set_name, ""))
		var track: String = tracks[randi() % tracks.size()]
		_last[set_name] = track
		var path := Music.DIR + track + ".ogg"
		if not ResourceLoader.exists(path):
			return
		var v := AudioStreamPlayer.new()
		v.stream = load(path)
		v.bus = Settings.BUS_MUSIC
		v.volume_db = Music.SILENT if fade_in > 0.0 else float(s[1])
		add_child(v)
		v.finished.connect(_ended.bind(v))
		# A track still playing when the game closes is stopped, or the audio server
		# keeps its playback past the end.
		v.tree_exiting.connect(v.stop)
		v.play()
		if fade_in > 0.0:
			v.create_tween().tween_property(v, "volume_db", float(s[1]), fade_in) \
					.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		_voice = v

	func _ended(v: AudioStreamPlayer) -> void:
		v.queue_free()
		if v != _voice:
			return
		_voice = null
		var s: Array = Music.SETS[set_name]
		if s[3]:
			# A result's music plays once; then it is quiet until the next screen.
			return
		_gap = float(s[2])
		set_process(true)

	## The silence between two tracks, counted in real time (a fast game speed does not
	## shorten it).
	func _process(dt: float) -> void:
		_gap -= dt / maxf(Engine.time_scale, 0.001)
		if _gap <= 0.0:
			set_process(false)
			if _voice == null and set_name != "":
				_next(0.0)

	func _drop(v: AudioStreamPlayer, fade: float) -> void:
		if fade <= 0.0:
			v.stop()
			v.queue_free()
			return
		var t := v.create_tween()
		t.set_ignore_time_scale(true)
		t.tween_property(v, "volume_db", Music.SILENT, fade).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		t.tween_callback(v.stop)
		t.tween_callback(v.queue_free)
