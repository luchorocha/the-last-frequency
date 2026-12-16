extends Node3D
## Replaces BoxMesh visuals on direct children with metre-UV boxes at runtime.
## Collision shapes are untouched; this only fixes texture density/stretching.

@export var batch_static_children: bool = true

func _ready() -> void:
	for child in get_children():
		var mesh_instance := child as MeshInstance3D
		if mesh_instance == null:
			continue
		var box := mesh_instance.mesh as BoxMesh
		if box == null:
			continue
		mesh_instance.mesh = UVMeshFactory.make_box(box.size)
	for child in get_children():
		var mesh_instance := child as MeshInstance3D
		if mesh_instance == null or mesh_instance.mesh == null:
			continue
		var bounds := mesh_instance.mesh.get_aabb().size * mesh_instance.scale.abs()
		if minf(bounds.x, minf(bounds.y, bounds.z)) <= 0.05:
			mesh_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if not batch_static_children:
		return
	var static_meshes: Array[MeshInstance3D] = []
	for child in get_children():
		var mesh_instance := child as MeshInstance3D
		if mesh_instance == null or mesh_instance.is_in_group("no_batch") or mesh_instance.get_meta("no_batch", false):
			continue
		static_meshes.append(mesh_instance)
	StaticMeshBatcher.batch_meshes(self, static_meshes)
