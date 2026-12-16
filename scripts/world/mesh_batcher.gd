class_name StaticMeshBatcher
extends RefCounted
## Combines static mesh surfaces by material and shadow mode while keeping
## collision bodies and their shapes in their original scene locations.

static func batch_meshes(parent: Node3D, meshes: Array[MeshInstance3D],
		batch_name: String = "BatchedGeometry") -> Array[MeshInstance3D]:
	var buckets: Dictionary = {}
	var eligible: Array[MeshInstance3D] = []
	for instance in meshes:
		if not is_instance_valid(instance) or instance.mesh == null or not instance.is_inside_tree():
			continue
		var transform := parent.global_transform.affine_inverse() * instance.global_transform
		# SurfaceTool transforms positions, normals and tangents. Keep mirrored
		# geometry untouched because its triangle winding needs explicit reversal.
		if transform.basis.determinant() <= 0.0:
			continue
		eligible.append(instance)
		for surface in instance.mesh.get_surface_count():
			var material := instance.material_override
			if material == null:
				material = instance.get_surface_override_material(surface)
			if material == null:
				material = instance.mesh.surface_get_material(surface)
			var cast_shadow := int(instance.cast_shadow)
			var bucket_key := str(cast_shadow)
			var bucket: Dictionary = buckets.get(bucket_key, {})
			if bucket.is_empty():
				bucket = {"cast_shadow": cast_shadow, "surfaces": {}}
				buckets[bucket_key] = bucket
			var surface_key := str(material.get_instance_id() if material != null else 0)
			var surfaces: Dictionary = bucket["surfaces"]
			var surface_bucket: Dictionary = surfaces.get(surface_key, {})
			var tool: SurfaceTool
			if surface_bucket.is_empty():
				tool = SurfaceTool.new()
				tool.begin(Mesh.PRIMITIVE_TRIANGLES)
				tool.set_material(material)
				surface_bucket = {"tool": tool, "material": material}
				surfaces[surface_key] = surface_bucket
			else:
				tool = surface_bucket["tool"] as SurfaceTool
			tool.append_from(instance.mesh, surface, transform)
	var result: Array[MeshInstance3D] = []
	var index := 0
	for bucket_key in buckets:
		var bucket: Dictionary = buckets[bucket_key]
		var combined_mesh := ArrayMesh.new()
		for surface_key in bucket["surfaces"]:
			var surface_bucket: Dictionary = bucket["surfaces"][surface_key]
			var tool := surface_bucket["tool"] as SurfaceTool
			var surface_mesh := tool.commit()
			var arrays := surface_mesh.surface_get_arrays(0)
			combined_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
			combined_mesh.surface_set_material(combined_mesh.get_surface_count() - 1,
					surface_bucket["material"] as Material)
		var combined := MeshInstance3D.new()
		combined.name = "%s_%02d" % [batch_name, index]
		combined.mesh = combined_mesh
		combined.cast_shadow = int(bucket["cast_shadow"]) as GeometryInstance3D.ShadowCastingSetting
		parent.add_child(combined)
		result.append(combined)
		index += 1
	for instance in eligible:
		instance.visible = false
		instance.queue_free()
	return result
