extends RefCounted
## Central quality-preset data. Profiles own capability switches and
## resolution-dependent values only; light colours/energies, material tints,
## fog density and exposure stay authored in scenes and material resources.

const LOW := "low"
const MEDIUM := "medium"
const HIGH := "high"

const PROFILES := {
	LOW: {
		"label": "Baja",
		# Screen-space AA: 0 off, 1 FXAA, 2 SMAA. MSAA: 0 off, 1 2x.
		"msaa_3d": 0,
		"screen_space_aa": 0,
		# Viewport anisotropy: 1 = 2x, 2 = 4x, 3 = 8x.
		"anisotropic_filtering_level": 0,
		"positional_shadow_atlas_size": 1024,
		"shadow_softness": 0.5,
		"shadows": false,
		"ssao": false,
		"glow": false,
		"reflection_probe": false,
		"volumetric_fog": false,
		"grain_strength": 0.0,
		"vignette_strength": 0.1,
	},
	MEDIUM: {
		"label": "Media",
		"msaa_3d": 0,
		"screen_space_aa": 2,
		"shadows": true,
		"anisotropic_filtering_level": 2,
		"positional_shadow_atlas_size": 4096,
		"shadow_softness": 1.0,
		"ssao": true,
		"glow": true,
		"reflection_probe": true,
		"volumetric_fog": true,
		"grain_strength": 0.009,
		"vignette_strength": 0.14,
	},
	HIGH: {
		"label": "Alta",
		"msaa_3d": 1,
		"screen_space_aa": 0,
		"shadows": true,
		"anisotropic_filtering_level": 3,
		"positional_shadow_atlas_size": 8192,
		"shadow_softness": 1.35,
		"ssao": true,
		"glow": true,
		"reflection_probe": true,
		"volumetric_fog": true,
		"grain_strength": 0.006,
		"vignette_strength": 0.12,
	},
}

static func get_profile(id: String) -> Dictionary:
	var key := id if PROFILES.has(id) else MEDIUM
	return (PROFILES[key] as Dictionary).duplicate()
