class_name Game
extends Node3D
## Aetherfall sandbox: a 3D card table for a creature-battling card game.
## Player 0 is the human at the bottom of the screen, player 1 is a simple AI, or
## another person playing over the network (see net.gd).
##
## Rules in brief: each side fights with one Active creature and keeps up to five on
## the Bench. Once per turn you may attach one Energy, play one Divine Tactic and retreat
## once (paying the Active's retreat cost in Energy). Attacks need the right Energy
## attached and end the turn; they may flip coins and leave Special Conditions
## (Poisoned, Burned, Asleep, Paralyzed, Confused) that act between turns. Weakness
## doubles damage, Resistance takes 20 off. Creatures evolve up their line (not on the
## turn they came into play) and may have abilities. Gear attaches to a creature; a
## Field stays in play for both sides. Knocking out a creature lets you take a Prize
## card (two for a Prime); take all six, or leave the opponent with no creatures or no
## card to draw, and you win.
##
## Command line (after `--`):  --auto            both sides are played by the AI
##                             --test            scripted mouse input plays your seat
##                             --shots=<dir>     save periodic screenshots, then quit
##                             --faces=<dir>     save every card face as a PNG
##                             --log             print game events to the console
##                             --host[=port]     host an online game straight away, with
##                                               the deck named by --deck
##                             --join=<address>  join the online game hosted at that address
##                             --net-bot         the AI plays your seat in an online game
##                             --fx              keep showing the targeting arrow and the
##                                               draw effect, to look at them
##                             --status=<list>   draw every Active creature with these
##                                               looks, to see them. Special Conditions:
##                                               poison,burn,asleep,paralyzed,confused;
##                                               shield and marks: shield,veil,armour,
##                                               power,weaken,blind,disarm,seal,spent,
##                                               root,bond,attune
##                             --lang=<code>     show the interface in this language for this run
##                                               (en, ja, fr, de, it, es), not saved
##                             --ground=<id>     the battleground: hall, forest, forge, reef, spire, sanctum, frost (default: random)
##                             --lab             add the mechanics-lab test cards (data/lab);
##                                               their decks are --deck=lab-a .. lab-h

signal turn_done
signal target_chosen(t: Variant)
## The human picked card number `i` in a selectable card window.
signal choice_made(i: int)
## The pictures of the coin's two sides: [heads, tails]. Loaded at the first flip.
var _coin_tex: Array = []
## The human settled a card picking window: the indices of the cards, in the order picked.
signal cards_chosen(picks: Array)
## The human pressed Confirm on their choice of Prize cards.
signal prize_confirmed

const ACTIVE_Z := [1.3, -1.3]
const BENCH_Z := [3.3, -3.3]
const BENCH_X := 0.0
## Where the board's centre is in art/grounds/stone/table.png, as a fraction of the picture.
const TABLE_MID := Vector2(0.5, 498.5 / 1024.0)
const BENCH_STEP := 2.0
const BENCH_MAX := 5
const DECK_POS := [Vector3(-7.0, 0, 3.35), Vector3(-7.0, 0, -3.35)]
const GRAVE_POS := [Vector3(-5.75, 0, 3.35), Vector3(-5.75, 0, -3.35)]
const PRIZES := 6
## Where the Field card in play lies.
const FIELD_POS := Vector3(-6.4, 0.02, 0.0)
const FIELD_S := 0.72
## The Prize window, in camera space: its panel, the quad it is drawn on (with room
## for its shadow) and the height of its centre.
const PRIZE_PANEL := Vector2(7.5, 2.95)
const PRIZE_QUAD := Vector2(8.3, 3.7)
const PRIZE_Y := 0.4
const ACTIVE_S := 1.2
const BENCH_S := 0.9
const PRIZE_S := 0.5
const PILE_S := 0.72
const HAND_S := 0.52
## The size a dragged card is held at, close to the camera.
const DRAG_S := 0.8
const HAND_D := 6.0
## Depth between neighbouring cards in the hand fan.
const HAND_GAP := 0.022
const CARD_STEP := 0.012
## Attached Energy is drawn at this fraction of its creature's size.
const ENERGY_K := 0.62

const COL_PLAY := Color(0.12, 0.5, 1.0)
## A dragged card held over the table, where letting go plays it.
const COL_DROP := Color(1.0, 0.5, 0.08)
const COL_READY := Color(1.0, 0.65, 0.2)
const COL_ATTACK := Color(1.0, 0.3, 0.15)
const COL_TARGET := Color(1.0, 0.9, 0.3)
const COL_PICK := Color(0.35, 0.6, 1.0)
const COL_HURT := Color(1.0, 0.2, 0.15)
## The colour of the turn effects on the table. It is the
## battleground's own accent colour (`mid_color`); this is the stone hall's.
const COL_TURN := Color(1.0, 0.84, 0.55)
var turn_col := COL_TURN
## The player whose half the turn effects belong on now, or -1 outside the turns.
var _turn_lit := -1


var cam: Camera3D
var cam_xf: Transform3D
var cam_q: Quaternion
var fx: Fx
var hud: Hud
var faces := {}
## Faces redrawn for creatures an effect has changed, by what they now show.
var alt_faces := {}
## Counts the times the faces are redrawn for a new language: a redraw that a later one
## has overtaken drops its pictures.
var _face_lang := 0
var back_tex: Texture2D
var deck_nodes: Array = []

## Per player: deck (card data, top last), hand, active, bench, prizes, grave (Cards),
## plus the once-per-turn flags.
var P: Array = []
var phase := "anim"
var busy := 0
var turn_p := 0
var first_p := 0
## Every line note() was given: {turn, player, text, cards}. See "the game log" below.
var game_log: Array = []
var _replay_decks: Array = []
var _replay_seed := 0
var _replay_stamp := ""
var _replay_result := {}
var setup := false
var over := false
var auto := false
## An online game: player 1 is another person, whose game is linked to this one
## through `net`. Both games play the same decisions out from the same seed.
var net: Net
var online := false
## Which seat this game's player 0 holds: 0 for the host, 1 for the one who joined.
## Wherever the order of the two players could matter, both games go by seat.
var seat := 0
## The player the next choice window is for; human() sets it.
var asking := 0
## The AI plays this game's own seat in an online game (`--net-bot`, for testing).
var bot := false
## Everything random in the rules is rolled here, so two online games roll alike.
## (What is random only to the eye, like a card's wobble, uses the global functions.)
var rng := RandomNumberGenerator.new()
var _net_n := [0, 0]
var _net_cards := {}
var _net_decks: Array = []
signal _lobby_done(ok: bool)
## The menu screen to open on when the scene is loaded again after a game: "decks" or
## "online", the one that game was started from ("" = the title screen).
static var _resume := ""
## Online set-up: the opponent's is played out here while this player does their own.
## `_foe_set` is whether the opponent has finished, `_me_set` whether this player has.
var _foe_set := false
var _me_set := false
signal _foe_set_up

var hover: Card = null
var hover_hand := -1
## Right-clicking a card in the hand shows it in the big preview; it stays on for
## whichever hand card is hovered until the mouse leaves the hand.
var hand_peek := false
var drag: Card = null
## The dragged card is over the table, where releasing it plays it.
var drag_ready := false
## The creature the dragged card would be played onto if released now.
var drop_t: Card = null
## Prize selection: how many the human must take, and the ones picked so far.
var prize_need := 0
var prize_sel: Array = []
var prize_frame: MeshInstance3D
var prize_dim: MeshInstance3D
## The Field card in play, shared by both players.
var field: Card = null
## The creature whose action menu is open.
var sel: Card = null
var target_src: Card = null
var target_opts: Array = []
var trauma := 0.0
var mouse_pos := Vector2(-1000, -1000)
## Whether the opponent's hand is lying face up at the moment.
var _hand_open := false
var test_mode := false
var verbose := false
## Normal game speed (the --time-scale engine option), restored after each hit-stop.
var _sfx_cache := {}

## The battleground this game is played on (see scripts/ground.gd); "" picks one at
## random.
var ground_id := ""
## What was asked for: a battleground's id, or "" for a random one.
var ground_want := ""
var ground: Ground = null
## How far the Active spots and the Benches lie from the centre line, and the size an
## Active creature is drawn at. A battleground may set its own (`active_z`, `bench_z`,
## `active_s`) to keep the cards off what is painted along its centre line.
var active_z := ACTIVE_Z[0]
var bench_z := BENCH_Z[0]
var active_s := ACTIVE_S
var _table: Node3D = null
var _env: Environment
var _sun: DirectionalLight3D
var _floor_mat: StandardMaterial3D
var shot_dir := ""
var shot_dt := 0.5
var shot_end := 20.0
var shot_start := 0.0
var _shot_t := 0.0
var _shot_next := 0.0
var _shot_i := 0


func _ready() -> void:
	randomize()
	rng.randomize()
	net = Net.new()
	net.name = "Net"
	add_child(net)
	Effects.check()
	Settings.start()
	Settings.in_battle = false
	var want := ["", ""]
	var net_mode := ""
	var net_addr := ""
	var list_decks := false
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--deck="):
			want[0] = a.substr(7)
		elif a.begins_with("--deck2="):
			want[1] = a.substr(8)
		elif a == "--decks":
			list_decks = true
		elif a == "--host" or a.begins_with("--host="):
			net_mode = "host"
			net_addr = ":" + a.substr(7) if a.length() > 7 else ""
		elif a.begins_with("--join="):
			net_mode = "join"
			net_addr = a.substr(7)
		elif a == "--net-bot":
			bot = true
		elif a == "--auto":
			auto = true
		elif a == "--test":
			test_mode = true
		elif a == "--log":
			verbose = true
		elif a == "--fx":
			fx_demo = true
		elif a.begins_with("--status="):
			show_status = Array(a.substr(9).split(",", false))
		elif a.begins_with("--lang="):
			I18n.set_lang(a.substr(7))
		elif a.begins_with("--ground="):
			ground_want = a.substr(9)
		elif a.begins_with("--set="):
			DB.only_set = a.substr(6)
		elif a.begins_with("--shots="):
			shot_dir = a.substr(8)
		elif a.begins_with("--shot-dt="):
			shot_dt = float(a.substr(10))
		elif a.begins_with("--shot-end="):
			shot_end = float(a.substr(11))
		elif a.begins_with("--shot-start="):
			shot_start = float(a.substr(13))
	if list_decks:
		# Print every deck list, with whatever is wrong with it, and leave.
		for d: Dictionary in Decks.all():
			print(Decks.text(d) + "
")
		set_process(false)
		get_tree().quit()
		return
	_shot_next = shot_start
	ground_id = ground_want
	_build_world()
	hud = Hud.new()
	add_child(hud)
	hud.main_pressed.connect(_on_main_pressed)
	hud.action_chosen.connect(_on_action)
	hud.prize_pressed.connect(_on_prize_pressed)
	hud.surrender_pressed.connect(func() -> void:
		if online:
			net.send(["quit"])
		end_game(1, tr("You surrendered."))
	)
	hud.face_of = func(card: String) -> Texture2D:
		if card == "#back":
			return back_tex
		if card == "#heads" or card == "#tails":
			if _coin_tex.is_empty():
				_coin_tex = [_load_image_tex("res://art/coin/heads"), _load_image_tex("res://art/coin/tails")]
			return _coin_tex[0 if card == "#heads" else 1]
		return faces.get(card)
	net.verbose = verbose
	net.quit.connect(func() -> void: end_game(0, tr("The opponent surrendered.")))
	net.lost.connect(func(why: String) -> void:
		if online:
			end_game(0, why, tr("GAME ENDED"))
	)
	if "--menu" in OS.get_cmdline_user_args():
		hud.toggle_settings()
	hud.cards_picked.connect(func(picks: Array) -> void:
		if phase == "choose":
			cards_chosen.emit(picks)
	)
	hud.pick_changed.connect(refresh)
	hud.language_changed.connect(refresh)
	fx = Fx.new()
	fx.cam = cam
	add_child(fx)
	hud.set_hint("")
	hud.set_button("", false)
	await _bake_faces()
	# A person at the table chooses the decks first, and can go to the deck editor and
	# back; `--deck=` and the AI modes skip that.
	var pick_ui: bool = want[0] == "" and not auto and DB.only_set == ""
	var visit := 0
	# No battleground named on the command line: the screen starts on the last one played.
	var ground_sel := ground_want if ground_want != "" else "?"
	# The screen shown first: the title, or the one the last game was started from. The
	# test run goes straight to the decks.
	var screen := "decks" if test_mode else ("title" if _resume == "" else _resume)
	_resume = ""
	# The deck viewer is opened from the title or from the Online screen, to choose the
	# active deck; Go Back returns there.
	var decks_from := "title"
	# The battleground chosen on the Online screen, kept while the deck viewer is open.
	var online_ground: Variant = null
	# `--show=<screen>` opens on that screen: online, decks, or one the title screen
	# lays over itself (single, settings, exit), for looking at them.
	for arg in OS.get_cmdline_user_args():
		if arg == "--show=online" or arg == "--show=decks":
			screen = arg.substr(7)
	while true:
		while pick_ui:
			if screen == "title":
				var title := TitleScreen.new()
				add_child(title)
				screen = await title.chosen
				title.queue_free()
				continue
			if screen == "online":
				# A game against a person: "host" on the battleground chosen there, or "join"
				# at the address typed in, where the host's battleground is played on.
				var lobby := OnlineScreen.new()
				lobby.faces = faces
				lobby.ground_id = online_ground if online_ground != null else ground_sel
				add_child(lobby)
				var went: Array = await lobby.chosen
				lobby.queue_free()
				online_ground = lobby.ground_id
				if went[0] == "back":
					screen = "title"
					continue
				if went[0] == "decks":
					screen = "decks"
					decks_from = "online"
					continue
				want[0] = went[1]
				net_mode = went[0]
				net_addr = went[2]
				if net_mode == "host":
					ground_sel = lobby.ground_id
					set_ground(ground_sel)
				break
			var sel := DeckSelect.new()
			sel.faces = faces
			sel.start_id = want[0]
			sel.foe_id = want[1]
			sel.ground_id = ground_sel
			sel.for_online = decks_from == "online"
			add_child(sel)
			if test_mode:
				sel.demo(visit)
			visit += 1
			var picked: Array = await sel.chosen
			ground_sel = sel.ground_id
			sel.queue_free()
			want[0] = picked[1]
			want[1] = picked[2]
			if picked[0] == "back":
				screen = decks_from
				decks_from = "title"
				continue
			if picked[0] == "edit":
				var editor := DeckScreen.new()
				editor.faces = faces
				editor.start_id = want[0]
				add_child(editor)
				if test_mode:
					editor.demo()
				want[0] = await editor.done
				editor.queue_free()
				continue
			# A battle against the computer.
			net_mode = ""
			set_ground(ground_sel)
			break
		if net_mode == "" or await _net_open(net_mode, net_addr, want[0]):
			break
		# Backed out of the online game: choose again.
		net_mode = ""
		pick_ui = true
		screen = "online"
	if pick_ui:
		# When this game ends, the player comes back to where it was started.
		_resume = screen
	Settings.in_battle = not online and not auto and not test_mode
	Engine.time_scale = Settings.time_scale()
	_replay_seed = rng.seed
	_replay_stamp = Time.get_datetime_string_from_system().replace(":", "-").replace("T", "_")
	for p in 2:
		var deck: Dictionary = _net_decks[p ^ seat] if online else _pick_deck(want[p])
		_replay_decks.append(_replay_deck(deck))
		print("P%d plays the deck %s" % [p, deck.name])
		P.append({
			"deck": deck.cards, "deck_name": deck.name, "hand": [], "active": null, "bench": [],
			"prizes": [], "grave": [], "energy_played": false, "divine_played": false, "tactic_ban": false, "retreated": false, "turns": 0,
		})
		_build_deck_node(p)
		update_deck(p)
	if test_mode:
		_test_driver()
	_run()


# ───────────────────────────────────────────────────────────── world ──

## The deck a player starts with, as {name, cards}: the deck list with id `want`, or
## a random legal one if none is asked for. "generated" (or the --set option) builds
## one from two random elements instead, as DB.deck() does.
func _pick_deck(want: String) -> Dictionary:
	if want.begins_with("lab"):
		var lab: Variant = DB._read(DB.LAB_DIR + "/decks.json")
		for ld: Dictionary in (lab if lab is Array else []):
			if ld.id == want:
				return {"name": ld.name, "cards": Decks.build(ld)}
		push_error("No lab deck called %s (lab decks need --lab)" % want)
	if want == "generated" or (want == "" and DB.only_set != ""):
		var el := DB.random_elems()
		return {"name": "%s and %s" % [String(el[0]).capitalize(), String(el[1]).capitalize()], "cards": DB.deck(el)}
	var d := Decks.find(want)
	if want != "" and (d.is_empty() or not Decks.legal(d)):
		push_error("No playable deck called %s; a random one is used instead" % want)
		d = {}
	if d.is_empty():
		var legal: Array = Decks.all().filter(func(x: Dictionary) -> bool: return Decks.legal(x))
		if legal.is_empty():
			return _pick_deck("generated")
		d = legal.pick_random()
	return {"name": d.name, "cards": Decks.build(d)}


func _build_world() -> void:
	cam = Camera3D.new()
	cam.fov = 40.0
	cam.near = 0.1
	cam.far = 120.0
	add_child(cam)
	cam.position = Vector3(0, 12.9, 5.7)
	cam.look_at(Vector3(0, 0, 1.0), Vector3.UP)
	cam.current = true
	cam_xf = cam.global_transform
	cam_q = cam_xf.basis.get_rotation_quaternion()

	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.015, 0.02, 0.03)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.75, 0.8, 0.95)
	env.ambient_light_energy = 0.55
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.glow_enabled = true
	env.glow_intensity = 0.9
	env.glow_bloom = 0.08
	env.glow_hdr_threshold = 1.05
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_ADDITIVE
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-58, 28, 0)
	sun.light_energy = 1.15
	sun.light_color = Color(1.0, 0.96, 0.9)
	sun.shadow_enabled = true
	sun.shadow_blur = 2.0
	sun.directional_shadow_max_distance = 40.0
	add_child(sun)

	var floor_m := MeshInstance3D.new()
	var fpm := PlaneMesh.new()
	fpm.size = Vector2(80, 60)
	var fmat := StandardMaterial3D.new()
	fmat.albedo_color = Color(0.02, 0.022, 0.03)
	fmat.roughness = 1.0
	fpm.material = fmat
	floor_m.mesh = fpm
	floor_m.position.y = -0.05
	add_child(floor_m)
	_env = env
	_sun = sun
	_floor_mat = fmat
	set_ground(ground_id)


## Put the table on battleground `id` ("" or an unknown name: one at random). The
## scenery is rebuilt, so this is for before the cards are dealt.
var fx_demo := false
## --status=: looks every Active creature is drawn with, whatever it really has.
var show_status: Array = []
var _fx_t := 0.0
var _fx_next := 1.0


## --fx: the draw effect, from the middle of the hand to your deck.
func _fx_draw() -> void:
	var col: Color = DB.ELEM["tide"]
	var top := deck_top(0)
	await wait(fx.projectile(Vector3(0, 0.6, 4.6), top + Vector3(0, 0.1, 0), col, 0.4, 2.0, 0.55))
	fx.deck_pulse(top, col)


func set_ground(id: String) -> void:
	var all := Ground.ids()
	if not all.has(id):
		id = all.pick_random()
	if id == ground_id and (ground != null or _table != null):
		return
	ground_id = id
	if ground != null:
		ground.queue_free()
		ground = null
	if _table != null:
		_table.queue_free()
		_table = null
	# The stone hall's own light; a painted battleground brings its own.
	_env.background_color = Color(0.015, 0.02, 0.03)
	_env.ambient_light_color = Color(0.75, 0.8, 0.95)
	_env.adjustment_enabled = false
	_sun.light_color = Color(1.0, 0.96, 0.9)
	_floor_mat.albedo_color = Color(0.02, 0.022, 0.03)
	var gdef := {} if ground_id == Ground.HALL else Ground.load_def(ground_id)
	turn_col = Color.html(gdef.mid_color) if gdef.has("mid_color") else COL_TURN
	active_z = float(gdef.get("active_z", ACTIVE_Z[0]))
	bench_z = float(gdef.get("bench_z", BENCH_Z[0]))
	active_s = float(gdef.get("active_s", ACTIVE_S))
	if ground_id != Ground.HALL:
		ground = Ground.new()
		add_child(ground)
		ground.setup(gdef, cam)
		if gdef.has("sky"):
			_env.background_color = ground.sky()
			_floor_mat.albedo_color = ground.sky()
		_env.ambient_light_color = ground.ambient()
		_sun.light_color = ground.sun()
		var gr := ground.grade()
		if not gr.is_empty():
			_env.adjustment_enabled = true
			_env.adjustment_saturation = float(gr.get("saturation", 1.0))
			_env.adjustment_contrast = float(gr.get("contrast", 1.0))
	# The stone table lies under every battleground that has no floor of its own.
	if not gdef.has("terrain"):
		# A battleground may bring its own picture for the table (`floor`).
		var own: bool = gdef.has("floor")
		var ttex := _load_image_tex("%s/%s/%s" % [Ground.ART, ground_id, gdef.floor] if own else "res://art/grounds/stone/table")
		var table := MeshInstance3D.new()
		var pm := PlaneMesh.new()
		pm.size = Vector2(21.9, 14.6) if ttex != null else Vector2(34, 22)
		if own and gdef.has("floor_size"):
			pm.size = Vector2(gdef.floor_size[0], gdef.floor_size[1])
		table.mesh = pm
		var tm := ShaderMaterial.new()
		tm.shader = load("res://shaders/table.gdshader")
		tm.set_shader_parameter("world_size", pm.size)
		if ttex != null:
			tm.set_shader_parameter("tex", ttex)
			tm.set_shader_parameter("has_tex", true)
			# The picture's centre line is rarely drawn exactly in its middle: slide the
			# table so that line lies between the two Active spots.
			var mid := TABLE_MID
			if own:
				var fm: Array = gdef.get("floor_mid", [0.5, 0.5])
				mid = Vector2(fm[0], fm[1])
				tm.set_shader_parameter("mid_glow", float(gdef.get("mid_glow", 0.0)))
				if gdef.has("mid_color"):
					tm.set_shader_parameter("mid_color", Color.html(gdef.mid_color))
			tm.set_shader_parameter("center", mid)
			table.position = Vector3((0.5 - mid.x) * pm.size.x, 0, (0.5 - mid.y) * pm.size.y)
		table.material_override = tm
		add_child(table)
		_table = table


func _load_image_tex(base: String) -> Texture2D:
	for ext in [".png", ".jpg", ".webp"]:
		var gp := DB.disk_path(base + ext)
		if FileAccess.file_exists(gp):
			var img := Image.load_from_file(gp)
			if img != null:
				img.generate_mipmaps()
				return ImageTexture.create_from_image(img)
	return null


func _back_viewport() -> SubViewport:
	var vp := SubViewport.new()
	vp.size = CardFace.SZ
	vp.disable_3d = true
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var gold := Color(0.85, 0.68, 0.32)
	var root := CardFace._panel(vp, Rect2(0, 0, 512, 716), CardFace._box(Color(0.03, 0.035, 0.06), 0))
	CardFace._panel(root, Rect2(14, 14, 484, 688), CardFace._box(Color(0.07, 0.1, 0.2), 22, 4, gold))
	CardFace._panel(root, Rect2(34, 34, 444, 648), CardFace._box(Color(0.05, 0.07, 0.15), 14, 2, gold.darkened(0.3)))
	var art := TextureRect.new()
	art.position = Vector2(56, 158)
	art.size = Vector2(400, 400)
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.texture = CardFace.placeholder_art(Color(0.3, 0.55, 1.0))
	root.add_child(art)
	CardFace._panel(root, Rect2(156, 258, 200, 200), CardFace._box(Color(0.04, 0.05, 0.1), 100, 5, gold))
	CardFace._panel(root, Rect2(206, 308, 100, 100), CardFace._box(gold, 50, 0))
	return vp


func _bake(vp: SubViewport) -> Texture2D:
	var img: Image = vp.get_texture().get_image()
	if img == null or img.is_empty():
		return CardFace.placeholder_art(Color.GRAY)
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


func _bake_faces() -> void:
	var vps := {}
	for d: Dictionary in DB.CARDS:
		var vp := CardFace.build(d)
		add_child(vp)
		vps[d.name] = vp
	# The back the player chose last time; the first one if that picture has gone.
	back_tex = Card.load_back(Hud.card_back())
	if back_tex == null:
		back_tex = Card.load_back(Card.BACK_DEFAULT)
	var bvp: SubViewport = null
	if back_tex == null:
		bvp = _back_viewport()
		add_child(bvp)
	await get_tree().process_frame
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	for k: String in vps:
		faces[k] = _bake(vps[k])
		vps[k].queue_free()
	# `--faces=<dir>` saves every baked card face as a PNG, for checking card layout.
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--faces="):
			var dir := a.trim_prefix("--faces=")
			DirAccess.make_dir_recursive_absolute(dir)
			for k: String in faces:
				(faces[k] as Texture2D).get_image().save_png(dir.path_join(DB.slug(k) + ".png"))
	if bvp != null:
		back_tex = _bake(bvp)
		bvp.queue_free()


## The card faces carry the rules and flavour text in the language in use, drawn once
## into pictures; a change of language draws them all again.
func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and is_node_ready() and not faces.is_empty():
		_relocalize_faces()


## Draw every face again in the language now in use, into the same `faces` (the deck
## screens share it, so they show the new pictures the next time they draw a card), and
## put the new pictures on the cards already out.
func _relocalize_faces() -> void:
	_face_lang += 1
	var mine := _face_lang
	# Wait a frame first, so a change that comes in several steps redraws only once.
	await get_tree().process_frame
	if mine != _face_lang:
		return
	var vps := {}
	for d: Dictionary in DB.CARDS:
		var vp := CardFace.build(d)
		add_child(vp)
		vps[d.name] = vp
	await get_tree().process_frame
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	if mine == _face_lang:
		for k: String in vps:
			faces[k] = _bake(vps[k])
	for k: String in vps:
		vps[k].queue_free()
	if mine != _face_lang:
		return
	alt_faces.clear()
	for c: Card in _cards_out(self, []):
		if c.data.type == "unit" and not c.data.get("token", false) and (c.zone == "active" or c.zone == "bench"):
			reface(c)
		elif faces.has(c.data.name):
			c.set_face(faces[c.data.name])


## Every Card under `n`.
func _cards_out(n: Node, found: Array) -> Array:
	for ch: Node in n.get_children():
		if ch is Card:
			found.append(ch)
		else:
			_cards_out(ch, found)
	return found


func _build_deck_node(p: int) -> void:
	var root := Node3D.new()
	add_child(root)
	root.position = DECK_POS[p]
	var box := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(CardMesh.W * PILE_S * 0.985, 1.0, CardMesh.H * PILE_S * 0.985)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.5, 0.48, 0.44)
	mat.roughness = 0.9
	bm.material = mat
	box.mesh = bm
	root.add_child(box)
	var top := MeshInstance3D.new()
	top.mesh = CardMesh.get_mesh()
	for s in 2:
		top.set_surface_override_material(s, Card.back_mat(back_tex))
	top.set_surface_override_material(2, Card.edge_mat())
	top.quaternion = Card.FLAT_DOWN
	top.scale = Vector3.ONE * PILE_S
	root.add_child(top)
	var lbl := Label3D.new()
	lbl.font = CardFace.title_font()
	lbl.font_size = 64
	lbl.pixel_size = 0.005
	lbl.outline_size = 16
	lbl.modulate = Color(0.9, 0.92, 1.0, 0.9)
	lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	lbl.no_depth_test = true
	# Over the deck's own flashes and sparks, like any floating text.
	lbl.render_priority = 10
	# A Label3D draws its outline at priority -1 unless told: under everything else.
	lbl.outline_render_priority = 9
	lbl.sorting_offset = Fx.TEXT_SORT
	lbl.position = Vector3(0, 0.6, 0.0)
	root.add_child(lbl)
	deck_nodes.append({"box": box, "top": top, "label": lbl})


## A loose face-down card, used by the shuffle animation.
func _back_card() -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = CardMesh.get_mesh()
	for s in 2:
		m.set_surface_override_material(s, Card.back_mat(back_tex))
	m.set_surface_override_material(2, Card.edge_mat())
	m.quaternion = Card.FLAT_DOWN
	m.scale = Vector3.ONE * PILE_S
	return m


## A stack of face-down cards `h` high: a block with a card back on top.
func _pile_node(h: float) -> Node3D:
	var root := Node3D.new()
	var box := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(CardMesh.W * PILE_S * 0.985, 1.0, CardMesh.H * PILE_S * 0.985)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.5, 0.48, 0.44)
	mat.roughness = 0.9
	bm.material = mat
	box.mesh = bm
	root.add_child(box)
	root.add_child(_back_card())
	_pile_set(root, h)
	return root


func _pile_set(root: Node3D, h: float) -> void:
	var box: MeshInstance3D = root.get_child(0)
	var top: MeshInstance3D = root.get_child(1)
	box.scale.y = maxf(h, 0.001)
	box.position.y = h * 0.5
	top.position.y = h + 0.01
	root.visible = h > 0.004


## Riffle-shuffle a deck: cut it into two halves that tilt towards each other, let
## the cards cascade alternately from each half into one pile, then square it up.
func shuffle_anim(p: int) -> void:
	var n: int = P[p].deck.size()
	if n < 2:
		return
	note(tr("P%d shuffles their deck") % p)
	var h := n * CARD_STEP
	var dn: Dictionary = deck_nodes[p]
	dn.box.visible = false
	dn.top.visible = false
	var holder := Node3D.new()
	add_child(holder)
	holder.position = DECK_POS[p]
	var gap := 0.58
	for pass_i in 1:
		var left := _pile_node(h * 0.5)
		var right := _pile_node(h * 0.5)
		var mid := _pile_node(0.0)
		holder.add_child(left)
		holder.add_child(right)
		holder.add_child(mid)
		# Cut: the top half lifts off and both halves part, tilting their inner edges up.
		right.position = Vector3(0, h * 0.5, 0)
		sfx("draw", -7.0, 0.9)
		var tw := create_tween().set_parallel(true)
		tw.tween_property(left, "position", Vector3(-gap, 0.1, 0), 0.2).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tw.tween_property(left, "rotation:z", 0.2, 0.2)
		tw.tween_property(right, "position:x", gap, 0.2).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tw.tween_property(right, "position:y", 0.1, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
		tw.tween_property(right, "rotation:z", -0.2, 0.2)
		await wait(0.27)
		# Riffle: cards drop from each half in turn while the halves run down and the
		# middle pile builds up underneath the falling cards.
		var count := 20
		var dur := 0.46 - 0.08 * pass_i
		var run := create_tween().set_parallel(true)
		run.tween_method(func(v: float) -> void: _pile_set(left, v), h * 0.5, 0.0, dur)
		run.tween_method(func(v: float) -> void: _pile_set(right, v), h * 0.5, 0.0, dur)
		run.tween_method(func(v: float) -> void: _pile_set(mid, v), 0.0, h, dur + 0.08)
		var loose: Array = []
		for i in count:
			var side := -1.0 if i % 2 == 0 else 1.0
			var f := float(i) / count
			var m := _back_card()
			holder.add_child(m)
			loose.append(m)
			m.position = Vector3(side * (gap - 0.26), 0.2 + h * 0.5 * (1.0 - f), 0)
			m.quaternion = Quaternion(Vector3.BACK, -side * 0.42) * Card.FLAT_DOWN
			var land := Vector3(randf_range(-0.025, 0.025), h * (f + 1.0 / count) + 0.03, randf_range(-0.025, 0.025))
			var ct := create_tween().set_parallel(true)
			ct.tween_property(m, "position", land, 0.11).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			ct.tween_property(m, "quaternion", Quaternion(Vector3.UP, randf_range(-0.07, 0.07)) * Card.FLAT_DOWN, 0.11)
			if i % 2 == 0:
				sfx("tap", -15.0, 1.5 + f * 0.6)
			await wait(dur / count)
		await wait(0.16)
		# Square up: the ragged pile snaps into a neat block with a small bump.
		for m: MeshInstance3D in loose:
			m.queue_free()
		left.queue_free()
		right.queue_free()
		_pile_set(mid, h)
		sfx("land", -9.0, 1.4)
		mid.scale = Vector3(1.07, 0.93, 1.07)
		create_tween().tween_property(mid, "scale", Vector3.ONE, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		await wait(0.2)
		mid.queue_free()
	holder.queue_free()
	update_deck(p)


func update_deck(p: int) -> void:
	var n: int = P[p].deck.size()
	var h := n * CARD_STEP
	var dn: Dictionary = deck_nodes[p]
	dn.box.visible = n > 0
	dn.top.visible = n > 0
	dn.box.scale.y = maxf(h, 0.001)
	dn.box.position.y = h * 0.5
	dn.top.position.y = h + 0.01
	dn.label.text = str(n)



# ──────────────────────────────────────────────────────────── helpers ──

## Wait `t` seconds. Once the game has left the tree (a battle left part-way, the
## scene reloading) it never returns, so the play that awaited it stops there.
func wait(t: float) -> void:
	if not is_inside_tree():
		await tree_entered
		return
	await get_tree().create_timer(t).timeout


## Play a one-shot sound from res://sfx (silently ignored if the file is missing).
func sfx(sname: String, vol_db := 0.0, pitch := 1.0) -> void:
	if not is_inside_tree():
		return
	if not _sfx_cache.has(sname):
		var path := "res://sfx/%s.wav" % sname
		_sfx_cache[sname] = load(path) if ResourceLoader.exists(path) else null
	var stream: AudioStream = _sfx_cache[sname]
	if stream == null:
		return
	var pl := AudioStreamPlayer.new()
	pl.stream = stream
	pl.bus = Settings.BUS_SFX
	pl.volume_db = vol_db
	pl.pitch_scale = pitch * randf_range(0.96, 1.04)
	add_child(pl)
	pl.finished.connect(pl.queue_free)
	pl.play()


## Keep a line of what happened. `a` and `b` are the cards it is about (a Card, or a
## card's data for one that is not on the table): the log shows them beside the line.
func note(msg: String, a: Variant = null, b: Variant = null) -> void:
	var t := 0
	if P.size() == 2 and not setup:
		t = P[0].turns + P[1].turns
	var said := _log_marked(log_line(msg))
	var about: Array = [a, b].filter(func(x: Variant) -> bool: return x != null)
	if about.is_empty():
		# No card was given: the ones the line names are shown.
		for piece: Array in said:
			if piece[1] == "card" and about.size() < 2:
				var live := _card_named(piece[0])
				var d := DB.by_name(piece[0])
				if live != null:
					about.append(live)
				elif not d.is_empty():
					about.append(d)
	var cards: Array = []
	var refs: Array = []
	for x: Variant in about:
		cards.append(_log_card(x))
		refs.append(x if x is Card else null)
	var e := {"turn": t, "player": turn_p, "text": msg, "cards": cards}
	game_log.append(e)
	_log_refs.append(refs)
	if hud != null:
		var mine: bool = turn_p == 0
		if msg.begins_with("P0") or msg.ends_with("(P0)"):
			mine = true
		elif msg.begins_with("P1") or msg.ends_with("(P1)"):
			mine = false
		var head := tr("Before the first turn") if t == 0 else tr("Turn %d  ·  %s") % [t, tr("you") if turn_p == 0 else tr("the opponent")]
		hud.log_add({"head": head, "mine": mine, "text": said, "cards": cards})
	if verbose:
		print("[P%d t%d] %s" % [turn_p, P[turn_p].turns, msg])


## Every name the log may meet, longest first: [name, kind].
var _log_names: Array = []
## For each line of game_log, the Card behind each of its `cards` (null if none).
var _log_refs: Array = []


## A line of the log cut into pieces, [words, kind]: kind is "card", "attack" or
## "ability" for a name (the log panel puts it on a block of that kind's colour) and
## "" for the words between.
func _log_marked(text: String) -> Array:
	if _log_names.is_empty():
		var seen := {}
		for d: Dictionary in DB.CARDS:
			for n: String in [String(d.name), DB.species(d.name)]:
				if not seen.has(n):
					seen[n] = "card"
			for atk: Dictionary in d.get("attacks", []):
				if not seen.has(atk.name):
					seen[atk.name] = "attack"
			var ab: Dictionary = d.get("ability", {})
			if ab.has("name") and not seen.has(ab.name):
				seen[ab.name] = "ability"
		for n: String in seen:
			if n.length() >= 3:
				_log_names.append([n, seen[n]])
		_log_names.sort_custom(func(x: Array, y: Array) -> bool: return String(x[0]).length() > String(y[0]).length())
	# Whole names only, the longest first, none inside another.
	var spans: Array = []
	for pair: Array in _log_names:
		var n: String = pair[0]
		var at := text.find(n)
		while at >= 0:
			var end := at + n.length()
			var whole := (at == 0 or not _is_letter(text[at - 1])) and (end == text.length() or not _is_letter(text[end]))
			var free := whole
			for sp: Array in spans:
				if at < sp[1] and end > sp[0]:
					free = false
			if free:
				spans.append([at, end, pair[1]])
			at = text.find(n, end)
	spans.sort_custom(func(x: Array, y: Array) -> bool: return x[0] < y[0])
	var out: Array = []
	var from := 0
	for sp: Array in spans:
		if sp[0] > from:
			out.append([text.substr(from, sp[0] - from), ""])
		out.append([text.substr(sp[0], sp[1] - sp[0]), sp[2]])
		from = sp[1]
	if from < text.length():
		out.append([text.substr(from), ""])
	return out


func _is_letter(ch: String) -> bool:
	return ch.to_lower() != ch.to_upper() or ch.is_valid_int()


## The creature in play with this name (null if there is none).
func _card_named(n: String) -> Card:
	for p in P.size():
		for c: Card in creatures(p):
			if c.data.name == n:
				return c
	return null


## A creature's HP has changed: the line of the log that told of it (the latest one
## about this creature, a few lines back at most) shows the new HP.
func _log_hurt(c: Card) -> void:
	for i in range(game_log.size() - 1, maxi(game_log.size() - 6, -1), -1):
		var k: int = _log_refs[i].find(c)
		if k >= 0:
			game_log[i].cards[k].hp = maxi(c.hp, 0)
			if hud != null:
				hud.log_state(i, k, game_log[i].cards[k])
			return


## A card as the log keeps it, as it is at this moment: its name and, for a creature
## on the table, its HP, the Energy attached to it and what it is under. A name that
## begins with "#" is a picture that is not a card's face: "#back", "#heads", "#tails".
func _log_card(x: Variant) -> Dictionary:
	if x is String:
		return {"name": x, "unit": false, "energy": [], "status": "", "hp": 0, "max_hp": 0}
	if x is Dictionary:
		return {"name": String(x.name), "unit": false, "energy": [], "status": "", "hp": 0, "max_hp": 0}
	var c: Card = x
	var unit: bool = c.data.type == "unit" and c.max_hp > 0
	return {
		"name": String(c.data.name), "unit": unit,
		"energy": energy_pool(c) if unit and not c.attached.is_empty() else [],
		"status": status_text(c) if unit else "",
		"hp": maxi(c.hp, 0), "max_hp": c.max_hp,
	}


# ── the game log and the replay ──────────────────────────────────────────────
# note() keeps every line of what happened. The log panel shows them in the
# player's words; the replay file written when the game ends holds them as they
# are, with the decks, the seed and the result. Nothing plays a replay back yet.

## Where replays are kept.
const REPLAY_DIR := "user://replays"
## Verbs in the log that do not just drop an "s" after "You".
const LOG_VERBS := {"has": "have", "goes": "go", "searches": "search", "switches": "switch", "attaches": "attach"}


## One line of the log as the player reads it: "P0 plays X" is "You play X".
func log_line(raw: String) -> String:
	var s := raw
	if s.begins_with("KO ") and s.ends_with(")") and s.rfind(" (P") > 0:
		var at := s.rfind(" (P")
		return (tr("Your %s is defeated") if s[at + 3] == "0" else tr("The opponent's %s is defeated")) % s.substr(3, at - 3)
	if s.begins_with("GAME OVER, winner P"):
		return (tr("Game over: you win. %s") if s[19] == "0" else tr("Game over: the opponent wins. %s")) % s.substr(s.find(": ") + 2)
	if I18n.lang() != "en":
		# A translated line keeps P0 / P1 for the players (the rewording below is
		# English grammar): they are named in its place.
		if s.begins_with("P0"):
			s = tr("You") + s.substr(2)
		elif s.begins_with("P1"):
			s = tr("The opponent") + s.substr(2)
		return s.replace("P0", tr("you")).replace("P1", tr("the opponent"))
	if s.begins_with("P0's "):
		s = "Your " + s.substr(5)
	elif s.begins_with("P1's "):
		s = "The opponent's " + s.substr(5)
	elif s.begins_with("P0 "):
		var rest := s.substr(3)
		var verb := rest.get_slice(" ", 0)
		var plain: String = LOG_VERBS.get(verb, verb.trim_suffix("s"))
		s = "You " + plain + rest.substr(verb.length()).replace(" their ", " your ")
	elif s.begins_with("P1 "):
		s = "The opponent " + s.substr(3)
	s = s.replace("P0's", "your").replace("P1's", "the opponent's")
	return s[0].to_upper() + s.substr(1)


## Write the game to a replay file and return where it went ("" if it could not be
## written). end_game() does this once the game is over.
func save_replay() -> String:
	if _replay_decks.size() < 2:
		return ""
	DirAccess.make_dir_recursive_absolute(REPLAY_DIR)
	var names: Array = []
	for d: Dictionary in _replay_decks:
		names.append(String(d.name).validate_filename().replace(" ", "_").substr(0, 28))
	var path := "%s/%s_%s_vs_%s.json" % [REPLAY_DIR, _replay_stamp, names[0], names[1]]
	var data := {
		"game": "Aetherfall", "format": 1, "started": _replay_stamp, "seed": str(_replay_seed),
		"online": online, "battleground": ground_id, "first_player": first_p,
		"players": [{"who": "you", "deck": _replay_decks[0]}, {"who": "opponent", "deck": _replay_decks[1]}],
		"turns": P[0].turns + P[1].turns if P.size() == 2 else 0,
		"result": _replay_result,
		"log": game_log,
	}
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		push_error("Could not write the replay %s" % path)
		return ""
	f.store_string(JSON.stringify(data, " ") + "\n")
	f.close()
	return ProjectSettings.globalize_path(path)


## A deck as a replay keeps it: its name, and how many of each card.
func _replay_deck(deck: Dictionary) -> Dictionary:
	var counts := {}
	for c: Dictionary in deck.cards:
		counts[c.name] = int(counts.get(c.name, 0)) + 1
	return {"name": String(deck.name), "cards": counts}


func shake(amount: float) -> void:
	if not bool(Settings.get_v("graphics/shake")):
		return
	trauma = minf(trauma + amount, 1.0)


## Hold everything almost still for a few frames so an impact has weight.
func hitstop(sec: float) -> void:
	Engine.time_scale = 0.05 * Settings.time_scale()
	await get_tree().create_timer(sec, true, false, true).timeout
	Engine.time_scale = Settings.time_scale()


## A card hit the table at `pos`: everything lying nearby hops and rocks away from it.
func thump(pos: Vector3, power: float, skip: Card) -> void:
	for c: Card in field_cards():
		if c == skip or c.flying:
			continue
		var d := c.position - pos
		d.y = 0.0
		var f := power / (1.0 + d.length_squared() * 0.35)
		c.kick(d.normalized() * f * 0.5 + Vector3(0, f, 0), Vector3(randf_range(-1.0, 1.0), 0, randf_range(-1.0, 1.0)) * f * 0.3)


func make_card(d: Dictionary, p: int) -> Card:
	var c := Card.new()
	add_child(c)
	c.setup(d, faces[d.name], back_tex)
	c.owner_id = p
	# Numbered by seat, in the order each seat's cards appear: the same card bears the
	# same number in both games of an online match.
	var s := p ^ seat
	c.net_id = "%d:%d" % [s, _net_n[s]]
	_net_n[s] += 1
	_net_cards[c.net_id] = c
	return c


func deck_top(p: int) -> Vector3:
	var base: Vector3 = DECK_POS[p]
	return base + Vector3(0, P[p].deck.size() * CARD_STEP + 0.03, 0)


func grave_top(p: int) -> Vector3:
	var base: Vector3 = GRAVE_POS[p]
	return base + Vector3(0, P[p].grave.size() * CARD_STEP + 0.02, 0)


## Prize cards sit face down in two columns on the right of each player's side.
func prize_pos(p: int, i: int) -> Vector3:
	# Each set sits the same distance from the line between the two sides (the far
	# one a touch more in table units, since it looks smaller from the camera).
	var row := (i >> 1) * 0.95
	return Vector3(6.2 + (i % 2) * 0.8, 0.02, 1.15 + row if p == 0 else -1.2 - row)


## The player's creatures in play, Active first.
func creatures(p: int) -> Array:
	var out: Array = []
	if P[p].active != null:
		out.append(P[p].active)
	out.append_array(P[p].bench)
	return out


## Every card lying in the play area, including attached Energy, Gear and earlier stages.
func field_cards() -> Array:
	var out: Array = []
	for p in 2:
		for c: Card in creatures(p):
			out.append(c)
			out.append_array(c.attached)
			out.append_array(c.under)
			if c.tool != null:
				out.append(c.tool)
	return out


## The creature a field card belongs to (itself, or the one it is tucked under).
func creature_of(c: Card) -> Card:
	if c != null and (c.zone == "attached" or c.zone == "under"):
		return c.host
	return c


func attacks_of(c: Card) -> Array:
	return c.data.get("attacks", [])


## Energy symbols attached to a creature; "wild" pays for any element.
func energy_pool(c: Card) -> Array:
	var pool: Array = []
	for e: Card in c.attached:
		pool.append_array(DB.provides(e.data))
	if c.marks.has("attune"):
		for i in pool.size():
			pool[i] = c.marks.attune.elem
	return ask("energy_pool", {"c": c, "pool": pool}).pool


## Energy the creature still lacks for `cost`, e.g. ["ember", "any"].
func missing_for(c: Card, cost: Array) -> Array:
	var pool := energy_pool(c)
	var out: Array = []
	var any := 0
	for k: String in cost:
		if k == "any":
			any += 1
		elif pool.has(k):
			pool.erase(k)
		elif pool.has("wild"):
			pool.erase("wild")
		else:
			out.append(k)
	for i in maxi(any - pool.size(), 0):
		out.append("any")
	return out


## What the creature lacks for the attack it is closest to affording.
func missing(c: Card) -> Array:
	var best: Array = []
	var first := true
	for atk: Dictionary in attacks_of(c):
		var m := missing_for(c, atk.cost)
		if first or m.size() < best.size():
			best = m
			first = false
	return best


func can_pay(c: Card) -> bool:
	return not attacks_of(c).is_empty() and missing(c).is_empty()


## Asleep and Paralyzed creatures can neither attack nor retreat.
func blocked(c: Card) -> bool:
	return c.cond == "asleep" or c.cond == "paralyzed"


## The player who goes first cannot attack on their first turn.
func can_use_attack(p: int, i: int) -> bool:
	var a: Card = P[p].active
	if a == null or P[1 - p].active == null or setup or blocked(a):
		return false
	if p == first_p and P[p].turns <= 1:
		return false
	if a.marks.has("disarm") or a.locked.has(i):
		return false
	for m: String in ["seal", "spent"]:
		if a.marks.has(m) and int(a.marks[m].n) == i:
			return false
	var atks := attacks_of(a)
	if i < 0 or i >= atks.size():
		return false
	# A step marked "only_if_damaged" needs damage on the attacker to be used at all.
	for op: Dictionary in atks[i].get("fx", []):
		if op.get("only_if_damaged", false) and a.hp >= a.max_hp:
			return false
		if not Effects.of("attack", op.op).usable(self, p, a, op):
			return false
	return missing_for(a, atks[i].cost).is_empty() and can_pay_extra(a, atks[i])


## An attack's `extra_cost`: {"energy": n} Energy cards (of `elem`, if given) discarded
## from the attacker to use it, or {"energy": "all"} for every one attached.
func can_pay_extra(a: Card, atk: Dictionary) -> bool:
	var ec: Dictionary = atk.get("extra_cost", {})
	if ec.is_empty() or str(ec.get("energy", 0)) == "all":
		return true
	var el: String = ec.get("elem", "")
	var all_count: bool = el == "" or (a.marks.has("attune") and a.marks.attune.elem == el)
	var have: int = a.attached.filter(func(e: Card) -> bool:
		return all_count or e.data.elem == el or DB.provides(e.data).has("wild")).size()
	return have >= int(ec.energy)


func can_attack(p: int) -> bool:
	var a: Card = P[p].active
	if a == null:
		return false
	for i in attacks_of(a).size():
		if can_use_attack(p, i):
			return true
	return false


## The Special Conditions on a creature, e.g. ["poison", "asleep"].
func status_list(c: Card) -> Array:
	var out: Array = []
	if c.poison:
		out.append("poison")
	if c.burn:
		out.append("burn")
	if c.cond != "":
		out.append(c.cond)
	return out


func status_text(c: Card) -> String:
	var parts: Array = []
	if c.shield:
		parts.append(tr("Shielded"))
	for m: String in c.marks:
		parts.append(tr(MARK_NAME.get(m, m)))
	for s: String in status_list(c):
		parts.append(tr(DB.STATUS_NAME[s]))
	return "  ·  ".join(parts)


## Redraw what a creature is under, as effects on the card (nothing is written out; the
## card preview names them): its Special Conditions, its shield and its marks.
func update_status(c: Card) -> void:
	var list := status_list(c)
	var looks: Array = ["shield"] if c.shield else []
	for m: String in c.marks:
		looks.append(MARK_LOOK.get(m, m))
	if not show_status.is_empty() and c.zone == "active":
		list = show_status
		looks = show_status
	c.set_ailments(list)
	c.set_auras(looks)


## The creature's ability if it is of `kind` and working (Asleep, Paralyzed and
## Confused creatures lose theirs), otherwise an empty dictionary.
func ability_of(c: Card, kind: String) -> Dictionary:
	var ab: Dictionary = c.data.get("ability", {})
	if ab.is_empty() or ab.kind != kind or c.cond != "":
		return {}
	if ab.op != "silence" and silenced(c):
		return {}
	return ab


## Every passive effect in play: working passive abilities, Gear and the Field. Each
## entry holds its effect script (fx), the creature it sits on (host, null for the
## Field) and its data (def).
func sources() -> Array:
	var out: Array = []
	for p: int in seats():
		for u: Card in creatures(p):
			var ab := ability_of(u, "passive")
			if not ab.is_empty():
				out.append({"fx": Effects.of("passive", ab.op), "host": u, "def": ab})
			if u.tool != null:
				out.append({"fx": Effects.of("passive", u.tool.data.op), "host": u, "def": u.tool.data})
	if field != null:
		out.append({"fx": Effects.of("field", field.data.op), "host": null, "def": field.data})
	return out


## Put a question to every passive in play: each may change the values in `x`, which
## is returned. See the events listed in effects/effect.gd.
func ask(event: String, x: Dictionary) -> Dictionary:
	for src: Dictionary in sources():
		src.fx.call(event, self, src, x)
	return x


## Announce something that happened to every passive in play, waiting for each one
## that reacts to finish.
func tell(event: String, x: Dictionary) -> void:
	for src: Dictionary in sources():
		await src.fx.call(event, self, src, x)


func retreat_cost(p: int) -> int:
	var a: Card = P[p].active
	if a == null:
		return 0
	return maxi(int(ask("retreat_cost", {"p": p, "a": a, "n": int(a.data.retreat)}).n), 0)


## Retreating is allowed once per turn and costs Energy from the Active.
func can_retreat(p: int) -> bool:
	var a: Card = P[p].active
	if a == null or P[p].retreated or P[p].bench.is_empty() or setup or blocked(a) or a.marks.has("root") or a.data.get("token", false):
		return false
	return energy_pool(a).size() >= retreat_cost(p)


## Extra damage the attacker's Gear, its side's abilities and the Field add.
func attack_bonus(a: Card) -> int:
	return int(ask("attack_bonus", {"a": a, "n": 0}).n)


## Damage an attack with `base` damage does to the Defender, after bonuses, Weakness
## (x2), Resistance (-20) and armour. Returns [damage, weak, resisted].
## `pierce` ignores Weakness, Resistance and everything protecting the Defender.
func calc_damage(a: Card, d: Card, base: int, pierce := false) -> Array:
	if base <= 0:
		return [0, false, false]
	var dmg := base + attack_bonus(a) + marked(a, "charge") - marked(a, "weaken")
	if pierce:
		return [maxi(dmg + (marked(a, "spur") if dmg > 0 else 0), 0), false, false]
	var weak: bool = weak_of(d) == a.data.elem
	var res: bool = resist_of(d) == a.data.elem
	if weak:
		dmg *= 2
	if res:
		dmg -= 20
	# Added after Weakness and Resistance, and only to an attack that still does damage.
	if dmg > 0:
		dmg += marked(a, "spur")
	dmg = int(ask("damage_taken", {"a": a, "d": d, "n": dmg}).n)
	if d.marks.has("halve"):
		dmg = (dmg / 20) * 10
	dmg -= marked(d, "brace")
	if dmg <= marked(d, "harden"):
		dmg = 0
	if d.shield or d.marks.has("veil"):
		dmg = 0
	return [maxi(dmg, 0), weak, res]


func can_use_ability(c: Card) -> bool:
	var ab := ability_of(c, "active")
	if ab.is_empty() or c.ability_used or setup:
		return false
	return Effects.of("ability", ab.op).can_use(self, c, ab)


## What a search asks for, as a window's title says it: shown as tr(WHAT_NAME[what]).
const WHAT_NAME := {
	"basic":
		"a Base creature", #i18n
	"evolve":
		"an Ascension card", #i18n
	"energy":
		"a basic Crystal", #i18n
	"unit":
		"a creature", #i18n
	"anyenergy":
		"a Crystal", #i18n
	"tactic":
		"a Tactic", #i18n
	"normal":
		"a Cantrip", #i18n
	"divine":
		"a Divine Tactic", #i18n
	"any":
		"a card", #i18n
}


func needs_target(c: Card) -> bool:
	match c.data.type:
		"energy", "gear":
			return true
		"unit":
			return c.data.stage > 0
		"tactic":
			return tactic_aim(c) != ""
	return false


## Whether a passive in play lets player `p` attach Energy card `e` to `t` without
## using up the turn's Energy attachment.
func free_energy(p: int, e: Card, t: Card) -> bool:
	return ask("free_energy", {"p": p, "e": e, "t": t, "ok": false}).ok


## Aims that only ever point at the player's own creatures.
const OWN_AIMS := ["hurt", "sick", "bench", "own", "evolved"]


## What a tactic card is aimed at: the card's own `aim` if it gives one, otherwise its
## effect's.
func tactic_aim(c: Card) -> String:
	var kind: String = c.data.get("aim", "")
	return kind if kind != "" else Effects.of("tactic", c.data.fx).aim()


## The creatures a hand card may legally be played onto.
func targets_for(p: int, c: Card) -> Array:
	match c.data.type:
		"energy":
			# Once the turn's Energy is attached, only attachments a passive makes free.
			if P[p].energy_played:
				return creatures(p).filter(func(u: Card) -> bool: return free_energy(p, c, u))
			return creatures(p)
		"gear":
			return creatures(p).filter(func(u: Card) -> bool: return u.tool == null)
		"unit":
			if c.data.stage == 0 or P[p].turns <= 1 or not ask("can_evolve", {"ok": true}).ok:
				return []
			var from := DB.species(c.data.evolves)
			return creatures(p).filter(func(u: Card) -> bool: return DB.species(u.data.name) == from and not u.fresh)
		"tactic":
			var kind := tactic_aim(c)
			var opts := aim_targets(p, kind)
			# A cost paid in Energy comes off the creature the card is played on, so
			# that creature must have it.
			var en := int(c.data.get("cost", {}).get("energy", 0))
			if en > 0 and OWN_AIMS.has(kind):
				opts = opts.filter(func(u: Card) -> bool: return u.attached.size() >= en)
			return opts
	return []


## The creatures an effect of player `p` aimed at `kind` may choose from.
func aim_targets(p: int, kind: String) -> Array:
	match kind:
		"foe":
			return creatures(1 - p)
		"hurt":
			return creatures(p).filter(func(u: Card) -> bool: return u.hp < u.max_hp)
		"sick":
			return creatures(p).filter(func(u: Card) -> bool: return not status_list(u).is_empty())
		"bench":
			return P[p].bench.duplicate() if P[p].active != null else []
		"foe_bench":
			return P[1 - p].bench.duplicate() if P[1 - p].active != null else []
		"own":
			return creatures(p)
		"foe_energy":
			return creatures(1 - p).filter(func(u: Card) -> bool: return not u.attached.is_empty())
		"evolved":
			return creatures(p).filter(func(u: Card) -> bool: return not u.under.is_empty())
		"foe_evolved":
			return creatures(1 - p).filter(func(u: Card) -> bool: return not u.under.is_empty())
		"any_evolved":
			return (creatures(p) + creatures(1 - p)).filter(func(u: Card) -> bool: return not u.under.is_empty())
	return []


func deck_has(p: int, what: String) -> bool:
	return P[p].deck.any(func(d: Dictionary) -> bool: return DB.matches(d, what))


## Cards in a player's discard pile that a recover effect may take.
func grave_cards(p: int, what: String) -> Array:
	return P[p].grave.filter(func(c: Card) -> bool: return DB.matches(c.data, what))


## Whether the rules let player `p` play this hand card right now.
func playable_by(p: int, c: Card) -> bool:
	var d: Dictionary = c.data
	var pl: Dictionary = P[p]
	var room: bool = pl.active == null or pl.bench.size() < BENCH_MAX
	if setup:
		return d.type == "unit" and d.stage == 0 and room
	match d.type:
		"energy":
			return not targets_for(p, c).is_empty()
		"unit":
			if d.stage == 0:
				return room
			return not targets_for(p, c).is_empty()
		"gear":
			return not targets_for(p, c).is_empty()
		"field":
			return field == null or field.data.name != d.name
		"tactic":
			# A card played as a creature is not a Divine Tactic being played.
			# A ban (the book calls every tactic a support card) stops them all.
			if pl.get("tactic_ban", false):
				return false
			if d.kind == "divine" and d.fx != "token_summon" and pl.divine_played:
				return false
			return can_pay_cost(p, c) and Effects.of("tactic", d.fx).can_play(self, p, c)
	return false


func can_act() -> bool:
	return phase == "main" and busy == 0 and turn_p == 0 and not auto and not over


func playable(c: Card) -> bool:
	return can_act() and playable_by(0, c)


func stack_slot() -> Array:
	return [cam_xf * Vector3(3.5, 0.75, -8.0), cam_q * Quaternion(Vector3.UP, -0.2), 1.0]


func hand_slot(p: int, i: int, n: int, hov := -1) -> Array:
	var hh := HAND_D * tan(deg_to_rad(cam.fov * 0.5))
	var k := float(i) - float(n - 1) * 0.5
	var radius := 16.0
	if p == 0:
		var sp := minf(0.54, 6.2 / maxf(float(n), 1.0))
		var a := k * sp / radius
		var lp := Vector3(sin(a) * radius, -hh + 0.14 + (cos(a) - 1.0) * radius, -HAND_D + (n - 1 - i) * HAND_GAP)
		var roll := -a
		var s := HAND_S
		if hov >= 0:
			if i == hov:
				lp.y = -hh + 1.09
				lp.z += 0.5
				roll = 0.0
				s = 0.95
			else:
				# Neighbours step aside just enough to show the hovered card whole.
				lp.x += signf(i - hov) * 0.24 / float(absi(i - hov))
		return [cam_xf * lp, cam_q * Quaternion(Vector3.BACK, roll), s]
	var sp2 := minf(0.36, 3.6 / maxf(float(n), 1.0))
	var a2 := k * sp2 / radius
	var lp2 := Vector3(sin(a2) * radius, hh + 0.2 + (1.0 - cos(a2)) * radius, -HAND_D + i * 0.014)
	if hand_open(p):
		return [cam_xf * lp2, cam_q * Quaternion(Vector3.BACK, a2), 0.42]
	return [cam_xf * lp2, cam_q * Quaternion(Vector3.BACK, PI + a2) * Quaternion(Vector3.UP, PI), 0.42]


## Whether a passive makes player `p` play with their hand face up.
func hand_open(p: int) -> bool:
	return ask("shows_hand", {"p": p, "ok": false}).ok


func slot_xf(s: Array) -> Transform3D:
	var q: Quaternion = s[1]
	var sc: float = s[2]
	return Transform3D(Basis(q).scaled(Vector3.ONE * sc), s[0])


func layout_hand(p: int, dur := 0.28) -> void:
	var hand: Array = P[p].hand
	var n := hand.size()
	for i in n:
		var c: Card = hand[i]
		if c.flying or c == drag:
			continue
		var s := hand_slot(p, i, n, hover_hand if p == 0 else -1)
		# The hovered card pops towards the viewer with some bounce. The rest settle
		# without overshooting: they sit only HAND_GAP apart in depth, so a card that
		# swung past its slot would pass through its neighbour.
		c.settle(s[0], s[1], s[2], dur, 0.62 if (p == 0 and i == hover_hand) else 1.0)
		c.calm = true


func layout_field(p: int, dur := 0.3, skip: Card = null) -> void:
	var pl: Dictionary = P[p]
	if pl.active != null:
		_place_stack(pl.active, Vector3(0, 0, active_z * signf(ACTIVE_Z[p])), active_s, dur, skip)
	var n: int = pl.bench.size()
	for i in n:
		_place_stack(pl.bench[i], Vector3(BENCH_X + (i - (n - 1) * 0.5) * BENCH_STEP, 0, bench_z * signf(BENCH_Z[p])), BENCH_S, dur, skip)


## Lay out one creature with everything tucked beneath it: attached Energy fans out
## from under its right edge, Gear peeks out on the left, earlier stages above its top.
func _place_stack(c: Card, base: Vector3, s: float, dur: float, skip: Card) -> void:
	var na := c.attached.size()
	var nu := c.under.size()
	for i in na:
		var e: Card = c.attached[i]
		var pos := base + Vector3((0.5 + 0.17 * i) * s, 0.012 + (na - 1 - i) * CARD_STEP, 0.12 * s)
		_send(e, pos, s * ENERGY_K, dur, skip)
	if c.tool != null:
		_send(c.tool, base + Vector3(-0.52 * s, 0.012, 0.12 * s), s * ENERGY_K, dur, skip)
	for j in nu:
		var u: Card = c.under[j]
		var pos := base + Vector3(0, 0.012 + (na + j) * CARD_STEP, -0.07 * s * (nu - j))
		_send(u, pos, s, dur, skip)
	var top := base + Vector3(0, 0.02 + (na + nu) * CARD_STEP, 0)
	if c.armed:
		top += Vector3(0, 0.33, -0.3 if c.owner_id == 0 else 0.3)
	_send(c, top, s, dur, skip)


func _send(c: Card, pos: Vector3, s: float, dur: float, skip: Card) -> void:
	var q := Card.FLAT_DOWN if c.hidden else Card.FLAT_UP
	c.home = [pos, q, s]
	if c != skip and not c.flying:
		c.settle(pos, q, s, dur)


func refresh() -> void:
	if P.size() < 2:
		return
	var open := hand_open(1)
	if open != _hand_open:
		_hand_open = open
		layout_hand(1, 0.3)
	var act := can_act()
	var lit: Array = []
	if phase == "target":
		lit = target_opts
	elif phase == "promote":
		lit = P[0].bench
	elif drag != null and needs_target(drag):
		lit = targets_for(0, drag)
	for c: Card in P[0].hand:
		if c == drag:
			continue
		c.set_glow(COL_PLAY, 1.0 if (act and playable(c)) else 0.0)
	for c: Card in P[0].prizes:
		if phase == "prize":
			c.set_glow(COL_DROP if prize_sel.has(c) else COL_PICK, 1.3 if prize_sel.has(c) else 1.0)
		else:
			c.set_glow(COL_PICK, 0.0)
	for p in 2:
		for c: Card in creatures(p):
			var g := 0.0
			var col := COL_READY
			if c.armed:
				g = 1.0
				col = COL_ATTACK
			elif c == drop_t:
				g = 1.3
				col = COL_DROP
			elif lit.has(c):
				g = 1.0
				col = COL_PICK if phase == "promote" else COL_TARGET
			elif act and p == 0 and c == P[0].active and can_attack(0):
				g = 0.55
			elif act and p == 0 and can_use_ability(c):
				g = 0.4
				col = COL_PLAY
			c.set_glow(col, g)
	var a: Card = P[0].active
	var txt := tr("End Turn")
	var en := act and a != null
	if over:
		txt = tr("Game Over")
		en = false
	elif phase == "promote":
		txt = tr("Choose a Creature")
		en = false
	elif phase == "target":
		txt = tr("Choose a Target")
		en = false
	elif phase == "prize":
		txt = tr("Break a Sigil")
		en = false
		hud.set_prize_count(prize_sel.size(), prize_need)
	elif phase == "choose" and hud.picking():
		# The main button settles a card picking window, once enough cards are selected.
		txt = tr("Confirm") if hud.pick_need == 1 and hud.pick_least == 1 else tr("Confirm  %d / %d") % [hud.pick_sel.size(), hud.pick_need]
		en = hud.pick_ready()
	elif phase == "choose":
		txt = tr("Choose an Option")
		en = false
	elif setup:
		txt = tr("Begin")
	elif auto:
		txt = tr("Auto-play")
	elif turn_p == 1:
		txt = tr("Opponent's Turn")
	hud.set_button(txt, en)
	if setup:
		hud.set_phase(tr("Set up"))
	elif turn_p == 0:
		var bits: Array = [tr("Your turn")]
		if not P[0].energy_played:
			bits.append(tr("Crystal"))
		if not P[0].divine_played:
			bits.append(tr("Divine"))
		if not P[0].retreated:
			bits.append(tr("Withdraw"))
		hud.set_phase("  ·  ".join(bits))
	else:
		hud.set_phase(tr("Opponent's turn"))


func end_game(winner: int, why: String, title := "") -> void:
	if over:
		return
	over = true
	_turn_lit = -1
	_show_turn_fx()
	if online:
		net.send(["over"])
		if bot:
			print("NET OVER: seat %d wins. %s" % [winner ^ seat, why])
	if title == "":
		title = tr("VICTORY") if winner == 0 else tr("DEFEAT")
	hud.set_surrender_enabled(false)
	note("GAME OVER, winner P%d: %s" % [winner, why])
	_replay_result = {"winner": winner, "why": why}
	var kept := save_replay()
	if kept != "":
		print("Replay saved: %s" % kept)
	phase = "anim"
	fx.arrow_hide()
	hud.set_hint(why)
	hud.banner(title, Color(1.0, 0.85, 0.4) if winner == 0 else Color(1.0, 0.4, 0.35), 3.2)
	refresh()
	turn_done.emit()
	await wait(4.6)
	if online:
		# Let the other game reach its own end before the link is closed under it.
		var held := 0.0
		while net.is_open() and not net.peer_over and held < 12.0:
			await wait(0.25)
			held += 0.25
		if bot:
			get_tree().quit()
			return
	Settings.in_battle = false
	Engine.time_scale = Settings.time_scale()
	get_tree().reload_current_scene()


# ─────────────────────────────────────────────────────────── game flow ──

func _run() -> void:
	await wait(0.5)
	await first_toss()
	shuffle_anim(1)
	await shuffle_anim(0)
	await wait(0.3)
	for i in 7:
		draw_card(0, false)
		await wait(0.12 / DRAW_SPEED)
		draw_card(1)
		await wait(0.12 / DRAW_SPEED)
	await wait(1.0)
	await mulligans()
	await do_setup()
	turn_p = first_p
	while not over:
		await take_turn(turn_p)
		if over:
			break
		turn_p = 1 - turn_p


## The coin toss for who goes first. One player, picked at random, calls heads or
## tails; a coin is flipped, and whoever is right takes the first turn.
func first_toss() -> void:
	var caller: int = seats()[rng.randi() % 2]
	var heads := true
	if human(caller) and not test_mode:
		heads = await choose_option(tr("Coin toss for the first turn: call it"), [tr("Heads"), tr("Tails")]) == 0
	else:
		heads = randi() % 2 == 0
	var call_name := tr("Heads") if heads else tr("Tails")
	note(tr("P%d calls %s") % [caller, call_name])
	var came: bool = (await flips(1, null, [(tr("Your call: %s") if mine(caller) else tr("Opponent: %s")) % call_name]))[0]
	first_p = caller if came == heads else 1 - caller
	note(tr("P%d goes first") % first_p)
	if not auto:
		hud.banner(tr("You go first") if first_p == 0 else tr("The opponent goes first"), COL_TURN, 1.2)
		await wait(1.5)


## The mulligan: a player whose opening hand holds no Basic creature shows it, shuffles
## it back into the deck and draws seven new cards, as often as it takes (only the
## first is played out; further ones are counted on screen). Whoever did
## that less often is then offered one extra card for each mulligan the other player
## took beyond their own, and may draw any number of them.
func mulligans() -> void:
	var is_basic := func(d: Dictionary) -> bool: return DB.matches(d, "basic")
	var took: Array[int] = [0, 0]
	for p: int in seats():
		var pl: Dictionary = P[p]
		if over or pl.hand.any(func(c: Card) -> bool: return is_basic.call(c.data)):
			continue
		# A deck without a single Basic could never stop.
		if not pl.deck.any(is_basic):
			continue
		took[p] = 1
		note(tr("P%d has no Base creature in hand: mulligan") % p)
		hud.banner(tr("MULLIGAN"), Color(1.0, 0.8, 0.5), 0.9)
		sfx("tap", -6.0, 0.8)
		if p == 1 and not auto:
			# The opponent's hand is shown, as the rule asks.
			hud.show_cards(tr("The opponent has no Base creature  ·  mulligan"), pl.hand.map(func(c: Card) -> Dictionary: return _tile(c.data)), false)
			await wait(2.4)
			if hud.viewing():
				hud.hide_cards()
		else:
			hud.set_hint(tr("You have no Base creature  ·  mulligan") if p == 0 else "")
			await wait(1.6)
			hud.set_hint("")
		await return_to_deck(p, pl.hand.duplicate(), true, false)
		# Only that first one is played out. If the next seven cards would again hold no
		# Basic, those mulligans happen unseen - the deck is just shuffled again and the
		# count goes up on screen - so the hand that is drawn can always be played.
		var top := func() -> Array: return pl.deck.slice(maxi(pl.deck.size() - 7, 0))
		while took[p] < 60 and not top.call().any(is_basic):
			took[p] += 1
			mix(pl.deck)
			note(tr("P%d has no Base creature in hand: mulligan %d") % [p, took[p]])
			hud.banner(tr("MULLIGAN  x%d") % took[p], Color(1.0, 0.8, 0.5), 0.5)
			sfx("tap", -6.0, 0.8 + 0.05 * took[p])
			await wait(0.75)
		if took[p] > 1:
			await wait(0.5)
		for i in 7:
			draw_card(p, false)
			await wait(0.12 / DRAW_SPEED)
		await wait(1.0)
	if took[0] == took[1] or over:
		return
	var who := 0 if took[0] < took[1] else 1
	# Never so many that the Prize cards and a first draw could not be dealt.
	var most := mini(absi(took[0] - took[1]), P[who].deck.size() - PRIZES - 1)
	if most <= 0:
		return
	var n := most
	if human(who):
		var labels: Array = []
		for k in range(most, -1, -1):
			labels.append(tr("Draw no extra card") if k == 0 else (tr("Draw 1 extra card") if k == 1 else tr("Draw %d extra cards") % k))
		var more: int = took[1 - who] - took[who]
		var title: String
		if who == 0:
			title = tr("The opponent took %d more mulligan than you") if more == 1 else tr("The opponent took %d more mulligans than you")
		else:
			title = tr("You took %d more mulligan than the opponent") if more == 1 else tr("You took %d more mulligans than the opponent")
		title = title % more
		var skip: int = await choose_option(title, labels)
		n = most - skip
	note((tr("P%d draws %d extra card for the mulligans") if n == 1 else tr("P%d draws %d extra cards for the mulligans")) % [who, n])
	for i in n:
		draw_card(who, false)
		await wait(0.12 / DRAW_SPEED)
	if n > 0:
		await wait(1.0)


## Both players lay out their Prize cards, side by side.
func deal_prizes() -> void:
	for i in PRIZES:
		for p in 2:
			deal_prize(p, i)
		await wait(0.15 / PRIZE_SPEED)
	await wait(0.8)
	# With all twelve down, a gleam runs along both rows.
	var gold := Color(1.0, 0.85, 0.4)
	for i in PRIZES:
		for p in 2:
			if i < P[p].prizes.size():
				var c: Card = P[p].prizes[i]
				c.flash(gold, 0.55)
				c.punch(0.1)
		sfx("tap", -12.0, 1.3 + i * 0.09)
		await wait(0.055)
	await wait(0.5)


func deal_prize(p: int, i: int) -> void:
	var pl: Dictionary = P[p]
	if pl.deck.is_empty():
		return
	var start := deck_top(p)
	var c := make_card(pl.deck.pop_back(), p)
	c.snap(start, Card.FLAT_DOWN, PILE_S)
	update_deck(p)
	c.zone = "prize"
	c.home = [prize_pos(p, i), Card.FLAT_DOWN, PRIZE_S]
	pl.prizes.append(c)
	sfx("draw", -13.0, 1.25 + i * 0.05)
	# Straight from the deck to its spot, rising and falling in one clean arc, and
	# landing with a ring of gold.
	var dst := prize_pos(p, i)
	var dur := 0.6 / PRIZE_SPEED
	c.flying = true
	c.move(dst, Card.FLAT_DOWN, PRIZE_S, dur, Vector3(0, 3.4, 0), Tween.TRANS_SINE, Tween.EASE_IN_OUT)
	await wait(dur)
	c.flying = false
	var gold := Color(1.0, 0.85, 0.4)
	sfx("land", -11.0, 1.15 + i * 0.07)
	c.punch(0.2)
	c.flash(gold, 0.35)
	fx.shockwave(dst, gold, 0.85, 0.42)
	fx.burst(dst + Vector3(0, 0.08, 0), gold, 8, 1.5, true, 0.4, 0.13)
	shake(0.05)


## Both players put a Basic creature in the Active spot (and any others on the Bench)
## before the first turn. The opponent's lie face down until both players are ready;
## then the Prize cards are laid out, the creatures are turned over and the game starts.
func do_setup() -> void:
	setup = true
	turn_p = 0
	hud.banner(tr("SET UP"), Color(0.85, 0.9, 1.0))
	await wait(0.9)
	if not online:
		await ai_setup(1)
	else:
		# Each player sets up at their own table, both at once: the opponent's creatures
		# come down here, face down, the moment they are put down there.
		_foe_set = false
		_me_set = false
		_remote_setup()
	if auto or (online and bot):
		await ai_setup(0)
	else:
		phase = "main"
		refresh()
		await turn_done
		phase = "anim"
		refresh()
	if online and not over:
		net.send(["end", ""])
		_me_set = true
		refresh()
		if not _foe_set:
			hud.set_hint(tr("Waiting for the opponent to set up"))
			await _foe_set_up
	hud.set_hint("")
	if not over:
		phase = "anim"
		refresh()
		await deal_prizes()
	await reveal_setup()
	setup = false
	hud.set_hint("")
	refresh()


## Follow the opponent's set-up as their game reports it, alongside this player's own.
func _remote_setup() -> void:
	await remote_turn()
	_foe_set = true
	_foe_set_up.emit()


## Turn the opponent's face-down set-up creatures over, the Active one first.
func reveal_setup() -> void:
	var cards: Array = creatures(1).filter(func(c: Card) -> bool: return c.hidden)
	if cards.is_empty() or over:
		return
	await wait(0.35)
	for c: Card in cards:
		c.hidden = false
		var pos: Vector3 = c.home[0]
		var s: float = c.home[2]
		c.home[1] = Card.FLAT_UP
		c.flying = true
		c.move(pos, Card.FLAT_UP, s, 0.42, Vector3(0, 1.3, 0), Tween.TRANS_SINE, Tween.EASE_IN_OUT)
		sfx("draw", -8.0, 0.9)
		await wait(0.42)
		c.flying = false
		var col: Color = DB.ELEM[c.data.elem]
		c.set_labels(true)
		c.refresh_stats()
		c.punch(0.14)
		c.flash(col.lerp(Color.WHITE, 0.5), 0.45)
		fx.shockwave(pos, col, 1.5, 0.5)
		sfx("land", -6.0, 1.1)
		await wait(0.12)
	await wait(0.45)


## Put the turn effects (the motes rising from the active player's half of the table,
## the chevrons beside the centre, the wave at a change of turn) where they belong.
func _show_turn_fx() -> void:
	fx.turn_side(_turn_lit, turn_col, bench_z + 1.6)


func take_turn(p: int) -> void:
	turn_p = p
	phase = "anim"
	var pl: Dictionary = P[p]
	pl.turns += 1
	pl.energy_played = false
	pl.divine_played = false
	pl.retreated = false
	for c: Card in creatures(p):
		c.fresh = false
		c.armed = false
		c.ability_used = false
	hud.banner(tr("YOUR TURN") if p == 0 else tr("OPPONENT'S TURN"), Color(0.55, 0.9, 1.0) if p == 0 else Color(1.0, 0.55, 0.45))
	_turn_lit = p
	_show_turn_fx()
	layout_field(p, 0.4)
	refresh()
	sfx("turn", -4.0)
	await wait(0.95)
	if pl.deck.is_empty():
		end_game(1 - p, tr("You have no cards left to draw.") if p == 0 else tr("The opponent has no cards left to draw."))
		return
	await draw_card(p)
	if over:
		return
	if online and p == 1:
		await remote_turn()
	elif p == 1 or auto or (online and bot):
		await ai_turn(p)
	else:
		phase = "main"
		refresh()
		await turn_done
		phase = "anim"
		close_menu()
		hud.set_hint("")
		refresh()
	if online and p == 0 and not over:
		net.send(["end", state_id()])
	if not over:
		await checkup(p)


## Between turns, after player `p`'s: Special Conditions act on both Active creatures,
## then end-of-turn healing, then anything at 0 HP is knocked out.
func checkup(p: int) -> void:
	for q: int in [p, 1 - p]:
		var a: Card = P[q].active
		if a == null:
			continue
		if a.poison:
			note(tr("%s takes %d from poison") % [a.data.name, a.poison_n], a)
			sfx("hit", -8.0, 1.3)
			a.flash(DB.STATUS_COL.poison, 0.5)
			deal(a, a.poison_n)
			await wait(0.5)
		if a.burn and a.hp > 0:
			note(tr("%s takes 20 from its burn") % a.data.name, a)
			sfx("hit", -8.0, 0.8)
			a.flash(DB.STATUS_COL.burn, 0.5)
			deal(a, 20)
			await wait(0.4)
			if await flip(a):
				a.burn = false
				fx.number(a.position + Vector3(0, 0.6, 0), tr("Burn healed"), Color(0.7, 1.0, 0.8))
				await wait(0.3)
		if a.cond == "asleep" and a.hp > 0:
			if await flip(a):
				a.cond = ""
				fx.number(a.position + Vector3(0, 0.6, 0), tr("Woke up"), Color(0.7, 1.0, 0.8))
				await wait(0.3)
		update_status(a)
	var mine: Card = P[p].active
	if mine != null and mine.cond == "paralyzed":
		mine.cond = ""
		update_status(mine)
	await tell("turn_end", {"p": p})
	_expire_marks(p)
	P[p].tactic_ban = false
	for u: Card in creatures(1 - p):
		if u.shield:
			u.shield = false
			update_status(u)
	await check_ko()


## `present` holds the player's drawn card up to the camera for a beat before it joins
## the hand; the opening deal skips that to stay brisk.
## How much faster than their original pace cards are drawn, and Prize cards are dealt
## and taken.
const DRAW_SPEED := 1.5
const PRIZE_SPEED := 1.2


func draw_card(p: int, present := true) -> void:
	var pl: Dictionary = P[p]
	if pl.deck.is_empty():
		return
	var start := deck_top(p)
	var d: Dictionary = pl.deck.pop_back()
	var c := make_card(d, p)
	c.position = start
	c.quaternion = Card.FLAT_DOWN
	c.scale = Vector3.ONE * PILE_S
	update_deck(p)
	sfx("draw", -6.0 if p == 0 else -12.0, 1.0 if p == 0 else 1.15)
	await _into_hand(p, c, present, -1.0, DRAW_SPEED)


## Fly a card from wherever it lies into the player's hand, flipping it face up for
## the human. `side` picks which half of the screen the card is presented on.
func _into_hand(p: int, c: Card, present: bool, side: float, speed := 1.0) -> void:
	var pl: Dictionary = P[p]
	var start := c.position
	printed(c)
	c.zone = "hand"
	c.flying = true
	pl.hand.append(c)
	layout_hand(p, 0.3 / speed)
	var n: int = pl.hand.size()
	var s := hand_slot(p, n - 1, n)
	var end: Vector3 = s[0]
	if p == 0 and present:
		# Snap up off the table and flip towards the viewer, hang there, then let the
		# spring carry it down into the fan.
		var rv := cam_xf * Vector3(1.5 * side, -0.55, -4.5)
		c.fly(start + Vector3(-0.2 * side, 2.6, -0.3), rv + cam_xf.basis * Vector3(1.6 * side, -0.6, -0.4), rv, cam_q * Quaternion(Vector3.UP, -0.12 * side), HAND_S * 0.95, 0.5 / speed, 0.0, Tween.TRANS_QUAD, Tween.EASE_OUT)
		await wait(0.66 / speed)
		c.flying = false
		layout_hand(p, 0.26 / speed)
		await wait(0.3 / speed)
		refresh()
		return
	var dur := (0.82 if p == 0 else 0.62) / speed
	if p == 0:
		# Lift off the library, sweep high across the table towards the viewer, then
		# drop into the fan: one big arc, flipping face-up on the way.
		c.fly(start + Vector3(0.6, 5.5, -1.0), cam_xf * Vector3(-0.5, 1.15, -4.0), end, s[1], s[2], dur, 0.1 / speed)
	else:
		c.fly(start + Vector3(-1.0 * side, 4.5, 1.2), end + cam_xf.basis * Vector3(2.2 * side, -1.8, -1.0), end, s[1], s[2], dur, 0.0)
	await wait(dur)
	c.flying = false
	layout_hand(p, 0.2 / speed)
	if p == 0:
		refresh()


## Raise the card over its slot, then drive it into the table.
func slam(c: Card, big: bool) -> void:
	var pos: Vector3 = c.home[0]
	var q: Quaternion = c.home[1]
	var s: float = c.home[2]
	# A face-down card gives nothing away, its element's colour included.
	var col: Color = Color(0.75, 0.78, 0.85) if c.hidden else DB.ELEM[c.data.elem]
	var rise := 0.42 if big else 0.24
	c.flying = true
	# Wind-up: the card rears back towards the viewer at the top of its rise, then
	# flattens out as it accelerates into the table.
	var wind := q * Quaternion(Vector3.RIGHT, 0.42 if big else 0.22)
	c.move(pos + Vector3(0, 3.4 if big else 1.5, 0.5), wind, s * (1.7 if big else 1.25), rise, Vector3(0, 0.8, 0), Tween.TRANS_CUBIC, Tween.EASE_OUT)
	await wait(rise + (0.28 if big else 0.03))
	c.move(pos, q, s, 0.11, Vector3.ZERO, Tween.TRANS_QUART if big else Tween.TRANS_QUAD, Tween.EASE_IN)
	await wait(0.11)
	c.flying = false
	sfx("slam" if big else "land", 0.0 if big else -5.0)
	c.punch(0.22 if big else 0.14)
	thump(pos, 3.2 if big else 1.0, c)
	if big:
		hitstop(0.09)
	fx.burst(pos, Color(0.9, 0.85, 0.75).lerp(col, 0.35), 46 if big else 20, 6.5 if big else 3.2, true, 0.8, 0.5 if big else 0.3)
	fx.shockwave(pos, col, 3.8 if big else 1.5, 0.75 if big else 0.5)
	if big:
		fx.shockwave(pos, Color.WHITE, 2.2, 0.45)
		fx.light(pos, col, 9.0, 0.9)
		fx.flash(pos + Vector3(0, 0.4, 0), col.lerp(Color.WHITE, 0.4), 5.0, 0.4)
		fx.burst(pos + Vector3(0, 0.2, 0), col, 40, 7.0, false, 0.9, 0.22, Vector3(0, -5, 0))
		c.flash(Color.WHITE, 0.5)
		shake(0.95)
	else:
		shake(0.3)
	await wait(0.28 if big else 0.12)


## Play a card from hand. Cards that go onto a creature (Energy, evolutions, aimed
## tactics) use `target` if it is legal, otherwise ask for one; cancelling returns
## the card to the hand.
func play_card(p: int, c: Card, target: Card = null) -> void:
	# The opponent's set-up plays of an online game happen while this player is busy
	# with their own, and must not lock their input.
	var hold := 0 if (online and setup and p == 1) else 1
	busy += hold
	var pl: Dictionary = P[p]
	if online and p == 0:
		net.send(["play", c.net_id, target.net_id if target != null else ""])
	c.set_glow(Color.WHITE, 0.0)
	if needs_target(c):
		var opts := targets_for(p, c)
		if not opts.has(target):
			target = null
			if opts.size() == 1:
				target = opts[0]
			elif opts.size() > 1:
				if human(p):
					if p == 0:
						var st := stack_slot()
						c.set_orb(false)
						c.flying = true
						c.vel = c.vel.limit_length(10.0)
						c.settle(st[0], st[1], st[2], 0.3, 0.62)
					target = await pick_target(c, opts)
					c.flying = false
				else:
					target = ai_target(p, c, opts)
		if target == null or over:
			layout_hand(p, 0.25)
			busy -= hold
			refresh()
			return
	pl.hand.erase(c)
	layout_hand(p, 0.3)
	refresh()
	match c.data.type:
		"energy":
			var free := free_energy(p, c, target)
			var was: bool = pl.energy_played
			await attach_energy(p, c, target)
			if free:
				pl.energy_played = was
		"unit":
			if c.data.stage == 0:
				await place_basic(p, c)
			else:
				await evolve(p, c, target)
		"tactic":
			await run_tactic(p, c, target)
		"gear":
			await attach_gear(p, c, target)
		"field":
			await play_field(p, c)
	busy -= hold
	refresh()


## Let the human pick one of `opts` with the targeting arrow. Returns null if cancelled.
## In an online game the pick is the opponent's when it is theirs to make, and a pick
## made here is passed on to them unless `share` is false.
func pick_target(src: Card, opts: Array, share := true) -> Card:
	if online and asking == 1:
		var k := int((await _net_take("t"))[1])
		return opts[k] if k >= 0 and k < opts.size() else null
	var t: Variant = null
	if online and bot:
		t = opts[randi() % opts.size()] if not opts.is_empty() else null
	else:
		var prev := phase
		phase = "target"
		target_src = src
		target_opts = opts
		hud.set_hint(tr("Choose a creature for %s   ·   right-click to cancel") % src.data.name)
		refresh()
		t = await target_chosen
		phase = prev
		target_src = null
		target_opts = []
		fx.arrow_hide()
		hud.set_hint("")
		refresh()
	if online and share:
		net.send(["t", opts.find(t)])
	return t as Card


func place_basic(p: int, c: Card) -> void:
	var pl: Dictionary = P[p]
	if pl.active == null:
		pl.active = c
		c.zone = "active"
	else:
		pl.bench.append(c)
		c.zone = "bench"
	c.fresh = true
	# During set-up the opponent's creatures go down unseen; do_setup turns them over.
	if setup and p == 1:
		c.hidden = true
		c.set_labels(false)
	update_status(c)
	note(tr("P%d plays %s") % [p, c.data.name], c)
	layout_field(p, 0.3, c)
	await slam(c, false)
	await on_enter(p, c)


## `c` takes the place of `t`, keeping its damage, Energy, Gear and earlier stages.
## Evolving removes every Special Condition.
func evolve(p: int, c: Card, t: Card) -> void:
	var pl: Dictionary = P[p]
	var col: Color = DB.ELEM[c.data.elem]
	if pl.active == t:
		pl.active = c
		c.zone = "active"
	else:
		pl.bench[pl.bench.find(t)] = c
		c.zone = "bench"
	c.under = t.under.duplicate()
	c.under.append(t)
	c.attached = t.attached
	c.tool = t.tool
	c.shield = t.shield
	var taken: int = t.max_hp - t.hp
	t.attached = []
	t.under = []
	_reset_unit(t)
	for e: Card in c.attached:
		e.host = c
	if c.tool != null:
		c.tool.host = c
		Effects.of("passive", c.tool.data.op).equipped(self, c, int(c.tool.data.n), false)
	for u: Card in c.under:
		u.host = c
		u.zone = "under"
		u.set_labels(false)
		u.set_glow(Color.WHITE, 0.0)
	note(tr("P%d ascends %s into %s") % [p, t.data.name, c.data.name], c)
	c.hp = c.max_hp - taken
	c.refresh_stats()
	# The conditions were on the card beneath, which has just been reset; clear the new
	# card too rather than trust that it came into play clean.
	cure(c)
	c.fresh = true
	var big: bool = c.data.stage >= 2
	sfx("cast", -4.0)
	t.flash(Color.WHITE, 0.7)
	fx.shockwave(t.position, col, 1.8, 0.55)
	fx.burst(t.position + Vector3(0, 0.15, 0), col.lerp(Color.WHITE, 0.4), 34, 2.6, false, 0.9, 0.18, Vector3(0, 4.5, 0))
	fx.light(t.position, col, 5.0, 0.7)
	layout_field(p, 0.3, c)
	await slam(c, big)
	c.flash(col.lerp(Color.WHITE, 0.5), 0.5)
	await on_enter(p, c)


## Abilities that trigger when the card comes into play from the hand.
func on_enter(p: int, c: Card) -> void:
	var ab := ability_of(c, "enter")
	if ab.is_empty() or setup or over:
		return
	var col: Color = DB.ELEM[c.data.elem]
	note("%s: %s" % [c.data.name, ab.name], c)
	fx.number(c.position + Vector3(0, 0.9, 0), ab.name, col.lightened(0.45))
	await wait(0.5)
	if ab.get("flip", false) and not await flip(c):
		fx.number(c.position + Vector3(0, 0.6, 0), tr("No effect"), Color(0.8, 0.8, 0.85))
		await wait(0.4)
		return
	await Effects.of("ability", ab.op).use(self, c, ab, null)


## Attach a Gear card to creature `t`.
func attach_gear(p: int, c: Card, t: Card) -> void:
	var col: Color = DB.ELEM[c.data.elem]
	t.tool = c
	c.zone = "attached"
	c.host = t
	Effects.of("passive", c.data.op).equipped(self, t, int(c.data.n), true)
	note(tr("P%d binds %s to %s") % [p, c.data.name, t.data.name], t, c)
	var ts: float = t.home[2]
	c.flying = true
	c.move(t.position + Vector3(-0.5 * ts, 1.3, 0.2), Card.FLAT_UP, ts * 0.85, 0.3, Vector3(0, 0.8, 0), Tween.TRANS_CUBIC, Tween.EASE_OUT)
	await wait(0.36)
	c.flying = false
	layout_field(p, 0.2)
	await wait(0.13)
	sfx("tap", -4.0)
	t.flash(col, 0.5)
	t.punch(0.12)
	fx.shockwave(t.position, col, 1.4, 0.5)
	await wait(0.28)


## Put a Field card into play, discarding the one already there.
func play_field(p: int, c: Card) -> void:
	var col: Color = DB.ELEM[c.data.elem]
	if field != null:
		to_grave(field)
	field = c
	c.zone = "field"
	note(tr("P%d plays the Domain %s") % [p, c.data.name], c)
	sfx("cast", -5.0)
	c.flying = true
	c.move(FIELD_POS, Card.FLAT_UP, FIELD_S, 0.5, Vector3(0, 2.2, 0), Tween.TRANS_CUBIC, Tween.EASE_IN_OUT)
	await wait(0.55)
	c.flying = false
	c.home = [FIELD_POS, Card.FLAT_UP, FIELD_S]
	sfx("land", -4.0)
	fx.shockwave(FIELD_POS, col, 3.2, 0.7)
	fx.light(FIELD_POS, col, 6.0, 0.8)
	shake(0.25)
	hud.banner(c.data.name, col.lightened(0.35), 0.5)
	await wait(0.6)


func attach_energy(p: int, c: Card, t: Card) -> void:
	var col: Color = DB.ELEM[c.data.elem]
	P[p].energy_played = true
	t.attached.append(c)
	c.zone = "attached"
	c.host = t
	var ts: float = t.home[2]
	c.flying = true
	if c.is_orb():
		# A dragged Energy arrives as its orb: it glides to the middle of the creature
		# and sinks in, and waves of its colour roll out across the card. The Energy
		# card itself then slides out from underneath into its usual place.
		note(tr("P%d binds %s to %s") % [p, c.data.name, t.data.name], t, c)
		# One unbroken dive that starts the instant the card is let go; the wave
		# breaks out as the orb reaches the card rather than after it has gone.
		c.move(t.position + Vector3(0, 0.06, 0), Card.FLAT_UP, 0.03, 0.2, Vector3.ZERO, Tween.TRANS_QUAD, Tween.EASE_OUT)
		await wait(0.11)
		sfx("cast", -5.0, 1.35)
		sfx("tap", -6.0)
		t.wave(col)
		t.punch(0.1)
		fx.burst(t.position + Vector3(0, 0.15, 0), col, 14, 1.8, false, 0.6, 0.12, Vector3(0, 2.5, 0))
		await wait(0.4)
		c.set_orb(false, true)
		c.flying = false
		layout_field(p, 0.3)
		await wait(0.3)
		return
	c.move(t.position + Vector3(0.5 * ts, 1.3, 0.2), Card.FLAT_UP, ts * 0.85, 0.3, Vector3(0, 0.8, 0), Tween.TRANS_CUBIC, Tween.EASE_OUT)
	await wait(0.36)
	c.flying = false
	layout_field(p, 0.2)
	await wait(0.13)
	sfx("tap", -4.0)
	t.flash(col, 0.5)
	t.punch(0.12)
	fx.shockwave(t.position, col, 1.4, 0.5)
	fx.burst(t.position + Vector3(0, 0.15, 0), col, 18, 2.4, false, 0.7, 0.16, Vector3(0, 3, 0))
	await wait(0.28)


func run_tactic(p: int, c: Card, target: Card) -> void:
	var col: Color = DB.ELEM[c.data.elem]
	var pl: Dictionary = P[p]
	c.zone = "stack"
	if c.data.kind == "divine" and c.data.fx != "token_summon":
		pl.divine_played = true
	note(tr("P%d plays %s on %s") % [p, c.data.name, target.data.name] if target != null else tr("P%d plays %s") % [p, c.data.name], c, target)
	var st := stack_slot()
	sfx("cast", -5.0)
	if p == 0:
		# Released from the hand: keep the throw's momentum and swing onto the stack.
		c.vel = c.vel.limit_length(10.0)
		c.settle(st[0], st[1], st[2], 0.3, 0.62)
	else:
		c.move(st[0], st[1], st[2], 0.4, cam_xf.basis * Vector3(0, 0.7, 1.2), Tween.TRANS_BACK, Tween.EASE_OUT)
	await wait(0.45)
	c.set_glow(col, 1.0)
	await wait(0.4)
	c.punch(0.1)
	c.flash(col.lerp(Color.WHITE, 0.5), 0.4)
	await pay_cost(p, c, target)
	var ok := true
	if c.data.get("flip", false):
		ok = await flip(c)
	if ok:
		await Effects.of("tactic", c.data.fx).run(self, p, c, target)
	else:
		fx.number(c.position + Vector3(0, 0.4, 0), tr("No effect"), Color(0.8, 0.8, 0.85))
	await wait(0.3)
	c.set_glow(col, 0.0)
	# A card that was played as a creature has left the stack and stays in play.
	if c.zone == "stack":
		to_grave(c)
	await wait(0.5)
	await check_ko()


## One browser tile for card data `d`.
func _tile(d: Dictionary, on := true, tag := "") -> Dictionary:
	return {"tex": faces[d.name], "on": on, "tag": tag}


## Show the human a window of cards and wait until one is picked. Returns its index.
func choose_card(title: String, items: Array) -> int:
	var picks := await choose_cards(title, items, 1)
	return picks[0] if not picks.is_empty() else 0


## Show the human a window of cards and wait until `need` of them are picked and
## confirmed (never more than can be picked). Returns their indices in the order picked.
func choose_cards(title: String, items: Array, need: int, least := -1) -> Array:
	var open: Array = range(items.size()).filter(func(i: int) -> bool: return items[i].get("on", true))
	need = mini(need, open.size())
	var picks: Array = []
	if need <= 0:
		return picks
	if online and asking == 1:
		# An "up to" pick comes padded with -1 for the cards not taken.
		for k in need:
			var got := int((await _net_take("c"))[1])
			if got >= 0:
				picks.append(got)
		return picks
	if online and bot:
		open.shuffle()
		picks = open.slice(0, need)
		for i: int in picks:
			net.send(["c", i])
		return picks
	var prev := phase
	phase = "choose"
	close_menu()
	hud.show_cards(title, items, true, need, least)
	refresh()
	picks = await cards_chosen
	hud.hide_cards()
	phase = prev
	refresh()
	if online:
		for i: int in picks:
			net.send(["c", i])
		for k in need - picks.size():
			net.send(["c", -1])
	return picks


## Show the human a short list of named options and wait until one is picked. Returns
## its index.
func choose_option(title: String, labels: Array) -> int:
	if online and asking == 1:
		return clampi(int((await _net_take("c"))[1]), 0, labels.size() - 1)
	if online and bot:
		var b := randi() % labels.size()
		net.send(["c", b])
		return b
	var prev := phase
	phase = "choose"
	close_menu()
	var items: Array = []
	for i in labels.size():
		items.append({"id": "opt:%d" % i, "text": String(labels[i]), "on": true})
	var vs := get_viewport().get_visible_rect().size
	hud.show_menu(title, items, Vector2(vs.x * 0.5 - 140.0, vs.y * 0.36), true)
	refresh()
	var i: int = await choice_made
	hud.hide_menu()
	phase = prev
	refresh()
	i = clampi(i, 0, labels.size() - 1)
	if online:
		net.send(["c", i])
	return i


## Whether player `p`'s choices are made by a person rather than the AI. Ask this
## right before opening a choice window for them: in an online game both players are
## people, and the window that follows is then answered by whoever `p` is.
func human(p: int) -> bool:
	if online:
		asking = p
		return true
	return not auto and p == 0


## Whether player `p` is the person at this screen.
func mine(p: int) -> bool:
	return not auto and p == 0


## The two players in seat order. Both games of an online match walk them alike.
func seats() -> Array:
	return [seat, 1 - seat]


## Every creature in play, in seat order.
func everyone() -> Array:
	return creatures(seat) + creatures(1 - seat)


## Shuffle `a` with the rules' dice.
func mix(a: Array) -> void:
	for i in range(a.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var held: Variant = a[i]
		a[i] = a[j]
		a[j] = held


## One of `a` at random, by the rules' dice.
func any_of(a: Array) -> Variant:
	return a[rng.randi_range(0, a.size() - 1)]


## Show the cards in `datas` to the person at this screen for a few seconds; a click
## on the window's Close button ends it sooner. Nothing is shown in a game without one.
func reveal(title: String, datas: Array) -> void:
	if auto or datas.is_empty():
		return
	hud.show_cards(title, datas.map(func(d: Dictionary) -> Dictionary: return _tile(d)), false)
	var timer := get_tree().create_timer(2.5 + 0.5 * datas.size())
	while timer.time_left > 0.0 and hud.viewing():
		await get_tree().process_frame
	if hud.viewing():
		hud.hide_cards()


## Fly `cards` to the middle of the screen and hold them up face up side by side, where
## both players see them. The cards are left hanging: the caller sends them on.
func show_cards(cards: Array, hold := 1.2) -> void:
	var n := cards.size()
	if n == 0:
		return
	# A long row is spaced tighter and its cards shrink so that it stays on screen.
	var sp := minf(1.1, 5.6 / float(n))
	var s := 0.8 * minf(1.0, sp / 1.1)
	sfx("draw", -4.0, 0.85)
	for i in n:
		var c: Card = cards[i]
		printed(c)
		c.flying = true
		c.set_glow(Color.WHITE, 0.0)
		var x := (float(i) - float(n - 1) * 0.5) * sp
		c.move(cam_xf * Vector3(x, 0.25, -5.0 + 0.01 * i), cam_q, s, 0.45, cam_xf.basis * Vector3(0, 0.5, 0.8), Tween.TRANS_CUBIC, Tween.EASE_OUT)
		if i < n - 1:
			await wait(0.07)
	await wait(0.45 + hold + minf(0.15 * (n - 1), 1.2))


## Hold `cards` up for both players, then let them drop into player `p`'s hand. Each
## card must already be out of its old zone, lying where it starts from.
func reveal_to_hand(p: int, cards: Array) -> void:
	if cards.is_empty():
		return
	await show_cards(cards)
	for c: Card in cards:
		c.zone = "hand"
		P[p].hand.append(c)
		c.flying = false
	sfx("draw", -6.0, 1.0)
	layout_hand(p, 0.32)
	await wait(0.45)
	refresh()


## Take the card at `at` out of player `p`'s deck, lying face down on top of the pile.
func take_from_deck(p: int, at: int) -> Card:
	var deck: Array = P[p].deck
	var d: Dictionary = deck[at]
	deck.remove_at(at)
	var c := make_card(d, p)
	c.snap(deck_top(p), Card.FLAT_DOWN, PILE_S)
	update_deck(p)
	return c


## Look through the whole deck, take one card of kind `what` into the hand, shuffle.
## The card is held up for both players on its way to the hand. `shuffle` false leaves
## out the shuffle animation, for a deck that was just seen shuffling.
func search_deck(p: int, what: String, shuffle := true) -> Dictionary:
	var pl: Dictionary = P[p]
	var deck: Array = pl.deck
	var pick := -1
	if human(p):
		# Shown in the deck's own order, top card first (the top is the end of the array).
		# The deck is shuffled afterwards, so the order seen here tells nothing later.
		var order: Array = range(deck.size())
		order.reverse()
		var items: Array = []
		for i: int in order:
			items.append(_tile(deck[i], DB.matches(deck[i], what)))
		var k: int = await choose_card(tr("Your deck  ·  choose %s") % tr(WHAT_NAME[what]), items)
		pick = order[k]
	else:
		pick = ai_search(p, what)
	if pick < 0:
		return {}
	var c := take_from_deck(p, pick)
	var d: Dictionary = c.data
	mix(deck)
	note(tr("P%d searches the deck for %s") % [p, d.name], d)
	await reveal_to_hand(p, [c])
	if shuffle:
		await shuffle_anim(p)
	return d


## Take up to `n` cards of kind `what` from the discard pile into the hand: a person
## asked for more than one may take fewer, or none.
func recover(p: int, what: String, n: int) -> void:
	# A person picks all of them in one window.
	var picked: Array = []
	var person := human(p)
	if person:
		var all := grave_cards(p, what)
		var take := mini(n, all.size())
		if take > 0:
			var title := tr("Your Ashes  ·  choose %s") % tr(WHAT_NAME[what])
			if n > 1:
				title += "  " + tr("(up to %d cards)") % take
			for i: int in await choose_cards(title, all.map(func(x: Card) -> Dictionary: return _tile(x.data)), take, 0 if n > 1 else -1):
				picked.append(all[clampi(i, 0, all.size() - 1)])
	var got: Array = []
	for k in n:
		var opts := grave_cards(p, what)
		if opts.is_empty():
			break
		var c: Card = opts[-1]
		if person:
			if k >= picked.size():
				break
			c = picked[k]
		elif what == "unit":
			for x: Card in opts:
				if int(x.data.hp) > int(c.data.hp):
					c = x
		note(tr("P%d recovers %s from the Ashes") % [p, c.data.name], c)
		P[p].grave.erase(c)
		got.append(c)
	restack_grave(p)
	# Held up for both players together, then into the hand.
	await reveal_to_hand(p, got)


## Close up the gaps in a discard pile after a card left it.
func restack_grave(p: int) -> void:
	var g: Array = P[p].grave
	for i in g.size():
		var c: Card = g[i]
		var base: Vector3 = GRAVE_POS[p]
		c.settle(base + Vector3(0, i * CARD_STEP + 0.02, 0), Card.FLAT_UP, PILE_S, 0.2)


## Move an Energy card from its owner's discard pile onto creature `t`.
func attach_from_grave(e: Card, t: Card) -> void:
	var p := e.owner_id
	var col: Color = DB.ELEM[e.data.elem]
	P[p].grave.erase(e)
	restack_grave(p)
	t.attached.append(e)
	e.zone = "attached"
	e.host = t
	note(tr("%s is bound to %s from the Ashes") % [e.data.name, t.data.name], t, e)
	var ts: float = t.home[2]
	e.flying = true
	e.move(t.position + Vector3(0.5 * ts, 1.3, 0.2), Card.FLAT_UP, ts * 0.85, 0.4, Vector3(0, 1.4, 0), Tween.TRANS_CUBIC, Tween.EASE_IN_OUT)
	await wait(0.45)
	e.flying = false
	layout_field(t.owner_id, 0.2)
	sfx("tap", -4.0)
	t.flash(col, 0.5)
	t.punch(0.12)
	fx.shockwave(t.position, col, 1.4, 0.5)
	await wait(0.3)
	refresh()


## Open a window showing every card in a discard pile, newest first.
func view_pile(p: int) -> void:
	var items: Array = []
	var g: Array = P[p].grave
	for i in range(g.size() - 1, -1, -1):
		items.append(_tile(g[i].data))
	hud.show_cards((tr("Your Ashes  ·  %d cards") if p == 0 else tr("Opponent's Ashes  ·  %d cards")) % g.size(), items, false)


## Open a window showing a creature with everything attached to it: its earlier
## stages, Gear and Energy.
func view_creature(c: Card) -> void:
	var where := tr("Vanguard") if c.zone == "active" else tr("Reserve")
	var st := status_text(c)
	var items: Array = [_tile(c.data, true, tr("%s  ·  HP %d  ·  %d damage") % [where, c.max_hp, c.max_hp - c.hp])]
	items[0].note = st
	for i in range(c.under.size() - 1, -1, -1):
		items.append(_tile(c.under[i].data, true, tr("Ascended from")))
	if c.tool != null:
		items.append(_tile(c.tool.data, true, tr("Relic")))
	for e: Card in c.attached:
		items.append(_tile(e.data, true, tr("Crystal")))
	var title := tr("%s  ·  %d Aether") % [c.data.name, energy_pool(c).size()]
	if st != "":
		title += "  ·  " + st
	hud.show_cards(title, items, false)


## Discard a card onto its owner's pile.
func to_grave(c: Card) -> void:
	var p := c.owner_id
	var gp := grave_top(p)
	P[p].grave.append(c)
	c.zone = "grave"
	c.host = null
	c.flying = false
	c.armed = false
	c.set_glow(Color.WHITE, 0.0)
	if c.data.type == "unit":
		_reset_unit(c)
		c.set_labels(true)
	printed(c)
	if field == c:
		field = null
	c.move(gp, Card.FLAT_UP, PILE_S, 0.5, Vector3(0, 1.5, 0), Tween.TRANS_CUBIC, Tween.EASE_IN_OUT)


## Give a card that an effect turned into another one (a copy, a changed element, a
## tactic played as a creature) its own printed data and picture back.
func printed(c: Card) -> void:
	if c.data.has("was"):
		var d := DB.by_name(c.data.was)
		c.become(d, faces[d.name])
		# The card has left play: a creature goes back to its own printed HP, not the
		# HP of whatever it had turned into.
		if d.type == "unit":
			c.max_hp = int(d.hp)
			c.hp = c.max_hp
			c.refresh_stats()


## What creature `c` shows on its face now, when an effect has changed what is printed
## on it: its type, Weakness, Resistance, or the damage of an attack it has charged up.
func _shown(c: Card) -> Dictionary:
	var d: Dictionary = c.data.duplicate()
	d.weak = weak_of(c)
	d.resist = resist_of(c)
	if c.marks.has("focus") and c.marks.focus.get("name", "") != "":
		var atks: Array = []
		for atk: Dictionary in d.get("attacks", []):
			if atk.name == c.marks.focus.name:
				atk = atk.duplicate()
				atk.dmg = int(atk.dmg) * int(c.marks.focus.n)
			atks.append(atk)
		d.attacks = atks
	return d


## Redraw the face of a creature in play after an effect changed what it shows (or
## changed it back). The new face is drawn over the next frames and then swapped in.
func reface(c: Card) -> void:
	if c == null or c.data.type != "unit" or c.data.get("token", false):
		return
	var d := _shown(c)
	var key := JSON.stringify([d.name, d.elem, d.weak, d.resist, d.get("attacks", []).map(func(k: Dictionary) -> int: return int(k.dmg))])
	var plain: Dictionary = DB.by_name(d.name)
	if not alt_faces.has(key):
		if not plain.is_empty() and key == JSON.stringify([plain.name, plain.elem, DB.weak_of(plain), DB.resist_of(plain), plain.get("attacks", []).map(func(k: Dictionary) -> int: return int(k.dmg))]):
			alt_faces[key] = faces[d.name]
		else:
			var vp := CardFace.build(d)
			add_child(vp)
			await get_tree().process_frame
			await get_tree().process_frame
			await RenderingServer.frame_post_draw
			if not alt_faces.has(key):
				alt_faces[key] = _bake(vp)
			vp.queue_free()
	# Only if it is still in play and still looks like that.
	if is_instance_valid(c) and (c.zone == "active" or c.zone == "bench") and c.data.name == d.name and _shown(c).hash() == d.hash():
		c.set_face(alt_faces[key])


## Return a creature card to its printed state when it leaves play.
func _reset_unit(c: Card) -> void:
	c.max_hp = int(c.data.hp)
	c.hp = c.max_hp
	c.poison = false
	c.burn = false
	c.cond = ""
	c.shield = false
	c.marks = {}
	c.poison_n = 10
	c.weak_as = ""
	c.resist_as = ""
	c.last_hit = 0
	c.last_fx = []
	c.locked = []
	c.tool = null
	c.fresh = false
	c.armed = false
	c.ability_used = false
	if faces.has(c.data.name):
		c.set_face(faces[c.data.name])
	c.refresh_stats()
	update_status(c)


func deal(c: Card, n: int, big := false) -> void:
	if n <= 0:
		return
	c.hp -= n
	_log_hurt(c)
	c.refresh_stats()
	c.flash(COL_HURT, 0.45)
	c.hit_shake(0.13 if big else 0.09)
	fx.number(c.position + Vector3(0, 0.7, 0), "-%d" % n, Color(1.0, 0.35, 0.3), big)


## Flip a coin for card `at`. Returns true for heads.
func flip(at: Card) -> bool:
	return (await flips(1, at))[0]


## Flip `n` coins for card `at`, all at the same time, in the coin toss window. Returns
## true for each heads, in order. `tags` may name what each coin is flipped for.
func flips(n: int, at: Card = null, tags: Array = []) -> Array:
	var res: Array = []
	for i in n:
		res.append(rng.randf() < 0.5)
	if n <= 0:
		return res
	if _coin_tex.is_empty():
		_coin_tex = [_load_image_tex("res://art/coin/heads"), _load_image_tex("res://art/coin/tails")]
	sfx("tap", -5.0, 1.6)
	await hud.coin_toss(res, _coin_tex[0], _coin_tex[1], at.data.name if at != null else "", tags)
	sfx("land", -6.0, 1.7 if res.has(true) else 1.2)
	for heads: bool in res:
		note(tr("coin flip: %s") % (tr("heads") if heads else tr("tails")), "#heads" if heads else "#tails")
	# Long enough for the result to be read and the window to have gone before
	# anything else happens.
	await wait(1.4)
	return res


## Give the Active creature `c` a Special Condition. Asleep, Paralyzed and Confused
## replace one another; Poisoned and Burned stack with everything.
## `n` is the damage Poison does between turns.
func afflict(c: Card, s: String, n := 10) -> void:
	if c == null or c.hp <= 0 or c.zone != "active":
		return
	if c.marks.has("veil") or c.data.get("token", false) or not ask("can_afflict", {"c": c, "s": s, "ok": true}).ok:
		fx.number(c.position + Vector3(0, 0.6, 0), tr("Immune"), Color(0.8, 0.9, 1.0))
		return
	match s:
		"poison":
			c.poison = true
			c.poison_n = maxi(n, 10)
		"burn":
			c.burn = true
		_:
			c.cond = s
	note(tr("%s is now %s") % [c.data.name, tr(DB.STATUS_NAME[s])], c)
	var col: Color = DB.STATUS_COL[s]
	c.flash(col, 0.6)
	sfx("tap", -6.0, 0.7)
	fx.number(c.position + Vector3(0, 0.45, 0), tr(DB.STATUS_NAME[s]), col)
	fx.burst(c.position + Vector3(0, 0.15, 0), col, 20, 3.0, true, 0.6, 0.16)
	fx.shockwave(c.position, col, 1.2, 0.45)
	update_status(c)


## Remove every Special Condition.
func cure(c: Card) -> void:
	c.poison = false
	c.poison_n = 10
	c.burn = false
	c.cond = ""
	update_status(c)


## Heal up to `n` damage. Returns how much was healed.
func heal(c: Card, n: int) -> int:
	if c == null or c.hp <= 0:
		return 0
	var before := c.hp
	c.hp = mini(c.hp + n, c.max_hp)
	c.refresh_stats()
	var got := c.hp - before
	if got > 0:
		var col := Color(0.5, 1.0, 0.6)
		c.flash(col, 0.5)
		fx.number(c.position + Vector3(0, 0.6, 0), "+%d" % got, col)
	return got


## Whether a passive ability protects player `p`'s Bench from damage.
func guarded(p: int) -> bool:
	return ask("guards_bench", {"p": p, "ok": false}).ok


## Damage to a Benched creature: no Weakness or Resistance applies.
func bench_hit(u: Card, n: int) -> void:
	if guarded(u.owner_id):
		fx.number(u.position + Vector3(0, 0.6, 0), tr("Guarded"), Color(0.8, 0.9, 1.0))
		return
	fx.impact(u.position, Color(1.0, 0.6, 0.4), 0.7)
	deal(u, n)


## Discard `n` Energy cards from a creature, those of `elem` first.
## Discard `n` Energy from creature `c` (of element `elem` where it has some). Player
## `by` is the one doing it: the human picks which cards in a window whenever there is
## a real choice, the AI takes them from the top.
func discard_energy(c: Card, n: int, elem: String, by: int) -> void:
	var done := 0
	while done < n and not c.attached.is_empty():
		var pool: Array = c.attached.filter(func(x: Card) -> bool: return x.data.elem == elem)
		if pool.is_empty():
			pool = c.attached.duplicate()
		var gone: Array = [pool[-1]]
		var names := {}
		for x: Card in pool:
			names[x.data.name] = true
		var left := n - done
		if pool.size() > left and names.size() > 1 and human(by):
			# Everything still owed is picked in one window.
			var items: Array = []
			for x: Card in pool:
				items.append(_tile(x.data))
			var title := tr("%s  ·  choose a crystal to discard") % c.data.name if left == 1 else tr("%s  ·  choose %d crystals to discard") % [c.data.name, left]
			var ks := await choose_cards(title, items, left)
			if not ks.is_empty():
				gone = []
				for k: int in ks:
					gone.append(pool[clampi(k, 0, pool.size() - 1)])
		for e: Card in gone:
			if not c.attached.has(e):
				continue
			c.attached.erase(e)
			note(tr("%s is discarded from %s") % [e.data.name, c.data.name], c, e)
			to_grave(e)
			sfx("tap", -8.0, 0.9)
		done += gone.size()
	layout_field(c.owner_id, 0.25)


# ─────────────────────────────────────────────── shared effect machinery ──

## What a creature's short-lived marks are called on the table: shown as
## tr(MARK_NAME[m]).
const MARK_NAME := {
	"brace":
		"Braced", #i18n
	"harden":
		"Hardened", #i18n
	"veil":
		"Untouchable", #i18n
	"weaken":
		"Weakened", #i18n
	"blind":
		"Blinded", #i18n
	"disarm":
		"Cannot attack", #i18n
	"seal":
		"Attack locked", #i18n
	"root":
		"Cannot withdraw", #i18n
	"bond":
		"Bond", #i18n
	"charge":
		"Empowered", #i18n
	"spent":
		"Recovering", #i18n
	"halve":
		"Half damage", #i18n
	"attune":
		"Attuned", #i18n
	"focus":
		"Focused", #i18n
	"spur":
		"Bonus damage", #i18n
}


## The look each mark has on the card (Card.AURAS, shaders/aura.gdshader). Marks that do
## much the same share one.
const MARK_LOOK := {
	"brace": "armour", "harden": "armour", "halve": "armour", "veil": "veil",
	"charge": "power", "focus": "power", "weaken": "weaken", "blind": "blind",
	"disarm": "disarm", "seal": "seal", "spent": "spent", "root": "root",
	"bond": "bond", "attune": "attune", "spur": "power",
}


## Put a short-lived mark on a creature. It lasts until the end of player `ends`'s turn
## (by default the opponent of whoever's turn it is, i.e. through their next turn);
## with `skip` it first survives that many of those turn ends. Marks go when the
## creature leaves the Active spot. What each one does:
##   brace n     attacks do n less damage to it          harden n  damage of n or less is prevented
##   veil        no damage or effects of attacks reach it
##   weaken n    its attacks do n less damage            charge n  its attacks do n more
##   blind       it must flip a coin to attack           disarm    it cannot attack
##   seal i      it cannot use attack number i           spent i   the same, put on itself
##   root        it cannot retreat                       bond      if an attack knocks it out, the attacker goes too
##   halve       attacks do half damage to it            attune    its Energy all counts as one element
##   focus n     one named attack of its does n times its base damage
##   spur n      its attacks do n more, added after Weakness and Resistance
func mark(c: Card, mname: String, n := 1, ends := -1, skip := 0) -> void:
	if c == null or c.hp <= 0:
		return
	c.marks[mname] = {"n": n, "ends": (1 - turn_p) if ends < 0 else ends, "skip": skip}
	update_status(c)


## The number a mark carries, or 0 if the creature does not have it.
func marked(c: Card, mname: String) -> int:
	if c == null or not c.marks.has(mname):
		return 0
	return int(c.marks[mname].n)


func _expire_marks(p: int) -> void:
	for u: Card in creatures(p):
		u.last_hit = 0
		u.last_fx = []
	for q: int in seats():
		for u: Card in creatures(q):
			var gone := false
			for m: String in u.marks.keys():
				var k: Dictionary = u.marks[m]
				if int(k.ends) != p:
					continue
				if int(k.skip) > 0:
					k.skip = int(k.skip) - 1
				else:
					u.marks.erase(m)
					gone = true
			if gone:
				update_status(u)
				reface(u)


func weak_of(c: Card) -> String:
	return c.weak_as if c.weak_as != "" else DB.weak_of(c.data)


func resist_of(c: Card) -> String:
	return c.resist_as if c.resist_as != "" else DB.resist_of(c.data)


## Whether another creature's ability is switching this creature's ability off.
func silenced(c: Card) -> bool:
	for p in 2:
		for u: Card in creatures(p):
			if u != c and u.cond == "" and u.data.get("ability", {}).get("op", "") == "silence":
				return true
	return false


## The hand card the AI can best do without.
func _ai_spare(p: int, opts: Array) -> Card:
	var names: Array = creatures(p).map(func(u: Card) -> String: return DB.species(u.data.name))
	var energy: int = P[p].hand.filter(func(h: Card) -> bool: return h.data.type == "energy").size()
	var worth := func(h: Card) -> int:
		match h.data.type:
			"unit":
				if h.data.stage == 0:
					return 3
				return 5 if names.has(DB.species(h.data.evolves)) else 1
			"energy":
				return 2 if energy > 2 else 4
			"tactic":
				return 3
		return 2
	var best: Card = opts[0]
	for h: Card in opts:
		if worth.call(h) < worth.call(best):
			best = h
	return best


## Have player `p` choose up to `n` cards of kind `what` from their hand.
func pick_hand(p: int, n: int, title: String, what := "any") -> Array:
	var out: Array = []
	# A person picks all of them in one window.
	if human(p):
		var all: Array = P[p].hand.filter(func(h: Card) -> bool: return DB.matches(h.data, what))
		var take := mini(n, all.size())
		if take > 0:
			var label := title if take == 1 else tr("%s  (%d cards)") % [title, take]
			for i: int in await choose_cards(label, all.map(func(h: Card) -> Dictionary: return _tile(h.data)), take):
				if i >= 0 and i < all.size() and not out.has(all[i]):
					out.append(all[i])
		return out
	for k in n:
		var opts: Array = P[p].hand.filter(func(h: Card) -> bool: return not out.has(h) and DB.matches(h.data, what))
		if opts.is_empty():
			break
		out.append(_ai_spare(p, opts))
	return out


func discard_from_hand(p: int, cards: Array) -> void:
	for c: Card in cards:
		P[p].hand.erase(c)
		note(tr("P%d discards %s") % [p, c.data.name], c)
		to_grave(c)
		sfx("tap", -8.0, 0.9)
		await wait(0.12)
	layout_hand(p, 0.25)
	await wait(0.3)


## Shuffle cards (from the hand or anywhere else) into their owner's deck. With `show`
## they are first held up in the middle of the screen for both players.
func return_to_deck(p: int, cards: Array, shuffle := true, show := true) -> void:
	var pl: Dictionary = P[p]
	if show and not cards.is_empty():
		for c: Card in cards:
			pl.hand.erase(c)
			pl.grave.erase(c)
		layout_hand(p, 0.25)
		restack_grave(p)
		await show_cards(cards)
	for c: Card in cards:
		pl.hand.erase(c)
		pl.grave.erase(c)
		printed(c)
		pl.deck.append(c.data)
		c.zone = "deck"
		c.set_glow(Color.WHITE, 0.0)
		c.flying = true
		c.move(deck_top(p), Card.FLAT_DOWN, PILE_S, 0.35, Vector3(0, 1.5, 0), Tween.TRANS_CUBIC, Tween.EASE_IN_OUT)
		get_tree().create_timer(0.4).timeout.connect(c.queue_free)
		await wait(0.08)
	await wait(0.45)
	update_deck(p)
	layout_hand(p, 0.25)
	restack_grave(p)
	if shuffle:
		mix(pl.deck)
		await shuffle_anim(p)


## A tactic's extra `cost`: {"discard": n} other cards from the hand, {"return": n,
## "what": kind} hand cards shuffled into the deck, {"energy": n} Energy discarded from
## one of the player's creatures.
func can_pay_cost(p: int, c: Card) -> bool:
	var cost: Dictionary = c.data.get("cost", {})
	if cost.is_empty():
		return true
	var others: Array = P[p].hand.filter(func(h: Card) -> bool: return h != c)
	if int(cost.get("discard", 0)) > others.size():
		return false
	var what: String = cost.get("what", "any")
	if int(cost.get("return", 0)) > others.filter(func(h: Card) -> bool: return DB.matches(h.data, what)).size():
		return false
	var en := int(cost.get("energy", 0))
	if en > 0 and not creatures(p).any(func(u: Card) -> bool: return u.attached.size() >= en):
		return false
	return true


func pay_cost(p: int, c: Card, target: Card) -> void:
	var cost: Dictionary = c.data.get("cost", {})
	var n := int(cost.get("discard", 0))
	if n > 0:
		await discard_from_hand(p, await pick_hand(p, n, tr("Choose a card to discard")))
	n = int(cost.get("return", 0))
	if n > 0:
		await return_to_deck(p, await pick_hand(p, n, tr("Choose a card to shuffle into your deck"), cost.get("what", "any")))
	n = int(cost.get("energy", 0))
	if n > 0:
		var from: Card = null
		if target != null and target.owner_id == p and target.attached.size() >= n:
			from = target
		else:
			var opts: Array = creatures(p).filter(func(u: Card) -> bool: return u.attached.size() >= n)
			if opts.is_empty():
				return
			from = opts[0]
			for u: Card in opts:
				if from == P[p].active or (u != P[p].active and u.attached.size() > from.attached.size()):
					from = u
			if opts.size() > 1 and human(p):
				var t := await pick_target(c, opts)
				if t != null:
					from = t
		await discard_energy(from, n, "", p)


## Put the top `n` cards of player `p`'s deck into the discard pile.
func mill(p: int, n: int) -> void:
	for i in n:
		if P[p].deck.is_empty():
			break
		var d: Dictionary = P[p].deck.pop_back()
		var c := make_card(d, p)
		c.snap(deck_top(p), Card.FLAT_DOWN, PILE_S)
		update_deck(p)
		note(tr("P%d's %s is discarded from the deck") % [p, d.name], d)
		sfx("draw", -8.0, 0.8)
		to_grave(c)
		await wait(0.3)
	await wait(0.3)


## Take the top Evolution card off creature `c`: it goes to its owner's hand (or to the
## discard pile with `to` "grave") and the stage beneath takes over, keeping the
## damage, Energy and Gear but none of the Special Conditions. Returns the creature now
## in play.
func devolve(c: Card, to := "hand") -> Card:
	if c.under.is_empty():
		return c
	var p := c.owner_id
	var pl: Dictionary = P[p]
	var t: Card = c.under[-1]
	var taken: int = c.max_hp - c.hp
	note(tr("%s descends to %s") % [c.data.name, t.data.name], c)
	t.under = c.under.slice(0, c.under.size() - 1)
	t.attached = c.attached
	var gear: Card = c.tool
	c.attached = []
	c.under = []
	if pl.active == c:
		pl.active = t
		t.zone = "active"
	else:
		pl.bench[pl.bench.find(c)] = t
		t.zone = "bench"
	_reset_unit(c)
	_reset_unit(t)
	t.host = null
	t.set_labels(true)
	for e: Card in t.attached:
		e.host = t
	for u: Card in t.under:
		u.host = t
	if gear != null:
		t.tool = gear
		gear.host = t
		Effects.of("passive", gear.data.op).equipped(self, t, int(gear.data.n), false)
	t.hp = t.max_hp - taken
	t.fresh = true
	t.refresh_stats()
	fx.shockwave(t.position, DB.ELEM[t.data.elem], 1.6, 0.5)
	sfx("cast", -6.0, 0.7)
	c.host = null
	if to == "grave":
		to_grave(c)
	else:
		await _into_hand(p, c, false, -1.0)
	layout_field(p, 0.3)
	refresh()
	await wait(0.4)
	return t


## Take creature `c` out of play. Its Basic card goes to its owner's hand and every
## other card on it to the discard pile; with `to` "deck" all of them are shuffled
## into the deck instead, and with "hand_all" all of them go to the hand.
func scoop(c: Card, to := "hand") -> void:
	var p := c.owner_id
	var pl: Dictionary = P[p]
	var basic: Card = c.under[0] if not c.under.is_empty() else c
	var loose: Array = c.attached + c.under
	if c.tool != null:
		loose.append(c.tool)
	if basic != c:
		loose.erase(basic)
		loose.append(c)
	if pl.active == c:
		pl.active = null
	else:
		pl.bench.erase(c)
	c.attached = []
	c.under = []
	note(tr("%s leaves play") % c.data.name, c)
	sfx("swing", -6.0, 0.8)
	for e: Card in loose + [basic]:
		e.host = null
		if e.data.type == "unit":
			_reset_unit(e)
			e.set_labels(true)
	if to == "deck":
		await return_to_deck(p, loose + [basic])
	else:
		for e: Card in loose:
			if to == "hand_all":
				await _into_hand(p, e, false, -1.0)
			else:
				to_grave(e)
		await _into_hand(p, basic, false, -1.0)
	layout_field(p, 0.3)
	refresh()
	await wait(0.3)
	if pl.active == null and not pl.bench.is_empty() and not over:
		await promote(p)


## Its owner discards a tactic card that is in play as a creature, with everything on it.
func discard_token(c: Card) -> void:
	var p := c.owner_id
	var pl: Dictionary = P[p]
	busy += 1
	if online and p == 0:
		net.send(["toss", c.net_id])
	var loose: Array = c.attached.duplicate()
	if c.tool != null:
		loose.append(c.tool)
	if pl.active == c:
		pl.active = null
	else:
		pl.bench.erase(c)
	c.attached = []
	note(tr("P%d discards %s from play") % [p, c.data.name], c)
	sfx("tap", -6.0, 0.9)
	for e: Card in loose:
		to_grave(e)
	to_grave(c)
	layout_field(p, 0.3)
	refresh()
	await wait(0.5)
	if pl.active == null and not pl.bench.is_empty() and not over:
		await promote(p)
	busy -= 1
	refresh()


## Put creature card `c` from a discard pile onto its owner's Bench, at half HP
## (rounded up to the next 10) with `half`.
func revive(c: Card, half := false) -> void:
	var p := c.owner_id
	var pl: Dictionary = P[p]
	if pl.bench.size() >= BENCH_MAX or not pl.grave.has(c):
		return
	pl.grave.erase(c)
	restack_grave(p)
	if pl.active == null:
		pl.active = c
		c.zone = "active"
	else:
		pl.bench.append(c)
		c.zone = "bench"
	c.fresh = true
	if half:
		c.hp = maxi(ceili(c.max_hp / 20.0) * 10, 10)
	c.refresh_stats()
	note(tr("%s returns to play") % c.data.name, c)
	layout_field(p, 0.3, c)
	await slam(c, false)


## Have player `p` look at the top `n` cards of player `q`'s deck and put them back in
## any order (the human picks the card to go on top first; the AI puts what `p` would
## rather see drawn on top if the deck is its own, underneath if it is the opponent's).
func scry(p: int, q: int, n: int) -> void:
	var deck: Array = P[q].deck
	n = mini(n, deck.size())
	if n <= 1:
		return
	var top: Array = []
	for i in n:
		top.append(deck.pop_back())
	var order: Array = []
	if human(p):
		# All of them are picked in one window, the card to go on top first.
		var ks := await choose_cards(tr("Your deck  ·  choose the cards in order, the top card first") if q == 0 else tr("The opponent's deck  ·  choose the cards in order, the top card first"), top.map(func(d: Dictionary) -> Dictionary: return _tile(d)), top.size())
		var used := {}
		for k: int in ks:
			if k >= 0 and k < top.size() and not used.has(k):
				used[k] = true
				order.append(top[k])
		for k in top.size():
			if not used.has(k):
				order.append(top[k])
	else:
		var worth := func(d: Dictionary) -> int:
			return 3 if d.type == "energy" else (2 if d.type == "unit" else 1)
		top.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return worth.call(a) > worth.call(b))
		if q != p:
			top.reverse()
		order = top
	note(tr("P%d rearranges the top %d cards of P%d's deck") % [p, n, q])
	# `order` runs from the new top card downwards; the deck's top is its last element.
	for i in range(order.size() - 1, -1, -1):
		deck.append(order[i])
	fx.shockwave(deck_top(q), Color(0.8, 0.85, 1.0), 1.6, 0.5)
	sfx("draw", -6.0, 0.8)
	await wait(0.5)


## The Benched creature best suited to fight: closest to attacking, then most HP.
func best_bench(p: int) -> Card:
	var pl: Dictionary = P[p]
	if pl.bench.is_empty():
		return null
	var c: Card = pl.bench[0]
	for u: Card in pl.bench:
		if missing(u).size() < missing(c).size() or (missing(u).size() == missing(c).size() and u.hp > c.hp):
			c = u
	return c


## Have player `p` choose one of their Benched creatures: the human clicks one, the AI
## takes the best fighter.
func pick_bench(p: int, hint: String) -> Card:
	var pl: Dictionary = P[p]
	if pl.bench.is_empty():
		return null
	var c: Card = null
	if online and p == 1:
		var k := int((await _net_take("b"))[1])
		if k >= 0 and k < pl.bench.size():
			c = pl.bench[k]
	elif not auto and p == 0 and not (online and bot):
		var prev := phase
		phase = "promote"
		close_menu()
		hud.hide_cards()
		hud.set_hint(hint)
		refresh()
		var t: Variant = await target_chosen
		c = t as Card
		phase = prev
		hud.set_hint("")
		refresh()
	if c == null or not pl.bench.has(c):
		c = best_bench(p)
	if online and p == 0:
		net.send(["b", pl.bench.find(c)])
	return c


## Swap player `p`'s Active with their benched creature `b`. Going to the Bench
## removes every Special Condition.
func swap_active(p: int, b: Card) -> void:
	var pl: Dictionary = P[p]
	var a: Card = pl.active
	if a == null or not pl.bench.has(b):
		return
	note(tr("P%d switches %s for %s") % [p, a.data.name, b.data.name], a, b)
	pl.bench[pl.bench.find(b)] = a
	pl.active = b
	a.zone = "bench"
	b.zone = "active"
	a.armed = false
	b.armed = false
	a.marks = {}
	cure(a)
	reface(a)
	sfx("swing", -8.0, 0.8)
	layout_field(p, 0.4)
	refresh()
	await wait(0.55)


## An effect makes player `p` switch their Active with a Benched creature they choose.
func force_switch(p: int) -> void:
	if P[p].active == null or P[p].bench.is_empty():
		return
	var b := await pick_bench(p, tr("Choose a Reserve creature to switch in"))
	if b != null:
		await swap_active(p, b)


## The Energy cards to discard for a retreat: the ones the creature needs least.
func _retreat_discards(a: Card, cost: int) -> Array:
	var wanted: Array = []
	for atk: Dictionary in attacks_of(a):
		wanted.append_array(atk.cost)
	var keep := func(e: Card) -> int:
		var gives := DB.provides(e.data)
		if gives.size() > 1 or gives.has("wild"):
			return 3
		return 2 if wanted.has(e.data.elem) else 1
	var cards: Array = a.attached.duplicate()
	cards.sort_custom(func(x: Card, y: Card) -> bool: return keep.call(x) < keep.call(y))
	var out: Array = []
	var paid := 0
	for e: Card in cards:
		if paid >= cost:
			break
		out.append(e)
		paid += DB.provides(e.data).size()
	return out


## Pay the Active's retreat cost and swap it with benched creature `b`.
func retreat(p: int, b: Card) -> void:
	var pl: Dictionary = P[p]
	var a: Card = pl.active
	busy += 1
	if online and p == 0:
		net.send(["retreat", b.net_id])
	pl.retreated = true
	a.armed = false
	# Pay one Energy card at a time. A person picks each card whenever there is a real
	# choice (the cards differ and not all of them are needed); otherwise, and for the
	# AI, the cards the creature needs least go first.
	var cost := retreat_cost(p)
	var paid := 0
	while paid < cost and not a.attached.is_empty():
		var left := cost - paid
		var e: Card = _retreat_discards(a, left)[0]
		var names := {}
		var total := 0
		for k: Card in a.attached:
			names[k.data.name] = true
			total += DB.provides(k.data).size()
		if names.size() > 1 and total > left and human(p):
			var title := tr("%s  ·  choose a crystal to discard to withdraw%s") % [a.data.name, "" if left == 1 else "  " + tr("(%d more to pay)") % left]
			var i: int = await choose_card(title, a.attached.map(func(k: Card) -> Dictionary: return _tile(k.data)))
			if i >= 0 and i < a.attached.size():
				e = a.attached[i]
		a.attached.erase(e)
		paid += DB.provides(e.data).size()
		to_grave(e)
		sfx("tap", -8.0, 0.9)
		layout_field(p, 0.2)
		await wait(0.12)
	note(tr("P%d withdraws %s") % [p, a.data.name], a)
	await swap_active(p, b)
	busy -= 1
	refresh()


## Use a creature's once-per-turn ability.
func use_ability(c: Card) -> void:
	var ab := ability_of(c, "active")
	if ab.is_empty():
		return
	var p := c.owner_id
	var col: Color = DB.ELEM[c.data.elem]
	var eff := Effects.of("ability", ab.op)
	var target: Card = null
	if online and p == 0:
		net.send(["abil", c.net_id])
	if eff.needs_target():
		var opts := eff.targets(self, c, ab)
		if opts.size() > 1 and human(p):
			target = await pick_target(c, opts)
		elif not opts.is_empty():
			target = eff.ai_pick(self, c, ab, opts)
		if target == null:
			return
	busy += 1
	c.ability_used = not ab.get("repeat", false)
	note(tr("%s uses its ability %s") % [c.data.name, ab.name], c)
	sfx("cast", -6.0, 1.2)
	c.flash(col.lerp(Color.WHITE, 0.4), 0.5)
	c.punch(0.14)
	fx.number(c.position + Vector3(0, 0.9, 0), ab.name, col.lightened(0.45))
	fx.shockwave(c.position, col, 1.6, 0.5)
	refresh()
	await wait(0.45)
	if ab.get("flip", false) and not await flip(c):
		fx.number(c.position + Vector3(0, 0.6, 0), tr("No effect"), Color(0.8, 0.8, 0.85))
	else:
		await eff.use(self, c, ab, target)
	await wait(0.3)
	await check_ko()
	busy -= 1
	refresh()


# ───────────────────────────────────────────────────────────── combat ──

## The Active creature uses attack number `idx` on the opposing Active. Ends the turn.
func attack(p: int, idx: int) -> void:
	var a: Card = P[p].active
	var d: Card = P[1 - p].active
	if a == null or d == null:
		return
	var atk: Dictionary = attacks_of(a)[idx]
	var ops: Array = atk.get("fx", [])
	if online and p == 0:
		net.send(["atk", idx])
	var prev := phase
	phase = "anim"
	close_menu()
	layout_field(p, 0.2, a)
	refresh()
	fx.number(a.position + Vector3(0, 0.9, 0), atk.name, (DB.ELEM[a.data.elem] as Color).lightened(0.45))
	await wait(0.3)
	var ec: Dictionary = atk.get("extra_cost", {})
	if not ec.is_empty():
		var ec_n: int = a.attached.size() if str(ec.energy) == "all" else int(ec.energy)
		await discard_energy(a, ec_n, ec.get("elem", ""), p)
		await wait(0.3)
	if a.cond == "confused":
		var clear := await flip(a)
		if not clear:
			note(tr("%s is confused and hurts itself") % a.data.name, a)
			sfx("hit", -3.0)
			deal(a, 30)
			await wait(0.6)
			await check_ko()
			phase = prev
			return
	if a.marks.has("blind") and not await flip(a):
		note(tr("%s is blinded and its attack fails") % a.data.name, a)
		fx.number(a.position + Vector3(0, 0.6, 0), tr("Blinded"), Color(0.8, 0.8, 0.85))
		await wait(0.6)
		phase = prev
		return
	# Work out the damage: coin flips and counting effects come first. A step may add
	# further steps to x.ops (an attack that copies another one does).
	ops = ops.duplicate()
	var x := {"p": p, "a": a, "d": d, "atk": atk, "base": int(atk.dmg), "hit": true, "dmg": 0, "pierce": false, "ops": ops}
	if a.marks.has("focus") and a.marks.focus.name == atk.name:
		x.base = int(x.base) * int(a.marks.focus.n)
	var oi := 0
	while oi < ops.size():
		await Effects.of("attack", ops[oi].op).power(self, x, ops[oi])
		oi += 1
	# Passives that can stop the attack hear of it if it does damage or anything else.
	if x.hit and not x.pierce and (int(x.base) > 0 or not ops.is_empty()):
		await tell("before_hit", x)
	var base: int = x.base
	var hit: bool = x.hit
	if not hit:
		note(tr("%s uses %s, but it fails") % [a.data.name, atk.name], a)
		fx.number(a.position + Vector3(0, 0.6, 0), tr("Missed"), Color(0.8, 0.8, 0.85))
		await wait(0.6)
		phase = prev
		return
	var r := calc_damage(a, d, base, x.pierce)
	var dmg: int = r[0]
	var weak: bool = r[1]
	note(tr("%s uses %s on %s for %d%s%s (%d hp left)") % [a.data.name, atk.name, d.data.name, dmg, " " + tr("WEAK") if weak else "", " " + tr("RESIST") if r[2] else "", d.hp - dmg], a, d)
	await strike(a, d, dmg, weak and dmg > 0)
	if base > 0 and dmg == 0 and not x.pierce and (d.shield or d.marks.has("veil") or d.marks.has("harden")):
		fx.number(d.position + Vector3(0, 0.6, 0), tr("Blocked"), Color(0.7, 0.9, 1.0))
	elif r[2]:
		fx.number(d.position + Vector3(0, 0.35, 0), tr("Resisted"), Color(0.8, 0.85, 0.95))
	x.dmg = dmg
	d.last_hit = dmg
	var had := status_list(d)
	if dmg > 0:
		await tell("after_hit", x)
	if dmg > 0 and d.hp <= 0 and d.marks.has("bond") and a.hp > 0:
		note(tr("%s is dragged down with %s") % [a.data.name, d.data.name], a)
		fx.number(a.position + Vector3(0, 0.6, 0), tr("Bond"), DB.ELEM[d.data.elem])
		deal(a, a.hp, true)
		await wait(0.4)
	# Everything the attack does besides damage.
	for op: Dictionary in ops:
		if over:
			break
		if op.has("flip"):
			var heads := await flip(a)
			# "flip" is "heads" or "tails"; plain true means heads.
			if heads != (str(op.flip) != "tails"):
				continue
		await Effects.of("attack", op.op).after(self, x, op)
	# What the attack left on the Defender besides damage, for an attack that answers it.
	d = x.d
	d.last_fx = status_list(d).filter(func(s: String) -> bool: return not had.has(s))
	await wait(0.2)
	await check_ko()
	phase = prev


func strike(a: Card, d: Card, dmg: int, weak: bool) -> void:
	var home: Vector3 = a.home[0]
	var q: Quaternion = a.home[1]
	var s: float = a.home[2]
	var tgt := d.position
	var dir := tgt - home
	dir.y = 0.0
	dir = dir.normalized()
	var col: Color = DB.ELEM[a.data.elem]
	var power := clampf(dmg / 40.0, 0.6, 3.0)
	# anticipation: rear back and rise
	a.move(home - dir * 0.65 + Vector3(0, 0.6, 0), q, s * 1.12, 0.24, Vector3.ZERO, Tween.TRANS_CUBIC, Tween.EASE_OUT)
	await wait(0.27)
	sfx("swing", -6.0)
	var hit := tgt - dir * 1.95 + Vector3(0, 0.25, 0)
	a.move(hit, q, s * 1.12, 0.09, Vector3.ZERO, Tween.TRANS_QUAD, Tween.EASE_IN)
	await wait(0.09)
	# Freeze on contact so the hit registers, then let both cards recoil on their springs.
	hitstop(0.05 + 0.02 * power)
	fx.impact((hit + tgt) * 0.5, col, 0.9 + 0.35 * power)
	if weak:
		fx.shockwave(tgt, Color.WHITE, 2.6, 0.5)
		fx.light(tgt, col, 7.0, 0.6)
	shake(0.3 + 0.2 * power)
	sfx("blast" if weak else "hit", -1.0)
	deal(d, dmg, weak)
	var shove := dir * (3.0 + 1.5 * power) + Vector3(0, 1.5, 0)
	d.kick(shove)
	for e: Card in d.attached + d.under:
		e.kick(shove)
	a.settle(home, q, s, 0.36, 0.66)
	a.vel = -dir * 5.0 + Vector3(0, 2.5, 0)
	await wait(0.5)


## Knock out every creature at 0 HP, hand out Prize cards, then fill empty Active spots.
func check_ko() -> void:
	var ko: Array = []
	for p: int in seats():
		for c: Card in creatures(p):
			if c.hp <= 0:
				ko.append(c)
	if ko.is_empty() or over:
		return
	var owed := [0, 0]
	for c: Card in ko:
		var p := c.owner_id
		owed[1 - p] += int(c.data.get("prize", 1))
		if P[p].active == c:
			P[p].active = null
		else:
			P[p].bench.erase(c)
		knock_out(c)
	await wait(1.0)
	layout_field(0)
	layout_field(1)
	refresh()
	for p: int in seats():
		await take_prizes(p, owed[p])
	for p: int in seats():
		if P[p].prizes.is_empty():
			end_game(p, tr("You broke your last Sigil.") if p == 0 else tr("The opponent broke their last Sigil."))
			return
	for p: int in seats():
		if creatures(p).is_empty():
			end_game(1 - p, tr("You have no creatures left in play.") if p == 0 else tr("The opponent has no creatures left in play."))
			return
	for p: int in seats():
		if P[p].active == null:
			await promote(p)


func knock_out(c: Card) -> void:
	var p := c.owner_id
	var col: Color = DB.ELEM[c.data.elem]
	c.zone = "grave"
	note("KO %s (P%d)" % [c.data.name, p], c)
	var loose: Array = c.attached + c.under
	if c.tool != null:
		loose.append(c.tool)
	c.attached = []
	c.under = []
	fx.burst(c.position + Vector3(0, 0.15, 0), col.lerp(Color(1.0, 0.6, 0.2), 0.5), 44, 2.4, false, 1.1, 0.18, Vector3(0, 3.5, 0))
	c.dissolve(0.75)
	sfx("die", -3.0)
	for e: Card in loose:
		to_grave(e)
	await wait(0.8)
	c.snap(grave_top(p), Card.FLAT_UP, PILE_S)
	_reset_unit(c)
	printed(c)
	P[p].grave.append(c)
	c.undissolve(0.4)


## Player `p` takes `n` Prize cards into their hand. The AI takes them at random. For
## the human every Prize card flies up into a row in front of the camera, still face
## down; they click the ones they want and press Confirm, and the rest fly back.
func take_prizes(p: int, n: int) -> void:
	var pl: Dictionary = P[p]
	n = mini(n, pl.prizes.size())
	if n <= 0:
		return
	var gold := Color(1.0, 0.85, 0.4)
	var taken: Array = []
	var choose: bool = pl.prizes.size() > n
	if online and p == 1 and choose:
		for k: Variant in (await _net_take("z"))[1]:
			if int(k) >= 0 and int(k) < pl.prizes.size() and not taken.has(pl.prizes[int(k)]):
				taken.append(pl.prizes[int(k)])
	elif online and bot and choose:
		taken = pl.prizes.slice(0, n)
	elif not auto and p == 0 and choose:
		var prev := phase
		phase = "prize"
		close_menu()
		hud.hide_cards()
		prize_need = n
		prize_sel = []
		var row: Array = pl.prizes.duplicate()
		sfx("draw", -5.0, 0.85)
		_prize_window(true)
		for i in row.size():
			var c: Card = row[i]
			var s := _prize_slot(i, row.size(), false)
			c.flying = true
			c.move(s[0], s[1], s[2], 0.5, Vector3(0, 1.6, 0), Tween.TRANS_CUBIC, Tween.EASE_IN_OUT)
			await wait(0.07)
		await wait(0.5)
		hud.set_hint("")
		refresh()
		await prize_confirmed
		taken = prize_sel.duplicate()
		prize_sel = []
		phase = prev
		_prize_window(false)
		hud.set_hint("")
		# The ones left behind go back to their places on the table.
		for c: Card in row:
			c.set_glow(Color.WHITE, 0.0)
			if not taken.has(c):
				c.move(c.home[0], c.home[1], c.home[2], 0.5, Vector3(0, 1.6, 0), Tween.TRANS_CUBIC, Tween.EASE_IN_OUT)
				c.flying = false
				await wait(0.05)
	else:
		var pool: Array = pl.prizes.duplicate()
		mix(pool)
		taken = pool.slice(0, n)
	if online and p == 0 and choose:
		net.send(["z", taken.map(func(z: Card) -> int: return pl.prizes.find(z))])
	for c: Card in taken:
		pl.prizes.erase(c)
		c.set_glow(Color.WHITE, 0.0)
		refresh()
		# The player sees which card it was; the opponent's stays face down.
		note(tr("P%d breaks a Sigil, %d left") % [p, pl.prizes.size()], c if p == 0 else "#back")
		sfx("draw", -4.0, 0.85)
		c.flash(gold, 0.5)
		if c.position.y < 1.0:
			fx.shockwave(c.position, gold, 1.5, 0.55)
			fx.burst(c.position + Vector3(0, 0.1, 0), gold, 16, 2.2, false, 0.7, 0.16, Vector3(0, 3, 0))
		await _into_hand(p, c, true, 1.0, PRIZE_SPEED)


## Show or hide the Prize window: a framed panel hung in front of the camera behind
## the row of cards, the table dimmed beyond it, and its title and Confirm button.
func _prize_window(on: bool) -> void:
	if prize_frame == null:
		prize_dim = MeshInstance3D.new()
		var dm := QuadMesh.new()
		dm.size = Vector2(30, 18)
		var dmat := StandardMaterial3D.new()
		dmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		dmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		dmat.albedo_color = Color(0.0, 0.0, 0.02, 0.0)
		dm.material = dmat
		prize_dim.mesh = dm
		prize_dim.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		prize_dim.position = Vector3(0, 0, -6.6)
		# See-through things are drawn farthest first, by the distance to their centre.
		# The cards at the ends of the row are farther from the camera than the centre of
		# the window behind them, so the window was drawn over their glow. Counted 1.5
		# farther, the dimming and the frame are drawn after everything on the table (13
		# and more away) and before the whole row (6.7 at most).
		prize_dim.sorting_offset = -1.5
		cam.add_child(prize_dim)
		prize_frame = MeshInstance3D.new()
		var fm := QuadMesh.new()
		fm.size = PRIZE_QUAD
		var fmat := ShaderMaterial.new()
		fmat.shader = load("res://shaders/frame.gdshader")
		fmat.set_shader_parameter("quad_size", PRIZE_QUAD)
		fmat.set_shader_parameter("panel_size", PRIZE_PANEL)
		prize_frame.mesh = fm
		prize_frame.material_override = fmat
		prize_frame.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		prize_frame.position = Vector3(0, PRIZE_Y, -6.35)
		prize_frame.sorting_offset = -1.5
		cam.add_child(prize_frame)
	prize_frame.visible = true
	prize_dim.visible = true
	hud.btn.visible = not on
	# HP and status numbers draw over everything, so put them away while it is open.
	for c: Card in field_cards():
		c.set_labels(not on)
	if on:
		hud.set_hint("")
		hud.show_preview(null, -1, 0, "")
	var dmat: StandardMaterial3D = (prize_dim.mesh as QuadMesh).material
	var tw := create_tween().set_parallel(true)
	tw.tween_method(func(v: float) -> void: prize_frame.set_instance_shader_parameter("fade", v), 0.0 if on else 1.0, 1.0 if on else 0.0, 0.28)
	tw.tween_property(dmat, "albedo_color:a", 0.55 if on else 0.0, 0.28)
	if on:
		# Screen heights of the frame's top edge, its two hairlines and its bottom edge
		# (0.62 and 0.74 are the strip heights in frame.gdshader).
		var ys: Array = []
		for y: float in [PRIZE_PANEL.y * 0.5, PRIZE_PANEL.y * 0.5 - 0.62, -PRIZE_PANEL.y * 0.5 + 0.74, -PRIZE_PANEL.y * 0.5]:
			ys.append(cam.unproject_position(cam_xf * Vector3(0, PRIZE_Y + y, -6.35)).y)
		hud.show_prize_ui(prize_need, ys[0], ys[1], ys[2], ys[3])
	else:
		hud.hide_prize_ui()
		tw.chain().tween_callback(func() -> void:
			prize_frame.visible = false
			prize_dim.visible = false
		)


## Where Prize card `i` of `n` is held in the selection row; chosen ones sit forward.
func _prize_slot(i: int, n: int, chosen: bool) -> Array:
	var x := (i - (n - 1) * 0.5) * 1.12
	# A chosen card comes towards the camera; scale its offset so it stays in its column.
	var k := 5.6 / 6.0 if chosen else 1.0
	var lp := Vector3(x * k, (PRIZE_Y + (0.1 if chosen else -0.05)) * k, -6.0 * k)
	return [cam_xf * lp, cam_q * Quaternion(Vector3.UP, PI), 0.62]


## The human clicked Prize card `c` in the selection row: choose it or put it back.
func _toggle_prize(c: Card) -> void:
	if prize_sel.has(c):
		prize_sel.erase(c)
	elif prize_sel.size() < prize_need:
		prize_sel.append(c)
	elif prize_need == 1:
		prize_sel = [c]
	else:
		c.nudge()
		return
	sfx("hover", -8.0, 1.1)
	var row: Array = P[0].prizes
	for i in row.size():
		var x: Card = row[i]
		var s := _prize_slot(i, row.size(), prize_sel.has(x))
		x.settle(s[0], s[1], s[2], 0.2)
	refresh()


## Move a benched creature into the empty Active spot.
func promote(p: int) -> void:
	var pl: Dictionary = P[p]
	if pl.bench.is_empty():
		return
	# A lone Benched creature steps up by itself: there is nothing to choose. Both
	# games of an online match skip the choice alike, so no message is sent for it.
	var c: Card = pl.bench[0]
	if pl.bench.size() > 1:
		c = await pick_bench(p, tr("Your Vanguard was defeated: click a Reserve creature to take its place"))
	note(tr("P%d promotes %s") % [p, c.data.name], c)
	pl.bench.erase(c)
	pl.active = c
	c.zone = "active"
	sfx("land", -5.0)
	layout_field(p, 0.4)
	refresh()
	await wait(0.6)


# ───────────────────────────────────────────────────────────────── AI ──

func ai_setup(p: int) -> void:
	var basics: Array = P[p].hand.filter(func(c: Card) -> bool: return c.data.type == "unit" and c.data.stage == 0)
	basics.sort_custom(func(a: Card, b: Card) -> bool: return a.data.hp > b.data.hp)
	for i in mini(basics.size(), 3):
		await play_card(p, basics[i])
		await wait(0.15)


## How much creature `u` wants Energy card `e`.
func _energy_score(p: int, e: Card, u: Card) -> float:
	var atks := attacks_of(u)
	if atks.is_empty():
		return 0.0
	# Build towards the biggest attack.
	var need := missing_for(u, atks[-1].cost)
	var gives := DB.provides(e.data)
	var s := 0.1
	if need.is_empty():
		s = 0.1
	elif gives.has("wild") or need.has(gives[0]):
		s = 3.0
	elif need.has("any"):
		s = 2.0
	elif u.data.elem == e.data.elem and u.data.stage < 2:
		s = 0.6
	if u == P[p].active:
		s += 0.5
	return s


## Rough expected damage of an attack, for the AI.
func est_damage(a: Card, d: Card, atk: Dictionary) -> float:
	var x := {"p": a.owner_id, "a": a, "d": d, "atk": atk, "base": float(atk.dmg), "mult": 1.0}
	for op: Dictionary in atk.get("fx", []):
		Effects.of("attack", op.op).ai_power(self, x, op)
	if float(x.base) <= 0.0:
		return 0.0
	return float(calc_damage(a, d, int(x.base), x.get("pierce", false))[0]) * float(x.mult)


## The attack the AI likes best right now, or -1 if it cannot attack.
func ai_pick_attack(p: int) -> int:
	var a: Card = P[p].active
	var d: Card = P[1 - p].active
	var best := -1
	var top := -INF
	if a == null or d == null:
		return -1
	var atks := attacks_of(a)
	for i in atks.size():
		if not can_use_attack(p, i):
			continue
		var atk: Dictionary = atks[i]
		var e := est_damage(a, d, atk)
		var score := e
		if e >= d.hp:
			score += 1000.0
		var x := {"p": p, "a": a, "d": d, "atk": atk, "est": e}
		for op: Dictionary in atk.get("fx", []):
			score += Effects.of("attack", op.op).ai_score(self, x, op)
		if score > top:
			top = score
			best = i
	return best


## The most damage player `p`'s Active could do to `d` with an attack it can pay for.
func _ai_reach(p: int, d: Card) -> float:
	var a: Card = P[p].active
	var top := 0.0
	if a == null or blocked(a):
		return 0.0
	for atk: Dictionary in attacks_of(a):
		if missing_for(a, atk.cost).is_empty():
			top = maxf(top, est_damage(a, d, atk))
	return top


func ai_target(p: int, c: Card, opts: Array) -> Card:
	if opts.is_empty():
		return null
	var best: Card = opts[0]
	match c.data.type:
		"energy":
			for u: Card in opts:
				if _energy_score(p, c, u) > _energy_score(p, c, best):
					best = u
		"unit", "gear":
			if opts.has(P[p].active):
				best = P[p].active
		"tactic":
			best = Effects.of("tactic", c.data.fx).ai_target(self, p, c, opts)
	return best


## Which deck card the AI takes with a search effect (index into the deck, or -1).
func ai_search(p: int, what: String) -> int:
	var deck: Array = P[p].deck
	var pick := -1
	var names: Array = creatures(p).map(func(u: Card) -> String: return DB.species(u.data.name))
	var need: Array = []
	for u: Card in creatures(p):
		need.append_array(missing(u))
	for i in deck.size():
		var d: Dictionary = deck[i]
		if not DB.matches(d, what):
			continue
		if pick < 0:
			pick = i
		if what == "evolve" and names.has(DB.species(d.evolves)):
			pick = i
		elif what == "energy" and need.has(d.elem):
			pick = i
	return pick


func _ai_wants(p: int, c: Card) -> bool:
	return Effects.of("tactic", c.data.fx).ai_wants(self, p, c)


func ai_turn(p: int) -> void:
	var pl: Dictionary = P[p]
	await wait(0.5)
	for round in 2:
		# Bench every Basic.
		for x: Variant in pl.hand.duplicate():
			if over:
				return
			# A hand reshuffle earlier in this loop frees the cards it put back.
			if not is_instance_valid(x):
				continue
			var c: Card = x
			if c.zone == "hand" and c.data.type == "unit" and c.data.stage == 0 and playable_by(p, c):
				await play_card(p, c)
				await wait(0.2)
		# Evolve whatever can.
		var guard := 0
		var again := true
		while again and guard < 8 and not over:
			again = false
			guard += 1
			for c: Card in pl.hand:
				if c.data.type == "unit" and c.data.stage > 0 and playable_by(p, c):
					await play_card(p, c)
					await wait(0.25)
					again = true
					break
		# Attach the Energy that helps most; then, as long as a passive makes more
		# attachments free, whatever still pays towards an attack.
		for attach_try in 12:
			if over or creatures(p).is_empty():
				break
			var spare: bool = pl.energy_played
			var pick: Card = null
			var onto: Card = null
			var top := 1.9 if spare else -1.0
			for c: Card in pl.hand:
				if c.data.type != "energy":
					continue
				for u: Card in targets_for(p, c):
					# An attachment that is free anyway is better than spending the turn's one.
					var s := _energy_score(p, c, u) + (0.2 if not spare and free_energy(p, c, u) else 0.0)
					if s > top:
						top = s
						pick = c
						onto = u
			if pick == null:
				break
			await play_card(p, pick, onto)
			await wait(0.2)
		# Gear, Fields and tactics.
		for x: Variant in pl.hand.duplicate():
			if over:
				return
			# A hand reshuffle earlier in this loop frees the cards it put back.
			if not is_instance_valid(x):
				continue
			var c: Card = x
			if c.zone != "hand" or not playable_by(p, c):
				continue
			var want := false
			match c.data.type:
				"gear":
					want = true
				"field":
					want = field == null or field.owner_id != p
				"tactic":
					want = _ai_wants(p, c)
			if want:
				await play_card(p, c)
				await wait(0.3)
		# Abilities.
		for u: Card in creatures(p):
			if over:
				return
			if can_use_ability(u) and Effects.of("ability", u.data.ability.op).ai_use(self, u, u.data.ability):
				await use_ability(u)
				await wait(0.2)
	if over:
		return
	# Swap out an Active that cannot attack for a benched creature that can.
	if pl.active != null and not can_pay(pl.active) and can_retreat(p):
		for u: Card in pl.bench:
			if can_pay(u):
				await retreat(p, u)
				break
	var idx := ai_pick_attack(p)
	if idx >= 0 and not over:
		pl.active.armed = true
		layout_field(p, 0.25)
		refresh()
		await wait(0.55)
		pl.active.armed = false
		await attack(p, idx)
	await wait(0.45)


# ────────────────────────────────────────────────────────────── input ──

## The Prize window's Confirm button.
func _on_prize_pressed() -> void:
	if phase == "prize" and prize_sel.size() == prize_need:
		prize_confirmed.emit()


func _on_main_pressed() -> void:
	if phase == "choose":
		hud.confirm_pick()
		return
	if not can_act() or P[0].active == null:
		return
	close_menu()
	hud.hide_cards()
	turn_done.emit()


## What attack `atk` of `a` would do to `d` right now, for the window it is chosen from:
## the damage after everything that changes it (what the attack counts, marks, Gear,
## Fields, Weakness, Resistance, whatever protects the Defender), and where coins come
## into it. `lo` and `hi` are the damage with every coin against the attacker and with
## every coin for it; `open` means heads can keep adding to `hi`. Nothing is changed.
func attack_preview(a: Card, d: Card, atk: Dictionary) -> Dictionary:
	var out := {"printed": int(atk.dmg), "lo": 0, "hi": 0, "open": false, "vary": false, "may_fail": false, "fails": false,
		"coin_before": false, "coin_after": false, "weak": false, "resist": false, "blocked": false}
	if d == null:
		out.lo = int(atk.dmg)
		out.hi = int(atk.dmg)
		return out
	var sides: Array = []
	for best: bool in [false, true]:
		var x := {"p": a.owner_id, "a": a, "d": d, "atk": atk, "base": int(atk.dmg), "hit": true, "dmg": 0, "pierce": false, "ops": [],
			"best": best, "coin": false, "coin_after": false, "open": false, "vary": false}
		if a.marks.has("focus") and a.marks.focus.name == atk.name:
			x.base = int(x.base) * int(a.marks.focus.n)
		for op: Dictionary in atk.get("fx", []):
			var e := Effects.of("attack", op.op)
			e.preview(self, x, op)
			if e.flips_after(op):
				x.coin_after = true
		var r := calc_damage(a, d, int(x.base), x.pierce) if x.hit else [0, false, false]
		x["r"] = r
		sides.append(x)
	var worst: Dictionary = sides[0]
	var best_x: Dictionary = sides[1]
	out.lo = int(worst.r[0])
	out.hi = int(best_x.r[0])
	out.open = best_x.open
	out.vary = best_x.vary
	out.coin_before = best_x.coin or worst.coin
	out.coin_after = best_x.coin_after or worst.coin_after
	out.fails = not best_x.hit
	out.may_fail = not worst.hit and best_x.hit
	out.weak = best_x.r[1] and out.hi > 0
	out.resist = best_x.r[2]
	out.blocked = best_x.hit and int(best_x.base) > 0 and out.hi == 0
	# A Confused or blinded attacker flips before it may attack at all.
	if a.cond == "confused" or a.marks.has("blind"):
		out.coin_before = true
		out.may_fail = not out.fails
		out.lo = 0
	return out


## Why player `p` cannot use attack `i` of their Active now, in words; "" if they can.
func attack_why(p: int, i: int) -> String:
	if can_use_attack(p, i):
		return ""
	var a: Card = P[p].active
	if a == null:
		return ""
	if setup:
		return tr("Not during set-up")
	if P[1 - p].active == null:
		return tr("There is nothing to attack")
	if a.cond == "asleep" or a.cond == "paralyzed":
		return tr("%s cannot attack") % tr(DB.STATUS_NAME[a.cond])
	if p == first_p and P[p].turns <= 1:
		return tr("No attack on the first turn of the game")
	if a.marks.has("disarm"):
		return tr("Its attacks are disarmed this turn")
	if a.locked.has(i):
		return tr("This attack is spent for the rest of the game")
	for m: String in ["seal", "spent"]:
		if a.marks.has(m) and int(a.marks[m].n) == i:
			return tr("This attack cannot be used this turn")
	var atk: Dictionary = attacks_of(a)[i]
	var lack := missing_for(a, atk.cost)
	if not lack.is_empty():
		var parts: Array = []
		for k: String in lack:
			var t := "%d %s" % [lack.count(k), tr("Prism") if k == "any" else tr(DB.elem_name(k))]
			if not parts.has(t):
				parts.append(t)
		return tr("Needs more Aether: %s") % ", ".join(parts)
	if not can_pay_extra(a, atk):
		return tr("Not enough Aether to pay for it")
	return tr("Cannot be used now")


## One attack as the action window shows it: its cost, what it says, the damage it
## would do now and where its coins fall.
func _attack_entry(c: Card, i: int, live: bool) -> Dictionary:
	var atk: Dictionary = attacks_of(c)[i]
	var foe: Card = P[1 - c.owner_id].active
	var pv := attack_preview(c, foe, atk)
	var chips: Array = []
	if pv.coin_before:
		chips.append({"text": tr("Coin before the attack"), "coin": true, "col": Color(1.0, 0.86, 0.5)})
	if pv.coin_after:
		chips.append({"text": tr("Coin after the attack"), "coin": true, "col": Color(0.75, 0.88, 1.0)})
	var ec: Dictionary = atk.get("extra_cost", {})
	if not ec.is_empty():
		var n_txt := tr("all") if str(ec.energy) == "all" else str(int(ec.energy))
		var el_txt := (tr(DB.elem_name(ec.elem)) + " ") if ec.get("elem", "") != "" else ""
		var dc := tr("Discard 1 %scrystal") % el_txt if n_txt == "1" else tr("Discard %s %scrystals") % [n_txt, el_txt]
		chips.append({"text": dc, "col": Color(1.0, 0.62, 0.5)})
	if pv.weak:
		chips.append({"text": tr("Weakness ×2"), "col": Color(1.0, 0.55, 0.45)})
	if pv.resist:
		chips.append({"text": tr("Resistance −20"), "col": Color(0.7, 0.82, 1.0)})
	if pv.blocked:
		chips.append({"text": tr("Reduced to 0 by the Defender"), "col": Color(0.7, 0.82, 1.0)})
	if pv.may_fail:
		chips.append({"text": tr("May fail"), "col": Color(1.0, 0.62, 0.5)})
	if pv.vary:
		chips.append({"text": tr("Damage is rolled"), "col": Color(0.85, 0.8, 1.0)})
	var dmg := ""
	if pv.fails:
		dmg = "—"
	elif pv.open:
		dmg = "%d+" % pv.lo
	elif pv.lo != pv.hi:
		dmg = "%d – %d" % [pv.lo, pv.hi]
	elif pv.hi > 0 or pv.printed > 0:
		dmg = str(pv.hi)
	# What is printed on the card, where the damage now differs from it.
	var printed := ""
	if pv.printed > 0 and (pv.lo != pv.printed or pv.hi != pv.printed):
		printed = tr("printed %d") % pv.printed
	# Only the Active's attacks can be used; on the Bench they are there to be read.
	var why := attack_why(c.owner_id, i) if live else ""
	return {"id": "atk:%d" % i, "kind": "attack", "name": atk.name, "cost": atk.cost, "text": I18n.card(atk.get("text", "")), "dmg": dmg, "printed": printed,
		"chips": chips, "on": live and why == "", "why": why, "read_only": not live,
		"hot": pv.weak, "cold": pv.resist or pv.blocked}


## Pop up the action window for one of the human's creatures: every attack and ability
## in full, with what it costs, what it does and the damage it would do now, then the
## things that can be done with the creature itself.
func open_menu(c: Card) -> void:
	sel = c
	c.armed = true
	layout_field(0, 0.22)
	sfx("hover", -8.0, 0.8)
	var items: Array = []
	var is_active: bool = c == P[0].active
	var ab: Dictionary = c.data.get("ability", {})
	if not ab.is_empty():
		var active_ab: bool = ab.get("kind", "") == "active"
		var why := ""
		if active_ab and not can_use_ability(c):
			why = tr("Already used this turn") if c.ability_used else tr("Cannot be used now")
		items.append({"id": "abil", "kind": "ability", "name": ab.get("name", tr("Ability")), "cost": [], "text": I18n.card(ab.get("text", "")), "dmg": "", "printed": "",
			"chips": [{"text": tr("Once a turn") if active_ab else (tr("On summon") if ab.get("kind", "") == "enter" else tr("Always on")), "col": Color(0.8, 0.9, 1.0)}],
			"on": active_ab and can_use_ability(c), "why": why, "read_only": not active_ab, "hot": false, "cold": false})
	# The ability first, then the attacks: the order they are printed on the card.
	for i in attacks_of(c).size():
		items.append(_attack_entry(c, i, is_active))
	var cost := retreat_cost(0)
	var pay := tr("free") if cost == 0 else tr("pay %d Aether") % cost
	if is_active:
		items.append({"id": "retreat", "kind": "action", "name": tr("Withdraw"), "text": pay, "on": can_retreat(0)})
	else:
		items.append({"id": "swap", "kind": "action", "name": tr("Promote"), "text": tr("withdraw, %s") % pay, "on": can_retreat(0)})
	if c.data.get("token", false):
		items.append({"id": "discard", "kind": "action", "name": tr("Discard from play"), "text": "", "on": can_act() and creatures(0).size() > 1})
	items.append({"id": "view", "kind": "action", "name": tr("Bound cards"), "text": "", "on": true})
	var at: Vector2 = cam.unproject_position(c.home[0]) + Vector2(110, -240)
	hud.show_actions(c.data.name, tr("%d / %d HP") % [c.hp, c.max_hp], items, at, DB.ELEM[c.data.elem])
	refresh()


func close_menu() -> void:
	hud.hide_menu()
	if sel != null:
		sel.armed = false
		sel = null
		if P.size() == 2:
			layout_field(0, 0.2)
			refresh()


## A button in the creature menu was pressed.
func _on_action(id: String) -> void:
	if id.begins_with("opt:"):
		if phase == "choose":
			choice_made.emit(int(id.substr(4)))
		return
	var c := sel
	close_menu()
	if c == null:
		return
	if id == "view":
		view_creature(c)
		return
	if not can_act() or setup:
		return
	busy += 1
	if id.begins_with("atk:"):
		var i := int(id.substr(4))
		if can_use_attack(0, i):
			await attack(0, i)
			busy -= 1
			turn_done.emit()
			return
	elif id == "abil":
		if can_use_ability(c):
			await use_ability(c)
	elif id == "discard":
		if c.data.get("token", false) and creatures(0).size() > 1:
			await discard_token(c)
	elif can_retreat(0):
		var b: Card = c
		if id == "retreat":
			b = P[0].bench[0]
			if P[0].bench.size() > 1:
				# Only the retreat itself is told to an online opponent.
				asking = 0
				b = await pick_target(P[0].active, P[0].bench.duplicate(), false)
		if b != null and P[0].bench.has(b):
			await retreat(0, b)
	busy -= 1
	refresh()


func _input(e: InputEvent) -> void:
	if e is InputEventMouse:
		mouse_pos = e.position


func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed:
			_press(e.double_click)
		else:
			_release()
	elif e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_RIGHT and e.pressed:
		if phase == "target":
			target_chosen.emit(null)
		elif sel != null:
			close_menu()
		elif hud.browser != null:
			if not hud.browser_pick:
				hud.hide_cards()
		elif P.size() == 2 and drag == null and hover_hand >= 0:
			hand_peek = not hand_peek
		elif P.size() == 2 and drag == null:
			var c := creature_of(_field_at_mouse())
			if c != null:
				view_creature(c)
	elif Settings.pressed(e, "auto") and not online:
		auto = not auto
		close_menu()
		refresh()


func _ray_hit(o: Vector3, d: Vector3, xf: Transform3D, ext_down := 0.0) -> float:
	var inv := xf.affine_inverse()
	var lo := inv * o
	var ld := inv.basis * d
	if absf(ld.z) < 0.00001:
		return -1.0
	var t := -lo.z / ld.z
	if t < 0.0:
		return -1.0
	var h := lo + ld * t
	if absf(h.x) <= CardMesh.W * 0.5 and h.y <= CardMesh.H * 0.5 and h.y >= -CardMesh.H * 0.5 - ext_down:
		return t
	return -1.0


func _mouse_on_plane(y: float) -> Vector3:
	var m := mouse_pos
	var o := cam.project_ray_origin(m)
	var d := cam.project_ray_normal(m)
	if absf(d.y) < 0.0001:
		return Vector3.ZERO
	return o + d * ((y - o.y) / d.y)


## The field card under the mouse (nearest to the camera), or null.
func _field_at_mouse() -> Card:
	var o := cam.project_ray_origin(mouse_pos)
	var d := cam.project_ray_normal(mouse_pos)
	var best: Card = null
	var bt := INF
	for c: Card in field_cards():
		var t := _ray_hit(o, d, c.global_transform)
		if t >= 0.0 and t < bt:
			bt = t
			best = c
	return best


## A card under the mouse that can be looked at but not played with: the top of either
## discard pile, or the Field card.
func _extra_at_mouse() -> Card:
	var o := cam.project_ray_origin(mouse_pos)
	var d := cam.project_ray_normal(mouse_pos)
	for p in 2:
		var g: Array = P[p].grave
		if not g.is_empty() and _ray_hit(o, d, g[-1].global_transform) >= 0.0:
			return g[-1]
	if field != null and _ray_hit(o, d, field.global_transform) >= 0.0:
		return field
	return null


## The human's Prize card under the mouse, or null.
func _prize_at_mouse() -> Card:
	var o := cam.project_ray_origin(mouse_pos)
	var d := cam.project_ray_normal(mouse_pos)
	for c: Card in P[0].prizes:
		if _ray_hit(o, d, c.global_transform) >= 0.0:
			return c
	return null


func _update_hover() -> void:
	if P.size() < 2:
		return
	var m := mouse_pos
	var o := cam.project_ray_origin(m)
	var d := cam.project_ray_normal(m)
	var hh := -1
	var hand: Array = P[0].hand
	var n := hand.size()
	# A choice window put aside leaves the table free to be looked at (not played on).
	var free := (hud.browser == null and phase != "choose") or (hud.tucked and not hud.viewing())
	if free and drag == null and phase != "target" and phase != "promote" and phase != "prize" and not over:
		# Resting slots decide first, so sliding sideways switches cards even while the
		# enlarged hovered card overlaps its neighbours; its raised part is the fallback.
		# The leftmost card lies on top, so it is asked first.
		for i in n:
			if hand[i].flying:
				continue
			if _ray_hit(o, d, slot_xf(hand_slot(0, i, n)), 1.0) >= 0.0:
				hh = i
				break
		if hh < 0 and hover_hand >= 0 and hover_hand < n and _ray_hit(o, d, slot_xf(hand_slot(0, hover_hand, n, hover_hand)), 1.0) >= 0.0:
			hh = hover_hand
	if hh != hover_hand:
		hover_hand = hh
		if hh >= 0:
			sfx("hover", -14.0)
		else:
			hand_peek = false
		layout_hand(0, 0.14)
	var raw: Card = null
	if hh < 0 and drag == null and free:
		raw = _field_at_mouse()
		# A face-down creature cannot be looked at or clicked.
		if raw != null and creature_of(raw).hidden:
			raw = null
	hover = creature_of(raw)
	# Over the opponent's hand: say how many cards they hold.
	var foe_n: int = P[1].hand.size()
	var on_foe := false
	if hh < 0 and drag == null and hud.browser == null and phase != "prize":
		for c: Card in P[1].hand:
			if not c.flying and _ray_hit(o, d, c.global_transform) >= 0.0:
				on_foe = true
				break
	hud.set_tip((tr("Opponent's hand: %d card") if foe_n == 1 else tr("Opponent's hand: %d cards")) % foe_n if on_foe else "", m)
	# While a card window is open it drives the preview itself.
	if not free or phase == "prize":
		return
	# Discard piles and the Field can be inspected, but are never a play target.
	if raw == null and hh < 0 and drag == null:
		raw = _extra_at_mouse()
	if hand_peek and hh >= 0 and hh < n and drag == null:
		raw = hand[hh]
		if raw.data.type == "unit":
			hud.show_preview(raw.face_tex, int(raw.data.hp))
			return
	var live: bool = raw != null and raw.data.type == "unit" and (raw.zone == "active" or raw.zone == "bench")
	hud.show_preview(raw.face_tex if raw != null else null, raw.max_hp if live else -1, raw.max_hp - raw.hp if live else 0, status_text(raw) if live else "")


func _press(twice := false) -> void:
	if over or P.size() < 2:
		return
	if phase == "choose":
		# With the choice window put away the table can be looked into: a click opens
		# a discard pile or a creature, the next click closes it again.
		if hud.tucked:
			if hud.viewing():
				hud.hide_cards()
			elif hover != null:
				view_creature(hover)
			else:
				var pile := _extra_at_mouse()
				if pile != null and pile.zone == "grave":
					view_pile(pile.owner_id)
		return
	if hud.browser != null:
		hud.hide_cards()
		return
	var had := sel
	close_menu()
	if phase == "target":
		if hover != null and target_opts.has(hover):
			target_chosen.emit(hover)
	elif phase == "promote":
		if hover != null and P[0].bench.has(hover):
			target_chosen.emit(hover)
	elif phase == "prize":
		var pz := _prize_at_mouse()
		if pz != null and twice and prize_need == 1:
			# A double-click on the one Prize asked for takes it at once.
			if not prize_sel.has(pz):
				_toggle_prize(pz)
			prize_confirmed.emit()
		elif pz != null:
			_toggle_prize(pz)
	elif can_act() and hover_hand >= 0 and hover_hand < P[0].hand.size():
		var c: Card = P[0].hand[hover_hand]
		if playable(c):
			drag = c
			c.calm = false
			c.set_glow(COL_PLAY, 1.3)
			hover_hand = -1
			layout_hand(0, 0.2)
			refresh()
		else:
			c.nudge()
	elif hover != null:
		# Your own creatures open the action menu, which has the option to look at them;
		# when you cannot act, a click on them does nothing. The opponent's creatures
		# have no menu, so a click looks at them.
		if creatures(0).has(hover):
			if can_act() and not setup and hover != had:
				open_menu(hover)
		else:
			view_creature(hover)
	else:
		var x := _extra_at_mouse()
		if x != null and x.zone == "grave":
			view_pile(x.owner_id)


## Whether the cursor is over the play area rather than the hand, so that letting go
## of a dragged card plays it. The Bench reaches down close to the hand fan.
func _over_table() -> bool:
	return mouse_pos.y < get_viewport().get_visible_rect().size.y * 0.8


func _release() -> void:
	if drag == null:
		return
	var c := drag
	drag = null
	drag_ready = false
	c.set_hot(false)
	if drop_t != null:
		drop_t.set_hot(false)
		drop_t = null
	if not (_over_table() and playable(c)):
		c.set_orb(false)
	if _over_table() and playable(c):
		# Dropping straight onto a creature picks it as the target.
		play_card(0, c, creature_of(_field_at_mouse()))
	else:
		layout_hand(0, 0.25)
		refresh()


func _process(dt: float) -> void:
	# Camera shake: a smooth rumble rather than per-frame noise, so it reads as a jolt.
	trauma = maxf(trauma - dt * 1.9, 0.0)
	var k := trauma * trauma
	var st := Time.get_ticks_msec() * 0.001
	cam.h_offset = (sin(st * 83.0) + sin(st * 47.0 + 1.7)) * 0.11 * k
	cam.v_offset = (sin(st * 91.0 + 0.6) + sin(st * 53.0 + 4.1)) * 0.11 * k

	_update_hover()

	if drag != null:
		# Over the table the card is ready to play: its highlight swells, pulses and
		# turns orange. Back over the hand it returns to the resting blue outline.
		var ready := _over_table() and playable(drag)
		if ready != drag_ready:
			drag_ready = ready
			drag.set_glow(COL_DROP if ready else COL_PLAY, 1.3)
			drag.set_hot(ready)
			# Over the table an Energy card is drawn through a vortex into an orb of
			# its element, small enough to see exactly which creature it is held over.
			if drag.data.type == "energy":
				drag.set_orb(ready)
				sfx("cast", -13.0, 1.7 if ready else 1.3)
				if ready:
					fx.burst(drag.position, DB.ELEM[drag.data.elem], 14, 1.4, false, 0.4, 0.05)
		var m := mouse_pos
		var target := cam.project_ray_origin(m) + cam.project_ray_normal(m) * 5.0
		var size := DRAG_S
		# The creature a card would land on lights up while the card is held over it.
		var aim: Card = null
		if ready and needs_target(drag):
			var under := creature_of(_field_at_mouse())
			if under != null and targets_for(0, drag).has(under):
				aim = under
		if aim != drop_t:
			if drop_t != null:
				drop_t.set_hot(false)
			drop_t = aim
			if aim != null:
				aim.set_hot(true)
				sfx("hover", -12.0, 1.2)
			refresh()
		# A stiff, critically damped spring: the card trails the cursor slightly and
		# leans with its speed (see Card._process), then keeps that momentum on release.
		drag.settle(target, cam_q, size, 0.11, 1.0)

	# targeting arrow
	if phase == "target" and target_src != null:
		var to := _mouse_on_plane(0.3)
		var col := Color(1.0, 0.4, 0.2)
		if target_src.data.type != "tactic" or not Effects.of("tactic", target_src.data.fx).hostile() or OWN_AIMS.has(tactic_aim(target_src)):
			col = (DB.ELEM[target_src.data.elem] as Color).lightened(0.2)
		if hover != null and target_opts.has(hover):
			to = hover.position + Vector3(0, 0.15, 0)
		fx.arrow_show(target_src.position, to, col)
	elif fx_demo:
		_fx_t += dt
		var sw := sin(_fx_t * 0.8)
		if fmod(_fx_t, 6.0) < 3.0:
			fx.arrow_show(Vector3(0, 0.3, 1.2), Vector3(5.5 * sw, 0.3, -3.3), Color(1.0, 0.4, 0.2))
		else:
			fx.arrow_show(Vector3(-4.4, 0.3, 3.3), Vector3(4.0 + sw, 0.3, 3.3), Color(0.3, 0.7, 1.0))
		if _fx_t >= _fx_next:
			_fx_next = _fx_t + 1.6
			_fx_draw()
	else:
		fx.arrow_hide()

	if shot_dir != "":
		_shot_t += dt
		if _shot_t >= _shot_next:
			_shot_next += shot_dt
			var img := get_viewport().get_texture().get_image()
			img.resize(1120, 630, Image.INTERPOLATE_BILINEAR)
			img.save_png("%s/shot_%03d.png" % [shot_dir, _shot_i])
			_shot_i += 1
		if _shot_t >= shot_end:
			get_tree().quit()


# ──────────────────────────────────────────────────────── online play ──
# Two games linked through `net` play the same match. Each plays its own player as
# player 0 and the other as player 1, and both run the whole game from one seed, so
# they only have to tell each other what their player decides: the cards played, the
# attacks, and every choice an effect asks for, in the order they are made.

## Open the link for an online game and agree on the match with the other player.
## `mode` is "host" or "join", `addr` the host's address (the host may give ":port")
## and `deck_id` the deck this player brings. False if the player backed out.
func _net_open(mode: String, addr: String, deck_id: String) -> bool:
	var d := Decks.find(deck_id)
	if d.is_empty() or not Decks.legal(d):
		var legal: Array = Decks.all().filter(func(x: Dictionary) -> bool: return Decks.legal(x))
		d = legal.pick_random()
	var deck := {"name": d.name, "cards": d.cards}
	var at := Net.parse(addr)
	var host_addr: String = at[0] if at[0] != "" else "127.0.0.1"
	var port: int = at[1]
	var lobby := NetLobby.new()
	add_child(lobby)
	var say := func(title: String, text: String, button: String) -> void:
		lobby.say(title, text, button)
		if bot:
			print("NET LOBBY: %s %s" % [title, text.replace("\n", " ")])
			if button == tr("Back"):
				get_tree().quit()
	var err := net.host(port) if mode == "host" else net.join(host_addr, port)
	if err != OK:
		if mode == "host":
			say.call(tr("Cannot host"), tr("Port %d could not be opened. Another game may already be hosting on it.") % port, tr("Back"))
		else:
			say.call(tr("Cannot join"), tr("%s is not an address this game can connect to.") % host_addr, tr("Back"))
	elif mode == "host":
		var where: Array = Net.local_addresses().map(func(a: String) -> String: return a if port == Net.PORT else "%s:%d" % [a, port])
		var text := tr("Waiting for your opponent to join.") + "\n\n"
		if where.is_empty():
			text += tr("This computer has no network address yet.")
		else:
			text += tr("On the same network they join at\n%s") % ("   " + tr("or") + "   ").join(where)
		text += "\n\n" + tr("Over the internet they need your public address, and your router must forward UDP port %d to this computer.") % port
		say.call(tr("Hosting  ·  %s") % d.name, text, tr("Cancel"))
	else:
		say.call(tr("Joining  ·  %s") % d.name, tr("Connecting to %s ...") % (host_addr if port == Net.PORT else "%s:%d" % [host_addr, port]), tr("Cancel"))
	var fail := func(why: String) -> void:
		if not online:
			say.call(tr("No game"), why, tr("Back"))
	net.lost.connect(fail)
	lobby.cancelled.connect(func() -> void: _lobby_done.emit(false))
	if err == OK:
		_net_shake(mode, deck, say)
	var ok: bool = await _lobby_done
	net.lost.disconnect(fail)
	lobby.queue_free()
	if not ok:
		net.close()
	return ok


## Whether `d`, a deck as it came over the link, can be played here.
func _net_deck_ok(d: Variant) -> bool:
	if not d is Dictionary or not d.get("name") is String or not d.get("cards") is Dictionary:
		return false
	for k: Variant in d.cards:
		if not k is String or not d.cards[k] is int:
			return false
	return Decks.legal(d)


## The two games agree on the match: the joiner shows its cards' fingerprint and its
## deck, and the host answers with the seed, its own deck and the battleground.
func _net_shake(mode: String, deck: Dictionary, say: Callable) -> void:
	var g := net.gen
	var id := Net.cards_id()
	if mode == "host":
		var m: Array = await net.take()
		var why := ""
		if m.size() != 4 or m[0] != "hello":
			why = "The other game did not introduce itself properly." #i18n
		elif not m[1] is int or m[1] != Net.PROTO or not m[2] is String or m[2] != id:
			why = "The two games are not the same version, or do not have the same cards." #i18n
		elif not _net_deck_ok(m[3]):
			why = "The opponent's deck cannot be played in this game." #i18n
		if why != "":
			# Sent in English: each game shows it in its own language.
			net.send(["no", why])
			say.call(tr("No game"), tr(why), tr("Back"))
			return
		var sd := randi()
		net.send(["start", sd, deck, ground_id])
		_net_begin(0, sd, [deck, m[3]])
	else:
		await net.linked
		if g != net.gen:
			return
		say.call(tr("Joining  ·  %s") % deck.name, tr("Connected. Waiting for the host to start the game ..."), tr("Cancel"))
		net.send(["hello", Net.PROTO, id, deck])
		var m: Array = await net.take()
		if m.size() == 4 and m[0] == "start" and m[1] is int and m[3] is String and _net_deck_ok(m[2]):
			set_ground(m[3])
			_net_begin(1, m[1], [m[2], deck])
		else:
			say.call(tr("No game"), tr(String(m[1])) if m.size() == 2 and m[0] == "no" and m[1] is String else tr("The host did not start the game properly."), tr("Back"))
			return
	_lobby_done.emit(true)


## Start an online match in seat `s` from seed `sd`. `decks` are the two decks, the
## host's first. Everything here is rolled alike in both games.
func _net_begin(s: int, sd: int, decks: Array) -> void:
	online = true
	seat = s
	auto = false
	rng.seed = sd
	_net_decks = []
	for d: Dictionary in decks:
		_net_decks.append({"name": String(d.name), "cards": Decks.build(d, rng)})


## The card numbered `id` in both games (null if there is none).
func net_card(id: Variant) -> Card:
	if not id is String or not _net_cards.has(id) or not is_instance_valid(_net_cards[id]):
		return null
	return _net_cards[id]


## The next thing the opponent decided, which must be of `kind`.
func _net_take(kind: String) -> Array:
	if not over:
		hud.set_hint(tr("Waiting for the opponent"))
	var m: Array = await net.take()
	if not over:
		hud.set_hint("")
	if m.size() < 2 or m[0] != kind:
		_net_broken("expected %s, got %s" % [kind, m])
		await net.never
	return m


## The two games no longer agree; there is no way to go on.
func _net_broken(what: String) -> void:
	push_warning("Online game out of step: %s" % what)
	if bot:
		print("NET BROKEN: %s" % what)
	end_game(0, tr("The two games fell out of step with each other."), tr("GAME ENDED"))


## Play out the opponent's turn (or their setup) as their game reports it.
func remote_turn() -> void:
	while not over:
		# During set-up this runs beside the player's own: leave their hints alone.
		if not setup:
			hud.set_hint("")
		var m: Array = await net.take()
		if over:
			return
		var c: Card = net_card(m[1]) if m.size() > 1 else null
		var ok := false
		match m[0]:
			"play":
				if c != null and P[1].hand.has(c) and m.size() == 3:
					ok = true
					await play_card(1, c, net_card(m[2]))
			"abil":
				if c != null and c.owner_id == 1 and not setup:
					ok = true
					await use_ability(c)
			"atk":
				if m.size() == 2 and m[1] is int and P[1].active != null and not setup and m[1] >= 0 and m[1] < attacks_of(P[1].active).size():
					ok = true
					await attack(1, m[1])
			"retreat":
				if c != null and P[1].bench.has(c) and not setup:
					ok = true
					await retreat(1, c)
			"toss":
				if c != null and creatures(1).has(c) and not setup:
					ok = true
					await discard_token(c)
			"end":
				if m.size() == 2 and (setup or m[1] == state_id()):
					if not setup or _me_set:
						hud.set_hint("")
					return
				if bot:
					print("NET STATE here %s there %s" % [state_id(), m[1]])
		if not ok and not over:
			_net_broken("could not follow %s" % [m])
			return


## A fingerprint of the whole table, the same in both games as long as they agree.
func state_id() -> String:
	var ids := func(list: Array) -> Array: return list.map(func(c: Card) -> String: return c.net_id)
	var unit := func(c: Card) -> Array:
		if c == null:
			return []
		var marks: Array = c.marks.keys()
		marks.sort()
		return [c.net_id, c.data.name, c.hp, c.max_hp, c.poison, c.burn, c.cond, c.shield, marks, ids.call(c.attached), ids.call(c.under), c.tool.net_id if c.tool != null else ""]
	var all: Array = [str(rng.state), field.net_id if field != null else ""]
	for p: int in seats():
		var pl: Dictionary = P[p]
		all.append([
			pl.deck.map(func(d: Dictionary) -> String: return d.name), ids.call(pl.hand), ids.call(pl.prizes),
			ids.call(pl.grave), unit.call(pl.active), pl.bench.map(unit), pl.turns,
		])
	return JSON.stringify(all).md5_text()


# ─────────────────────────────────────────────── scripted input test ──
# `--test` drives the human seat with synthetic mouse events, so drag-to-play,
# targeting, attacking, retreating and promoting can be exercised without a person.

func _sim_move(pos: Vector2) -> void:
	var e := InputEventMouseMotion.new()
	e.position = pos
	e.global_position = pos
	Input.parse_input_event(e)


func _sim_button(pos: Vector2, pressed: bool, button := MOUSE_BUTTON_LEFT) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = button
	e.pressed = pressed
	e.position = pos
	e.global_position = pos
	Input.parse_input_event(e)


func _sim_glide(from: Vector2, to: Vector2, dur: float) -> void:
	var steps := int(dur * 60.0)
	for i in steps:
		_sim_move(from.lerp(to, smoothstep(0.0, 1.0, float(i + 1) / steps)))
		await get_tree().process_frame


func _sim_click(c: Card) -> void:
	var pos := cam.unproject_position(c.position)
	await _sim_glide(mouse_pos, pos, 0.25)
	await wait(0.15)
	_sim_button(pos, true)
	await wait(0.05)
	_sim_button(pos, false)
	await wait(0.3)


func _test_driver() -> void:
	mouse_pos = Vector2(800, 450)
	var looked := 0
	var peeked := 0
	while not over:
		await wait(0.2)
		if phase == "target":
			if not target_opts.is_empty():
				await _sim_click(target_opts[randi() % target_opts.size()])
			continue
		if phase == "promote":
			if not P[0].bench.is_empty():
				await _sim_click(P[0].bench[0])
			continue
		if phase == "prize":
			if hud.prize_btn != null and not hud.prize_btn.disabled:
				await wait(0.5)
				hud.prize_pressed.emit()
				await wait(0.5)
			elif prize_need > 0:
				var left: Array = P[0].prizes.filter(func(c: Card) -> bool: return not prize_sel.has(c))
				await wait(0.4)
				await _sim_click(left[randi() % left.size()])
			continue
		if phase == "choose":
			await wait(0.6)
			if hud.menu != null:
				choice_made.emit(0)
				continue
			# Select as many cards as asked for; only then may the main button confirm.
			if not hud.btn.disabled:
				push_error("TEST: Confirm is lit before any card is selected")
			for i in hud.browser_items.size():
				if hud.browser_items[i].get("on", true) and hud.pick_sel.size() < hud.pick_need:
					hud._toggle_pick(i)
			if hud.btn.disabled:
				push_error("TEST: Confirm is not lit with %d of %d cards selected" % [hud.pick_sel.size(), hud.pick_need])
			await wait(0.3)
			hud.main_pressed.emit()
			continue
		if not can_act():
			continue
		if hud.browser != null:
			await wait(0.8)
			hud.hide_cards()
			continue
		var pick: Card = null
		for c: Card in P[0].hand:
			if playable(c):
				pick = c
				break
		if pick != null:
			var i: int = P[0].hand.find(pick)
			var hp: Vector3 = hand_slot(0, i, P[0].hand.size())[0]
			var from := cam.unproject_position(hp) + Vector2(0, -20)
			await _sim_glide(mouse_pos, from, 0.3)
			await wait(0.35)
			# Now and then, right-click the hovered card to see it large first.
			if peeked < 3:
				peeked += 1
				_sim_button(from, true, MOUSE_BUTTON_RIGHT)
				await wait(0.8)
				if not hand_peek:
					push_error("TEST: right-click on a hand card did not show its preview")
			_sim_button(from, true)
			var drop := Vector2(1150, 330)
			var onto := targets_for(0, pick)
			if needs_target(pick) and not onto.is_empty():
				drop = cam.unproject_position(onto[randi() % onto.size()].position)
			await _sim_glide(from, drop, 0.45)
			await wait(0.7 if pick.data.type == "energy" else 0.25)
			_sim_button(drop, false)
			await wait(0.4)
			continue
		if setup:
			hud.main_pressed.emit()
			await wait(0.5)
			continue
		# Now and then look at a discard pile and at a creature's attached cards.
		if looked < P[0].turns and P[0].turns % 3 == 0:
			looked = P[0].turns
			if not P[1].grave.is_empty():
				await _sim_click(P[1].grave[-1])
				await wait(0.9)
				_sim_button(Vector2(300, 450), true)
				_sim_button(Vector2(300, 450), false)
				await wait(0.3)
			if P[1].active != null:
				await _sim_click(P[1].active)
				await wait(0.9)
				hud.hide_cards()
			continue
		var used := false
		for u: Card in creatures(0):
			if can_use_ability(u):
				await _sim_click(u)
				await wait(0.5)
				hud.action_chosen.emit("abil")
				await wait(0.8)
				used = true
				break
		if used:
			continue
		if not can_attack(0) and can_retreat(0):
			var sub: Card = null
			for u: Card in P[0].bench:
				if can_pay(u):
					sub = u
			if sub != null:
				await _sim_click(sub)
				await wait(0.4)
				hud.action_chosen.emit("swap")
				await wait(0.8)
				continue
		var idx := ai_pick_attack(0)
		if idx >= 0:
			await _sim_click(P[0].active)
			await wait(0.6)
			hud.action_chosen.emit("atk:%d" % idx)
			await wait(0.5)
			continue
		await wait(0.3)
		hud.main_pressed.emit()
		await wait(0.5)

