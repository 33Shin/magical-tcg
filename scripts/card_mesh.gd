class_name CardMesh
## Procedural rounded card with real thickness. Surfaces: 0 = front, 1 = back, 2 = edge.
## The card lies in the XY plane with its face towards +Z.

const W := 1.26
const H := 1.76
const R := 0.085
const T := 0.016
const CORNER_STEPS := 7

static var _mesh: ArrayMesh


static func outline() -> PackedVector2Array:
	var pts := PackedVector2Array()
	var cx := W * 0.5 - R
	var cy := H * 0.5 - R
	var centers := [Vector2(cx, cy), Vector2(-cx, cy), Vector2(-cx, -cy), Vector2(cx, -cy)]
	for ci in 4:
		for s in CORNER_STEPS + 1:
			var a := (ci + float(s) / CORNER_STEPS) * PI * 0.5
			pts.append(centers[ci] + Vector2(cos(a), sin(a)) * R)
	return pts


static func get_mesh() -> ArrayMesh:
	if _mesh != null:
		return _mesh
	var pts := outline()
	var n := pts.size()
	_mesh = ArrayMesh.new()
	for side in 2:
		var z := T * 0.5 if side == 0 else -T * 0.5
		var nrm := Vector3(0, 0, 1.0 if side == 0 else -1.0)
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in n:
			var a := pts[i]
			var b := pts[(i + 1) % n]
			var tri := [Vector2.ZERO, b, a] if side == 0 else [Vector2.ZERO, a, b]
			for v: Vector2 in tri:
				var u := v.x / W + 0.5
				if side == 1:
					u = 1.0 - u
				st.set_normal(nrm)
				st.set_uv(Vector2(u, 0.5 - v.y / H))
				st.add_vertex(Vector3(v.x, v.y, z))
		st.commit(_mesh)
	var se := SurfaceTool.new()
	se.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in n:
		var a := pts[i]
		var b := pts[(i + 1) % n]
		var nrm := Vector3(a.x + b.x, a.y + b.y, 0).normalized()
		var quad := [
			Vector3(a.x, a.y, T * 0.5), Vector3(b.x, b.y, T * 0.5), Vector3(b.x, b.y, -T * 0.5),
			Vector3(a.x, a.y, T * 0.5), Vector3(b.x, b.y, -T * 0.5), Vector3(a.x, a.y, -T * 0.5),
		]
		for v: Vector3 in quad:
			se.set_normal(nrm)
			se.set_uv(Vector2(v.x / W + 0.5, 0.5 - v.y / H))
			se.add_vertex(v)
	se.commit(_mesh)
	return _mesh
