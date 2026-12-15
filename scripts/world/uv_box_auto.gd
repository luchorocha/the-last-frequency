extends Node3D
## Replaces BoxMesh visuals on direct children with metre-UV boxes at runtime.
## Collision shapes are untouched; this only fixes texture density/stretching.

func _ready() -> void:
	for child in get_children():
		var mesh_instance := child as MeshInstance3D
		if mesh_instance == null:
			continue
		var box := mesh_instance.mesh as BoxMesh
		if box == null:
			continue
		mesh_instance.mesh = UVMeshFactory.make_box(box.size)
