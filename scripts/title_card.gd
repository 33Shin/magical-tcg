class_name TitleCard
extends TextureRect
## The card that floats above the menu of title scene 26 ("One Card"): a real card, drawn in
## its own small 3D world and shown here as a picture. It faces the player, swaying, for HOLD
## seconds, then turns right round in TURN seconds; while its back is towards the player it
## takes the face of another card, so every turn shows a new one. A warm glow rims it, a faint
## ring circles it, and a few sparks ride the ring, passing in front of it and behind it;
## they rush while it turns.
## Lay it on the title's stage at `position`/`size` (stage pixels); it draws itself at the
## stage's real scale, so it stays sharp at any window size.

## Seconds it faces the player between turns, and seconds a turn takes.
const HOLD := 3.4
const TURN := 1.6
## How it rests, in degrees: tipped back at the top, leaning to the right (as in the design).
const LEAN := Vector3(16.0, 0.0, -17.0)
## Its sway while it waits: degrees each way about its upright axis, and seconds per sway.
const SWAY := 13.0
const SWAY_T := 5.0
## The camera: vertical field of view, and how far it stands back (CardMesh units).
const FOV := 30.0
const DIST := 4.95
## The ring round the card: radius, how far it is laid back (degrees; its far side up, so it is
## seen from a little above), and how much it rises to the right (as in the design).
const RING_R := 1.62
const RING_BACK := -77.0
const RING_RISE := 8.0
const WARM := Color(1.0, 0.8, 0.5)

## The faces it may show, and the back it shows between them.
var faces: Array[Texture2D] = []
var back: Texture2D

var _vp: SubViewport
var _spin: Node3D
var _front: ShaderMaterial
var _sparks: MultiMesh
## One entry per spark: its orbit and look (see _make_sparks).
var _orbit: Array[Dictionary] = []
var _t := 0.0
## Seconds into the current wait-and-turn, and whether this turn has changed the face yet.
var _cycle := HOLD * 0.55
var _swapped := false
var _shown := -1
## How hard the sparks are rushing (0 at rest, up to 1 in the middle of a turn).
var _rush := 0.0


func _ready() -> void:
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	stretch_mode = TextureRect.STRETCH_SCALE
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	# The 3D picture's colour is already multiplied by its coverage: the sparks and the glow
	# are light added to whatever is behind, the card itself covers it.
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_PREMULT_ALPHA
	material = mat
	_vp = SubViewport.new()
	_vp.own_world_3d = true
	_vp.transparent_bg = true
	_vp.msaa_3d = Viewport.MSAA_4X
	_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_vp.size = Vector2i(maxi(int(size.x), 8), maxi(int(size.y), 8))
	add_child(_vp)
	var cam := Camera3D.new()
	cam.fov = FOV
	cam.keep_aspect = Camera3D.KEEP_HEIGHT
	cam.position = Vector3(0, 0, DIST)
	_vp.add_child(cam)
	var lean := Node3D.new()
	lean.rotation_degrees = LEAN
	_vp.add_child(lean)
	_spin = Node3D.new()
	lean.add_child(_spin)
	_make_card()
	_make_ring()
	_make_sparks()
	texture = _vp.get_texture()
	_next_face()


## The card itself: the game's rounded card with its thickness, the face in front, the back
## behind, a cream edge, and the warm glow round its rim.
func _make_card() -> void:
	var card := MeshInstance3D.new()
	card.mesh = CardMesh.get_mesh()
	_front = ShaderMaterial.new()
	_front.shader = _face_shader()
	card.set_surface_override_material(0, _front)
	var back_mat := StandardMaterial3D.new()
	back_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	back_mat.albedo_texture = back
	back_mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	if back == null:
		back_mat.albedo_color = Color(0.11, 0.12, 0.25)
	card.set_surface_override_material(1, back_mat)
	var edge := StandardMaterial3D.new()
	edge.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	edge.albedo_color = Color(0.93, 0.84, 0.62)
	card.set_surface_override_material(2, edge)
	_spin.add_child(card)
	var halo := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2(CardMesh.W * 1.7, CardMesh.H * 1.5)
	halo.mesh = quad
	var glow := ShaderMaterial.new()
	glow.shader = _halo_shader()
	glow.set_shader_parameter("quad", quad.size)
	glow.set_shader_parameter("card", Vector2(CardMesh.W, CardMesh.H) * 0.5)
	glow.set_shader_parameter("radius", CardMesh.R)
	glow.set_shader_parameter("tint", WARM)
	halo.material_override = glow
	_spin.add_child(halo)


## The face, with a soft band of light that sweeps across it as the card turns.
func _face_shader() -> Shader:
	var s := Shader.new()
	s.code = """
shader_type spatial;
render_mode unshaded, cull_back;
uniform sampler2D face : source_color, filter_linear_mipmap_anisotropic;
uniform float sweep = -1.0;
void fragment() {
	vec3 c = texture(face, UV).rgb;
	// A diagonal band of light, where `sweep` says, brighter in the middle of a turn.
	float d = (UV.x + UV.y * 0.55) - sweep;
	float band = exp(-d * d / 0.012);
	ALBEDO = c + vec3(1.0, 0.95, 0.85) * band * 0.22;
}
"""
	return s


## Light round the card's rim, fading away from it; none over the card, so neither side of
## the card is washed by it when it turns.
func _halo_shader() -> Shader:
	var s := Shader.new()
	s.code = """
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled;
uniform vec2 quad;
uniform vec2 card;
uniform float radius;
uniform vec4 tint : source_color;
uniform float strength = 1.0;
void fragment() {
	vec2 p = (UV - 0.5) * quad;
	vec2 q = abs(p) - (card - radius);
	float d = length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - radius;
	float o = max(d, 0.0);
	// Gone well before the quad's edge: the faintest light is brightened a great deal on the
	// way to the screen, so any left at the edge would show the quad.
	float g = smoothstep(-0.004, 0.006, d) * (exp(-o / 0.03) * 0.7 + exp(-o / 0.08) * 0.22) * smoothstep(0.36, 0.12, o);
	ALBEDO = tint.rgb * strength;
	ALPHA = clamp(g, 0.0, 1.0);
}
"""
	return s


## A faint ring round the card, brighter where a spark of light runs along it.
func _make_ring() -> void:
	var ring := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE * (RING_R * 2.0 + 0.4)
	ring.mesh = quad
	var s := Shader.new()
	s.code = """
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled;
uniform float size;
uniform float r;
void fragment() {
	vec2 p = (UV - 0.5) * size;
	float d = length(p) - r;
	float a = atan(p.y, p.x);
	float line = exp(-d * d / 0.00012) + exp(-d * d / 0.003) * 0.12;
	float run = pow(0.5 + 0.5 * sin(a * 2.0 - TIME * 1.3), 6.0);
	ALBEDO = vec3(0.86, 0.82, 1.0);
	ALPHA = clamp(line * (0.3 + 0.7 * run), 0.0, 1.0);
}
"""
	var mat := ShaderMaterial.new()
	mat.shader = s
	mat.set_shader_parameter("size", quad.size.x)
	mat.set_shader_parameter("r", RING_R)
	ring.material_override = mat
	# The ring neither leans nor turns with the card.
	_orbit_node().add_child(ring)


## The sparks: a few bright ones riding the ring.
func _make_sparks() -> void:
	var cols := [Color(1.0, 0.95, 0.85), Color(1.0, 0.85, 0.55), Color(0.82, 0.78, 1.0), Color(0.7, 0.85, 1.0)]
	var rng := RandomNumberGenerator.new()
	rng.seed = 26
	for i in 6:
		_orbit.append({"kind": "ring", "r": RING_R, "tilt": Vector3.ZERO, "speed": 0.075, "phase": i / 6.0 + rng.randf() * 0.05,
			"size": rng.randf_range(0.12, 0.19), "col": cols[0], "tw": rng.randf() * TAU})
	_sparks = MultiMesh.new()
	_sparks.transform_format = MultiMesh.TRANSFORM_3D
	_sparks.use_colors = true
	var quad := QuadMesh.new()
	_sparks.mesh = quad
	_sparks.instance_count = _orbit.size()
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	mat.billboard_keep_scale = true
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	mat.vertex_color_use_as_albedo = true
	mat.albedo_texture = UiKit.tex("title/fx_spark")
	quad.material = mat
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = _sparks
	# Hung from the ring's tilt, so the ring riders follow the ring; the rest are tipped
	# about it.
	_orbit_node().add_child(mmi)


## The ring's plane: laid back, then risen to the right (two nodes, so the rise is a turn
## on the screen, not within the ring).
var _orbit_hold: Node3D
func _orbit_node() -> Node3D:
	if _orbit_hold == null:
		var rise := Node3D.new()
		rise.rotation_degrees = Vector3(0, 0, RING_RISE)
		_vp.add_child(rise)
		_orbit_hold = Node3D.new()
		_orbit_hold.rotation_degrees = Vector3(RING_BACK, 0, 0)
		rise.add_child(_orbit_hold)
	return _orbit_hold


## Show the face of another card than the one showing.
func _next_face() -> void:
	if faces.is_empty():
		return
	var i := randi() % faces.size()
	if faces.size() > 1 and i == _shown:
		i = (i + 1) % faces.size()
	_shown = i
	_front.set_shader_parameter("face", faces[i])


func _process(delta: float) -> void:
	_t += delta
	# Draw at the stage's real size on screen, so the card is sharp in any window.
	var s := get_global_transform_with_canvas().get_scale().x
	var want := Vector2i(maxi(8, roundi(size.x * s)), maxi(8, roundi(size.y * s)))
	if _vp.size != want:
		_vp.size = want
	_cycle += delta
	if _cycle >= HOLD + TURN:
		_cycle -= HOLD + TURN
		_swapped = false
	var sway := sin(_t * TAU / SWAY_T) * SWAY
	var yaw := sway
	var turning := 0.0
	if _cycle > HOLD:
		var k := (_cycle - HOLD) / TURN
		# Eased in and out, a whole turn; the sway carries on underneath it.
		var e := k * k * (3.0 - 2.0 * k)
		yaw += e * 360.0
		turning = sin(k * PI)
		if e >= 0.5 and not _swapped:
			_swapped = true
			_next_face()
	_spin.rotation_degrees = Vector3(0, yaw, 0)
	_spin.position = Vector3(0, sin(_t * 0.9) * 0.045, 0)
	# The band of light crosses the face as it turns towards the player, and drifts with
	# the sway while it waits.
	_front.set_shader_parameter("sweep", 0.75 - wrapf(yaw, -180.0, 180.0) / 60.0)
	_rush = lerpf(_rush, turning, 1.0 - exp(-6.0 * delta))
	_move_sparks(delta)


## Put every spark where its orbit has carried it, twinkling.
func _move_sparks(delta: float) -> void:
	var boost := 1.0 + 3.5 * _rush
	for i in _orbit.size():
		var o: Dictionary = _orbit[i]
		o.phase = fposmod(o.phase + o.speed * boost * delta, 1.0)
		var a: float = o.phase * TAU
		var on_ring: bool = o.kind == "ring"
		var r: float = o.r * (1.0 if on_ring else 1.0 + 0.12 * _rush)
		var pos := Vector3(cos(a) * r, sin(a) * r, 0.0)
		if not on_ring:
			var tilt: Vector3 = o.tilt
			pos.z = sin(a * 2.0 + float(o.tw)) * float(o.bob)
			pos = Basis.from_euler(tilt * PI / 180.0) * pos
		var tw: float = 0.55 + 0.45 * sin(_t * 3.1 + float(o.tw) * 5.0)
		var size: float = o.size * (0.75 + 0.5 * tw) * (1.0 + 0.4 * _rush)
		_sparks.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ONE * size), pos))
		var c: Color = o.col
		_sparks.set_instance_color(i, Color(c.r, c.g, c.b, clampf(tw, 0.0, 1.0)))
