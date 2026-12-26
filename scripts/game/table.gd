class_name GameTable
extends RefCounted
## The 3D table: building the world, baking the card faces, the piles, and where every
## card lies.

var g: Game

const ACTIVE_Z := [1.5, -1.5]
## Where the sun stands (pitch, yaw), unless the battleground places it.
const SUN_DIR := Vector3(-58, 28, 0)
const BENCH_X := 0.0
## Where the board's centre is in art/grounds/stone/table.png, as a fraction of the picture.
const TABLE_MID := Vector2(0.5, 498.5 / 1024.0)
const BENCH_STEP := 2.0
const ACTIVE_S := 1.2
const BENCH_S := 0.9
const HAND_D := 6.0
## Depth between neighbouring cards in the hand fan.
const HAND_GAP := 0.022
## Attached Energy is drawn at this fraction of its creature's size.
const ENERGY_K := 0.62
## How high a creature lies over the table, below the cards stacked under it.
const STACK_TOP := 0.04
## How far below where the camera aims the picture sits, as a share of the screen's
## height: 5 px on a 1080 px screen.
const VIEW_DOWN := 5.0 / 1080.0
## On a small screen, the least room between the card on the stack and the screen's
## right edge (it sways a little where it floats).
const STACK_EDGE := 22.0
## Counts the times the faces are redrawn for a new language: a redraw that a later one
## has overtaken drops its pictures.
var _face_lang := 0
var deck_nodes: Array = []
## Cards of each player's deck that are on their way back onto it (GameChoices._drop_deck):
## the pile is drawn that many cards lower until they have landed.
var deck_out: Array[int] = [0, 0]
var ground: Ground = null
## How far the Active spots and the Benches lie from the centre line, and the size an
## Active creature is drawn at. A battleground may set its own (`active_z`, `bench_z`,
## `active_s`) to keep the cards off what is painted along its centre line, and move the
## piles in to keep them on its table: `pile_x` for the Ash piles and the decks (each
## deck `grave_gap` behind its Ash pile), `prize_x` for the prize cards' inner column.
var active_z := ACTIVE_Z[0]
var active_s := ACTIVE_S
var _table: Node3D = null
var _env: Environment
var _sun: DirectionalLight3D
var _floor_mat: StandardMaterial3D


func _init(game: Game) -> void:
	g = game


func build_world() -> void:
	g.cam = Camera3D.new()
	g.cam.fov = 40.0
	g.cam.near = 0.1
	g.cam.far = 120.0
	g.add_child(g.cam)
	g.cam.position = Vector3(0, 12.9, 5.7)
	g.cam.look_at(Vector3(0, 0, 1.0), Vector3.UP)
	# The whole picture sits VIEW_DOWN of the screen's height lower than the camera aims:
	# a frustum shifted up shows the same view moved down, every part by the same amount
	# (moving or tilting the camera would move the near side more than the far side).
	# The frustum is the 40 degree one `fov` describes, which the code that lays things
	# out by the camera's angle still reads.
	g.cam.projection = Camera3D.PROJECTION_FRUSTUM
	g.cam.size = 2.0 * g.cam.near * tan(deg_to_rad(g.cam.fov) * 0.5)
	g.cam.frustum_offset = Vector2(0.0, g.cam.size * VIEW_DOWN)
	g.cam.current = true
	fit_view()
	g.get_viewport().size_changed.connect(fit_view)
	g.cam_xf = g.cam.global_transform
	g.cam_q = g.cam_xf.basis.get_rotation_quaternion()

	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.015, 0.02, 0.03)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.75, 0.8, 0.95)
	env.ambient_light_energy = 0.55
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.glow_enabled = true
	env.glow_intensity = 0.9
	# Only what is brighter than white glows: a bloom over the whole screen would lay a haze
	# over every card and wash out its print (and a foil's most), which the flat preview has not.
	env.glow_bloom = 0.0
	env.glow_hdr_threshold = 1.05
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_ADDITIVE
	var we := WorldEnvironment.new()
	we.environment = env
	g.add_child(we)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = SUN_DIR
	sun.light_energy = 1.15
	sun.light_color = Color(1.0, 0.96, 0.9)
	sun.shadow_enabled = true
	sun.shadow_blur = 2.0
	sun.directional_shadow_max_distance = 40.0
	g.add_child(sun)

	var floor_m := MeshInstance3D.new()
	var fpm := PlaneMesh.new()
	fpm.size = Vector2(80, 60)
	var fmat := StandardMaterial3D.new()
	fmat.albedo_color = Color(0.02, 0.022, 0.03)
	fmat.roughness = 1.0
	fpm.material = fmat
	floor_m.mesh = fpm
	floor_m.position.y = -0.05
	g.add_child(floor_m)
	_env = env
	_sun = sun
	_floor_mat = fmat
	set_ground(g.ground_id)


## --fx: the draw effect, from the middle of the hand to your deck.
func fx_draw() -> void:
	var col: Color = DB.col("tide")
	var top := g.rules.deck_top(0)
	await g.wait(g.fx.projectile(Vector3(0, 0.6, 4.6), top + Vector3(0, 0.1, 0), col, 0.4, 2.0, 0.55))
	g.fx.deck_pulse(top, col)


## Put the table on battleground `id` ("" or an unknown name: one at random). The
## scenery is rebuilt, so this is for before the cards are dealt.
func set_ground(id: String) -> void:
	var all := Ground.ids()
	if not all.has(id):
		id = all.pick_random()
	if id == g.ground_id and (ground != null or _table != null):
		return
	g.ground_id = id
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
	_sun.rotation_degrees = SUN_DIR
	_sun.shadow_opacity = 1.0
	_floor_mat.albedo_color = Color(0.02, 0.022, 0.03)
	var gdef := Ground.load_def(g.ground_id)
	g.turn_col = Color.html(gdef.mid_color) if gdef.has("mid_color") else Game.COL_TURN
	active_z = float(gdef.get("active_z", ACTIVE_Z[0]))
	g.bench_z = float(gdef.get("bench_z", Game.BENCH_Z[0]))
	active_s = float(gdef.get("active_s", ACTIVE_S))
	var piles := Game.pile_spots(gdef)
	g.deck_pos = piles[0]
	g.grave_pos = piles[1]
	g.prize_x = float(gdef.get("prize_x", 5.55))
	if not gdef.is_empty():
		ground = Ground.new()
		g.add_child(ground)
		ground.setup(gdef, g.cam)
		if gdef.has("sky"):
			_env.background_color = ground.sky()
			_floor_mat.albedo_color = ground.sky()
		_env.ambient_light_color = ground.ambient()
		_sun.light_color = ground.sun()
		var lt := ground.light()
		if lt.has("dir"):
			_sun.rotation_degrees = Vector3(float(lt.dir[0]), float(lt.dir[1]), 0.0)
		_sun.shadow_opacity = float(lt.get("shadow", 1.0))
		var gr := ground.grade()
		if not gr.is_empty():
			_env.adjustment_enabled = true
			_env.adjustment_saturation = float(gr.get("saturation", 1.0))
			_env.adjustment_contrast = float(gr.get("contrast", 1.0))
	# The stone table lies under every battleground that has no floor of its own.
	if not gdef.has("terrain") and not gdef.has("board"):
		# A battleground may bring its own picture for the table (`floor`).
		var own: bool = gdef.has("floor")
		var ttex := load_image_tex("%s/%s/%s" % [Ground.ART, g.ground_id, gdef.floor] if own else "res://art/grounds/stone/table")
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
				tm.set_shader_parameter("vignette", float(gdef.get("floor_vignette", 1.0)))
				tm.set_shader_parameter("gain", float(gdef.get("floor_gain", 1.25)))
				if gdef.has("mid_color"):
					tm.set_shader_parameter("mid_color", Color.html(gdef.mid_color))
			tm.set_shader_parameter("center", mid)
			table.position = Vector3((0.5 - mid.x) * pm.size.x, 0, (0.5 - mid.y) * pm.size.y)
		table.material_override = tm
		g.add_child(table)
		_table = table


## Fit the camera to the screen's shape. 16:9 is the designed view; a wider screen keeps
## its height and sees more to the sides, a narrower one (4:3) keeps its width and sees
## more beyond the far rim and below the near one. Battlegrounds of the new design are
## built to fill both. (The window only takes another shape when the content scale's
## aspect is "expand"; while it is "keep" the view is always 16:9 and this changes nothing.)
## The camera always keeps its height, made taller for a narrow screen: with "keep width"
## the engine draws the view right but works out where the pointer is on the table
## (project_ray_normal, unproject_position) as if the view were 4/3 as large.
func fit_view() -> void:
	if g.cam == null:
		return
	g.cam.keep_aspect = Camera3D.KEEP_HEIGHT
	g.cam.size = 2.0 * g.cam.near * tan(deg_to_rad(g.cam.fov) * 0.5) * view_tall()
	# The hands lie along the screen's edges: back to them when its shape changes in a duel.
	if g.P.size() == 2:
		for p in 2:
			layout_hand(p, 0.0)


## How many times taller than the designed 16:9 view the screen shows the table: 1 on a
## 16:9 or wider screen, 4/3 on a 4:3 one (see fit_view). What sits at the screen's top
## and bottom edges (the hands) is placed by it.
func view_tall() -> float:
	var vs := g.get_viewport().get_visible_rect().size
	if vs.x <= 0.0 or vs.y <= 0.0:
		return 1.0
	return maxf(1.0, 16.0 / 9.0 * vs.y / vs.x)


func load_image_tex(base: String) -> Texture2D:
	return DB.art_texture_any(base)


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


## The faces baked last, kept while the game runs: the scene is loaded again after every
## game, and drawing every face again each time is what made the wait after a game.
## `_kept_lang` is the language they are drawn in; `_kept_back` the back drawn when no
## back picture could be found.
static var _kept := {}
static var _kept_lang := ""
static var _kept_back: Texture2D = null
## How long, in microseconds, each frame may spend setting faces up to be drawn: a face
## takes about 10 ms, and the loading screen should keep moving while they are drawn.
const BAKE_BUDGET := 25000
## How many cards ahead of the face being set up have their pictures being read already,
## on the resource loader's own threads: reading one takes about as long as setting a
## face up, and done in the frame's own time it would halve the faces drawn each frame.
const READ_AHEAD := 16


## Draw every card's face (or take the ones drawn before, in this language), calling
## `report` with the share done after each batch.
func bake_faces(report := Callable()) -> void:
	# The back the player chose last time; the first one if that picture has gone.
	g.back_tex = Card.load_back(Hud.card_back())
	if g.back_tex == null:
		g.back_tex = Card.load_back(Card.BACK_DEFAULT)
	if g.back_tex == null:
		g.back_tex = _kept_back
	if _kept.size() == DB.CARDS.size() and _kept_lang == I18n.lang() and g.back_tex != null:
		g.faces = _kept
		if report.is_valid():
			report.call(1.0)
		return
	var bvp: SubViewport = null
	if g.back_tex == null:
		bvp = _back_viewport()
		g.add_child(bvp)
	await _draw_faces(report, Callable())
	_kept = g.faces
	_kept_lang = I18n.lang()
	# `--faces=<dir>` saves every baked card face as a PNG, for checking card layout.
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--faces="):
			var dir := a.trim_prefix("--faces=")
			DirAccess.make_dir_recursive_absolute(dir)
			for k: String in g.faces:
				(g.faces[k] as Texture2D).get_image().save_png(dir.path_join(DB.slug(DB.card(k).get("name", k)) + ".png"))
	if bvp != null:
		g.back_tex = _bake(bvp)
		_kept_back = g.back_tex
		bvp.queue_free()


## Draw the face of every card into `faces`, a few each frame (BAKE_BUDGET) so the
## screen keeps moving, calling `report` with the share done. Stops, returning false, as
## soon as `still` (if given) returns false.
func _draw_faces(report: Callable, still: Callable) -> bool:
	var n := DB.CARDS.size()
	var next := 0
	var done := 0
	var frame := 0
	# Faces set up but not yet read: [card id, viewport, the frame it was set up in].
	var drawing: Array = []
	# Pictures being read ahead: the file -> how many faces not yet set up may show it.
	# Every read that was asked for has to be taken from the loader once (_take), also the
	# ones no face used in the end, or the loader keeps the picture for good.
	var ahead := 0
	var reading := {}
	# Reads no face waits for any more, taken once they have ended.
	var spare: Array = []
	while done < n:
		var t0 := Time.get_ticks_usec()
		while next < n and (Time.get_ticks_usec() - t0 < BAKE_BUDGET or drawing.is_empty()):
			while ahead < mini(next + READ_AHEAD, n):
				for p: String in CardFace.art_files(DB.CARDS[ahead]):
					if reading.has(p):
						reading[p] += 1
					elif ResourceLoader.load_threaded_request(p) == OK:
						reading[p] = 1
				ahead += 1
			var d: Dictionary = DB.CARDS[next]
			next += 1
			var vp := CardFace.build(d)
			g.add_child(vp)
			drawing.append([d.id, vp, frame])
			for p: String in CardFace.art_files(d):
				if reading.has(p):
					reading[p] -= 1
					if reading[p] <= 0:
						reading.erase(p)
						spare.append(p)
		await RenderingServer.frame_post_draw
		frame += 1
		spare = _take(spare, false)
		var ok: bool = not still.is_valid() or still.call()
		# A face is read once it has been drawn twice (its text laid out, then drawn).
		while not drawing.is_empty() and (not ok or frame - int(drawing[0][2]) >= 2):
			var w: Array = drawing.pop_front()
			if ok:
				UiAudit.audit_face(w[0], w[1])
				g.faces[w[0]] = _bake(w[1])
				done += 1
			(w[1] as Node).queue_free()
		if not ok:
			_take(spare + reading.keys(), true)
			return false
		if report.is_valid():
			report.call(float(done) / n)
	_take(spare + reading.keys(), true)
	return true


## Take from the resource loader the pictures in `paths` whose reading ahead has ended
## (with `wait`, all of them: waiting for the rest), and return the ones still being read.
func _take(paths: Array, wait: bool) -> Array:
	var left: Array = []
	for p: String in paths:
		if wait or ResourceLoader.load_threaded_get_status(p) != ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			ResourceLoader.load_threaded_get(p)
		else:
			left.append(p)
	return left


## Draw every face again in the language now in use, into the same `faces` (the deck
## screens share it, so they show the new pictures the next time they draw a card), and
## put the new pictures on the cards already out. The loading screen covers the redraw
## (a few seconds).
func relocalize_faces() -> void:
	_face_lang += 1
	var mine := _face_lang
	# Wait a frame first, so a change that comes in several steps redraws only once.
	await g.get_tree().process_frame
	if mine != _face_lang:
		return
	await g.cover()
	var still := func() -> bool: return mine == _face_lang
	if not await _draw_faces(func(f: float) -> void: LoadingScreen.progress(f), still):
		# A newer change of language draws them all again, under the same loading screen.
		return
	if is_same(g.faces, _kept):
		_kept_lang = I18n.lang()
	g.alt_faces.clear()
	for c: Card in _cards_out(g, []):
		if c.data.type == "unit" and not c.data.get("token", false) and (c.zone == "active" or c.zone == "bench"):
			reface(c)
		elif g.faces.has(c.data.name):
			c.set_face(g.faces[c.data.id])
	if LoadingScreen.is_up():
		await LoadingScreen.close()


## Every Card under `n`.
func _cards_out(n: Node, found: Array) -> Array:
	for ch: Node in n.get_children():
		if ch is Card:
			found.append(ch)
		else:
			_cards_out(ch, found)
	return found


func build_deck_node(p: int) -> void:
	var root := Node3D.new()
	g.add_child(root)
	root.position = g.deck_pos[p]
	var box := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(CardMesh.W * Game.PILE_S * 0.985, 1.0, CardMesh.H * Game.PILE_S * 0.985)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.5, 0.48, 0.44)
	mat.roughness = 0.9
	bm.material = mat
	box.mesh = bm
	root.add_child(box)
	var top := MeshInstance3D.new()
	top.mesh = CardMesh.get_mesh()
	for s in 2:
		top.set_surface_override_material(s, g.back_mat(p))
	top.set_surface_override_material(2, Card.edge_mat())
	top.quaternion = Card.FLAT_DOWN
	top.scale = Vector3.ONE * Game.PILE_S
	root.add_child(top)
	# No number floats over the pile: the mouse over it says how many cards it holds
	# (Controls._pile_tip), and so does the player's panel.
	deck_nodes.append({"box": box, "top": top})


## A loose face-down card, used by the shuffle animation.
func _back_card(p: int) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = CardMesh.get_mesh()
	for s in 2:
		m.set_surface_override_material(s, g.back_mat(p))
	m.set_surface_override_material(2, Card.edge_mat())
	m.quaternion = Card.FLAT_DOWN
	m.scale = Vector3.ONE * Game.PILE_S
	return m


## A stack of player `p`'s face-down cards `h` high: a block with a card back on top.
func _pile_node(p: int, h: float) -> Node3D:
	var root := Node3D.new()
	var box := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(CardMesh.W * Game.PILE_S * 0.985, 1.0, CardMesh.H * Game.PILE_S * 0.985)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.5, 0.48, 0.44)
	mat.roughness = 0.9
	bm.material = mat
	box.mesh = bm
	root.add_child(box)
	root.add_child(_back_card(p))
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
	var n: int = g.P[p].deck.size()
	if n < 2:
		return
	g.journal.note(tr("P%d shuffles their deck") % p)
	var h := deck_h(p, n)
	var dn: Dictionary = deck_nodes[p]
	dn.box.visible = false
	dn.top.visible = false
	var holder := Node3D.new()
	g.add_child(holder)
	holder.position = g.deck_pos[p]
	var gap := 0.58
	for pass_i in 1:
		var left := _pile_node(p, h * 0.5)
		var right := _pile_node(p, h * 0.5)
		var mid := _pile_node(p, 0.0)
		holder.add_child(left)
		holder.add_child(right)
		holder.add_child(mid)
		# Cut: the top half lifts off and both halves part, tilting their inner edges up.
		right.position = Vector3(0, h * 0.5, 0)
		Sfx.play("shuffle_cut")
		var tw := g.create_tween().set_parallel(true)
		tw.tween_property(left, "position", Vector3(-gap, 0.1, 0), 0.2).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tw.tween_property(left, "rotation:z", 0.2, 0.2)
		tw.tween_property(right, "position:x", gap, 0.2).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tw.tween_property(right, "position:y", 0.1, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
		tw.tween_property(right, "rotation:z", -0.2, 0.2)
		await g.wait(0.27)
		# Riffle: cards drop from each half in turn while the halves run down and the
		# middle pile builds up underneath the falling cards.
		var count := 20
		var dur := 0.46 - 0.08 * pass_i
		var run := g.create_tween().set_parallel(true)
		run.tween_method(func(v: float) -> void: _pile_set(left, v), h * 0.5, 0.0, dur)
		run.tween_method(func(v: float) -> void: _pile_set(right, v), h * 0.5, 0.0, dur)
		run.tween_method(func(v: float) -> void: _pile_set(mid, v), 0.0, h, dur + 0.08)
		var loose: Array = []
		for i in count:
			var side := -1.0 if i % 2 == 0 else 1.0
			var f := float(i) / count
			var m := _back_card(p)
			holder.add_child(m)
			loose.append(m)
			m.position = Vector3(side * (gap - 0.26), 0.2 + h * 0.5 * (1.0 - f), 0)
			m.quaternion = Quaternion(Vector3.BACK, -side * 0.42) * Card.FLAT_DOWN
			var land := Vector3(randf_range(-0.025, 0.025), h * (f + 1.0 / count) + 0.03, randf_range(-0.025, 0.025))
			var ct := g.create_tween().set_parallel(true)
			ct.tween_property(m, "position", land, 0.11).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			ct.tween_property(m, "quaternion", Quaternion(Vector3.UP, randf_range(-0.07, 0.07)) * Card.FLAT_DOWN, 0.11)
			if i % 2 == 0:
				Sfx.play("shuffle_riffle", 1.0 + f * 0.4)
			await g.wait(dur / count)
		await g.wait(0.16)
		# Square up: the ragged pile snaps into a neat block with a small bump.
		for m: MeshInstance3D in loose:
			m.queue_free()
		left.queue_free()
		right.queue_free()
		_pile_set(mid, h)
		Sfx.play("shuffle_square")
		mid.scale = Vector3(1.07, 0.93, 1.07)
		g.create_tween().tween_property(mid, "scale", Vector3.ONE, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		await g.wait(0.2)
		mid.queue_free()
	holder.queue_free()
	update_deck(p)


## How much thinner a deck is drawn than its cards would really stack.
const DECK_THIN := 2.0 / 3.0
## The far deck's edge band faces the camera and reads thicker than the same height seen from
## above: a little lower again than the size ratio alone.
const FAR_TRIM := 0.86


## How high player `p`'s deck of `n` cards is drawn. The camera looks at the far deck more from
## the side, so the band of card edges below its top card shows much taller than the near
## deck's: it is made lower by the ratio of how far down the screen an upright stick reaches
## at each deck, so the two bands look equally thick.
func deck_h(p: int, n: int) -> float:
	return n * Game.CARD_STEP * DECK_THIN * (_far_deck_k() if p == 1 else 1.0)


var _far_k := 0.0


func _far_deck_k() -> float:
	if _far_k > 0.0:
		return _far_k
	if g.cam == null or not g.cam.is_inside_tree():
		return 1.0
	var tall := func(at: Vector3) -> float:
		return (g.cam.unproject_position(at + Vector3.UP * 0.3) - g.cam.unproject_position(at)).length()
	var near: float = tall.call(g.deck_pos[0])
	var far: float = tall.call(g.deck_pos[1])
	if far <= 0.0:
		return 1.0
	_far_k = clampf(near / far * FAR_TRIM, 0.3, 1.0)
	return _far_k


func update_deck(p: int) -> void:
	var n: int = maxi(g.P[p].deck.size() - deck_out[p], 0)
	var h := deck_h(p, n)
	var dn: Dictionary = deck_nodes[p]
	dn.box.visible = n > 0
	dn.top.visible = n > 0
	dn.box.scale.y = maxf(h, 0.001)
	dn.box.position.y = h * 0.5
	dn.top.position.y = h + 0.01


func shake(amount: float) -> void:
	if not bool(Settings.get_v("graphics/shake")):
		return
	g.trauma = minf(g.trauma + amount, 1.0)


## Hold everything almost still for a few frames so an impact has weight.
func hitstop(sec: float) -> void:
	Engine.time_scale = 0.05 * Settings.time_scale()
	await g.get_tree().create_timer(sec, true, false, true).timeout
	Engine.time_scale = Settings.time_scale()


## A card hit the table at `pos`: everything lying nearby hops and rocks away from it.
func thump(pos: Vector3, power: float, skip: Card) -> void:
	for c: Card in g.rules.field_cards():
		if c == skip or c.flying:
			continue
		var d := c.position - pos
		d.y = 0.0
		var f := power / (1.0 + d.length_squared() * 0.35)
		c.kick(d.normalized() * f * 0.5 + Vector3(0, f, 0), Vector3(randf_range(-1.0, 1.0), 0, randf_range(-1.0, 1.0)) * f * 0.3)


## Prize cards sit face down in two columns on the right of each player's side.
func prize_pos(p: int, i: int) -> Vector3:
	# Each set sits the same distance from the line between the two sides (the far
	# one a touch more in table units, since it looks smaller from the camera).
	var row := (i >> 1) * 0.95
	return Vector3(g.prize_x + (i % 2) * 0.8, 0.02, Game.PRIZE_Z[0] + row if p == 0 else Game.PRIZE_Z[1] - row)


## Where a card being played waits while it resolves: the hover preview's twin on the
## right of the screen, as tall and as high up, as far in from the right edge as the
## preview is from the left.
func stack_slot() -> Array:
	const D := 8.0
	var vis := g.get_viewport().get_visible_rect().size
	var box := g.hud.preview_box()
	# The card's height inside the preview box (drawn keeping its shape).
	var tall := minf(box.size.y, box.size.x * float(CardFace.SZ.y) / float(CardFace.SZ.x))
	# Screen pixels to table units at the stack's depth: the camera's 40 degrees span
	# the screen's height, and more than that on a screen narrower than 16:9.
	var u := 2.0 * D * tan(deg_to_rad(g.cam.fov * 0.5)) * view_tall() / vis.y
	var s := tall * u / CardMesh.H
	var cx := vis.x - g.hud.preview_gap - tall * CardMesh.W / CardMesh.H * 0.5
	var cy: float = g.hud.preview_box().get_center().y
	var at := Vector3((cx - vis.x * 0.5) * u, (vis.y * 0.5 - cy) * u, -D)
	var turn := g.cam_q * Quaternion(Vector3.UP, -0.2)
	# Turned, its near edge reaches out past its place. Where that place is at the edge
	# of a small screen, the card comes back in until its edge shows whole (the preview
	# on the left does the same: Hud._place_preview).
	if g.hud.preview_k > 1.0:
		var far := 0.0
		for k: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
			var corner: Vector3 = g.cam_xf * at + turn * Vector3(k.x * CardMesh.W, k.y * CardMesh.H, 0.0) * 0.5 * s
			far = maxf(far, g.cam.unproject_position(corner).x)
		at.x -= maxf(far - (vis.x - STACK_EDGE), 0.0) * u
	return [g.cam_xf * at, turn, s]


## The hover preview's corners on screen (top-left, top-right, bottom-right, bottom-left):
## the card on the stack seen in a mirror, so the preview turns in towards the middle
## the same way and floating with it, moved to wherever its flat `box` is (the log may
## push it right). On the `right` of the screen (moved there so as not to cover the card
## it shows) it is the card on the stack itself: in its place, leaning as it leans.
func preview_quad(box: Rect2, right := false) -> PackedVector2Array:
	var st := stack_slot()
	var xf := Transform3D(Basis(st[1]).scaled(Vector3.ONE * float(st[2])), st[0]) * Card.float_xf(Card.float_t())
	var w := CardMesh.W * 0.5
	var h := CardMesh.H * 0.5
	var vis := g.get_viewport().get_visible_rect().size
	var out := PackedVector2Array()
	# The stack card's top-right becomes the preview's top-left, and so on round; on the
	# right its corners are the preview's own.
	for k: Vector2 in [Vector2(w, h), Vector2(-w, h), Vector2(-w, -h), Vector2(w, -h)]:
		if right:
			out.append(g.cam.unproject_position(xf * Vector3(-k.x, k.y, 0.0)))
		else:
			var sp := g.cam.unproject_position(xf * Vector3(k.x, k.y, 0.0))
			# (Moved to wherever its own box is.)
			out.append(Vector2(vis.x - sp.x + box.position.x - g.hud.preview_gap, sp.y + box.position.y - g.hud.preview_box().position.y))
	return out


func hand_slot(p: int, i: int, n: int, hov := -1) -> Array:
	var hh := HAND_D * tan(deg_to_rad(g.cam.fov * 0.5)) * view_tall()
	var k := float(i) - float(n - 1) * 0.5
	var radius := 16.0
	if p == 0:
		var sp := hand_step(0.54, n)
		var a := k * sp / radius
		var lp := Vector3(sin(a) * radius, -hh + 0.14 + (cos(a) - 1.0) * radius, -HAND_D)
		var roll := -a
		var s := Game.HAND_S
		if hov >= 0:
			if i == hov:
				lp.y = -hh + 1.09
				lp.z += 0.5
				roll = 0.0
				s = 0.95
			else:
				# Neighbours step aside just enough to show the hovered card whole.
				lp.x += signf(i - hov) * 0.24 / float(absi(i - hov))
		var near := _nearer(lp, (n - 1 - i) * HAND_GAP)
		return [g.cam_xf * (lp * near), g.cam_q * Quaternion(Vector3.BACK, roll), s * near]
	var sp2 := hand_step(0.36, n)
	var a2 := k * sp2 / radius
	var lp2 := Vector3(sin(a2) * radius, hh + 0.2 + (1.0 - cos(a2)) * radius, -HAND_D)
	var near2 := _nearer(lp2, i * 0.014)
	lp2 *= near2
	if g.rules.hand_open(p):
		return [g.cam_xf * lp2, g.cam_q * Quaternion(Vector3.BACK, a2), 0.42 * near2]
	return [g.cam_xf * lp2, g.cam_q * Quaternion(Vector3.BACK, PI + a2) * Quaternion(Vector3.UP, PI), 0.42 * near2]


## What to scale a hand card's place `lp` (seen from the camera) and its size by to bring
## it `by` nearer to the camera and have it look the same on screen. Cards lie over each
## other by their depth; without this a big hand's near end grows and sinks, and the fan
## is lopsided.
static func _nearer(lp: Vector3, by: float) -> float:
	return (lp.z + by) / lp.z


## How far apart the cards of a hand of `n` lie, `step` apart at most: up to HAND_WIDE
## cards the hand spreads wider with each card, past that it keeps that width and the
## cards close up.
static func hand_step(step: float, n: int) -> float:
	if n <= HAND_WIDE:
		return step
	return step * float(HAND_WIDE - 1) / float(n - 1)


## The most cards a hand spreads out for (see hand_step()).
const HAND_WIDE := 8


func slot_xf(s: Array) -> Transform3D:
	var q: Quaternion = s[1]
	var sc: float = s[2]
	return Transform3D(Basis(q).scaled(Vector3.ONE * sc), s[0])


func layout_hand(p: int, dur := 0.28) -> void:
	var hand: Array = g.P[p].hand
	var n := hand.size()
	for i in n:
		var c: Card = hand[i]
		if c.flying or c == g.drag:
			continue
		var s := hand_slot(p, i, n, g.hover_hand if p == 0 else -1)
		# The hovered card pops towards the viewer with some bounce. The rest settle
		# without overshooting: they sit only HAND_GAP apart in depth, so a card that
		# swung past its slot would pass through its neighbour.
		c.settle(s[0], s[1], s[2], dur, 0.62 if (p == 0 and i == g.hover_hand) else 1.0)
		c.calm = true


func layout_field(p: int, dur := 0.3, skip: Card = null) -> void:
	var pl: Dictionary = g.P[p]
	if pl.active != null:
		var a: Card = pl.active
		_place_stack(a, Vector3(0, 0, active_z * signf(ACTIVE_Z[p])), active_s, dur, skip,
				a.attached.size() >= VANGUARD_ICONS_FROM, _left_n(a) >= ICONS_FROM)
	var n: int = pl.bench.size()
	var icons := _bench_icons(pl.bench)
	for i in n:
		_place_stack(pl.bench[i], Vector3(BENCH_X + (i - (n - 1) * 0.5) * BENCH_STEP, 0, g.bench_z * signf(Game.BENCH_Z[p])), BENCH_S, dur, skip, icons[i][0], icons[i][1])


## Which Reserve creatures show their bound cards as icons, [right, left] each: their
## cards stay fanned out unless they would overlap something. The Crystals on the right
## turn into icons when their fan would reach the next creature's card or the cards
## fanned out on its left; if even the icons would reach those, that creature's bound
## cards on the left turn into icons too. With no creature beside it, a side turns into
## icons from ICONS_FROM cards, as the Vanguard's left does.
func _bench_icons(bench: Array) -> Array:
	var n := bench.size()
	var out: Array = []
	for c: Card in bench:
		out.append([c.attached.size() >= ICONS_FROM, _left_n(c) >= ICONS_FROM])
	for i in n - 1:
		var a: Card = bench[i]
		var b: Card = bench[i + 1]
		out[i][0] = false
		out[i + 1][1] = _left_n(b) >= ICONS_FROM
		if _reach_right(a, false) + _reach_left(b, out[i + 1][1]) <= BENCH_STEP - BENCH_GAP:
			continue
		out[i][0] = true
		if _reach_right(a, true) + _reach_left(b, false) > BENCH_STEP - BENCH_GAP:
			out[i + 1][1] = true
	if n > 0:
		out[n - 1][0] = (bench[n - 1] as Card).attached.size() >= ICONS_FROM
	return out


## How many bound cards lie on a creature's left: its Gear and bound Tactics.
func _left_n(c: Card) -> int:
	return c.charms.size() + (1 if c.tool != null else 0)


## How far out from a Reserve creature's middle its right side reaches: its card's
## edge, the fan of its Crystals, or (`icons`) the column of their icons.
func _reach_right(c: Card, icons: bool) -> float:
	var s := BENCH_S
	var na := c.attached.size()
	var edge := CardMesh.W * 0.5 * s
	if na == 0:
		return edge
	if icons:
		# (Their counts are badges on the icons, not beside them.)
		return edge + Card.ICON_D * 0.75 * s
	return (FAN_OUT + FAN * (na - 1)) * s + CardMesh.W * s * ENERGY_K * 0.5


## How far out from a Reserve creature's middle its left side reaches: its card's edge
## (or the earlier stages peeking out past it), the fan of its Gear and bound Tactics,
## or (`icons`) the column of their icons.
func _reach_left(c: Card, icons: bool) -> float:
	var s := BENCH_S
	var nl := _left_n(c)
	var edge := (CardMesh.W * 0.5 + 0.06 * c.under.size()) * s
	if nl == 0:
		return edge
	if icons:
		var left: Array = c.charms.duplicate()
		if c.tool != null:
			left.append(c.tool)
		# (Their counts are badges on the gems, not beside them.)
		return maxf(edge, CardMesh.W * 0.5 * s + Card.ICON_D * 0.75 * s)
	return maxf(edge, (GEAR_OUT + FAN * (nl - 1)) * s + CardMesh.W * s * ENERGY_K * 0.5)


## Lay out one creature with everything tucked beneath it: attached Energy fans out
## from under its right edge, Gear peeks out on the left, earlier stages out to the left
## and past the edge away from the centre line (above the opponent's creatures, below
## the player's), so they never reach over the middle of the table.
func _place_stack(c: Card, base: Vector3, s: float, dur: float, skip: Card, icons_r: bool, icons_l: bool) -> void:
	var na := c.attached.size()
	var nu := c.under.size()
	# Crystals fan out from under its right edge, each one further out lying a step lower
	# so every one shows a strip. With `icons_r` they all go under the creature instead,
	# and an icon for each kind with its count stands beside it.
	var step_r := -1.0 if icons_r else FAN * s
	for i in na:
		var e: Card = c.attached[i]
		var x := 0.0 if step_r < 0.0 else FAN_OUT * s + step_r * i
		var pos := base + Vector3(x, 0.012 + (na - 1 - i) * Game.CARD_STEP, 0.12 * s if step_r >= 0.0 else 0.0)
		_send(e, pos, s * ENERGY_K, dur, skip)
	# (A face-down creature gives nothing away.)
	c.set_bound_icons(1, _kinds(c.attached) if step_r < 0.0 and not c.hidden else [])
	# Gear peeks out on the left, and short-lived Tactic cards bound to it fan out further
	# left past the Gear, the same way (with `icons_l`, icons on the left, Gear among them).
	var nc: int = c.charms.size()
	var nl := nc + (1 if c.tool != null else 0)
	var step_l := -1.0 if icons_l else FAN * s
	if c.tool != null:
		var gx := 0.0 if icons_l else -GEAR_OUT * s
		_send(c.tool, base + Vector3(gx, 0.012 + nc * Game.CARD_STEP, 0.0 if icons_l else 0.12 * s), s * ENERGY_K, dur, skip)
	var k0 := 1 if c.tool != null else 0
	for i in nc:
		var x := 0.0 if step_l < 0.0 else -(GEAR_OUT * s + step_l * (k0 + i))
		_send(c.charms[i], base + Vector3(x, 0.012 + (nc - 1 - i) * Game.CARD_STEP, 0.12 * s if step_l >= 0.0 else 0.0), s * ENERGY_K, dur, skip)
	var left: Array = c.charms.duplicate()
	if icons_l and c.tool != null:
		left.push_front(c.tool)
	c.set_bound_icons(-1, _kinds(left) if step_l < 0.0 and not c.hidden else [])
	# Earlier stages lie above all of those.
	var nb := maxi(na, nl)
	var away := 1.0 if base.z > 0.0 else -1.0
	for j in nu:
		var u: Card = c.under[j]
		var pos := base + Vector3(-0.06 * s * (nu - j), 0.012 + (nb + j) * Game.CARD_STEP, 0.06 * s * (nu - j) * away)
		u.set_bound_icons(1, [])
		u.set_bound_icons(-1, [])
		_send(u, pos, s, dur, skip)
	# The creature rests a little above what is tucked under it: its aura is a sheet just
	# beneath it (Card.glow) and must clear the tops of the Energy and earlier stages, or
	# they cut it off once the creature is back down from an attack.
	var top := base + Vector3(0, STACK_TOP + (nb + nu) * Game.CARD_STEP, 0)
	if c.armed:
		# Lifted, a card slides up the screen: the far one leans in to match the near
		# one, which then stops as far short of the centre line on screen.
		top += Vector3(0, 0.33, 0.0 if c.owner_id == 0 else 0.3)
	_send(c, top, s, dur, skip)



## How far out from a creature's middle (at size 1) its first bound card on the right
## (a Crystal) and on the left (Gear) lies, and how far apart the fan spreads them.
const FAN_OUT := 0.5
const GEAR_OUT := 0.52
const FAN := 0.17
## From this many bound cards on a side with nothing beside it (the Vanguard's left, the
## last Reserve creature's right), they show as icons by kind.
const ICONS_FROM := 5
## The Vanguard's Crystals stay fanned out up to 6 and show as icons only past that.
const VANGUARD_ICONS_FROM := 7
## The room kept between what two Reserve creatures put out towards each other.
const BENCH_GAP := 0.04


## Bound cards counted by kind, in the order first bound: [{data, n}].
func _kinds(cards: Array) -> Array:
	var out: Array = []
	var at := {}
	for b: Card in cards:
		var id: String = b.data.id
		if at.has(id):
			out[at[id]].n += 1
		else:
			at[id] = out.size()
			out.append({"data": b.data, "n": 1})
	return out


func _send(c: Card, pos: Vector3, s: float, dur: float, skip: Card) -> void:
	var q := Card.FLAT_DOWN if c.hidden else Card.FLAT_UP
	c.home = [pos, q, s]
	if c != skip and not c.flying:
		c.settle(pos, q, s, dur)


## One browser tile for `x`: a card, or card data (a foil copy's data names its finish,
## Foils.tagged). "foil" is its version (Foils.key()), so the window shows its finish;
## "card" is the card itself, when given one.
func tile(x: Variant, on := true, tag := "") -> Dictionary:
	var d: Dictionary = (x as Card).data if x is Card else x
	var finish: String = (x as Card).finish if x is Card else String(d.get("foil", ""))
	var it := {"tex": g.faces[d.id], "on": on, "tag": tag, "foil": Foils.key(d.id, finish)}
	if x is Card:
		it.card = x
	return it


## Give a card that an effect turned into another one (a copy, a changed element, a
## tactic played as a creature) its own printed data and picture back.
func printed(c: Card) -> void:
	if c.data.has("was"):
		var d := DB.card(c.data.was)
		c.become(d, g.faces[d.id])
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
	d.weak = g.status.weak_of(c)
	d.resist = g.status.resist_of(c)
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
	var key := JSON.stringify([d.id, d.elem, d.weak, d.resist, d.get("attacks", []).map(func(k: Dictionary) -> int: return int(k.dmg))])
	var plain: Dictionary = DB.card(d.id)
	if not g.alt_faces.has(key):
		if not plain.is_empty() and key == JSON.stringify([plain.id, plain.elem, DB.weak_of(plain), DB.resist_of(plain), plain.get("attacks", []).map(func(k: Dictionary) -> int: return int(k.dmg))]):
			g.alt_faces[key] = g.faces[d.id]
		else:
			var vp := CardFace.build(d)
			g.add_child(vp)
			await g.get_tree().process_frame
			await g.get_tree().process_frame
			await RenderingServer.frame_post_draw
			if not g.alt_faces.has(key):
				g.alt_faces[key] = _bake(vp)
			vp.queue_free()
	# Only if it is still in play and still looks like that.
	if is_instance_valid(c) and (c.zone == "active" or c.zone == "bench") and c.data.id == d.id and _shown(c).hash() == d.hash():
		c.set_face(g.alt_faces[key])
