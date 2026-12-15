class_name UVMeshFactory
extends RefCounted
## Builds simple box meshes whose UVs are measured in metres for every face.
## The procedural room and props use these instead of BoxMesh's per-face 0..1
## UVs, which stretch textures on long or non-square surfaces. Materials then
## tile with uv1_scale = 1 / tile_size_in_metres.

static func make_box(size: Vector3) -> ArrayMesh:
	var hx := size.x * 0.5
	var hy := size.y * 0.5
	var hz := size.z * 0.5
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Each face: outward normal, bottom-left origin, right axis and up axis,
	# with right x up = normal so the clockwise triangles face outward.
	# +X
	_add_face(st, Vector3(1, 0, 0), Vector3(hx, -hy, hz),
			Vector3(0, 0, -1), Vector3(0, 1, 0), size.z, size.y)
	# -X
	_add_face(st, Vector3(-1, 0, 0), Vector3(-hx, -hy, -hz),
			Vector3(0, 0, 1), Vector3(0, 1, 0), size.z, size.y)
	# +Y
	_add_face(st, Vector3(0, 1, 0), Vector3(-hx, hy, hz),
			Vector3(1, 0, 0), Vector3(0, 0, -1), size.x, size.z)
	# -Y
	_add_face(st, Vector3(0, -1, 0), Vector3(-hx, -hy, -hz),
			Vector3(1, 0, 0), Vector3(0, 0, 1), size.x, size.z)
	# +Z
	_add_face(st, Vector3(0, 0, 1), Vector3(-hx, -hy, hz),
			Vector3(1, 0, 0), Vector3(0, 1, 0), size.x, size.y)
	# -Z
	_add_face(st, Vector3(0, 0, -1), Vector3(hx, -hy, -hz),
			Vector3(-1, 0, 0), Vector3(0, 1, 0), size.x, size.y)
	st.generate_tangents()
	return st.commit()

static func _add_face(st: SurfaceTool, normal: Vector3, origin: Vector3,
		u_axis: Vector3, v_axis: Vector3, width: float, height: float) -> void:
	var p0 := origin
	var p1 := origin + u_axis * width
	var p2 := p1 + v_axis * height
	var p3 := origin + v_axis * height
	var uv0 := Vector2(0, height)
	var uv1 := Vector2(width, height)
	var uv2 := Vector2(width, 0)
	var uv3 := Vector2(0, 0)
	st.set_normal(normal)
	# Clockwise winding as seen from outside.
	st.set_uv(uv0); st.add_vertex(p0)
	st.set_uv(uv3); st.add_vertex(p3)
	st.set_uv(uv2); st.add_vertex(p2)
	st.set_uv(uv0); st.add_vertex(p0)
	st.set_uv(uv2); st.add_vertex(p2)
	st.set_uv(uv1); st.add_vertex(p1)
