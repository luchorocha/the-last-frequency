class_name UVMeshFactory
extends RefCounted
## Builds simple box meshes whose UVs are measured in metres for every face.
## The procedural room and props use these instead of BoxMesh's per-face 0..1
## UVs, which stretch textures on long or non-square surfaces. Materials then
## tile with uv1_scale = 1 / tile_size_in_metres.

static var _box_cache: Dictionary = {}

static func make_box(size: Vector3) -> ArrayMesh:
	var quantized := Vector3(snappedf(size.x, 0.0005), snappedf(size.y, 0.0005), snappedf(size.z, 0.0005))
	if _box_cache.has(quantized):
		return _box_cache[quantized] as ArrayMesh
	var hx := size.x * 0.5
	var hy := size.y * 0.5
	var hz := size.z * 0.5
	var vertices: Array[Vector3] = []
	var normals: Array[Vector3] = []
	var uvs: Array[Vector2] = []
	var tangents: Array[float] = []
	var indices: Array[int] = []
	# Each face: outward normal, bottom-left origin, right axis and up axis,
	# with right x up = normal so the clockwise triangles face outward.
	# +X
	_add_face(vertices, normals, uvs, tangents, indices, Vector3(1, 0, 0), Vector3(hx, -hy, hz),
			Vector3(0, 0, -1), Vector3(0, 1, 0), size.z, size.y)
	# -X
	_add_face(vertices, normals, uvs, tangents, indices, Vector3(-1, 0, 0), Vector3(-hx, -hy, -hz),
			Vector3(0, 0, 1), Vector3(0, 1, 0), size.z, size.y)
	# +Y
	_add_face(vertices, normals, uvs, tangents, indices, Vector3(0, 1, 0), Vector3(-hx, hy, hz),
			Vector3(1, 0, 0), Vector3(0, 0, -1), size.x, size.z)
	# -Y
	_add_face(vertices, normals, uvs, tangents, indices, Vector3(0, -1, 0), Vector3(-hx, -hy, -hz),
			Vector3(1, 0, 0), Vector3(0, 0, 1), size.x, size.z)
	# +Z
	_add_face(vertices, normals, uvs, tangents, indices, Vector3(0, 0, 1), Vector3(-hx, -hy, hz),
			Vector3(1, 0, 0), Vector3(0, 1, 0), size.x, size.y)
	# -Z
	_add_face(vertices, normals, uvs, tangents, indices, Vector3(0, 0, -1), Vector3(hx, -hy, -hz),
			Vector3(-1, 0, 0), Vector3(0, 1, 0), size.x, size.y)
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = PackedVector3Array(vertices)
	arrays[Mesh.ARRAY_NORMAL] = PackedVector3Array(normals)
	arrays[Mesh.ARRAY_TEX_UV] = PackedVector2Array(uvs)
	arrays[Mesh.ARRAY_TANGENT] = PackedFloat32Array(tangents)
	arrays[Mesh.ARRAY_INDEX] = PackedInt32Array(indices)
	var result := ArrayMesh.new()
	result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	_box_cache[quantized] = result
	return result

static func _add_face(vertices: Array[Vector3], normals: Array[Vector3], uvs: Array[Vector2],
		tangents: Array[float], indices: Array[int], normal: Vector3, origin: Vector3,
		u_axis: Vector3, v_axis: Vector3, width: float, height: float) -> void:
	var p0 := origin
	var p1 := origin + u_axis * width
	var p2 := p1 + v_axis * height
	var p3 := origin + v_axis * height
	var uv0 := Vector2(0, height)
	var uv1 := Vector2(width, height)
	var uv2 := Vector2(width, 0)
	var uv3 := Vector2(0, 0)
	var base := vertices.size()
	vertices.append_array([p0, p3, p2, p1])
	normals.append_array([normal, normal, normal, normal])
	uvs.append_array([uv0, uv3, uv2, uv1])
	for i in 4:
		tangents.append_array([u_axis.x, u_axis.y, u_axis.z, 1.0])
	indices.append_array([base, base + 1, base + 2, base, base + 2, base + 3])
