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
##   light     {dir: [pitch, yaw] in degrees, shadow: 0 to 1}: where the sun stands (default
##             [-58, 28]: the cards' shadows fall away up the screen; [-80, 201] down it,
##             a little to the right, and short, as a full deck stands tall) and how dark the shadows of
##             the cards are (1 full)
##   shadow_dir which way the table's and the props' shadows fall [x, z] (default
##             [0.08, 0.14]); for the table also how far, in table units
##   floor     a picture (3:2) to lie on the table in place of the stone one, with
##             floor_size [width, depth] in table units, floor_mid [x, y] where the
##             board's centre is in the picture (0..1), and mid_glow / mid_color for a
##             glow along the line between the two sides (0 = none); floor_vignette how
##             much its edges darken (1 full, 0 none, for a picture with its own light) and
##             floor_gain its brightness before the light falls on it (1.25)
##   active_z, bench_z, active_s   how far the Active spots and the Benches lie from the
##             centre line and the size of an Active creature (default 1.5, 3.5, 1.2);
##             set them to keep the cards off what the floor has painted in its middle
##   pile_x, grave_gap, prize_x   the x of the Ash piles and the decks (each Ash pile in
##             line with the first row of Sigils, its deck behind it, nearer the player), how far
##             behind the Ash pile the deck lies, and the x of the prize cards' inner column
##             (default -5.675, 1.51, 5.55)
##   terrain   a tiled floor instead; leave it out to play on the stone table. {base, blend, bank, water, noise: texture names; blend_amount: how much
##             of `blend` shows, 0..1; stream: bool; pond: [x, half-length, half-width];
##             water_tint, deep, foam, tint: colours; gain; edge_dark}
##   board     the battleground built from separate pieces instead of one `floor` picture:
##             {top, bottom: the floor picture of the opponent's half and of the player's
##              (each is cropped to cover all of that half the camera sees, so nothing is
##              cut off at the top of the screen); floor_tint, floor_gain, floor_curve (above 1: deeper darks), edge_dark;
##              divider: {t, h, w, gain, pulse, glow, glow_h, glow_gain}: a strip lying
##              across the centre line, `h` tall, its picture repeated along it, `w` long
##              (default: the whole view);
##              center: {t, s, gain, pulse, glow, glow_size, glow_gain, lift}: a piece
##              lying on the middle of the divider; table, below}. The side decorations
##              are `props`.
##             table: {t, w, d, mid, gain, tint, curve, edge_dark, shadow, blur}: a table top `w` by
##             `d` table units lying over the floor, lit like it (cards cast their shadows
##             on it), its see-through parts cut away; `mid` is where its centre line is in
##             the picture (0..1 from the top), set between the two Active creatures; the
##             floor darkens into its shadow (`shadow` how dark, `blur` how far it fades).
##             `z` [far, near] lays it between those two lines instead of by `d` and `mid`
##             (the new layout: [-4.95, 4.8825], your side cropped so both margins look the
##             same on screen). `sheen` {a, color, len, glint}: a wet surface, soft patches
##             of sky light drifting over it (`a` how bright, `len` their size in table
##             units) with fine glints in them.
##             A tiled floor (`tile`) reaches as far as a 4:3 screen that keeps the width
##             sees, and as wide as 21:9: an endless ground. `macro` lets its brightness
##             wander from place to place (0.12) in patches `macro_len` table units wide,
##             so the tile is not seen repeating.
##   props     standing sprites [{t, x, z, h, sway, gain, curve, pulse, flip, glow}]: `h` is the
##             height in table units, `glow` a colour for a soft light around it (with
##             `glow_floor` lying on the floor around its foot instead of over it). Or
##             placed as in a concept painting: `at` [x, y] is where the bottom middle of
##             the picture is on a 1920 x 1080 screen and `px` its height there in pixels.
##             `shadow` scales its shadow (0: none): a round patch under its base, the
##             lowest `foot` of the picture (see _foot_shadow), or for a flat thing
##             (`contact` 0) its own shape, reaching `cast` of its height (see
##             _cast_shadow), with a dark rim along its foot scaled by `rim` (0: none, for a
##             bright floor where it shows as a dark patch), or with `drop` a sharp edge of
##             its foot's own shape that many pixels (of 1080) straight under it in place
##             of both (see _drop_shadow); `sort` draws it over (higher)
##             or under (lower) the props around it
##   decals    sprites lying on the floor [{t, x, z, s, sz, rot, gain, pulse, a, glow, under, add, mul, over, drift, water}]:
##             `s` is the width, `sz` stretches the depth, `glow` a colour lighting the floor
##             around it, `under` keeps it (and its glow) below a board's table top; `add`
##             makes it a picture of light added to what lies under it (give it `tint`
##             "#ffffff"), `over` lets that light fall on the cards lying on the table too (not on
##             the decks, and under whatever is higher or marks a card), `drift` lets
##             it wander slowly, that many table units, and `water` makes it the ripples
##             of light under water, bending that many table units (not with `over`)
##             `flip` mirrors it; `shadow` gives it a soft shadow of its own shape (how dark;
##             `shadow_off` how far it falls, in table units, 0.07; `shadow_blur` 0 sharp to
##             4 soft, 2); `wave` lets it ripple like a frond in water, by that share of its
##             size, held at `anchor` [x, y] in the picture (0..1; `wave_speed` 1);
##             `frames` [columns, rows, count, fps] makes its picture a sheet of film frames
##             played round and round; `pool` makes it water: {mask: a picture, white where
##             the water is (none: all of it), wobble, wave_len, speed, flow [x, z],
##             caustics, light, mesh, sparkle, reps [x, y], lip, lip_w, end_fade} (see
##             shaders/ground_pool.gdshader)
##             `layer` (0 to 15) orders overlapping decals for certain: a higher layer is
##             drawn over a lower one, and its shadow falls on everything below its own
##             layer (water 0, weed 1, creatures 2, rocks 3, a rim 5...). Without it they
##             are sorted by distance, as before.
##   rays      shafts of light [{x, z, w, h, rot, a}]
##   fireflies {n, color, area: [x, z half-sizes]}
##   flyers    creatures circling [{t, x, z, r, s, speed}]
##
## Table units: x runs left to right, z from the opponent (negative) to the player; the
## Active spots are at z = -1.5 and 1.5 unless `active_z` moves them, the screen shows roughly x -9..9, z -4.5..5.5.

const DIR := "res://data/grounds"
const ART := "res://art/grounds"
## The Guild Hall, the first battleground in the list. Without a data/grounds/hall.json
## the game draws its old stone table instead.
const HALL := "hall"

static var _tex := {}

var def := {}
var _cam_basis := Basis.IDENTITY
var _cam: Camera3D
var _flyers: Array = []
var _t := 0.0
var _n := 0


## Every battleground there is, the plain table first.
static func ids() -> Array:
	var out: Array = [HALL]
	for f: String in DirAccess.get_files_at(DIR):
		if f.ends_with(".json") and f.get_basename() != HALL:
			out.append(f.get_basename())
	return out


## What a battleground is called on screen.
static func title(id: String) -> String:
	if id == HALL:
		return I18n.t("Guild Hall")
	return String(load_def(id).get("name", id.capitalize()))


static func load_def(id: String) -> Dictionary:
	if not FileAccess.file_exists("%s/%s.json" % [DIR, id]):
		return {}
	var d: Variant = DB._read("%s/%s.json" % [DIR, id])
	return d if d is Dictionary else {}


func _texture(tname: String) -> Texture2D:
	var path := "%s/%s/%s.png" % [ART, def.id, tname]
	# A soft round light, for glows and shadows, when the battleground has none of its own.
	if tname == "soft" and not FileAccess.file_exists(DB.disk_path(path)):
		path = "soft"
		if not _tex.has(path):
			var gt := GradientTexture2D.new()
			gt.width = 128
			gt.height = 128
			gt.fill = GradientTexture2D.FILL_RADIAL
			gt.fill_from = Vector2(0.5, 0.5)
			gt.fill_to = Vector2(0.5, 0.0)
			var gr := Gradient.new()
			gr.set_color(0, Color(1, 1, 1, 1))
			gr.set_color(1, Color(1, 1, 1, 0))
			gr.add_point(0.45, Color(1, 1, 1, 0.45))
			gt.gradient = gr
			_tex[path] = gt
		return _tex[path]
	if not _tex.has(path):
		var img := Image.load_from_file(DB.disk_path(path))
		if img == null:
			push_error("Battleground %s: no picture %s" % [def.id, path])
			_tex[path] = null
		else:
			# Invisible pixels still carry a colour (a cut-out's key, often green), and the
			# filtering and mipmaps blend it into the visible edge as an outline. Give them
			# the colour of the picture beside them first.
			if img.detect_alpha() != Image.ALPHA_NONE:
				img.fix_alpha_edges()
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
	_cam = cam
	if d.has("terrain"):
		_terrain(d.terrain)
	if d.has("board"):
		_board(d.board, cam)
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


func light() -> Dictionary:
	return def.get("light", {})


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


## The widest view the floor is made to cover, width over height (21:9 screens).
const VIEW_ASPECT := 2.4


## Where the camera's view meets the table (y = 0) at screen point `ndc` (-1..1, y up),
## on a screen `aspect` wide.
static func _on_table(cam: Camera3D, ndc: Vector2, aspect: float) -> Vector3:
	var th := tan(deg_to_rad(cam.fov) * 0.5)
	var b := cam.global_transform.basis
	var dir := (b * Vector3(ndc.x * th * aspect, ndc.y * th, -1.0)).normalized()
	var o := cam.global_position
	if dir.y > -0.001:
		dir.y = -0.001
	return o + dir * (-o.y / dir.y)


## The part of the table the camera sees on the widest screen, with a margin: [x0, x1,
## z0, z1].
static func view_box(cam: Camera3D) -> Array:
	var tl := _on_table(cam, Vector2(-1, 1), VIEW_ASPECT)
	var bl := _on_table(cam, Vector2(-1, -1), VIEW_ASPECT)
	var w := maxf(absf(tl.x), absf(bl.x)) + 1.0
	return [-w, w, tl.z - 1.0, bl.z + 1.0]


## `box` (see view_box) grown to what a 4:3 screen sees when it keeps the 16:9 view's
## width: more ground above and below.
static func _deep_box(cam: Camera3D, box: Array) -> Array:
	var k := (16.0 / 9.0) / (4.0 / 3.0)
	var tl := _on_table(cam, Vector2(-1, k), VIEW_ASPECT)
	var bl := _on_table(cam, Vector2(-1, -k), VIEW_ASPECT)
	var w := maxf(maxf(absf(tl.x), absf(bl.x)) + 1.0, float(box[1]))
	return [-w, w, minf(tl.z - 1.0, float(box[2])), maxf(bl.z + 1.0, float(box[3]))]


## A battleground made of pieces: two floor halves, the table top, the divider and the
## centre piece.
func _board(b: Dictionary, cam: Camera3D) -> void:
	var box := view_box(cam)
	if float(b.get("tile", 0.0)) > 0.0:
		# A tiled floor has no edge: lay it as far as a 4:3 screen that keeps the width sees
		# (more ground above and below than 16:9 shows).
		box = _deep_box(cam, box)
	var glow := _col(def.get("mid_color"), Color(1.0, 0.55, 0.25))
	var tab := _table_rect(b.table, cam) if b.has("table") else Rect2()
	_floor_half(b, String(b.get("top", "")), Rect2(box[0], box[2], box[1] - box[0], -box[2]), glow, tab)
	_floor_half(b, String(b.get("bottom", "")), Rect2(box[0], 0.0, box[1] - box[0], box[3]), glow, tab)
	if b.has("table"):
		_table_top(b.table, tab)
	if b.has("divider"):
		_divider(b.divider, _on_table(cam, Vector2(-1, 0), VIEW_ASPECT), glow)
	if b.has("center"):
		var c: Dictionary = b.center.duplicate()
		c.x = 0.0
		c.z = 0.0
		c.lift = float(c.get("lift", 0.03))
		_decal(c)


## Where the table top lies (x, z): `w` by `d`, its picture's centre line (`mid`, 0..1
## from the top) on the line the camera sees halfway between the inner edges of the two
## Active creatures. The near one looks bigger, so that line is a touch off z = 0.
func _table_rect(k: Dictionary, cam: Camera3D) -> Rect2:
	var az := float(def.get("active_z", GameTable.ACTIVE_Z[0]))
	var half := CardMesh.H * float(def.get("active_s", 1.2)) * 0.5
	var want := (cam.unproject_position(Vector3(0, 0.02, az - half)).y + cam.unproject_position(Vector3(0, 0.02, -az + half)).y) * 0.5
	var lo := -1.0
	var hi := 1.0
	for i in 30:
		var m := (lo + hi) * 0.5
		if cam.unproject_position(Vector3(0, 0, m)).y < want:
			lo = m
		else:
			hi = m
	if k.has("z"):
		var zz: Array = k.z
		return Rect2(-float(k.w) * 0.5, float(zz[0]), float(k.w), float(zz[1]) - float(zz[0]))
	var size := Vector2(float(k.w), float(k.d))
	return Rect2(-size.x * 0.5, (lo + hi) * 0.5 - float(k.get("mid", 0.5)) * size.y, size.x, size.y)


## One half of the floor: picture `tname` covering `r` (x, z) on the table, cropped to
## keep its shape, darkened into the shadow of the table top lying at `tab` (if any).
func _floor_half(b: Dictionary, tname: String, r: Rect2, glow: Color, tab: Rect2) -> void:
	var tex := _texture(tname) if tname != "" else null
	if tex == null:
		return
	var mi := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = r.size
	mi.mesh = pm
	mi.position = Vector3(r.get_center().x, 0.0, r.get_center().y)
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/board_floor.gdshader")
	m.set_shader_parameter("tex", tex)
	# Cover: the picture fills the plane, the overflow cut evenly off both sides.
	var pa := tex.get_width() / float(tex.get_height())
	var ra := r.size.x / r.size.y
	var sc := Vector2(1.0, pa / ra) if ra > pa else Vector2(ra / pa, 1.0)
	m.set_shader_parameter("uv_scale", sc)
	m.set_shader_parameter("uv_offset", (Vector2.ONE - sc) * 0.5)
	m.set_shader_parameter("tile", float(b.get("tile", 0.0)))
	m.set_shader_parameter("tint", _col(b.get("floor_tint"), Color.WHITE))
	m.set_shader_parameter("gain", float(b.get("floor_gain", 1.0)))
	m.set_shader_parameter("curve", float(b.get("floor_curve", 1.0)))
	m.set_shader_parameter("edge_dark", float(b.get("edge_dark", 0.35)))
	m.set_shader_parameter("macro", float(b.get("macro", 0.0)))
	m.set_shader_parameter("macro_len", float(b.get("macro_len", 7.0)))
	m.set_shader_parameter("mid_glow", float(def.get("mid_glow", 0.0)))
	m.set_shader_parameter("mid_color", glow)
	if tab.has_area():
		var k: Dictionary = b.table
		m.set_shader_parameter("tab_rect", Vector4(tab.get_center().x, tab.get_center().y, tab.size.x * 0.5, tab.size.y * 0.5))
		m.set_shader_parameter("tab_shadow", float(k.get("shadow", 0.6)))
		m.set_shader_parameter("tab_blur", float(k.get("blur", 0.5)))
		var off: Array = def.get("shadow_dir", [0.08, 0.14])
		m.set_shader_parameter("tab_off", Vector2(float(off[0]), float(off[1])))
	mi.material_override = m
	add_child(mi)


## A table top lying over the floor at `r` (x, z), lit like it, its see-through parts cut
## away.
func _table_top(k: Dictionary, r: Rect2) -> void:
	var tex := _texture(k.t)
	if tex == null:
		return
	var mi := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = r.size
	mi.mesh = pm
	mi.position = Vector3(r.get_center().x, 0.002, r.get_center().y)
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/board_floor.gdshader")
	m.set_shader_parameter("tex", tex)
	m.set_shader_parameter("cut", true)
	m.set_shader_parameter("gain", float(k.get("gain", 1.0)))
	m.set_shader_parameter("edge_dark", float(k.get("edge_dark", 0.15)))
	m.set_shader_parameter("tint", _col(k.get("tint"), Color.WHITE))
	m.set_shader_parameter("curve", float(k.get("curve", 1.0)))
	if k.has("sheen"):
		var sh: Dictionary = k.sheen
		m.set_shader_parameter("sheen", float(sh.get("a", 0.05)))
		m.set_shader_parameter("sheen_color", _col(sh.get("color"), Color(0.75, 0.86, 1.0)))
		m.set_shader_parameter("sheen_len", float(sh.get("len", 3.2)))
		m.set_shader_parameter("glint", float(sh.get("glint", 0.0)))
	mi.material_override = m
	add_child(mi)


## The divider: a strip across the centre line, from the left edge of the view (`left`)
## to the right, its picture repeated along it, with a glow beneath.
func _divider(k: Dictionary, left: Vector3, glow: Color) -> void:
	var tex := _texture(k.t)
	if tex == null:
		return
	var h := float(k.get("h", 0.5))
	var w := float(k.w) if k.has("w") else absf(left.x) * 2.0 + 2.0
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/board_strip.gdshader")
	m.set_shader_parameter("tex", tex)
	m.set_shader_parameter("reps", roundf(w / (h * tex.get_width() / float(tex.get_height()))))
	m.set_shader_parameter("gain", float(k.get("gain", 1.0)))
	m.set_shader_parameter("pulse", float(k.get("pulse", 0.0)))
	m.set_shader_parameter("fade", 0.6 / w)
	# Its shadow on the floor, then its glow, then the strip.
	var sh := _quad(Vector2(w, h * 1.9), _light_like("res://shaders/ground_sprite.gdshader", "soft", Color(0, 0, 0, 0.55)))
	sh.rotation.x = -PI / 2
	sh.position = Vector3(0.0, 0.006, 0.08)
	if float(k.get("glow_gain", 0.0)) > 0.0:
		var gl := _quad(Vector2(w, h * float(k.get("glow_h", 3.0))), _light_like("res://shaders/ground_light.gdshader", "soft", _col(k.get("glow"), glow), float(k.glow_gain), 0.25))
		gl.rotation.x = -PI / 2
		gl.position = Vector3(0.0, 0.009, 0.0)
	var mi := _quad(Vector2(w, h), m)
	mi.rotation.x = -PI / 2
	mi.position = Vector3(0.0, 0.012, 0.0)


func _sprite_mat(k: Dictionary, shader: String) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load(shader)
	m.set_shader_parameter("tex", _texture(k.t))
	# Sprites that do not glow take the battleground's own light (`shade`).
	var c := _col(k.get("tint"), _col(def.get("shade"), Color.WHITE) if float(k.get("gain", 1.0)) <= 1.0 else Color.WHITE)
	c.a = float(k.get("a", 1.0))
	m.set_shader_parameter("tint", c)
	m.set_shader_parameter("gain", float(k.get("gain", 1.0)))
	m.set_shader_parameter("curve", float(k.get("curve", 1.0)))
	m.set_shader_parameter("pulse", float(k.get("pulse", 0.0)))
	_n += 1
	m.set_shader_parameter("phase", float(k.get("phase", float(_n) * 1.71)))  # (light and the leaves' shadow share one, to move together)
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


## Where prop `k` stands, when it is placed by its spot on a 1920 x 1080 screen (`at`,
## `px`): its x, z and height `h` on the table. Measured from the camera at rest, and
## by the screen's height, so it keeps its place on wider or narrower screens.
func _from_screen(k: Dictionary) -> Dictionary:
	var at: Array = k.at
	var base := _on_table(_cam, Vector2((float(at[0]) - 960.0) / 540.0, (540.0 - float(at[1])) / 540.0), 1.0)
	var depth := (base - _cam.global_position).dot(-_cam_basis.z)
	var unit := 2.0 * tan(deg_to_rad(_cam.fov) * 0.5) * depth / 1080.0
	var out := k.duplicate()
	out.x = base.x
	out.z = base.z
	out.h = float(k.px) * unit
	return out


## A sprite standing on the floor at (x, z), facing the camera.
func _prop(k: Dictionary) -> void:
	var tex := _texture(k.t)
	if tex == null:
		return
	if k.has("at"):
		k = _from_screen(k)
	var h := float(k.h)
	var w := h * tex.get_width() / float(tex.get_height())
	var base := Vector3(float(k.x), 0.0, float(k.z))
	# Its shadow, for a prop painted for its spot (`at`) or given a `cast`: a round one under
	# its foot, or its own shape for a flat thing lying on the floor (`contact` 0). A soft
	# round one for the grass and bushes of the older battlegrounds. With a `drop` only a thin
	# edge straight under it, drawn with the picture below.
	var shade := float(k.get("shadow", 1.0))
	var seated: bool = shade > 0.0 and (k.has("at") or k.has("cast"))
	var drop := float(k.get("drop", 0.0))
	var on_floor := seated and drop <= 0.0
	if on_floor and float(k.get("contact", 0.6)) <= 0.0:
		_cast_shadow(k, tex, base, w, h, shade)
	elif on_floor:
		_foot_shadow(k, tex, base, w, h, shade)
	elif not seated and shade > 0.0:
		var sh := _quad(Vector2(w * 0.95, w * 0.5), _light_like("res://shaders/ground_sprite.gdshader", "soft", Color(0, 0.02, 0.03, 0.5 * shade)))
		sh.rotation.x = -PI / 2
		sh.position = base + Vector3(0.06 * h, 0.013 + 0.00002 * _n, -0.03 * h)
	var m := _sprite_mat(k, "res://shaders/ground_sprite.gdshader")
	m.set_shader_parameter("sway", float(k.get("sway", 0.0)))
	m.set_shader_parameter("size", w)
	var mi := _quad(Vector2(w, h), m)
	mi.sorting_offset = float(k.get("sort", 0.0))
	if k.get("flip", false):
		mi.scale.x = -1.0
	mi.basis = _cam_basis * mi.basis
	mi.position = base + _cam_basis.y * (h * 0.5) + Vector3(0, 0.02, 0)
	if seated and drop > 0.0:
		_drop_shadow(k, tex, mi.position, w, h, shade, drop)
	elif seated and float(k.get("rim", 1.0)) > 0.0:
		_contact_shadow(k, tex, mi.position, w, h, shade * float(k.get("rim", 1.0)))
	if k.has("glow"):
		var g := _quad(Vector2(w, w) * float(k.get("glow_size", 2.2)), _light_like("res://shaders/ground_light.gdshader", "soft", Color.html(k.glow), float(k.get("glow_gain", 0.5)), 0.25))
		if k.get("glow_floor", false):
			# Light pooled on the floor around its foot, under the picture and under a
			# board's table top (y 0.002), not over them.
			g.rotation.x = -PI / 2
			g.position = base + Vector3(0.0, 0.0015, 0.0)
			g.sorting_offset = -1.0
		else:
			g.basis = _cam_basis
			g.position = base + _cam_basis.y * (h * 0.55) + _cam_basis.z * 0.05


## The shadow under a standing prop at `base`, `w` by `h`: a soft round patch as wide as its
## base, which is the lowest `foot` of its picture (0.2: the pot of a plant, not its leaves).
## `foot_size` scales the patch; it leans the way the table's shadow falls, `foot_lean` of
## the base's width (0.12), stretched `foot_stretch` times that way (1: round); `foot_core`
## is how far out its edge stays dark before it fades (0.5 soft, 0.9 hard).
func _foot_shadow(k: Dictionary, tex: Texture2D, base: Vector3, w: float, h: float, shade: float) -> void:
	# The picture's solid part, and how wide it is over its lowest rows.
	var img := tex.get_image()
	var box := img.get_used_rect()
	if box.size.x <= 0:
		return
	var rows := maxi(int(box.size.y * float(k.get("foot", 0.2))), 1)
	var x0 := box.end.x
	var x1 := box.position.x
	for y in range(box.end.y - rows, box.end.y):
		for x in range(box.position.x, box.end.x):
			if img.get_pixel(x, y).a > 0.5:
				x0 = mini(x0, x)
				x1 = maxi(x1, x)
	if x1 <= x0:
		return
	var iw := float(img.get_width())
	var wide := (x1 - x0 + 1) / iw * w
	# The front of the base, its lowest rows, may sit a little to one side of its widest
	# row (a picture drawn from a little to one side): the shadow is centred under it.
	var f0 := box.end.x
	var f1 := box.position.x
	for y in range(box.end.y - maxi(rows / 4, 1), box.end.y):
		for x in range(box.position.x, box.end.x):
			if img.get_pixel(x, y).a > 0.5:
				f0 = mini(f0, x)
				f1 = maxi(f1, x)
	var front := ((f0 + f1 + 1) * 0.5 / iw - 0.5) * w * (-1.0 if k.get("flip", false) else 1.0)
	# The base is round: on the floor, a circle whose near edge is the picture's lowest solid
	# row. The picture stands facing the camera, so a height on it is a longer way along the
	# floor.
	var away := Vector3(_cam_basis.y.x, 0.0, _cam_basis.y.z)
	var lean := away.length()
	away /= lean
	var gap := (img.get_height() - box.end.y) / float(img.get_height()) * h / lean
	var dir: Array = def.get("shadow_dir", [0.08, 0.14])
	var fall := Vector3(float(dir[0]), 0.0, float(dir[1])).normalized()
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/prop_foot.gdshader")
	m.set_shader_parameter("strength", minf(0.75 * shade, 1.0))
	m.set_shader_parameter("core", float(k.get("foot_core", 0.5)))
	var size := wide * float(k.get("foot_size", 1.5))
	# Stretched `foot_stretch` times the way the shadow falls (below 1: flattened to the
	# painted base's oval), its back edge staying put, then moved on `foot_lean` of the width.
	var stretch := float(k.get("foot_stretch", 1.0))
	var mi := _quad(Vector2(size, size), m)
	mi.basis = Basis(fall * stretch, Vector3(-fall.z, 0.0, fall.x), Vector3.UP)
	var push := wide * float(k.get("foot_lean", 0.12)) + size * (stretch - 1.0) * 0.5
	mi.position = base + _cam_basis.x * front + away * (gap + wide * 0.5) + fall * push + Vector3(0, 0.013 + 0.00002 * _n, 0)
	_n += 1


## The shadow of a flat prop lying at `base`, `w` by `h`: its silhouette on the floor,
## falling from its foot the way the table's own shadow falls (`shadow_dir` on the
## battleground: x, z), the top of the picture `cast` of its height away. A map hardly
## lifts off the floor and casts a sliver.
func _cast_shadow(k: Dictionary, tex: Texture2D, base: Vector3, w: float, h: float, shade: float) -> void:
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/prop_shadow.gdshader")
	m.set_shader_parameter("tex", tex)
	m.set_shader_parameter("strength", 0.75 * shade)
	m.set_shader_parameter("flip", bool(k.get("flip", false)))
	var mi := _quad(Vector2.ONE, m)
	var dir: Array = def.get("shadow_dir", [0.08, 0.14])
	var reach: Vector3 = Vector3(float(dir[0]), 0.0, float(dir[1])).normalized() * (float(k.get("cast", 0.35)) * h)
	# The picture's foot is its near edge with a little margin below: start the shadow
	# back under the prop, or a strip of bare floor shows between them and it floats.
	var foot := base + Vector3(_cam_basis.y.x, 0.0, _cam_basis.y.z) * (float(k.get("tuck", 0.18)) * h)
	reach += base - foot
	mi.basis = Basis(Vector3(w, 0, 0), reach, Vector3(0, 1, 0))
	mi.position = foot + reach * 0.5 + Vector3(0, 0.013 + 0.00002 * _n, 0)
	_n += 1


## A thin sharp shadow straight under a prop standing at `mid` (the middle of its picture):
## the lowest `drop_from` of its silhouette (0.8: its base), drawn just behind it and `drop`
## pixels (of a 1080 high screen) lower, so an edge that thin shows under its foot, the
## same shape as the foot.
func _drop_shadow(k: Dictionary, tex: Texture2D, mid: Vector3, w: float, h: float, shade: float, drop: float) -> void:
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/prop_contact.gdshader")
	m.set_shader_parameter("tex", tex)
	m.set_shader_parameter("strength", minf(0.5 * shade, 1.0))
	m.set_shader_parameter("blur", 0.0)
	m.set_shader_parameter("from", float(k.get("drop_from", 0.8)))
	m.set_shader_parameter("fade", 0.04)
	m.set_shader_parameter("flip", bool(k.get("flip", false)))
	var mi := _quad(Vector2(w, h), m)
	mi.basis = _cam_basis
	mi.position = mid - _cam_basis.y * (drop * h / float(k.get("px", 1080.0))) - _cam_basis.z * 0.04


## The dark rim where a prop standing at `mid` (the middle of its picture) meets the floor:
## the lower part of its silhouette (from `contact` of the way down; 0 for flat things, which
## touch the floor all over), drawn just behind it and a touch lower and wider.
func _contact_shadow(k: Dictionary, tex: Texture2D, mid: Vector3, w: float, h: float, shade: float) -> void:
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/prop_contact.gdshader")
	m.set_shader_parameter("tex", tex)
	m.set_shader_parameter("strength", minf(1.0 * shade, 1.0))
	m.set_shader_parameter("from", float(k.get("contact", 0.6)))
	m.set_shader_parameter("flip", bool(k.get("flip", false)))
	var mi := _quad(Vector2(w * 1.1, h * 1.03), m)
	mi.basis = _cam_basis
	mi.position = mid - _cam_basis.y * (h * 0.045) - _cam_basis.z * 0.04


func _light_like(shader: String, tname: String, c: Color, gain := 1.0, pulse := 0.0) -> ShaderMaterial:
	return _sprite_mat({"t": tname, "tint": "#" + c.to_html(false), "a": c.a, "gain": gain, "pulse": pulse}, shader)


## A sprite lying on the floor.
func _decal(k: Dictionary) -> void:
	var tex := _texture(k.t)
	if tex == null:
		return
	var s := float(k.get("s", 1.0))
	var size := Vector2(s, s * float(k.get("sz", 1.0)) * tex.get_height() / float(tex.get_width()))
	# `add`: a picture of light, added to what lies under it (sun through leaves on a table).
	# `over`: that light falls on the cards lying on the table too, but on nothing higher (a
	# card picked up, the hand) and not on the two decks. It is drawn before everything else
	# that is see-through (priority -2), so the marks around a card you can choose, the
	# numbers and the effects all show over it.
	# `water`: that light is the ripples water throws on the table; they bend and part as
	# the water moves, up to that many table units (`water_len`: the length of a wave, 2.5
	# table units; `water_speed`: 1; `shimmer`: how much the light swells and fades, 0.15).
	# `mul`: a picture of shadow, multiplied over what lies under it (leaves' shadows on a
	# table); with `over` it falls on the cards lying on the table too, as the light does.
	var mul: bool = k.get("mul", false)
	var over: bool = (k.get("add", false) or mul) and k.get("over", false)
	var water: bool = k.get("add", false) and not over and k.has("water")
	var film: bool = k.has("frames")
	var pool: bool = k.has("pool")
	var plain: bool = not (mul or film or pool or k.get("add", false))
	var mat := _sprite_mat(k, "res://shaders/ground_shade_over.gdshader" if mul else "res://shaders/ground_anim.gdshader" if film else "res://shaders/ground_pool.gdshader" if pool else ("res://shaders/ground_light_over.gdshader" if over else "res://shaders/ground_water_light.gdshader" if water else "res://shaders/ground_light.gdshader") if k.get("add", false) else "res://shaders/ground_sprite.gdshader")
	var flip: bool = k.get("flip", false)
	if film:
		# A sheet of film frames: the piece is as big as one frame.
		var fr: Array = k.frames
		size = Vector2(s, s * float(k.get("sz", 1.0)) * (tex.get_height() / float(fr[1])) / (tex.get_width() / float(fr[0])))
		mat.set_shader_parameter("grid", Vector2(float(fr[0]), float(fr[1])))
		mat.set_shader_parameter("count", float(fr[2]))
		mat.set_shader_parameter("fps", float(fr[3]))
		mat.set_shader_parameter("flip", flip)
	if pool:
		var w: Dictionary = k.pool
		if w.has("mask"):
			mat.set_shader_parameter("mask", _texture(String(w.mask)))
			mat.set_shader_parameter("has_mask", true)
		mat.set_shader_parameter("size", size)
		if w.has("reps"):
			mat.set_shader_parameter("reps", Vector2(float(w.reps[0]), float(w.reps[1])))
		if w.has("flow"):
			mat.set_shader_parameter("flow", Vector2(float(w.flow[0]), float(w.flow[1])))
		if w.has("light"):
			mat.set_shader_parameter("light_color", Color.html(String(w.light)))
		for f: String in ["wobble", "wave_len", "speed", "caustics", "mesh", "sparkle", "lip", "lip_w", "end_fade"]:
			if w.has(f):
				mat.set_shader_parameter(f, float(w[f]))
	if plain and k.has("wave"):
		mat.set_shader_parameter("wave", float(k.wave))
		mat.set_shader_parameter("wave_speed", float(k.get("wave_speed", 1.0)))
		var an: Array = k.get("anchor", [0.5, 1.0])
		mat.set_shader_parameter("anchor", Vector2(float(an[0]), float(an[1])))
	if water:
		mat.set_shader_parameter("warp", Vector2(float(k.water) / size.x, float(k.water) / size.y))
		mat.set_shader_parameter("waves", size / float(k.get("water_len", 2.5)))
		mat.set_shader_parameter("speed", float(k.get("water_speed", 1.0)))
		mat.set_shader_parameter("shimmer", float(k.get("shimmer", 0.15)))
	# The line is drawn after those lights and before everything else see-through: drawn after
	# the centre ornament lying on it (they sit at the same place, so depth sorting may pick
	# either), it would paint over the ornament's soft edge, where its depth pre-pass leaves a
	# hard, stair-stepped outline.
	if k.t == "line" and not over:
		mat.render_priority = -1
	if over:
		mat.render_priority = -2
		var decks: Array = Game.pile_spots(def)[0]
		var hw := CardMesh.W * Game.PILE_S * 0.5 + 0.05
		var hd := CardMesh.H * Game.PILE_S * 0.5 + 0.05
		mat.set_shader_parameter("holes", PackedVector4Array([Vector4(decks[0].x, decks[0].z, hw, hd), Vector4(decks[1].x, decks[1].z, hw, hd)]))
	if k.has("drift"):
		mat.set_shader_parameter("drift", Vector2(float(k.drift) / size.x, float(k.drift) / size.y))
	var mi := _quad(size, mat)
	mi.rotation = Vector3(-PI / 2, deg_to_rad(float(k.get("rot", 0.0))), 0)
	if flip and not film:
		mi.scale.x = -1.0
	# `under`: between the floor and the table top (y 0.002), so the table covers it.
	var under: bool = k.get("under", false)
	var y := 0.0008 + 0.000004 * _n if under else 0.004 + 0.00004 * _n + float(k.get("lift", 0.0))
	mi.position = Vector3(float(k.x), y, float(k.z))
	# Things this flat sit at almost one depth, and the sorting by distance would put a far
	# one under a near one. A layer settles it: all below the cards' own effects (0).
	var layer := int(k.get("layer", -1))
	if layer >= 0:
		mat.render_priority = -40 + clampi(layer, 0, 15) * 2
		mi.position.y = 0.004 + 0.0006 * layer + 0.000004 * _n + float(k.get("lift", 0.0))
	if float(k.get("shadow", 0.0)) > 0.0:
		# Its shadow: its own shape, blurred, a little the way the light falls.
		var sm := ShaderMaterial.new()
		sm.shader = load("res://shaders/decal_shadow.gdshader")
		sm.set_shader_parameter("tex", tex)
		sm.set_shader_parameter("strength", float(k.shadow))
		sm.set_shader_parameter("blur", float(k.get("shadow_blur", 2.0)))
		sm.set_shader_parameter("flip", flip and film)
		if film:
			sm.set_shader_parameter("grid", Vector2(float(k.frames[0]), float(k.frames[1])))
		var sq := _quad(size, sm)
		sq.rotation = mi.rotation
		sq.scale = mi.scale
		var dir: Array = def.get("shadow_dir", [0.08, 0.14])
		var fall := Vector2(float(dir[0]), float(dir[1])).normalized() * float(k.get("shadow_off", 0.07))
		sq.position = mi.position + Vector3(fall.x, -0.0002, fall.y)
		if layer >= 0:
			sm.render_priority = mat.render_priority - 1
	if k.has("glow"):
		var g := _quad(Vector2(s, s) * float(k.get("glow_size", 2.4)), _light_like("res://shaders/ground_light.gdshader", "soft", Color.html(k.glow), float(k.get("glow_gain", 0.5)), 0.25))
		g.rotation.x = -PI / 2
		g.position = mi.position + Vector3(0, 0.0006 if under else 0.01, 0)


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
