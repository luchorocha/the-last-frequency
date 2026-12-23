extends RefCounted
## Validate benchmark arguments before making changes to the rendering device.

const Profiles = preload("res://scripts/graphics/quality_profiles.gd")
const SettingsScript = preload("res://scripts/settings.gd")
const LIMITS := {
	"msaa_3d": [0, Viewport.MSAA_MAX - 1],
	"screen_space_aa": [0, Viewport.SCREEN_SPACE_AA_MAX - 1],
	"anisotropic_filtering_level": [0, Viewport.ANISOTROPY_MAX - 1],
	"shadow_filter_quality": [0, RenderingServer.SHADOW_QUALITY_MAX - 1],
	"omni_shadow_mode": [0, 1],
	"ssao_quality": [0, RenderingServer.ENV_SSAO_QUALITY_ULTRA],
	"dust_motes": [0, Profiles.PROFILES[Profiles.HIGH].dust_motes],
	"rain_streaks": [0, Profiles.PROFILES[Profiles.HIGH].rain_streaks],
	"grain_strength": [0.0, 0.1],
	"vignette_strength": [0.0, 0.6],
	"shadow_softness": [0.0, 4.0],
	"volumetric_fog_size": [8, 512],
}

var out_path := "user://perf_report.json"
var presets := PackedStringArray(["low", "medium", "high"])
var size := Vector2i(1280, 720)
var render_scale := 1.0
var warmup := 10
var samples := 60
var storm_seed := 317
var live_storm := false
var overrides := {}

## Returns an error for invalid input. An empty string means the run can start.
func parse(args: PackedStringArray) -> String:
	for arg in args:
		if arg == "--live-storm":
			live_storm = true
			continue
		var pair := arg.split("=", true, 1)
		if pair.size() != 2 or pair[1].is_empty():
			return "Expected --option=value, got '%s'" % arg
		var value := pair[1]
		match pair[0]:
			"--out":
				out_path = value
			"--presets":
				presets = value.split(",")
				for preset in presets:
					if not Profiles.PROFILES.has(preset) or presets.count(preset) > 1:
						return "Unknown or repeated preset '%s'" % preset
			"--size":
				var dimensions := value.split("x")
				if dimensions.size() != 2 or not _integer(dimensions[0], 320, 16384) \
						or not _integer(dimensions[1], 240, 16384):
					return "Expected --size=WIDTHxHEIGHT between 320x240 and 16384x16384"
				size = Vector2i(int(dimensions[0]), int(dimensions[1]))
			"--scale":
				if not value.is_valid_float() or float(value) not in SettingsScript.RENDER_SCALES:
					return "Expected --scale=1, 0.75 or 0.5"
				render_scale = float(value)
			"--warmup", "--samples", "--seed":
				var maximum := 2147483647 if pair[0] == "--seed" else 1000000
				if not _integer(value, 1 if pair[0] == "--samples" else 0, maximum):
					return "Invalid integer or out of range: %s" % arg
				match pair[0]:
					"--warmup": warmup = int(value)
					"--samples": samples = int(value)
					"--seed": storm_seed = int(value)
			"--no":
				for key in value.split(","):
					var error := _override(key, "0")
					if not error.is_empty():
						return error
			"--set":
				var assignment := value.split("=", true, 1)
				if assignment.size() != 2:
					return "Expected --set=KEY=VALUE"
				var error := _override(assignment[0], assignment[1])
				if not error.is_empty():
					return error
			_:
				return "Unknown benchmark option '%s'" % pair[0]
	return ""

func _integer(raw: String, minimum: int, maximum: int) -> bool:
	return raw.is_valid_int() and raw.length() <= 10 and int(raw) >= minimum and int(raw) <= maximum

func _override(key: String, raw: String) -> String:
	if overrides.has(key):
		return "Repeated quality override '%s'" % key
	var default_value: Variant = Profiles.PROFILES[Profiles.MEDIUM].get(key)
	if default_value is bool:
		if raw not in ["true", "false", "1", "0"]:
			return "Expected a boolean for '%s'" % key
		overrides[key] = raw in ["true", "1"]
	elif key in ["positional_shadow_atlas_size", "directional_shadow_size"]:
		if not _integer(raw, 256, 8192) or nearest_po2(int(raw)) != int(raw):
			return "Expected a power of two from 256 to 8192 for '%s'" % key
		overrides[key] = int(raw)
	elif LIMITS.has(key):
		var bounds: Array = LIMITS[key]
		if default_value is int and _integer(raw, bounds[0], bounds[1]):
			overrides[key] = int(raw)
		elif default_value is float and raw.is_valid_float() \
				and float(raw) >= bounds[0] and float(raw) <= bounds[1]:
			overrides[key] = float(raw)
		else:
			return "Expected %s in %s for '%s'" % [type_string(typeof(default_value)), bounds, key]
	else:
		return "Unknown or unsupported quality key '%s'" % key
	return ""
