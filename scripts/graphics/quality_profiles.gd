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
		"material_ao": false,
		"parallax": false,
		"rain_streaks": 3000,
		# Screen-space AA: 0 off, 1 FXAA, 2 SMAA. MSAA: 0 off, 1 2x.
		"msaa_3d": 0,
		"screen_space_aa": 0,
		# Viewport anisotropy: 1 = 2x, 2 = 4x, 3 = 8x.
		"anisotropic_filtering_level": 0,
		"positional_shadow_atlas_size": 1024,
		"directional_shadow_size": 1024,
		"shadow_softness": 0.5,
		"shadow_filter_quality": 0,
		"omni_shadow_mode": 0,
		"shadows": false,
		"ssao": false,
		"ssao_quality": 0,
		"glow": false,
		"reflection_probe": false,
		"reflection_probe_shadows": false,
		"volumetric_fog": false,
		"volumetric_fog_size": 32,
		"grain_strength": 0.0,
		"vignette_strength": 0.1,
	},
	MEDIUM: {
		"label": "Media",
		"material_ao": true,
		"parallax": false,
		"rain_streaks": 5200,
		"msaa_3d": 0,
		"screen_space_aa": 1,
		"shadows": true,
		"anisotropic_filtering_level": 2,
		"positional_shadow_atlas_size": 1024,
		"directional_shadow_size": 2048,
		"shadow_softness": 1.0,
		"shadow_filter_quality": 1,
		"omni_shadow_mode": 0,
		"ssao": true,
		"ssao_quality": 1,
		"glow": true,
		"reflection_probe": true,
		"reflection_probe_shadows": false,
		"volumetric_fog": false,
		"volumetric_fog_size": 48,
		"grain_strength": 0.0,
		"vignette_strength": 0.14,
	},
	HIGH: {
		"label": "Alta",
		"material_ao": true,
		"parallax": true,
		"rain_streaks": 7600,
		"msaa_3d": 0,
		"screen_space_aa": 2,
		"shadows": true,
		"anisotropic_filtering_level": 3,
		"positional_shadow_atlas_size": 4096,
		"directional_shadow_size": 4096,
		"shadow_softness": 1.35,
		"shadow_filter_quality": 2,
		"omni_shadow_mode": 1,
		"ssao": true,
		"ssao_quality": 2,
		"glow": true,
		"reflection_probe": true,
		"reflection_probe_shadows": false,
		"volumetric_fog": true,
		"volumetric_fog_size": 48,
		"grain_strength": 0.006,
		"vignette_strength": 0.12,
	},
}

static func get_profile(id: String) -> Dictionary:
	var key := id if PROFILES.has(id) else MEDIUM
	return (PROFILES[key] as Dictionary).duplicate()
