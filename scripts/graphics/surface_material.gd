extends StandardMaterial3D
## Shared by the authored surfaces and duplicates such as wet paving.
## Wait for the resource loader to assign the maps before choosing features.
func _init() -> void:
	Graphics.profile_applied.connect(_apply_detail)
	_apply_detail.call_deferred()

func _apply_detail() -> void:
	ao_enabled = Graphics.profile.material_ao
	heightmap_enabled = Graphics.profile.parallax
