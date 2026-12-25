class_name Fx
extends Node3D
## One-shot visual effects: particle bursts, shockwave rings, impact flashes, floating
## numbers, projectiles and the targeting arrow.

var cam: Camera3D
## Sparks fade out where they meet the table or a card (see _add_mat): on a computer's
## renderer only.
var _soft_edges := RenderingServer.get_current_rendering_method() == "forward_plus"
var _soft: GradientTexture2D
var _fade: GradientTexture1D
var _part_mat: StandardMaterial3D
var _quad: QuadMesh
var _ring_mat: ShaderMaterial
var _plane: PlaneMesh
var _arrow: MeshInstance3D
var _arrow_im: ImmediateMesh
var _arrow_mat: ShaderMaterial


func _ready() -> void:
	var g := Gradient.new()
	g.set_color(0, Color(1, 1, 1, 1))
	g.set_color(1, Color(1, 1, 1, 0))
	g.add_point(0.35, Color(1, 1, 1, 0.45))
	_soft = GradientTexture2D.new()
	_soft.gradient = g
	_soft.fill = GradientTexture2D.FILL_RADIAL
	_soft.fill_from = Vector2(0.5, 0.5)
	_soft.fill_to = Vector2(1.0, 0.5)
	_soft.width = 64
	_soft.height = 64

	var g2 := Gradient.new()
	g2.set_color(0, Color(1, 1, 1, 1))
	g2.set_color(1, Color(1, 1, 1, 0))
	_fade = GradientTexture1D.new()
	_fade.gradient = g2

	_part_mat = _add_mat(true)
	_quad = QuadMesh.new()
	_quad.material = _part_mat

	_ring_mat = ShaderMaterial.new()
	_ring_mat.shader = load("res://shaders/ring.gdshader")
	_plane = PlaneMesh.new()
	_plane.size = Vector2(1, 1)

	_arrow_im = ImmediateMesh.new()
	_arrow_mat = ShaderMaterial.new()
	_arrow_mat.shader = load("res://shaders/arrow.gdshader")
	# Over the creatures' HP and damage numbers (Card.hp_label), which it crosses.
	_arrow_mat.render_priority = Card.OVER_LABELS
	_arrow = MeshInstance3D.new()
	_arrow.mesh = _arrow_im
	_arrow.material_override = _arrow_mat
	_arrow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_arrow.visible = false
	add_child(_arrow)


func _add_mat(particles: bool) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.albedo_texture = _soft
	m.vertex_color_use_as_albedo = true
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES if particles else BaseMaterial3D.BILLBOARD_ENABLED
	m.billboard_keep_scale = true
	m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	m.disable_receive_shadows = true
	# Sprites face the camera, so one that dips into the table or a card would be cut
	# off in a hard line there. Soften that edge. Not on a phone: the fade reads the
	# depth of what is drawn already, and while sparks doing so are in the air and a
	# played card is drawn over the hands (FlyLayer), a phone's graphics chip leaves the
	# battleground's props out of small squares of the picture for a few frames (seen on
	# an Adreno 740, with 4× anti-aliasing).
	m.proximity_fade_enabled = _soft_edges
	m.proximity_fade_distance = 0.05
	return m


func _later(sec: float, n: Node) -> void:
	get_tree().create_timer(sec).timeout.connect(n.queue_free)


## Particle burst. `flat` sprays outwards along the table (dust); otherwise up and out in
## a dome, never down: a spark thrown down into the table would vanish into it at once.
func burst(pos: Vector3, col: Color, amount := 24, speed := 3.0, flat := true, life := 0.7, size := 0.28, grav := Vector3.ZERO) -> void:
	var p := GPUParticles3D.new()
	var m := ParticleProcessMaterial.new()
	m.direction = Vector3(1, 0, 0) if flat else Vector3(0, 1, 0)
	m.spread = 180.0 if flat else 90.0
	m.flatness = 1.0 if flat else 0.0
	m.initial_velocity_min = speed * 0.45
	m.initial_velocity_max = speed
	m.damping_min = speed * 1.1
	m.damping_max = speed * 1.6
	m.gravity = grav
	m.scale_min = size * 0.5
	m.scale_max = size
	m.color = Color(col.r * 1.6, col.g * 1.6, col.b * 1.6, 1.0)
	m.color_ramp = _fade
	p.process_material = m
	p.draw_pass_1 = _quad
	p.amount = amount
	p.lifetime = life
	p.one_shot = true
	p.explosiveness = 1.0
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(p)
	# Dust sprayed along the table rides just above it: a sprite centred on the table
	# would have its lower half inside it.
	if flat:
		pos.y = maxf(pos.y, size * 0.5 + 0.02)
	p.position = pos
	p.emitting = true
	_later(life + 0.6, p)


## Expanding ring on the table.
func shockwave(pos: Vector3, col: Color, size := 2.0, dur := 0.55) -> void:
	var r := MeshInstance3D.new()
	r.mesh = _plane
	r.material_override = _ring_mat
	r.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(r)
	r.position = Vector3(pos.x, maxf(pos.y, 0.0) + 0.06, pos.z)
	r.scale = Vector3.ONE * size * 2.0
	r.set_instance_shader_parameter("color", col)
	var tw := r.create_tween()
	tw.tween_method(func(v: float) -> void: r.set_instance_shader_parameter("progress", v), 0.0, 1.0, dur).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_callback(r.queue_free)


## Camera-facing bloom flash.
func flash(pos: Vector3, col: Color, size := 2.0, dur := 0.3) -> void:
	var q := MeshInstance3D.new()
	var mesh := QuadMesh.new()
	var mat := _add_mat(false)
	mat.albedo_color = Color(col.r * 2.0, col.g * 2.0, col.b * 2.0, 1.0)
	mat.no_depth_test = true
	# Its lower half reaches below the table: the fade into nearby surfaces would hide
	# it there all the same, so it is off.
	mat.proximity_fade_enabled = false
	mesh.material = mat
	q.mesh = mesh
	q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(q)
	q.position = pos
	q.scale = Vector3.ONE * size * 0.3
	var tw := q.create_tween().set_parallel()
	tw.tween_property(q, "scale", Vector3.ONE * size, dur).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
	tw.tween_property(mat, "albedo_color:a", 0.0, dur).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.chain().tween_callback(q.queue_free)


## Short-lived coloured light, for big arrivals.
func light(pos: Vector3, col: Color, energy := 6.0, dur := 0.6) -> void:
	var l := OmniLight3D.new()
	l.light_color = col
	l.light_energy = energy
	l.omni_range = 9.0
	add_child(l)
	l.position = pos + Vector3(0, 1.2, 0)
	var tw := l.create_tween()
	tw.tween_property(l, "light_energy", 0.0, dur).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_callback(l.queue_free)


## A deck answering a card that draws from it: a ring on the table and a puff of light
## off the top card.
func deck_pulse(top: Vector3, col: Color) -> void:
	Sfx.play("deck_pulse")
	shockwave(top, col, 1.5, 0.5)
	flash(top + Vector3(0, 0.25, 0), col.lerp(Color.WHITE, 0.5), 0.95, 0.3)
	burst(top + Vector3(0, 0.15, 0), col.lerp(Color.WHITE, 0.4), 14, 2.4, false, 0.5, 0.1, Vector3(0, 2.0, 0))


## Combat / spell hit: flash + sparks + ring.
func impact(pos: Vector3, col: Color, power := 1.0) -> void:
	flash(pos + Vector3(0, 0.3, 0), col.lerp(Color.WHITE, 0.5), 2.2 * power, 0.28)
	burst(pos + Vector3(0, 0.3, 0), col.lerp(Color.WHITE, 0.3), int(22 * power), 6.0 * power, false, 0.5, 0.2, Vector3(0, -6, 0))
	shockwave(pos, col, 1.3 * power, 0.4)


## How much nearer than it is floating text counts when transparent things are sorted.
const TEXT_SORT := 100.0


## How long a creature's floating text has to itself before the next one rises from
## the same place: by then the first has climbed out of its way.
const TEXT_GAP := 0.45
## Where the next floating text over a spot may start, on the `_clock`, by spot (the
## table position under it, so texts set higher or lower over one creature share it).
var _text_free: Dictionary = {}
## Seconds of game time (it follows the game's speed, as the tweens do).
var _clock := 0.0


func _process(dt: float) -> void:
	_clock += dt
	if _strike_t >= 0.0:
		_strike_step(dt)


## Floating combat text. Texts over the same creature at the same moment (the attack's
## name, the damage, an Affliction, "Resisted" ...) rise one after another, not on top
## of each other.
func number(pos: Vector3, text: String, col: Color, big := false, rise := 0.9) -> void:
	var spot := Vector2i(roundi(pos.x * 2.0), roundi(pos.z * 2.0))
	var start := maxf(_clock, float(_text_free.get(spot, 0.0)))
	_text_free[spot] = start + TEXT_GAP
	if start > _clock:
		await get_tree().create_timer(start - _clock, false).timeout
		if not is_inside_tree():
			return
	var l := Label3D.new()
	l.text = text
	l.font = CardFace.title_font()
	l.font_size = 150 if big else 110
	l.pixel_size = 0.0042
	l.outline_size = 30
	l.outline_modulate = Color(0, 0, 0, 0.95)
	l.modulate = col
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true
	l.render_priority = 10
	# A Label3D draws its outline at priority -1 unless told: under everything else.
	l.outline_render_priority = 9
	# The priority alone does not keep it over particle bursts and the overlays of Special
	# Conditions and marks: transparent things are also sorted by distance, and this
	# counts as nearer than anything on the table, so it is always drawn last.
	l.sorting_offset = TEXT_SORT
	add_child(l)
	l.position = pos
	l.scale = Vector3.ONE * 0.4
	var tw := l.create_tween()
	tw.tween_property(l, "scale", Vector3.ONE * 1.25, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(l, "scale", Vector3.ONE, 0.1)
	tw.parallel().tween_property(l, "position", pos + Vector3(0, 1.1, -0.2), rise).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(l, "modulate:a", 0.0, 0.3)
	tw.parallel().tween_property(l, "outline_modulate:a", 0.0, 0.3)
	tw.tween_callback(l.queue_free)


## A comet travelling along an arc: a small bright head, a tapering streak of light
## behind it and a few fine sparks. Returns its flight time. It bursts where it lands;
## `splash` false leaves the flash, sparks and ring to the caller's own impact().
func projectile(from: Vector3, to: Vector3, col: Color, dur := 0.42, arc := 1.6, size := 0.7, splash := true) -> float:
	Sfx.play("projectile")
	var root := Node3D.new()
	add_child(root)
	var hot := Color(col.r * 1.6 + 0.5, col.g * 1.6 + 0.5, col.b * 1.6 + 0.5, 1.0)
	var head := Node3D.new()
	root.add_child(head)
	head.position = from
	# The head: a tight white-hot point inside a soft halo of the colour.
	for k: Array in [[size * 0.95, Color(col.r * 1.3, col.g * 1.3, col.b * 1.3, 0.55)], [size * 0.42, Color(hot.r + 0.6, hot.g + 0.6, hot.b + 0.6, 1.0)]]:
		var q := MeshInstance3D.new()
		var mesh := QuadMesh.new()
		var mat := _add_mat(false)
		mat.albedo_color = k[1]
		# It lands on a card lying on the table: drawn over everything, so the table
		# never cuts it off on the way down.
		mat.no_depth_test = true
		mat.proximity_fade_enabled = false
		mat.render_priority = Card.OVER_LABELS
		mesh.material = mat
		mesh.size = Vector2(k[0], k[0])
		q.mesh = mesh
		q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		head.add_child(q)

	var p := GPUParticles3D.new()
	var m := ParticleProcessMaterial.new()
	m.spread = 180.0
	m.initial_velocity_min = 0.3
	m.initial_velocity_max = 1.3
	m.damping_min = 1.0
	m.damping_max = 2.0
	m.gravity = Vector3(0, -1.5, 0)
	m.scale_min = size * 0.07
	m.scale_max = size * 0.2
	m.color = hot
	m.color_ramp = _fade
	p.process_material = m
	p.draw_pass_1 = _quad
	p.amount = 26
	p.lifetime = 0.4
	p.local_coords = false
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	head.add_child(p)

	# The streak: a ribbon through the places the head has just been.
	var im := ImmediateMesh.new()
	var trail := MeshInstance3D.new()
	trail.mesh = im
	var tmat := StandardMaterial3D.new()
	tmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	tmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	tmat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	tmat.vertex_color_use_as_albedo = true
	tmat.cull_mode = BaseMaterial3D.CULL_DISABLED
	tmat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	tmat.no_depth_test = true
	tmat.render_priority = Card.OVER_LABELS
	trail.material_override = tmat
	trail.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(trail)
	var past: Array[Vector3] = []
	var keep := 14
	var draw_trail := func() -> void:
		im.clear_surfaces()
		if past.size() < 2:
			return
		var cam_pos := cam.global_position
		im.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
		for i in past.size():
			var k := float(i) / float(keep - 1)
			var along: Vector3 = (past[mini(i + 1, past.size() - 1)] - past[maxi(i - 1, 0)]).normalized()
			var side := along.cross(cam_pos - past[i]).normalized() * size * 0.19 * k
			var c := Color(lerpf(col.r, hot.r, k), lerpf(col.g, hot.g, k), lerpf(col.b, hot.b, k), k * k)
			im.surface_set_color(c)
			im.surface_add_vertex(past[i] + side)
			im.surface_set_color(c)
			im.surface_add_vertex(past[i] - side)
		im.surface_end()

	var ctrl := (from + to) * 0.5 + Vector3(0, arc, 0)
	var tw := root.create_tween()
	tw.tween_method(func(t: float) -> void:
		var u := 1.0 - t
		head.position = u * u * from + 2.0 * u * t * ctrl + t * t * to
		past.append(head.position)
		if past.size() > keep:
			past.pop_front()
		draw_trail.call()
	, 0.0, 1.0, dur).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	# It does not just vanish on arrival: it bursts on the target. The head swells and
	# fades as a flash, sparks and a ring break out from where it struck.
	tw.tween_callback(func() -> void:
		p.emitting = false
		if splash:
			flash(to + Vector3(0, 0.2, 0), hot, size * 2.6, 0.26)
			burst(to + Vector3(0, 0.2, 0), hot, 16, 3.2, false, 0.4, size * 0.2, Vector3(0, -5, 0))
			shockwave(to, col, size * 1.7, 0.38)
		var pop := head.create_tween().set_parallel()
		pop.tween_property(head, "scale", Vector3.ONE * 2.4, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		for c: Node in head.get_children():
			if c is MeshInstance3D:
				var mat: StandardMaterial3D = (c as MeshInstance3D).mesh.material
				pop.tween_property(mat, "albedo_color:a", 0.0, 0.18)
	)
	# The streak catches up with the head and is gone.
	tw.tween_method(func(_t: float) -> void:
		if not past.is_empty():
			past.pop_front()
		draw_trail.call()
	, 0.0, 1.0, 0.16)
	_later(dur + 0.9, root)
	return dur


## The targeting arrow from `a` to `b`, rebuilt every frame while visible. It is drawn
## flat on the screen, not in the table: a deep bow between the two points as the player
## sees them, turning hardest over its first third, thin as a hair at its source and
## broad at the head. It always bows up and away from the side the target is on (out to
## the left while the target is right of the source, and the other way round), so it
## flips the moment the pointer crosses the source, and it keeps its bow however close
## the pointer comes.
func arrow_show(a: Vector3, b: Vector3, col: Color) -> void:
	arrow_col = col
	_arrow.visible = true
	_arrow_mat.set_shader_parameter("color", col)
	_arrow_im.clear_surfaces()
	var sa := cam.unproject_position(a)
	var sb := cam.unproject_position(b)
	var d := sb - sa
	var span := d.length()
	if span < 3.0:
		return
	# Screen y runs down: with the target on the right the arc bows out counter-
	# clockwise (up, then left as the target rises over the source), else clockwise.
	var bow := Vector2(d.y, -d.x) / span if d.x >= 0.0 else Vector2(-d.y, d.x) / span
	# A lopsided bow through both points: it leaves the source steeply and does most of
	# its turning over the first third, then runs on in a gentler sweep to the target. Its
	# highest point, about a third of its length off the straight line, is kept on the screen.
	var view := cam.get_viewport().get_visible_rect().size
	var rise := minf(span * ARROW_RISE, view.y * 0.32)
	var peak := sa + d * ARROW_PEAK_T
	var margin := view.y * 0.04
	for ax in 2:
		if absf(bow[ax]) > 0.01:
			var edge := view[ax] - margin if bow[ax] > 0.0 else margin
			rise = minf(rise, maxf((edge - peak[ax]) / bow[ax], 0.0))
	rise = maxf(rise, span * 0.16)
	# Everything lies on one plane square to the camera, as deep as the middle of the
	# table, so the arrow's width (in world units there) looks the same all over the screen.
	var depth := -(cam.global_transform.affine_inverse() * Vector3.ZERO).z
	var bx := cam.global_basis.x
	var by := cam.global_basis.y
	var per_px := cam.project_position(Vector2.ZERO, depth).distance_to(cam.project_position(Vector2(100, 0), depth)) / 100.0
	# The bow's length along the way, to find where the head starts.
	var ns := 240
	var lens: Array[float] = [0.0]
	var prev := sa
	for j in range(1, ns + 1):
		var q := _arrow_at(sa, d, bow, rise, float(j) / ns)
		lens.append(lens[j - 1] + q.distance_to(prev))
		prev = q
	# The head is a straight triangle on the bow's last stretch, from a point on the
	# bow to the target, so it points the way the bow is going and never bends with it.
	var arc_px := lens[ns]
	var head_px := minf(clampf(arc_px * per_px * 0.13, 0.32, 0.7) / per_px, arc_px * 0.4)
	var at_base := arc_px - head_px
	var t_base := 1.0
	for j in range(1, ns + 1):
		if lens[j] >= at_base:
			t_base = (j - 1 + (at_base - lens[j - 1]) / maxf(lens[j] - lens[j - 1], 0.0001)) / ns
			break
	var base := _arrow_at(sa, d, bow, rise, t_base)
	var nb := 100
	var nh := 20
	var n := nb + nh
	var pts: Array[Vector3] = []
	var sides: Array[Vector3] = []
	var runs: Array[float] = []
	var run := 0.0
	var head_at := 0.0
	for i in n + 1:
		var sp: Vector2
		var tan: Vector2
		if i <= nb:
			var t := t_base * float(i) / nb
			sp = _arrow_at(sa, d, bow, rise, t)
			tan = d + bow * rise * _arrow_bend_d(t)
		else:
			sp = base.lerp(sb, float(i - nb) / nh)
			tan = sb - base
		var pt := cam.project_position(sp, depth)
		if i > 0:
			run += pt.distance_to(pts[i - 1])
		if i == nb:
			head_at = run
		pts.append(pt)
		runs.append(run)
		# Square to the arc on the screen (screen y down, camera y up).
		sides.append((bx * -tan.y - by * tan.x).normalized())
	# One strip from source to tip, so beam and head are a single shape: the beam
	# swells along its length, sweeps out into the head and narrows to the point.
	var head_len := maxf(run - head_at, 0.001)
	var wide := clampf(run * 0.035, 0.09, 0.17)
	var head_w := wide * 2.5
	var glow := clampf(run * 0.04, 0.12, 0.2)
	var body_len := maxf(run - head_len, 0.001)
	_arrow_im.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i in n + 1:
		var left := run - runs[i]
		var w := 0.0
		if left > head_len:
			w = lerpf(0.012, wide, pow(runs[i] / body_len, 1.6))
		else:
			var h := left / head_len
			# A concave sweep out from the beam over the back quarter of the head.
			w = minf(head_w * h / 0.75, lerpf(wide, head_w, smoothstep(1.0, 0.75, h)))
		var k := runs[i] / run
		# The glow is thin where the arrow starts and closes in to the very tip, so the
		# point stays sharp with nothing running on past it.
		var gl := glow * lerpf(0.35, 1.0, smoothstep(0.0, 0.5, k)) * lerpf(0.12, 1.0, smoothstep(0.0, head_len * 0.6, left))
		var col_v := Color(0, k, 0, smoothstep(0.0, 0.05, k))
		for sgn: float in [1.0, -1.0]:
			_arrow_im.surface_set_color(col_v)
			_arrow_im.surface_set_uv(Vector2(runs[i], (w + gl) * sgn))
			_arrow_im.surface_set_uv2(Vector2(w, w + gl))
			_arrow_im.surface_add_vertex(pts[i] + sides[i] * (w + gl) * sgn)
	_arrow_im.surface_end()


## How far the arrow bows out at its highest, as a share of the straight line between its
## ends (before the screen edges cut it down).
const ARROW_RISE := 0.34
## How much of the bow is the lopsided part that turns hard near the source (0: an even
## arch, 1: all of its turning at the start).
const ARROW_LEAN := 0.65
## Where along the straight line (0 at the source, 1 at the target) the bow is highest.
const ARROW_PEAK_T := 0.45


## The point `t` of the way along the arrow's bow on the screen.
func _arrow_at(sa: Vector2, d: Vector2, bow: Vector2, rise: float, t: float) -> Vector2:
	return sa + d * t + bow * rise * _arrow_bend(t)


## How far off the straight line the bow is at `t`, about 1 at its highest: an even arch
## mixed with a lopsided one (u - u³, u = 1 - t) that bends hardest at the source and
## eases to nothing at the target. Both arch the same way, so the bow never kinks back.
func _arrow_bend(t: float) -> float:
	var u := 1.0 - t
	return (1.0 - ARROW_LEAN) * 4.0 * t * u + ARROW_LEAN * 1.5 * sqrt(3.0) * (u - u * u * u)


## How fast `_arrow_bend` changes along `t`.
func _arrow_bend_d(t: float) -> float:
	var u := 1.0 - t
	return (1.0 - ARROW_LEAN) * 4.0 * (1.0 - 2.0 * t) + ARROW_LEAN * 1.5 * sqrt(3.0) * (3.0 * u * u - 1.0)


func arrow_shown() -> bool:
	return _arrow.visible


func arrow_hide() -> void:
	if _strike_t >= 0.0:
		return
	_arrow.visible = false


## The colour the arrow was last drawn in.
var arrow_col := Color.WHITE
## The arrow's strike once its target is picked: [source, target, colour], and how far
## into it (seconds; < 0: none).
var _strike: Array = []
var _strike_t := -1.0
const STRIKE_DUR := 0.16


## The arrow does not just vanish when its target is picked: its tail runs down it into
## the head, and it breaks on the target as a small impact.
func arrow_strike(a: Vector3, b: Vector3, col: Color) -> void:
	_strike = [a, b, col]
	_strike_t = 0.0
	arrow_show(a, b, col)


func _strike_step(dt: float) -> void:
	_strike_t += dt
	var k := _strike_t / STRIKE_DUR
	var b: Vector3 = _strike[1]
	var col: Color = _strike[2]
	if k >= 1.0:
		_strike_t = -1.0
		_arrow.visible = false
		var hot := col.lerp(Color.WHITE, 0.45)
		flash(b + Vector3(0, 0.2, 0), hot, 1.5, 0.24)
		burst(b + Vector3(0, 0.2, 0), hot, 14, 3.0, false, 0.4, 0.13, Vector3(0, -5, 0))
		shockwave(b, col, 1.2, 0.36)
		return
	arrow_show((_strike[0] as Vector3).lerp(b, k * k), b, col)


# ─────────────────────────────────────────────── whose turn it is ──

## How wide the turn effects on a player's half of the table are.
const TURN_W := 12.5

var _turn_side := -1
var _turn_quads: Array[MeshInstance3D] = []
var _turn_mats: Array[ShaderMaterial] = []
var _turn_tw: Array = [null, null]
var _turn_motes: CPUParticles3D
## The chevrons either side of the middle of the table that point at that player. They
## sit beside the centre, clear of the Active creatures, on a pivot that is turned to
## point them at the other player.
var _turn_mark: Node3D
var _turn_mark_mat: ShaderMaterial
var _turn_mark_tw: Tween
var _turn_mark_str := 0.0
## How big each chevron marker is and how far from the centre it sits, in table units.
const TURN_MARK := 0.8
const TURN_MARK_X := 1.75
const TURN_MARK_Z := 0.55


func _turn_build() -> void:
	var sh: Shader = load("res://shaders/turn_field.gdshader")
	for side in 2:
		var m := ShaderMaterial.new()
		m.shader = sh
		m.set_shader_parameter("sweep", 2.0)
		var q := MeshInstance3D.new()
		q.mesh = _plane
		q.material_override = m
		q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		q.visible = false
		# The opponent's half is the same sheet turned round, so that for both the
		# wave runs from the centre line towards the player.
		if side == 1:
			q.rotation.y = PI
		add_child(q)
		_turn_quads.append(q)
		_turn_mats.append(m)
	_turn_mark_mat = ShaderMaterial.new()
	_turn_mark_mat.shader = load("res://shaders/turn_mark.gdshader")
	_turn_mark_mat.set_shader_parameter("strength", 0.0)
	_turn_mark = Node3D.new()
	_turn_mark.position = Vector3(0, 0.015, 0)
	_turn_mark.visible = false
	add_child(_turn_mark)
	for sx: float in [-1.0, 1.0]:
		var k := MeshInstance3D.new()
		k.mesh = _plane
		k.material_override = _turn_mark_mat
		k.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		k.scale = Vector3(TURN_MARK, 1.0, TURN_MARK)
		k.position = Vector3(sx * TURN_MARK_X, 0, TURN_MARK_Z)
		_turn_mark.add_child(k)
	# Motes of light rising slowly off that half of the table. Moved by the game itself,
	# not on the graphics chip (GPUParticles3D): they stay in the world's own space, and
	# there a phone's chip (an Adreno 740) drew one that was not in the air yet, white and
	# a whole unit large, at the world's middle: half a white disc on the centre line,
	# the table hiding the other half, for as long as the turn lasted.
	var g := Gradient.new()
	g.set_color(0, Color(1, 1, 1, 0))
	g.set_color(1, Color(1, 1, 1, 0))
	g.add_point(0.25, Color(1, 1, 1, 1))
	_turn_motes = CPUParticles3D.new()
	_turn_motes.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	_turn_motes.emission_box_extents = Vector3(TURN_W * 0.44, 0.02, 2.0)
	_turn_motes.direction = Vector3(0, 1, 0)
	_turn_motes.spread = 25.0
	_turn_motes.initial_velocity_min = 0.12
	_turn_motes.initial_velocity_max = 0.45
	_turn_motes.gravity = Vector3.ZERO
	_turn_motes.scale_amount_min = 0.03
	_turn_motes.scale_amount_max = 0.08
	_turn_motes.color_ramp = g
	_turn_motes.mesh = _quad
	_turn_motes.amount = 16
	_turn_motes.lifetime = 3.6
	# Motes already in the air stay where they are when the turn changes sides.
	_turn_motes.local_coords = false
	_turn_motes.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_turn_motes.emitting = false
	add_child(_turn_motes)


func _turn_mark_set(v: float) -> void:
	_turn_mark_str = v
	_turn_mark_mat.set_shader_parameter("strength", v)


## Point the (faded out) markers along +z or, turned by PI, at the opponent.
func _turn_mark_place(turn: float, col: Color) -> void:
	_turn_mark.rotation.y = turn
	_turn_mark.visible = true
	_turn_mark_mat.set_shader_parameter("color", col)


## Mark player `p`'s half of the table in `col` for their turn (-1: neither half).
## `depth` is how far that half reaches from the centre line. A few motes of light rise
## from that half all turn, and a pair of chevron markers either side of the middle of
## the table points at that player. When the turn changes sides a soft wave of light and
## a few sparks roll from the centre line across the half of the player whose turn begins.
func turn_side(p: int, col := Color.WHITE, depth := 4.9) -> void:
	if _turn_quads.is_empty():
		if p < 0:
			return
		_turn_build()
	if p == _turn_side:
		return
	_turn_side = p
	_turn_motes.emitting = p >= 0
	# The markers go out where they were and come up pointing at the player whose turn
	# it is, as the wave leaves the centre line.
	if _turn_mark_tw != null and _turn_mark_tw.is_valid():
		_turn_mark_tw.kill()
	if p >= 0 or _turn_mark_str > 0.0:
		_turn_mark_tw = create_tween()
		if _turn_mark_str > 0.0:
			_turn_mark_tw.tween_method(_turn_mark_set, _turn_mark_str, 0.0, 0.18)
		if p >= 0:
			_turn_mark_tw.tween_callback(_turn_mark_place.bind(0.0 if p == 0 else PI, col))
			_turn_mark_tw.tween_method(_turn_mark_set, 0.0, 1.0, 0.45).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	if p < 0:
		return
	var sgn := 1.0 if p == 0 else -1.0
	var q := _turn_quads[p]
	q.scale = Vector3(TURN_W, 1.0, depth)
	q.position = Vector3(0, 0.01, sgn * depth * 0.5)
	q.visible = true
	var m := _turn_mats[p]
	m.set_shader_parameter("color", col)
	# The sheet is only there while the wave crosses it.
	var old: Tween = _turn_tw[p]
	if old != null and old.is_valid():
		old.kill()
	var tw := create_tween()
	tw.tween_method(func(v: float) -> void: m.set_shader_parameter("sweep", v), -0.1, 1.4, 1.1).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.tween_callback(q.hide)
	_turn_tw[p] = tw
	_turn_motes.emission_box_extents = Vector3(TURN_W * 0.44, 0.02, depth * 0.42)
	_turn_motes.color = Color(col.r, col.g, col.b, 0.7)
	_turn_motes.position = Vector3(0, 0.15, sgn * depth * 0.5)
	# Sparks thrown from the centre line across the half, in step with the wave.
	var s := GPUParticles3D.new()
	var sm := ParticleProcessMaterial.new()
	sm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	sm.emission_box_extents = Vector3(TURN_W * 0.44, 0.02, 0.1)
	sm.direction = Vector3(0, 0.12, sgn)
	sm.spread = 8.0
	sm.initial_velocity_min = 2.5
	sm.initial_velocity_max = 6.0
	sm.damping_min = 2.5
	sm.damping_max = 4.5
	sm.gravity = Vector3.ZERO
	sm.scale_min = 0.04
	sm.scale_max = 0.1
	sm.color = Color(col.r, col.g, col.b, 0.8)
	sm.color_ramp = _fade
	s.process_material = sm
	s.draw_pass_1 = _quad
	s.amount = 26
	s.lifetime = 1.0
	s.one_shot = true
	s.explosiveness = 0.85
	s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(s)
	s.position = Vector3(0, 0.08, 0)
	s.emitting = true
	_later(1.8, s)
