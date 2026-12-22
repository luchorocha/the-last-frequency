extends Node
## Applies rendering preferences from Settings. Owns the root viewport's 3D
## scaling, antialiasing and shadow atlas; the brightness and quality switches
## of WorldEnvironment nodes; registered reflection probes; and registered
## post-process layers. Scenes register optional features via groups, so this
## controller never needs fixed scene paths.

signal profile_applied

const QualityProfiles = preload("res://scripts/graphics/quality_profiles.gd")
const PROBE_GROUP := &"graphics_reflection_probe"
const POST_FX_GROUP := &"graphics_post_fx"
const QUALITY_LIGHT_GROUP := &"graphics_quality_light"

var profile: Dictionary = {}
var _profile_overrides: Dictionary = {}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Settings.changed.connect(_on_settings_changed)
	get_tree().node_added.connect(_on_node_added)
	apply()

func _on_settings_changed() -> void:
	apply()

func _on_node_added(node: Node) -> void:
	apply_to_node(node)

## Temporary benchmark values never enter Settings or the saved preferences.
## Passing an empty dictionary restores the currently selected preset.
func set_profile_overrides(values: Dictionary) -> void:
	_profile_overrides = values.duplicate()
	apply()

## Reapplies everything after a scene changed or a registered feature became
## ready. Cheap enough to call from scene _ready() methods.
func apply() -> void:
	profile = QualityProfiles.get_profile(Settings.quality)
	profile["rain_streaks"] = Settings.RAIN_COUNTS[Settings.rain_level]
	profile["shadows"] = Settings.shadows_enabled
	profile["ssao"] = Settings.ssao_enabled
	profile["glow"] = Settings.glow_enabled
	profile["volumetric_fog"] = Settings.volumetric_fog_enabled
	profile.merge(_profile_overrides, true)
	_apply_viewport()
	for node in get_tree().root.find_children("*", "WorldEnvironment", true, false):
		_apply_environment((node as WorldEnvironment).environment)
	for node in get_tree().get_nodes_in_group(PROBE_GROUP):
		_apply_reflection_probe(node as ReflectionProbe)
	for node in get_tree().get_nodes_in_group(POST_FX_GROUP):
		_apply_post_fx(node)
	for node in get_tree().get_nodes_in_group(QUALITY_LIGHT_GROUP):
		_apply_light(node as Light3D)
	profile_applied.emit()

## Applies this controller's ownership to one node. Also called by feature
## scripts when they finish _ready() and join their group.
func apply_to_node(node: Node) -> void:
	if node == null or not is_instance_valid(node) or not node.is_inside_tree():
		return
	if not (node is WorldEnvironment or node is Light3D or node is ReflectionProbe or node is CanvasLayer):
		return
	if node is WorldEnvironment:
		_apply_environment((node as WorldEnvironment).environment)
	if node.is_in_group(PROBE_GROUP) and node is ReflectionProbe:
		_apply_reflection_probe(node as ReflectionProbe)
	if node.is_in_group(POST_FX_GROUP):
		_apply_post_fx(node)
	if node.is_in_group(QUALITY_LIGHT_GROUP) and node is Light3D:
		_apply_light(node as Light3D)

func _apply_viewport() -> void:
	var win := get_window()
	win.scaling_3d_scale = Settings.render_scale
	win.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR if Settings.render_scale < 0.999 else Viewport.SCALING_3D_MODE_BILINEAR
	win.msaa_3d = int(profile["msaa_3d"]) as Viewport.MSAA
	win.screen_space_aa = int(profile["screen_space_aa"]) as Viewport.ScreenSpaceAA
	win.use_taa = false
	win.use_debanding = true
	win.anisotropic_filtering_level = int(profile["anisotropic_filtering_level"]) as Viewport.AnisotropicFiltering
	win.positional_shadow_atlas_size = int(profile["positional_shadow_atlas_size"])
	RenderingServer.directional_shadow_atlas_set_size(int(profile["directional_shadow_size"]), false)
	RenderingServer.directional_soft_shadow_filter_set_quality(int(profile["shadow_filter_quality"]))
	RenderingServer.positional_soft_shadow_filter_set_quality(int(profile["shadow_filter_quality"]))

func _apply_environment(env: Environment) -> void:
	if env == null:
		return
	# Brightness is the user's final world-display control. Quality toggles
	# capabilities without rewriting the authored look (colours, densities,
	# exposure, radii and intensities).
	env.adjustment_enabled = true
	env.adjustment_brightness = Settings.brightness
	env.ssao_enabled = bool(profile["ssao"])
	RenderingServer.environment_set_ssao_quality(int(profile["ssao_quality"]), true, 0.5, 2, 50.0, 300.0)
	env.glow_enabled = bool(profile["glow"])
	RenderingServer.environment_glow_set_use_bicubic_upscale(Settings.quality == QualityProfiles.HIGH)
	env.volumetric_fog_enabled = bool(profile["volumetric_fog"])
	RenderingServer.environment_set_volumetric_fog_volume_size(int(profile["volumetric_fog_size"]), 64)

func _apply_reflection_probe(probe: ReflectionProbe) -> void:
	if probe == null:
		return
	probe.visible = bool(profile["reflection_probe"])
	probe.enable_shadows = bool(profile["reflection_probe_shadows"])

func _apply_post_fx(node: Node) -> void:
	if node.has_method("apply_quality_profile"):
		node.call("apply_quality_profile", profile)

func _apply_light(light: Light3D) -> void:
	if light == null:
		return
	# Keep authored base values so repeated preset changes never compound.
	if not light.has_meta("_graphics_base_light_size"):
		light.set_meta("_graphics_base_light_size", light.light_size)
		light.set_meta("_graphics_base_shadow_blur", light.shadow_blur)
		light.set_meta("_graphics_base_shadow_enabled", light.shadow_enabled)
	var softness := float(profile["shadow_softness"])
	light.light_size = float(light.get_meta("_graphics_base_light_size")) * softness
	light.shadow_blur = float(light.get_meta("_graphics_base_shadow_blur")) * softness
	light.shadow_enabled = bool(profile["shadows"]) and bool(light.get_meta("_graphics_base_shadow_enabled", light.shadow_enabled))
	if light is OmniLight3D:
		(light as OmniLight3D).omni_shadow_mode = int(profile["omni_shadow_mode"]) as OmniLight3D.ShadowMode
	if light.has_method("apply_quality_profile"):
		light.call("apply_quality_profile", profile)
