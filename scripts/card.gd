class_name Card
extends Node3D
## One physical card on the table. Owns its mesh, glow outline and stat labels, and
## knows how to move itself along curves. Game rules live in game.gd.

static var FLAT_UP := Quaternion(Vector3.RIGHT, -PI * 0.5)
static var FLAT_DOWN := Quaternion(Vector3.RIGHT, -PI * 0.5) * Quaternion(Vector3.UP, PI)
## A card this far above the table or higher casts no shadow on it.
const SHADOW_Y := 1.0

static var _shader: Shader
static var _glow_mat: ShaderMaterial
## The draw priority of see-through things that pass in front of the HP and damage
## numbers (whose own priorities are 1 to 4), so that the numbers do not show through.
const OVER_LABELS := 6
static var _glow_mesh: QuadMesh
static var _noise: NoiseTexture2D
static var _back_mat: ShaderMaterial
static var _opp_back_mat: ShaderMaterial
static var _edge_mat: ShaderMaterial

var data: Dictionary
## The foil finish this copy is printed in (Foils), or "" for the plain print. Set before
## setup(); it stays with the card whatever it turns into.
var finish := ""
var owner_id := 0
## The card's number in an online game, the same in both players' games.
var net_id := ""
## deck, hand, stack, active, bench, attached, under, prize or grave.
var zone := "deck"
var flying := false
var hp := 0
## Came into play or evolved this turn, so it cannot evolve yet.
var fresh := false
## Lifted forward, ready to attack when the player confirms.
var armed := false
## Lying face down on the field: the opponent's creatures during set-up.
var hidden := false
## A Sigil's place among its owner's, counted from 0 in the order they were dealt (the
## number it goes by is one more), or -1 for any other card.
var spot := -1
## Energy cards attached to this creature, and the earlier stages beneath it.
var attached: Array = []
var under: Array = []
## The creature this card is attached to or sits under.
var host: Card = null
## Gear card attached to this creature.
var tool: Card = null
## Short-lived Tactic cards bound to this creature (Ruby Spur, Aegis Brooch ...). Each
## is discarded at the end of the turn of the player its `ends` meta names.
var charms: Array = []
## HP when undamaged (the printed HP plus any Gear bonus).
var max_hp := 0
## Special Conditions. Poison and burn stack with anything; `cond` holds the one of
## "asleep", "paralyzed" or "confused" the creature is under, or "".
var poison := false
var burn := false
var cond := ""
## Takes no damage until its owner's next turn.
var shield := false
## Its once-per-turn ability has been used this turn.
var ability_used := false
## Short-lived effects of attacks and tactics, by name: {n, ends, skip}. See GameStatus.mark().
var marks := {}
## Damage Poison does to this creature between turns.
var poison_n := 10
## Weakness and Resistance an effect has changed ("" = as printed).
var weak_as := ""
var resist_as := ""
## Damage the last attack against this creature did.
var last_hit := 0
## The Special Conditions that attack gave it.
var last_fx: Array = []
## Attacks (by number) it may not use again while it stays in play.
var locked: Array = []
var home: Array = []
## Resting in a hand fan: the card stays flat instead of leaning into its movement, so
## it cannot tilt through the cards packed closely either side of it.
var calm := false
var _lean_k := 1.0
## Held on the mouse (GameControls): it leans into its movement further than a card
## flying on its own, so a drag feels like swinging it. Eased, so letting go does not snap.
var dragged := false
var _drag_k := 0.0
## How far the card has eased into the float a card on the stack keeps up (0 to 1).
var _float_k := 0.0

## Current velocity. Springs carry it from one move into the next, so nothing ever
## restarts from a standstill; game code may set it for recoils.
var vel := Vector3.ZERO

var lean: Node3D
var pivot: Node3D
var mesh_i: MeshInstance3D
var glow: MeshInstance3D
var hp_label: Label3D
## Hides the HP printed on the face, so the live number can be drawn in its place.
var hp_cover: MeshInstance3D
## The damage counter: a red burst on the art with the damage taken so far. Damage never
## changes the HP shown on the card; it piles up here instead.
var dmg_disc: Node3D
var dmg_label: Label3D
var _labels_on := true
## While true (the Sigil window is open) no card shows its HP or damage numbers, which
## are drawn over everything; each keeps whether it would, for when it is false again.
static var hush := false
var face_tex: Texture2D

var _move_tw: Tween
var _glow_tw: Tween
var _fx_tw: Tween
var _pivot_tw: Tween
var _glow_strength := 0.0
var _hot := false
## The glowing orb an Energy card turns into while it is dragged over the table.
var orb: MeshInstance3D
var _orb_on := false
var _orb_t := 0.0
var _orb_tw: Tween
static var _orb_mat: ShaderMaterial
static var _orb_mesh: QuadMesh
static var _seal_mesh: QuadMesh
static var _seal_small_mesh: QuadMesh
static var _wave_mat: ShaderMaterial
static var _wave_mesh: QuadMesh
## The look of the Special Conditions the creature is under (shaders/ailment.gdshader).
## `_ail` is how strongly each shows now, `_ail_to` where it is heading: poison, burn,
## asleep, paralyzed, confused.
var ailment: MeshInstance3D
var _ail: Array[float] = [0.0, 0.0, 0.0, 0.0, 0.0]
var _ail_to: Array[float] = [0.0, 0.0, 0.0, 0.0, 0.0]
const AILMENTS := ["poison", "burn", "asleep", "paralyzed", "confused"]
## The look of its shield and of the marks attacks and tactics have left on it
## (shaders/aura.gdshader), kept the same way. GameStatus.MARK_LOOK says which mark has which.
var aura: MeshInstance3D
var _aura: Array[float] = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
var _aura_to: Array[float] = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
const AURAS := ["shield", "veil", "armour", "power", "weaken", "blind", "disarm", "seal", "spent", "root", "bond", "attune"]
static var _over_mesh: QuadMesh
static var _over_mats := {}
var _hot_tw: Tween
var _dim := 0.0

var _spring := false
var _tp := Vector3.ZERO
var _tq := Quaternion.IDENTITY
var _ts := 1.0
var _freq := 3.5
var _damp := 0.74
var _avel := Vector3.ZERO
var _svel := 0.0
var _lean_v := Vector3.ZERO
var _last_pos := Vector3.ZERO
var _fresh := true


static func noise() -> NoiseTexture2D:
	if _noise == null:
		var n := FastNoiseLite.new()
		n.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
		n.frequency = 0.012
		n.fractal_octaves = 3
		_noise = NoiseTexture2D.new()
		_noise.noise = n
		_noise.width = 256
		_noise.height = 256
		_noise.seamless = true
	return _noise


static var _lit_ready := false

## Whether cards take the battleground's light (the "Battlefield light on cards"
## setting) or are self-lit and show their printed colours. The card shader reads it
## from a global, which has to exist before the shader is first loaded.
static func set_lit(on: bool) -> void:
	if _lit_ready:
		RenderingServer.global_shader_parameter_set("card_lit", on)
	else:
		RenderingServer.global_shader_parameter_add("card_lit", RenderingServer.GLOBAL_VAR_TYPE_BOOL, on)
		_lit_ready = true


static func card_shader() -> Shader:
	if _shader == null:
		if not _lit_ready:
			set_lit(Hud.cards_lit())
		_shader = load("res://shaders/card.gdshader")
	return _shader


## The folder of card backs (one picture each) and the one a new player starts with.
const BACK_DIR := "res://art/back"
const BACK_DEFAULT := "golden_star"


## Every card back there is a picture for: the first one, then the rest by name.
static func back_ids() -> Array:
	var out: Array = []
	for f: String in DirAccess.get_files_at(DB.disk_path(BACK_DIR)):
		if f.get_extension() in ["png", "jpg", "webp"] and f.get_basename() != BACK_DEFAULT:
			out.append(f.get_basename())
	out.sort()
	out.push_front(BACK_DEFAULT)
	return out


## What a card back is called on screen (its file name: azure_vortex -> Azure Vortex).
static func back_title(id: String) -> String:
	return I18n.t("Classic") if id == "back" else id.capitalize()


static func load_back(id: String) -> Texture2D:
	for ext in [".png", ".jpg", ".webp"]:
		var gp := DB.disk_path("%s/%s%s" % [BACK_DIR, id, ext])
		if FileAccess.file_exists(gp):
			var img := Image.load_from_file(gp)
			if img != null:
				img.generate_mipmaps()
				return ImageTexture.create_from_image(img)
	return null


## Put another back on every card: they all share one material.
static func set_back(back: Texture2D) -> void:
	if back != null:
		back_mat(back).set_shader_parameter("albedo_tex", back)


static func back_mat(back: Texture2D) -> ShaderMaterial:
	if _back_mat == null:
		_back_mat = ShaderMaterial.new()
		_back_mat.shader = card_shader()
		_back_mat.set_shader_parameter("albedo_tex", back)
		_back_mat.set_shader_parameter("noise_tex", noise())
	return _back_mat


## The back of the opponent's cards in an online game: the one they chose. One material
## for all of them, apart from this player's own, which the settings may change.
static func opp_back_mat(back: Texture2D) -> ShaderMaterial:
	if _opp_back_mat == null:
		_opp_back_mat = ShaderMaterial.new()
		_opp_back_mat.shader = card_shader()
		_opp_back_mat.set_shader_parameter("noise_tex", noise())
	_opp_back_mat.set_shader_parameter("albedo_tex", back)
	return _opp_back_mat


static func edge_mat() -> ShaderMaterial:
	if _edge_mat == null:
		_edge_mat = ShaderMaterial.new()
		_edge_mat.shader = card_shader()
		_edge_mat.set_shader_parameter("use_tex", false)
		_edge_mat.set_shader_parameter("tint", Color(0.02, 0.02, 0.03))
		_edge_mat.set_shader_parameter("noise_tex", noise())
	return _edge_mat


func setup(d: Dictionary, face: Texture2D, back: ShaderMaterial) -> void:
	data = d
	face_tex = face
	hp = d.get("hp", 0)
	max_hp = hp

	lean = Node3D.new()
	add_child(lean)
	pivot = Node3D.new()
	lean.add_child(pivot)

	mesh_i = MeshInstance3D.new()
	mesh_i.mesh = CardMesh.get_mesh()
	var fm: ShaderMaterial
	if finish != "":
		fm = Foils.card_material(d.id, finish, face)
	else:
		fm = ShaderMaterial.new()
		fm.shader = card_shader()
		fm.set_shader_parameter("albedo_tex", face)
		fm.set_shader_parameter("noise_tex", noise())
	mesh_i.set_surface_override_material(0, fm)
	mesh_i.set_surface_override_material(1, back)
	mesh_i.set_surface_override_material(2, edge_mat())
	var col: Color = DB.col(d.elem)
	mesh_i.set_instance_shader_parameter("burn", Vector3(col.r, col.g, col.b).lerp(Vector3(1.0, 0.5, 0.15), 0.5))
	pivot.add_child(mesh_i)

	if _glow_mesh == null:
		_glow_mesh = QuadMesh.new()
		_glow_mesh.size = Vector2(2.0, 2.5)
		_glow_mat = ShaderMaterial.new()
		_glow_mat.shader = load("res://shaders/glow.gdshader")
		_glow_mat.set_shader_parameter("quad_size", _glow_mesh.size)
		_glow_mat.set_shader_parameter("card_size", Vector2(CardMesh.W, CardMesh.H))
		_glow_mat.set_shader_parameter("radius", CardMesh.R)
	glow = MeshInstance3D.new()
	glow.mesh = _glow_mesh
	glow.material_override = _glow_mat
	glow.position = Vector3(0, 0, -CardMesh.T * 0.7)
	glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	glow.visible = false
	pivot.add_child(glow)

	if d.type == "unit":
		_make_labels()


func _process(dt: float) -> void:
	# The icons of its bound cards stay off while the card is in the air (it rears up and
	# slams down as it ascends, lunges to attack ...) and come back once it has landed.
	if not _icons.is_empty():
		for box: Node3D in _icons.values():
			box.visible = not flying
	if dt > 0.0:
		if _fresh:
			_fresh = false
			_last_pos = position
		if _spring and not _tweening():
			_integrate(minf(dt, 0.1))
		else:
			vel = (position - _last_pos) / dt
			if vel.length_squared() > 3600.0:
				vel = Vector3.ZERO
		_last_pos = position
		# Lean into travel: a card in the air tips with its (smoothed) velocity. Cards
		# lying on the table stay flat so they never cut into it.
		_lean_v = _lean_v.lerp(vel, 1.0 - exp(-dt * 12.0))
		var lv := quaternion.inverse() * _lean_v
		_lean_k = move_toward(_lean_k, 0.0 if calm else 1.0, dt * 10.0)
		_drag_k = move_toward(_drag_k, 1.0 if dragged else 0.0, dt * 3.0)
		var k := 0.045 * (1.0 + 1.2 * _drag_k) * smoothstep(0.1, 1.0, position.y) * _lean_k
		var most := 0.5 + 0.3 * _drag_k
		lean.quaternion = Quaternion(Vector3.UP, clampf(lv.x * k, -most, most)) * Quaternion(Vector3.RIGHT, clampf(-lv.y * k, -most, most))
		# A card waiting on the stack floats, easing in as it arrives and out as it leaves.
		var fk := _float_k
		_float_k = move_toward(_float_k, 1.0 if zone == "stack" else 0.0, dt * 1.5)
		# A foil there swings its finish as the hover preview does (shaders/card_foil.gdshader).
		if finish != "" and _float_k != fk:
			mesh_i.set_instance_shader_parameter("sway", smoothstep(0.0, 1.0, _float_k))
		if _float_k > 0.0:
			var f := float_xf(float_t())
			var e := smoothstep(0.0, 1.0, _float_k)
			lean.position = f.origin * e
			lean.quaternion = Quaternion.IDENTITY.slerp(f.basis.get_rotation_quaternion(), e) * lean.quaternion
		elif lean.position != Vector3.ZERO:
			lean.position = Vector3.ZERO
	# Only a card lying on the table, or lifted just off it, shadows the table. Higher up
	# (hand, stack, mid-flight) its shadow would land far from it, a dark slab adrift on
	# the field.
	var want := GeometryInstance3D.SHADOW_CASTING_SETTING_ON if position.y < SHADOW_Y else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if mesh_i != null and mesh_i.cast_shadow != want:
		mesh_i.cast_shadow = want
	if ailment != null and _ail != _ail_to:
		_ail_step(dt)
	if aura != null and _aura != _aura_to:
		_aura_step(dt)


## The HP and damage labels a creature card carries.
func _make_labels() -> void:
	# The creature's HP (higher than printed if something raises it), drawn over the pill
	# in the card's top-right corner. Damage does not lower it: see the damage counter.
	hp_cover = MeshInstance3D.new()
	var qm := QuadMesh.new()
	# The inside of the HP plate (CardFace.HP_RECT less its 2px rim), in the card's units.
	qm.size = (CardFace.HP_RECT.size - Vector2(4, 4)) * CardMesh.W / CardFace.SZ.x
	var cm := StandardMaterial3D.new()
	cm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	cm.albedo_color = CardFace.HP_PLATE
	qm.material = cm
	hp_cover.mesh = qm
	# Or it would throw a small square of shadow on the table from a card in the hand.
	hp_cover.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	hp_cover.position = Vector3(0.460, 0.777, CardMesh.T * 0.5 + 0.002)
	pivot.add_child(hp_cover)
	hp_label = Label3D.new()
	hp_label.font = CardFace.hp_font()
	# As big on the card as the printed number under it.
	hp_label.pixel_size = 0.0023
	hp_label.font_size = roundi(CardFace.HP_FS * CardMesh.W / CardFace.SZ.x / hp_label.pixel_size)
	hp_label.outline_size = 8
	hp_label.outline_modulate = Color(0, 0, 0, 0.95)
	hp_label.double_sided = false
	hp_label.shaded = false
	# The numbers are drawn after the card's own overlays (its Special Conditions and
	# marks lie over its face, nearer the camera than them): see-through things of a
	# higher priority are drawn later whatever their distance. A Label3D's outline has a
	# priority of its own, -1 unless set, which put it under those overlays.
	hp_label.render_priority = 2
	hp_label.outline_render_priority = 1
	# On the middle of its cover. A Label3D centres a line by the fonts its letters are
	# drawn in, which already puts these digits in the middle (measured: within a pixel of
	# the face); CardFace.center_shift is for 2D Labels and would put them 4px low.
	hp_label.position = Vector3(0.460, 0.777, CardMesh.T * 0.5 + 0.004)
	pivot.add_child(hp_label)
	# The damage counter, in the top right of the art.
	dmg_disc = make_counter()
	dmg_disc.position = COUNTER_AT
	pivot.add_child(dmg_disc)
	dmg_label = dmg_disc.get_node("label")
	refresh_stats()


## Where the damage counter sits on the card, and where it sits while it is shown big
## (moved in a little, so that the bigger counter stays inside the card's edges).
const COUNTER_AT := Vector3(0.40, 0.50, CardMesh.T * 0.5 + 0.003)
const COUNTER_BIG_AT := Vector3(0.33, 0.43, CardMesh.T * 0.5 + 0.003)
const COUNTER_BIG := 1.55
## The counter's picture (art/ui/damage_counter.png: a jagged impact burst in the middle
## of a square, the room round it left for the glow) is drawn COUNTER_ART wide, and the
## glow's own square (damage_counter_glow.png) COUNTER_GLOW times that. Both pictures and
## these numbers come from tools/make_damage_counter.py.
const COUNTER_ART := 0.434
const COUNTER_GLOW := 1.7
## The number on it: the letters' size for one or two digits, three, and more. From three
## digits on the burst itself is COUNTER_WIDE times as large, so that a big number still
## lies on its red middle and can be read.
const COUNTER_FS: Array[int] = [62, 56, 44]
const COUNTER_WIDE := 1.18
static var _counter_tex: Texture2D
var _counter_tw: Tween
var _counter_big := false
var _live_tw: Tween
var _live := 0.0
static var _halo_mat: ShaderMaterial
static var _halo_mesh: QuadMesh


## The counter's picture, with smaller copies of itself for when it is drawn small.
static func counter_tex() -> Texture2D:
	if _counter_tex == null:
		var img := (load("res://art/ui/damage_counter.png") as Texture2D).get_image()
		img.generate_mipmaps()
		_counter_tex = ImageTexture.create_from_image(img)
	return _counter_tex


## A damage counter: a red burst with a number (its Label3D is named "label"),
## facing +z. On a card it is `dmg_disc`; Pass the Wound lifts copies of it off the
## cards and onto the mouse.
static func make_counter(text := "") -> Node3D:
	var root := Node3D.new()
	# The light round it while it can be picked up or is held (counter_live), hidden
	# until then.
	if _halo_mat == null:
		_halo_mat = ShaderMaterial.new()
		_halo_mat.shader = load("res://shaders/counter_glow.gdshader")
		_halo_mat.set_shader_parameter("away", load("res://art/ui/damage_counter_glow.png"))
		_halo_mesh = QuadMesh.new()
		_halo_mesh.size = Vector2.ONE * COUNTER_ART * COUNTER_GLOW
	var halo := MeshInstance3D.new()
	halo.name = "halo"
	halo.mesh = _halo_mesh
	halo.material_override = _halo_mat
	halo.position.z = -0.0012
	halo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	halo.visible = false
	root.add_child(halo)
	var face := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE * COUNTER_ART
	var fm := StandardMaterial3D.new()
	fm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	fm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	fm.albedo_texture = counter_tex()
	fm.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	fm.render_priority = 2
	quad.material = fm
	face.mesh = quad
	face.position.z = 0.001
	face.name = "face"
	face.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(face)
	var lb := Label3D.new()
	lb.name = "label"
	lb.font = CardFace.card_title_font()
	lb.pixel_size = 0.0023
	lb.outline_size = 16
	lb.outline_modulate = Color(0.2, 0.0, 0.0, 0.95)
	lb.double_sided = false
	lb.shaded = false
	lb.render_priority = 4
	lb.outline_render_priority = 3
	root.add_child(lb)
	set_counter_text(root, text)
	return root


## Write `text` (a number) on counter `node`. One or two digits are as large as the
## burst's red middle takes; from three digits on the burst grows and the letters shrink
## a little, so that the whole number still lies on the red.
static func set_counter_text(node: Node3D, text: String) -> void:
	var lb: Label3D = node.get_node("label")
	var wide := text.length() >= 3
	lb.font_size = COUNTER_FS[clampi(text.length() - 2, 0, COUNTER_FS.size() - 1)]
	lb.outline_size = roundi(16.0 * lb.font_size / COUNTER_FS[0])
	lb.position = Vector3(0, -CardFace.center_shift(lb.font, lb.font_size, "80") * lb.pixel_size, 0.004)
	lb.text = text
	var k := Vector3.ONE * (COUNTER_WIDE if wide else 1.0)
	(node.get_node("face") as Node3D).scale = k
	(node.get_node("halo") as Node3D).scale = k


## Where the counter sits now. Shown big with three digits or more (when the burst is
## larger still), it moves in a little further, to stay on the card.
func _counter_home() -> Vector3:
	if not _counter_big:
		return COUNTER_AT
	return COUNTER_BIG_AT - (Vector3(0.045, 0.03, 0.0) if dmg_label.text.length() >= 3 else Vector3.ZERO)


## Show the damage counter big (true), to be picked up and dragged (Pass the Wound),
## or at its usual size again (false).
func big_counter(on: bool) -> void:
	if dmg_disc == null:
		return
	if _counter_tw != null and _counter_tw.is_valid():
		_counter_tw.kill()
	_counter_big = on
	_counter_tw = create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_counter_tw.tween_property(dmg_disc, "scale", Vector3.ONE * (COUNTER_BIG if on else 1.0), 0.22)
	_counter_tw.tween_property(dmg_disc, "position", _counter_home(), 0.22)
	if not on:
		counter_live(false)


## Light up counter `node` (made by make_counter): `live` 0 to 1 for one that can be
## picked up, `held` for one on the mouse.
static func light_counter(node: Node3D, live: float, held := 0.0) -> void:
	var halo: MeshInstance3D = node.get_node("halo")
	halo.visible = live > 0.0 or held > 0.0
	halo.set_instance_shader_parameter("live", live)
	halo.set_instance_shader_parameter("held", held)


## Draw counter `node` over everything, whatever is nearer the camera: the one held on
## the mouse, so that no card it passes over hides it.
static func counter_on_top(node: Node3D) -> void:
	var halo: MeshInstance3D = node.get_node("halo")
	var top := ShaderMaterial.new()
	top.shader = Shader.new()
	top.shader.code = (_halo_mat.shader as Shader).code.replace("depth_draw_never", "depth_draw_never, depth_test_disabled")
	top.set_shader_parameter("away", _halo_mat.get_shader_parameter("away"))
	top.render_priority = 10
	halo.material_override = top
	var m: StandardMaterial3D = (node.get_node("face") as MeshInstance3D).mesh.surface_get_material(0)
	m.no_depth_test = true
	m.render_priority = 12
	var lb: Label3D = node.get_node("label")
	lb.no_depth_test = true
	lb.outline_render_priority = 13
	lb.render_priority = 14


## Mark this card's damage counter as one that can be picked up (true) or not.
func counter_live(on: bool) -> void:
	if dmg_disc == null or (_live == (1.0 if on else 0.0) and (_live_tw == null or not _live_tw.is_valid())):
		return
	if _live_tw != null and _live_tw.is_valid():
		_live_tw.kill()
	_live_tw = create_tween()
	_live_tw.tween_method(func(x: float) -> void:
		_live = x
		light_counter(dmg_disc, x)
	, _live, 1.0 if on else 0.0, 0.2)


## Turn this card into card `d` with picture `face`: a creature copying another, or a
## tactic card that is played as a creature. GameTable.printed() turns it back.
func become(d: Dictionary, face: Texture2D) -> void:
	data = d
	face_tex = face
	var fm := mesh_i.get_surface_override_material(0) as ShaderMaterial
	fm.set_shader_parameter("albedo_tex", face)
	# A foil lays its finish over the parts of the face it now shows.
	if finish != "":
		Foils.apply(fm, d.id, finish, face)
	if d.type == "unit" and hp_label == null:
		_make_labels()
	set_labels(d.type == "unit")
	if d.type == "unit":
		refresh_stats()


## The card's version for the HUD's preview (Foils.key()): its name, with its finish.
func foil_key() -> String:
	return Foils.key(data.id, finish)


## Change the picture on the card's face, leaving the card what it is.
func set_face(face: Texture2D) -> void:
	if face == null or face == face_tex:
		return
	face_tex = face
	(mesh_i.get_surface_override_material(0) as ShaderMaterial).set_shader_parameter("albedo_tex", face)


func refresh_stats() -> void:
	if hp_label == null:
		return
	hp_label.text = str(max_hp)
	hp_label.modulate = Color(0.6, 1.0, 0.7) if max_hp > int(data.get("hp", max_hp)) else Color.WHITE
	var dmg := max_hp - hp
	set_counter_text(dmg_disc, str(dmg))
	if _counter_big and (_counter_tw == null or not _counter_tw.is_running()):
		dmg_disc.position = _counter_home()
	dmg_disc.visible = _labels_on and dmg > 0 and not hush


## Show the Special Conditions in `list` (names from AILMENTS) on the card; the ones
## not in it fade away.
func set_ailments(list: Array) -> void:
	for i in AILMENTS.size():
		_ail_to[i] = 1.0 if list.has(AILMENTS[i]) else 0.0
	if ailment == null and not list.is_empty():
		ailment = _overlay("res://shaders/ailment.gdshader", 0.012)


## Show the looks in `list` (names from AURAS) on the card: its shield and its marks.
func set_auras(list: Array) -> void:
	for i in AURAS.size():
		_aura_to[i] = 1.0 if list.has(AURAS[i]) else 0.0
	if aura == null and not list.is_empty():
		aura = _overlay("res://shaders/aura.gdshader", 0.009)


## A quad over the card's face drawn with `shader`, larger than the card.
func _overlay(shader: String, lift: float) -> MeshInstance3D:
	if _over_mesh == null:
		_over_mesh = QuadMesh.new()
		_over_mesh.size = Vector2(2.3, 3.0)
	if not _over_mats.has(shader):
		var m := ShaderMaterial.new()
		m.shader = load(shader)
		m.set_shader_parameter("noise_tex", noise())
		m.set_shader_parameter("quad_size", _over_mesh.size)
		m.set_shader_parameter("card_size", Vector2(CardMesh.W, CardMesh.H))
		m.set_shader_parameter("radius", CardMesh.R)
		_over_mats[shader] = m
	var o := MeshInstance3D.new()
	o.mesh = _over_mesh
	o.material_override = _over_mats[shader]
	o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	o.position = Vector3(0, 0, CardMesh.T * 0.5 + lift)
	o.set_instance_shader_parameter("seed", randf() * 20.0)
	o.visible = false
	pivot.add_child(o)
	return o


## Move every look in `now` towards `to`. Returns whether any of them still shows.
static func _fade(now: Array[float], to: Array[float], dt: float) -> bool:
	var any := false
	for i in now.size():
		# A look comes on quickly and takes a moment to clear.
		now[i] = move_toward(now[i], to[i], dt * (3.5 if to[i] > now[i] else 2.2))
		any = any or now[i] > 0.0
	return any


func _ail_step(dt: float) -> void:
	ailment.visible = _fade(_ail, _ail_to, dt)
	ailment.set_instance_shader_parameter("ail", Vector4(_ail[0], _ail[1], _ail[2], _ail[3]))
	ailment.set_instance_shader_parameter("confused", _ail[4])


func _aura_step(dt: float) -> void:
	aura.visible = _fade(_aura, _aura_to, dt)
	for g in 3:
		aura.set_instance_shader_parameter("g%d" % (g + 1), Vector4(_aura[g * 4], _aura[g * 4 + 1], _aura[g * 4 + 2], _aura[g * 4 + 3]))


## The icons beside a creature for the cards bound to it when fanned out they would
## overlap something (GameTable._place_stack): one per kind, a quarter of it over the
## card's edge, in a column centred on the card's right side (Crystals, `side` 1: the
## art in a round glass marble) or its left side (bound Tactics and Gear, `side` -1: the
## art in a cut gem like a bound card's seal). From two of a kind, "×N" is a badge on
## the icon's lower right corner, so a column never reaches past its icons. They do
## not glow, and shrink only when too many kinds to fit down the card.
## `groups` are {data, n}; [] takes them away.
const ICON_D := 0.4
var _icons := {}
var _icon_key := {}


func set_bound_icons(side: int, groups: Array) -> void:
	var key := ",".join(groups.map(func(gr: Dictionary) -> String: return "%s×%d" % [gr.data.id, gr.n]))
	if _icon_key.get(side, "") == key:
		return
	_icon_key[side] = key
	if _icons.has(side):
		(_icons[side] as Node).queue_free()
		_icons.erase(side)
	if groups.is_empty() or pivot == null:
		return
	var box := Node3D.new()
	box.visible = not flying
	_icons[side] = box
	pivot.add_child(box)
	var n := groups.size()
	const GAP := 0.03
	var d := minf(ICON_D, (CardMesh.H - GAP * (n - 1)) / n)
	var step := d + GAP
	var x := side * (CardMesh.W * 0.5 + d * 0.25)
	for i in n:
		var gr: Dictionary = groups[i]
		var y := ((n - 1) * 0.5 - i) * step
		var gem := MeshInstance3D.new()
		var q := QuadMesh.new()
		# The seal's stone is 0.405 of its quad across (seal.gdshader R).
		# The marble fills 0.96 of its quad, the gem 0.405 (seal.gdshader).
		q.size = Vector2.ONE * d / (0.96 if side > 0 else 0.405)
		gem.mesh = q
		var sm := ShaderMaterial.new()
		sm.shader = load("res://shaders/seal.gdshader")
		sm.render_priority = OVER_LABELS
		sm.set_shader_parameter("noise_tex", noise())
		sm.set_shader_parameter("marble", side > 0)
		sm.set_shader_parameter("gem", side < 0)
		sm.set_shader_parameter("halo_k", 0.0)
		var art := CardFace.load_art(gr.data)
		sm.set_shader_parameter("has_art", art != null)
		if art != null:
			sm.set_shader_parameter("art_tex", art)
			sm.set_shader_parameter("art_aspect", float(art.get_width()) / float(art.get_height()))
		gem.material_override = sm
		gem.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		gem.set_instance_shader_parameter("color", DB.col(gr.data.elem) if DB.typed(gr.data.elem) else UiKit.GOLD)
		gem.set_instance_shader_parameter("appear", 1.0)
		gem.position = Vector3(x, y, CardMesh.T * 0.5 + 0.02)
		box.add_child(gem)
		var lb := Label3D.new()
		lb.font = CardFace.card_title_font()
		# The count keeps its size when the icons shrink (too many kinds), to stay readable.
		lb.font_size = 80
		lb.pixel_size = 0.0023
		lb.outline_size = 22
		lb.outline_modulate = Color(0, 0, 0, 0.95)
		lb.double_sided = false
		lb.shaded = false
		lb.render_priority = OVER_LABELS + 2
		lb.outline_render_priority = OVER_LABELS + 1
		# A lone card needs no count: only "×2" and up are written on its icon.
		lb.text = "×%d" % int(gr.n) if int(gr.n) > 1 else ""
		lb.position = Vector3(x + d * 0.3, y - d * 0.3, CardMesh.T * 0.5 + 0.022)
		box.add_child(lb)


func set_labels(v: bool) -> void:
	if hp_label != null:
		_labels_on = v
		hp_label.visible = v and not hush
		hp_cover.visible = v and not hush
		dmg_disc.visible = v and max_hp - hp > 0 and not hush


## Show or hide every card's numbers at once (Card.hush).
static func hush_labels(cards: Array, on: bool) -> void:
	hush = on
	for c: Variant in cards:
		if is_instance_valid(c):
			(c as Card).set_labels((c as Card)._labels_on)


## The slow drift of a card held up in the air, in the card's own frame at time `t`
## seconds: a gentle rise and fall while it rocks a little about both axes. The card on
## the stack and the hover preview (GameTable.preview_quad) share it, in step.
static func float_xf(t: float) -> Transform3D:
	var q := Quaternion(Vector3.RIGHT, 0.012 * sin(t * 0.62)) * Quaternion(Vector3.UP, 0.01 * sin(t * 0.45 + 1.1))
	return Transform3D(Basis(q), Vector3(0.0, 0.008 * sin(t * 0.85), 0.0))


## The clock the float runs on.
static func float_t() -> float:
	return float(Time.get_ticks_msec()) * 0.001


func stop() -> void:
	if _move_tw != null and _move_tw.is_valid():
		_move_tw.kill()


func _tweening() -> bool:
	return _move_tw != null and _move_tw.is_valid() and _move_tw.is_running()


## Whether the card is on its way somewhere: thrown, flown along a curve, or still
## springing towards a place well away from where it is (a creature lifted to attack only
## rises a little, and counts as still).
func in_motion() -> bool:
	return flying or _tweening() or (_spring and position.distance_squared_to(_tp) > 0.25)


func _rest() -> void:
	vel = Vector3.ZERO
	_avel = Vector3.ZERO
	_svel = 0.0


func _aim(pos: Vector3, quat: Quaternion, scl: float) -> void:
	_tp = pos
	_tq = quat
	_ts = scl
	_spring = true


## Damped spring, integrated in small steps so it stays stable through frame hitches.
func _integrate(dt: float) -> void:
	var steps := int(ceil(dt / 0.006))
	var h := dt / steps
	var w := TAU * _freq
	var k := w * w
	var c := 2.0 * _damp * w
	var s := scale.x
	var q := quaternion
	var pos := position
	for i in steps:
		vel += (k * (_tp - pos) - c * vel) * h
		pos += vel * h
		_svel += (k * (_ts - s) - c * _svel) * h
		s += _svel * h
		var dq := _tq * q.inverse()
		if dq.w < 0.0:
			dq = -dq
		var axis := Vector3(dq.x, dq.y, dq.z)
		var sl := axis.length()
		var err := Vector3.ZERO
		if sl > 0.00001:
			err = axis / sl * (2.0 * atan2(sl, dq.w))
		_avel += (k * err - c * _avel) * h
		var al := _avel.length()
		if al > 0.00001:
			q = (Quaternion(_avel / al, al * h) * q).normalized()
	if pos.y < 0.01:
		pos.y = 0.01
		vel.y = maxf(vel.y, 0.0)
	position = pos
	quaternion = q
	scale = Vector3.ONE * maxf(s, 0.01)


## Spring towards a pose, keeping whatever momentum the card already has. `dur` is
## roughly how long it takes to get there; lower `damp` overshoots more before settling.
## Safe to call every frame with a moving target (dragging).
func settle(pos: Vector3, quat: Quaternion, scl: float, dur := 0.3, damp := 0.74) -> void:
	if _tweening():
		_move_tw.kill()
		vel = vel.limit_length(12.0)
	_aim(pos, quat, scl)
	_freq = clampf(1.0 / maxf(dur, 0.05), 2.0, 9.0)
	_damp = damp


## Teleport to a pose and stay there.
func snap(pos: Vector3, quat: Quaternion, scl: float) -> void:
	stop()
	position = pos
	quaternion = quat
	scale = Vector3.ONE * scl
	_last_pos = pos
	_aim(pos, quat, scl)
	_rest()


## Shove a resting card; its spring brings it back.
func kick(impulse: Vector3, spin := Vector3.ZERO) -> void:
	if _spring and not _tweening():
		vel += impulse
		_avel += spin


## Move along a quadratic curve. `arc` offsets the curve's control point from the midpoint.
func move(pos: Vector3, quat: Quaternion, scl: float, dur: float, arc := Vector3.ZERO, trans := Tween.TRANS_CUBIC, ease := Tween.EASE_OUT) -> void:
	stop()
	calm = false
	_aim(pos, quat, scl)
	var p0 := position
	var q0 := quaternion
	var s0 := scale.x
	var ctrl := (p0 + pos) * 0.5 + arc
	_move_tw = create_tween()
	_move_tw.tween_method(func(t: float) -> void:
		var u := 1.0 - t
		position = u * u * p0 + 2.0 * u * t * ctrl + t * t * pos
		quaternion = q0.slerp(quat, clampf(t, 0.0, 1.0))
		scale = Vector3.ONE * maxf(lerpf(s0, scl, t), 0.01)
	, 0.0, 1.0, dur).set_trans(trans).set_ease(ease)
	_move_tw.tween_callback(_rest)


## move() onto a pile (the Ashes): the card lands flat on `pos`, the top of the pile,
## without cutting into it. It has turned to `quat` by three quarters of the way, and on
## the way down its lowest corner (lean included) is kept above `pos`.
func land(pos: Vector3, quat: Quaternion, scl: float, dur: float, arc := Vector3.ZERO, trans := Tween.TRANS_CUBIC, ease := Tween.EASE_IN_OUT) -> void:
	stop()
	calm = false
	_aim(pos, quat, scl)
	var p0 := position
	var q0 := quaternion
	var s0 := scale.x
	var ctrl := (p0 + pos) * 0.5 + arc
	_move_tw = create_tween()
	_move_tw.tween_method(func(t: float) -> void:
		var u := 1.0 - t
		var at := u * u * p0 + 2.0 * u * t * ctrl + t * t * pos
		quaternion = q0.slerp(quat, smoothstep(0.0, 0.75, t))
		var s := maxf(lerpf(s0, scl, t), 0.01)
		scale = Vector3.ONE * s
		# How far below its middle the card reaches, tipped as it is now.
		var b := Basis(quaternion * lean.quaternion)
		var reach := s * (CardMesh.W * 0.5 * absf(b.x.y) + CardMesh.H * 0.5 * absf(b.y.y))
		at.y = lerpf(at.y, maxf(at.y, pos.y + reach), smoothstep(0.3, 0.7, t))
		position = at
	, 0.0, 1.0, dur).set_trans(trans).set_ease(ease)
	_move_tw.tween_callback(_rest)


## One unbroken flight to `pos` that passes through `mid` halfway: the card turns to
## `mid_q` (and grows to `mid_s`) on the way in, slows to under half speed as it crosses
## `mid` so it can be read there, and never stops until it lands.
func pass_through(mid: Vector3, mid_q: Quaternion, mid_s: float, pos: Vector3, quat: Quaternion, scl: float, dur: float) -> void:
	stop()
	calm = false
	_aim(pos, quat, scl)
	var p0 := position
	var q0 := quaternion
	var s0 := scale.x
	# A curve through `mid` at its halfway point.
	var ctrl := mid * 2.0 - (p0 + pos) * 0.5
	_move_tw = create_tween()
	_move_tw.tween_method(func(t: float) -> void:
		# Slower around the middle (speed 1 - 2π·0.09 ≈ 0.43 there), faster either side.
		var w := t - 0.09 * sin(TAU * (t - 0.5))
		var u := 1.0 - w
		position = u * u * p0 + 2.0 * u * w * ctrl + w * w * pos
		if w < 0.5:
			var a := smoothstep(0.0, 0.42, w)
			quaternion = q0.slerp(mid_q, a)
			scale = Vector3.ONE * maxf(lerpf(s0, mid_s, a), 0.01)
		else:
			var b := smoothstep(0.58, 1.0, w)
			quaternion = mid_q.slerp(quat, b)
			scale = Vector3.ONE * maxf(lerpf(mid_s, scl, b), 0.01)
	, 0.0, 1.0, dur).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_move_tw.tween_callback(_rest)


## Sweep along a cubic curve (p1/p2 are control points) while turning to `quat`.
## `swell` adds extra scale mid-flight so the card seems to pass close to the viewer.
func fly(p1: Vector3, p2: Vector3, p3: Vector3, quat: Quaternion, scl: float, dur: float, swell := 0.0, trans := Tween.TRANS_SINE, ease := Tween.EASE_IN_OUT) -> void:
	stop()
	calm = false
	_aim(p3, quat, scl)
	var p0 := position
	var q0 := quaternion
	var s0 := scale.x
	_move_tw = create_tween()
	_move_tw.tween_method(func(t: float) -> void:
		var u := 1.0 - t
		position = u * u * u * p0 + 3.0 * u * u * t * p1 + 3.0 * u * t * t * p2 + t * t * t * p3
		quaternion = q0.slerp(quat, smoothstep(0.05, 0.72, t))
		scale = Vector3.ONE * (lerpf(s0, scl, t) + sin(t * PI) * swell)
	, 0.0, 1.0, dur).set_trans(trans).set_ease(ease)
	_move_tw.tween_callback(_rest)


func set_glow(col: Color, strength: float) -> void:
	if is_equal_approx(strength, _glow_strength) and strength == 0.0:
		return
	glow.set_instance_shader_parameter("color", col)
	if _glow_tw != null and _glow_tw.is_valid():
		_glow_tw.kill()
	glow.visible = true
	var from := _glow_strength
	_glow_tw = create_tween()
	_glow_tw.tween_method(func(v: float) -> void:
		_glow_strength = v
		glow.set_instance_shader_parameter("strength", v)
	, from, strength, 0.18)
	if strength == 0.0:
		_glow_tw.tween_callback(func() -> void: glow.visible = false)


## Switch the highlight between its resting outline (false) and the wide pulsing glow
## of a card held where it can be played (true).
func set_hot(v: bool) -> void:
	if v == _hot:
		return
	_hot = v
	if _hot_tw != null and _hot_tw.is_valid():
		_hot_tw.kill()
	_hot_tw = create_tween()
	_hot_tw.tween_method(func(x: float) -> void: glow.set_instance_shader_parameter("hot", x), 0.0 if v else 1.0, 1.0 if v else 0.0, 0.16)


## Turn the card into its Energy orb (true) or back into a card (false). The card
## spins down into a vortex as the orb swells out of its centre.
func is_orb() -> bool:
	return _orb_on


## Crests of light roll out across the card's face: it has just received Energy.
func wave(col: Color, dur := 0.95) -> void:
	if _wave_mesh == null:
		_wave_mesh = QuadMesh.new()
		_wave_mesh.size = Vector2(CardMesh.W, CardMesh.H)
		_wave_mat = ShaderMaterial.new()
		_wave_mat.shader = load("res://shaders/wave.gdshader")
		_wave_mat.set_shader_parameter("card_size", _wave_mesh.size)
		_wave_mat.set_shader_parameter("radius", CardMesh.R)
	var w := MeshInstance3D.new()
	w.mesh = _wave_mesh
	w.material_override = _wave_mat
	w.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	w.position = Vector3(0, 0, CardMesh.T * 0.5 + 0.008)
	w.set_instance_shader_parameter("color", col)
	pivot.add_child(w)
	var tw := w.create_tween()
	tw.tween_method(func(v: float) -> void: w.set_instance_shader_parameter("progress", v), 0.0, 1.0, dur).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.tween_callback(w.queue_free)


func set_orb(on: bool, instant := false) -> void:
	if on == _orb_on:
		return
	_orb_on = on
	if orb == null and DB.seals(data):
		# A card that goes onto a creature (bound, or Ascending): a bigger round seal with its own art in the middle.
		# An Ascending creature's bubble is 1.2 times the Crystal orb and wears an aurora;
		# a bound card (Gear, Ruby Spur ...) is a cut gem the orb's own size.
		var big: bool = data.type == "unit"
		if _seal_mesh == null:
			_seal_mesh = QuadMesh.new()
			_seal_mesh.size = Vector2(1.6, 1.6)
			_seal_small_mesh = QuadMesh.new()
			_seal_small_mesh.size = Vector2(1.6, 1.6) / 1.2
		var sm := ShaderMaterial.new()
		sm.shader = load("res://shaders/seal.gdshader")
		sm.render_priority = OVER_LABELS
		sm.set_shader_parameter("noise_tex", noise())
		var art := CardFace.load_art(data)
		sm.set_shader_parameter("has_art", art != null)
		sm.set_shader_parameter("aurora", 1.0 if big else 0.0)
		sm.set_shader_parameter("gem", not big)
		if art != null:
			sm.set_shader_parameter("art_tex", art)
			sm.set_shader_parameter("art_aspect", float(art.get_width()) / float(art.get_height()))
		orb = MeshInstance3D.new()
		orb.mesh = _seal_mesh if big else _seal_small_mesh
		orb.material_override = sm
		orb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		orb.position = Vector3(0, 0, CardMesh.T * 0.5 + 0.02)
		orb.set_instance_shader_parameter("color", DB.col(data.elem) if DB.typed(data.elem) else UiKit.GOLD)
		orb.visible = false
		pivot.add_child(orb)
	if orb == null:
		if _orb_mesh == null:
			_orb_mesh = QuadMesh.new()
			_orb_mesh.size = Vector2(1.5, 1.5)
			_orb_mat = ShaderMaterial.new()
			_orb_mat.shader = load("res://shaders/orb.gdshader")
			# An orb carried over a creature passes in front of its numbers.
			_orb_mat.render_priority = OVER_LABELS
			_orb_mat.set_shader_parameter("noise_tex", noise())
		orb = MeshInstance3D.new()
		orb.mesh = _orb_mesh
		orb.material_override = _orb_mat
		orb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		orb.position = Vector3(0, 0, CardMesh.T * 0.5 + 0.02)
		orb.set_instance_shader_parameter("color", DB.col(data.elem))
		orb.set_instance_shader_parameter("rainbow", 1.0 if (data.get("provides", []) as Array).has("wild") else 0.0)
		orb.visible = false
		pivot.add_child(orb)
	if _orb_tw != null and _orb_tw.is_valid():
		_orb_tw.kill()
	# A creature's numbers have no card to sit on while it is a seal.
	if data.type == "unit":
		set_labels(not on)
	if instant:
		_orb_apply(1.0 if on else 0.0)
		return
	_orb_tw = create_tween()
	_orb_tw.tween_method(_orb_apply, _orb_t, 1.0 if on else 0.0, 0.36 if on else 0.26)


func _orb_apply(t: float) -> void:
	_orb_t = t
	var e := t * t * (3.0 - 2.0 * t)
	# The card twists away to nothing...
	var k := maxf(1.0 - e * 1.15, 0.0)
	mesh_i.visible = k > 0.01
	mesh_i.scale = Vector3.ONE * maxf(k, 0.001)
	mesh_i.rotation.z = -e * TAU * 0.8
	glow.scale = mesh_i.scale
	glow.rotation.z = mesh_i.rotation.z
	# ...while the orb unwinds out of the middle, overshooting a little as it lands.
	orb.visible = t > 0.01
	orb.scale = Vector3.ONE * maxf(e * (1.0 + 0.3 * sin(e * PI)), 0.001)
	orb.rotation.z = (1.0 - e) * 2.6
	orb.set_instance_shader_parameter("appear", minf(t * 2.2, 1.0))
	orb.set_instance_shader_parameter("swirl", sin(t * PI))


func set_dim(v: float) -> void:
	if is_equal_approx(v, _dim):
		return
	var from := _dim
	_dim = v
	var tw := create_tween()
	tw.tween_method(func(x: float) -> void: mesh_i.set_instance_shader_parameter("dim", x), from, v, 0.25)


func flash(col: Color, dur := 0.4) -> void:
	if _fx_tw != null and _fx_tw.is_valid():
		_fx_tw.kill()
	_fx_tw = create_tween()
	_fx_tw.tween_method(func(a: float) -> void:
		mesh_i.set_instance_shader_parameter("flash", Color(col.r, col.g, col.b, a))
	, 1.0, 0.0, dur).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func dissolve(dur := 0.8) -> void:
	set_glow(Color.WHITE, 0.0)
	set_labels(false)
	var tw := create_tween()
	tw.tween_method(func(v: float) -> void: mesh_i.set_instance_shader_parameter("dissolve", v), 0.0, 1.0, dur)


func undissolve(dur := 0.35) -> void:
	var tw := create_tween()
	tw.tween_method(func(v: float) -> void: mesh_i.set_instance_shader_parameter("dissolve", v), 1.0, 0.0, dur)
	tw.tween_callback(func() -> void: set_labels(true))


func _pivot_reset() -> Tween:
	if _pivot_tw != null and _pivot_tw.is_valid():
		_pivot_tw.kill()
	pivot.position = Vector3.ZERO
	pivot.rotation = Vector3.ZERO
	pivot.scale = Vector3.ONE
	_pivot_tw = create_tween()
	return _pivot_tw


## Squash-and-settle when a card lands.
func punch(amount := 0.16) -> void:
	var tw := _pivot_reset()
	# One firm swell, a shallow dip, then still: weightier than a long elastic wobble.
	tw.tween_method(func(t: float) -> void:
		var s := 1.0 + amount * exp(-7.0 * t) * cos(t * 19.0)
		pivot.scale = Vector3(s, s, 1.0)
	, 0.0, 1.0, 0.5)
	tw.tween_callback(func() -> void: pivot.scale = Vector3.ONE)


## Violent shake when taking damage.
func hit_shake(amount := 0.09) -> void:
	var tw := _pivot_reset()
	for i in 6:
		var k := amount * (1.0 - i / 6.0)
		tw.tween_property(pivot, "position", Vector3(randf_range(-k, k), randf_range(-k, k), 0), 0.035)
	tw.tween_property(pivot, "position", Vector3.ZERO, 0.04)


## Small "no" wiggle for an illegal click.
func nudge() -> void:
	Sfx.play("not_allowed")
	var tw := _pivot_reset()
	for a: float in [0.07, -0.06, 0.04, -0.02, 0.0]:
		tw.tween_property(pivot, "rotation:z", a, 0.045)
