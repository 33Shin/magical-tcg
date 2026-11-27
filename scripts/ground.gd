class_name Ground
extends Node3D
## A battleground: the scenery the cards are played on. Each one is a JSON file in
## data/grounds/ naming painted art from art/grounds/<id>/, so a new battleground is a
## folder of pictures and a list of where they go. This script only draws; it knows
## nothing about the rules.
##
## The file:
##   id, name
##   shade     colour every sprite that does not glow is multiplied by (the scene's light)
##   grade     {saturation, contrast} for the whole picture
##   sky       colour behind everything            ambient   colour of the fill light
##   sun       colour of the sun
##   floor     a picture (3:2) to lie on the table in place of the stone one, with
##             floor_size [width, depth] in table units, floor_mid [x, y] where the
##             board's centre is in the picture (0..1), and mid_glow / mid_color for a
##             glow along the line between the two sides (0 = none)
##   active_z, bench_z, active_s   how far the Active spots and the Benches lie from the
##             centre line and the size of an Active creature (default 1.3, 3.3, 1.2);
##             set them to keep the cards off what the floor has painted in its middle
##   terrain   a tiled floor instead; leave it out to play on the stone table. {base, blend, bank, water, noise: texture names; blend_amount: how much
##             of `blend` shows, 0..1; stream: bool; pond: [x, half-length, half-width];
##             water_tint, deep, foam, tint: colours; gain; edge_dark}
##   props     standing sprites [{t, x, z, h, sway, gain, pulse, flip, glow}]: `h` is the
##             height in table units, `glow` a colour for a soft light around it
##   decals    sprites lying on the floor [{t, x, z, s, sz, rot, gain, pulse, a}]: `s` is
##             the width, `sz` stretches the depth
##   rays      shafts of light [{x, z, w, h, rot, a}]
##   fireflies {n, color, area: [x, z half-sizes]}
##   flyers    creatures circling [{t, x, z, r, s, speed}]
##
## Table units: x runs left to right, z from the opponent (negative) to the player; the
## Active spots are at z = -1.3 and 1.3 unless `active_z` moves them, the screen shows roughly x -9..9, z -4.5..5.5.

const DIR := "res://data/grounds"
const ART := "res://art/grounds"
## The stone table the game started with; it is drawn by Game itself.
const HALL := "hall"

static var _tex := {}

var def := {}
var _cam_basis := Basis.IDENTITY
var _flyers: Array = []
var _t := 0.0
var _n := 0


## Every battleground there is, the plain table first.
static func ids() -> Array:
	var out: Array = [HALL]
	for f: String in DirAccess.get_files_at(DIR):
		if f.ends_with(".json"):
			out.append(f.get_basename())
	return out


## What a battleground is called on screen.
static func title(id: String) -> String:
	if id == HALL:
		return "Guild Hall"
	return String(load_def(id).get("name", id.capitalize()))


static func load_def(id: String) -> Dictionary:
	var d: Variant = DB._read("%s/%s.json" % [DIR, id])
	return d if d is Dictionary else {}


func _texture(tname: String) -> Texture2D:
	var path := "%s/%s/%s.png" % [ART, def.id, tname]
	if not _tex.has(path):
		var img := Image.load_from_file(ProjectSettings.globalize_path(path))
		if img == null:
			push_error("Battleground %s: no picture %s" % [def.id, path])
			_tex[path] = null
		else:
			img.generate_mipmaps()
			_tex[path] = ImageTexture.create_from_image(img)
	return _tex[path]


static func _col(v: Variant, fallback: Color) -> Color:
	if v is String:
		return Color.html(v)
	return fallback


## Build the scenery. `cam` is the game's camera: standing sprites face it.
func setup(d: Dictionary, cam: Camera3D) -> void:
	def = d
	_cam_basis = cam.global_transform.basis
	if d.has("terrain"):
		_terrain(d.terrain)
	for k: Dictionary in d.get("decals", []):
		_decal(k)
	var props: Array = d.get("props", [])
	for k: Dictionary in props:
		_prop(k)
	for k: Dictionary in d.get("rays", []):
		_ray(k)
	if d.has("fireflies"):
		_fireflies(d.fireflies)
	for k: Dictionary in d.get("flyers", []):
		_flyer(k)


## Colours for the game's sky and lights.
func sky() -> Color:
	return _col(def.get("sky"), Color(0.015, 0.02, 0.03))


func ambient() -> Color:
	return _col(def.get("ambient"), Color(0.75, 0.8, 0.95))


func grade() -> Dictionary:
	return def.get("grade", {})


func sun() -> Color:
	return _col(def.get("sun"), Color(1.0, 0.96, 0.9))


func _terrain(t: Dictionary) -> void:
	var mi := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(46, 32)
	mi.mesh = pm
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/ground.gdshader")
	for k: String in ["base", "blend", "bank", "water", "noise"]:
		if t.has(k):
			m.set_shader_parameter(k + "_tex", _texture(t[k]))
	if not t.has("blend"):
		m.set_shader_parameter("blend_tex", _texture(t.base))
	m.set_shader_parameter("blend", float(t.get("blend_amount", 1.0 if t.has("blend") else 0.0)))
	m.set_shader_parameter("stream", 1.0 if t.get("stream", false) else 0.0)
	m.set_shader_parameter("tint", _col(t.get("tint"), Color.WHITE))
	m.set_shader_parameter("gain", float(t.get("gain", 1.0)))
	m.set_shader_parameter("edge_dark", float(t.get("edge_dark", 0.22)))
	for k: String in ["water_tint", "deep", "foam"]:
		if t.has(k):
			m.set_shader_parameter(k, Color.html(t[k]))
	if t.has("pond"):
		m.set_shader_parameter("pond", Vector3(t.pond[0], t.pond[1], t.pond[2]))
	mi.material_override = m
	add_child(mi)


func _sprite_mat(k: Dictionary, shader: String) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load(shader)
	m.set_shader_parameter("tex", _texture(k.t))
	# Sprites that do not glow take the battleground's own light (`shade`).
	var c := _col(k.get("tint"), _col(def.get("shade"), Color.WHITE) if float(k.get("gain", 1.0)) <= 1.0 else Color.WHITE)
	c.a = float(k.get("a", 1.0))
	m.set_shader_parameter("tint", c)
	m.set_shader_parameter("gain", float(k.get("gain", 1.0)))
	m.set_shader_parameter("pulse", float(k.get("pulse", 0.0)))
	_n += 1
	m.set_shader_parameter("phase", float(_n) * 1.71)
	return m


func _quad(size: Vector2, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = size
	mi.mesh = q
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	return mi


## A sprite standing on the floor at (x, z), facing the camera.
func _prop(k: Dictionary) -> void:
	var tex := _texture(k.t)
	if tex == null:
		return
	var h := float(k.h)
	var w := h * tex.get_width() / float(tex.get_height())
	var base := Vector3(float(k.x), 0.0, float(k.z))
	# The shadow it stands in.
	var sh := _quad(Vector2(w * 0.95, w * 0.5), _light_like("res://shaders/ground_sprite.gdshader", "soft", Color(0, 0.02, 0.03, 0.5)))
	sh.rotation.x = -PI / 2
	sh.position = base + Vector3(0.06 * h, 0.013 + 0.00002 * _n, -0.03 * h)
	var m := _sprite_mat(k, "res://shaders/ground_sprite.gdshader")
	m.set_shader_parameter("sway", float(k.get("sway", 0.0)))
	m.set_shader_parameter("size", w)
	var mi := _quad(Vector2(w, h), m)
	if k.get("flip", false):
		mi.scale.x = -1.0
	mi.basis = _cam_basis * mi.basis
	mi.position = base + _cam_basis.y * (h * 0.5) + Vector3(0, 0.02, 0)
	if k.has("glow"):
		var g := _quad(Vector2(w, w) * float(k.get("glow_size", 2.2)), _light_like("res://shaders/ground_light.gdshader", "soft", Color.html(k.glow), float(k.get("glow_gain", 0.5)), 0.25))
		g.basis = _cam_basis
		g.position = base + _cam_basis.y * (h * 0.55) + _cam_basis.z * 0.05


func _light_like(shader: String, tname: String, c: Color, gain := 1.0, pulse := 0.0) -> ShaderMaterial:
	return _sprite_mat({"t": tname, "tint": "#" + c.to_html(false), "a": c.a, "gain": gain, "pulse": pulse}, shader)


## A sprite lying on the floor.
func _decal(k: Dictionary) -> void:
	var tex := _texture(k.t)
	if tex == null:
		return
	var s := float(k.get("s", 1.0))
	var mi := _quad(Vector2(s, s * float(k.get("sz", 1.0)) * tex.get_height() / float(tex.get_width())), _sprite_mat(k, "res://shaders/ground_sprite.gdshader"))
	mi.rotation = Vector3(-PI / 2, deg_to_rad(float(k.get("rot", 0.0))), 0)
	mi.position = Vector3(float(k.x), 0.004 + 0.00004 * _n + float(k.get("lift", 0.0)), float(k.z))
	if k.has("glow"):
		var g := _quad(Vector2(s, s) * float(k.get("glow_size", 2.4)), _light_like("res://shaders/ground_light.gdshader", "soft", Color.html(k.glow), float(k.get("glow_gain", 0.5)), 0.25))
		g.rotation.x = -PI / 2
		g.position = mi.position + Vector3(0, 0.01, 0)


## A shaft of light slanting across the table.
func _ray(k: Dictionary) -> void:
	var mi := _quad(Vector2(float(k.w), float(k.h)), _light_like("res://shaders/ground_light.gdshader", "soft", _col(k.get("tint"), Color(1.0, 0.95, 0.7)), float(k.get("a", 0.12)), 0.35))
	mi.basis = _cam_basis * Basis(Vector3.BACK, deg_to_rad(float(k.get("rot", 20.0))))
	mi.position = Vector3(float(k.x), 0.9, float(k.z))


func _fireflies(k: Dictionary) -> void:
	var area: Array = k.get("area", [9.0, 5.0])
	var c := _col(k.get("color"), Color(0.75, 1.0, 0.45))
	for i in int(k.get("n", 30)):
		var m := _light_like("res://shaders/ground_light.gdshader", "soft", c, randf_range(1.6, 2.6))
		m.set_shader_parameter("blink", 1.0)
		var s := randf_range(0.09, 0.17)
		var mi := _quad(Vector2(s, s), m)
		mi.basis = _cam_basis
		var home := Vector3(randf_range(-area[0], area[0]), randf_range(0.25, 1.3), randf_range(-area[1], area[1]))
		mi.position = home
		_flyers.append({"n": mi, "home": home, "r": randf_range(0.25, 0.7), "speed": randf_range(0.25, 0.6), "ph": randf() * TAU, "fly": false})


## A butterfly or the like, wandering around a spot.
func _flyer(k: Dictionary) -> void:
	var tex := _texture(k.t)
	if tex == null:
		return
	var s := float(k.get("s", 0.4))
	var mi := _quad(Vector2(s, s * tex.get_height() / float(tex.get_width())), _sprite_mat(k, "res://shaders/ground_sprite.gdshader"))
	_flyers.append({"n": mi, "home": Vector3(float(k.x), float(k.get("y", 0.9)), float(k.z)), "r": float(k.get("r", 1.5)), "speed": float(k.get("speed", 0.35)), "ph": randf() * TAU, "fly": true})


func _process(dt: float) -> void:
	# Scenery keeps its own pace however fast a test run plays the game.
	_t += dt / maxf(Engine.time_scale, 0.001)
	for f: Dictionary in _flyers:
		var n: MeshInstance3D = f.n
		var a: float = _t * f.speed + f.ph
		var home: Vector3 = f.home
		var r: float = f.r
		var pos := home + Vector3(sin(a) * r + sin(a * 2.3) * r * 0.3, sin(a * 1.7) * 0.18, cos(a * 0.8) * r * 0.7)
		if f.fly:
			var dir := pos - n.position
			n.position = pos
			# Lie flat, head along the way it is going, wings beating.
			var yaw := atan2(-dir.x, -dir.z) if dir.length() > 0.00001 else 0.0
			n.basis = Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, -PI / 2) * Basis.from_scale(Vector3(0.35 + 0.65 * absf(sin(_t * 9.0 + f.ph)), 1, 1))
		else:
			n.position = pos
