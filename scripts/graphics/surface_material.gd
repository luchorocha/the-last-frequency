extends StandardMaterial3D
## Shared by the authored surfaces and duplicates such as wet paving.
## Wait for the resource loader to assign the maps before choosing features.
func _init() -> void:
	Graphics.profile_applied.connect(_apply_detail)
	_apply_detail.call_deferred()

func _apply_detail() -> void:
	ao_enabled = Graphics.profile.material_ao
	heightmap_enabled = heightmap_texture != null and Graphics.profile.relief > 0
	heightmap_deep_parallax = Graphics.profile.relief == 2
	heightmap_min_layers = 8
	heightmap_max_layers = 24
	texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
