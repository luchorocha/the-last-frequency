extends SceneTree
## Graphics acceptance check (headless, no window needed):
##
##   godot --headless --path . --fixed-fps 60 -s res://tests/graphics_check.gd
##
## Verifies the Forward+ desktop configuration, the native-resolution default,
## the quality-preset data and its application to viewport/environment/
## reflection probe/post-FX, the independent 3D render scale, the lighting rig
## (moon/window/lamp/flashlight shadows), textured surfaces and their import
## settings, the exterior backdrop, and the UI layer ordering.
## Exits with code 0 when every check passes, 1 otherwise.

const MAIN_SCENE := "res://scenes/main/main.tscn"
const AudioTeardown = preload("res://scripts/audio_teardown.gd")
const QUALITY_PROFILES := preload("res://scripts/graphics/quality_profiles.gd")
const PBR := "res://assets/textures_pbr/"
const COOKIE := PBR + "special/flashlight_cookie.png"
const BACKDROP := PBR + "special/night_backdrop.png"
const MATERIAL_BASES: Array[String] = [
	"plaster_wall", "plaster_ceiling", "ceiling_boards", "floor_wood",
	"furniture_wood", "painted_metal", "fabric", "brass",
	"ground", "stone", "roof_shingle", "bark", "foliage", "outdoor_timber", "paper",
]

var failures: Array[String] = []
var main: Node3D
var settings: Node
var graphics: Node
var env: Environment
var post_material: ShaderMaterial
var probe: ReflectionProbe
var frames := 0
var checks_done := false

func _initialize() -> void:
	_check_project_settings()
	_check_asset_files()
	settings = root.get_node_or_null("Settings")
	graphics = root.get_node_or_null("Graphics")
	if settings == null:
		failures.append("Settings autoload missing")
	if graphics == null:
		failures.append("Graphics autoload missing")
	if settings == null or graphics == null:
		_finish()
		return
	var packed: Resource = load(MAIN_SCENE)
	if packed == null or not (packed is PackedScene):
		failures.append("main.tscn failed to load")
		_finish()
		return
	main = packed.instantiate()
	root.add_child(main)

func _process(_delta: float) -> bool:
	if checks_done:
		return false
	frames += 1
	# Room and lamp build their visual nodes in _ready, which runs after the
	# first tree iteration when the scene is added from _initialize.
	if frames < 3:
		return false
	checks_done = true
	_run_checks()
	return false

func _run_checks() -> void:
	# Let the Settings autoload finish loading first. Resetting during
	# SceneTree._initialize would be overwritten by its later _ready() load.
	settings.call("reset_to_defaults")
	_check_settings_defaults()
	_check_settings_video_toggles()
	_check_scene_structure()
	_check_materials()
	_check_material_assignments()
	_check_quality_profiles()
	_check_quality_application()
	_check_render_scale_independence()
	_check_brightness_isolation()
	await _check_native_window_follow()
	settings.call("reset_to_defaults")
	if not await AudioTeardown.drain(self, main):
		failures.append("Audio did not finish")
	_finish()

## canvas_items keeps the UI reference canvas fixed while the 3D target follows
## the drawable window size at 100% render scale.
func _check_native_window_follow() -> void:
	var original_size := DisplayServer.window_get_size()
	var resized := Vector2i(960, 540)
	DisplayServer.window_set_size(resized)
	for i in 3:
		await process_frame
	var actual_size := DisplayServer.window_get_size()
	_expect(actual_size == resized, "window resize did not reach 960x540")
	# Godot's headless display driver exposes a 64x64 root and a 4x4 dummy
	# texture, so only a real display can validate the physical render target.
	if DisplayServer.get_name() != "headless":
		_expect(root.size == actual_size,
				"root viewport size %s does not follow the window %s" % [str(root.size), str(actual_size)])
		var texture_size := Vector2i(root.get_texture().get_size())
		_expect(texture_size == actual_size,
				"native 3D target %s does not match the window %s" % [str(texture_size), str(actual_size)])
	_expect(is_equal_approx(root.scaling_3d_scale, 1.0),
			"quality settings changed native render scale during resize")
	_expect(root.content_scale_size == Vector2i(1280, 720),
			"window resize changed the 1280x720 UI reference canvas")
	DisplayServer.window_set_size(original_size)
	for i in 3:
		await process_frame

func _check_project_settings() -> void:
	_expect(
			str(ProjectSettings.get_setting("rendering/renderer/rendering_method", "")) == "forward_plus",
			"renderer is not forward_plus")
	_expect(
			int(ProjectSettings.get_setting("display/window/size/viewport_width", 0)) == 1280
			and int(ProjectSettings.get_setting("display/window/size/viewport_height", 0)) == 720,
			"UI reference viewport is not 1280x720")
	_expect(
			str(ProjectSettings.get_setting("display/window/stretch/mode", "")) == "canvas_items",
			"stretch mode is not canvas_items")
	_expect(
			str(ProjectSettings.get_setting("display/window/stretch/aspect", "")) == "expand",
			"stretch aspect is not expand")
	_expect(bool(ProjectSettings.get_setting("rendering/occlusion_culling/use_occlusion_culling", false)),
			"3D occlusion culling is disabled")
	_expect(
			bool(ProjectSettings.get_setting("rendering/anti_aliasing/quality/use_debanding", false)),
			"debanding is disabled")
	_expect(
			int(ProjectSettings.get_setting("rendering/textures/default_filters/anisotropic_filtering_level", 0)) >= 2,
			"default anisotropic filtering is below 4x")

func _check_canvas_images() -> void:
	# These controls scale photographs and paper independently of the project's canvas default.
	for pair in [["interactables/photo_view", "Preview/Print"], ["interactables/note_view", "Page"]]:
		var view := (load("res://scenes/%s.tscn" % pair[0]) as PackedScene).instantiate()
		var image := view.get_node(pair[1]) as Control
		_expect(image.texture_filter == CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS,
				"%s is not linearly filtered with mipmaps" % pair[0])
		if pair[1] == "Page":
			_expect(image.PAPER == load(PBR + "paper/paper_albedo.png"), "Reading view uses old paper")
		view.free()

func _check_map(path: String, source_size: Vector2i, normal: bool) -> void:
	var cfg := ConfigFile.new()
	if cfg.load(path + ".import") != OK:
		failures.append("Missing import settings for " + path)
		return
	var texture := load(path) as Texture2D
	if texture == null:
		failures.append("Missing PBR texture " + path)
		return
	var limit: int = cfg.get_value("params", "process/size_limit")
	var size := source_size if limit == 0 else source_size * limit / source_size.x
	_expect(Vector2i(texture.get_size()) == size, "Unexpected dimensions for " + path)
	_expect(cfg.get_value("params", "mipmaps/generate"), "No mipmaps for " + path)
	_expect(cfg.get_value("params", "compress/mode") == 2 and cfg.get_value("params", "detect_3d/compress_to") == 0,
			"VRAM compression is not fixed for " + path)
	_expect(cfg.get_value("params", "compress/normal_map") == int(normal)
			and not cfg.get_value("params", "process/normal_map_invert_y"), "Wrong OpenGL normal settings for " + path)

func _check_asset_files() -> void:
	_check_canvas_images()
	var manifest: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(PBR + "manifest.json"))
	for base in MATERIAL_BASES:
		var size: Array = manifest[base]["size"]
		for suffix: String in manifest[base]["maps"]:
			_check_map(PBR + "%s/%s_%s.png" % [base, base, suffix], Vector2i(size[0], size[1]), suffix == "normal")
	_check_map(COOKIE, Vector2i(2048, 2048), false)
	_check_map(BACKDROP, Vector2i(4096, 2048), false)
	var ground_texture := load(PBR + "ground/ground_albedo.png") as Texture2D
	var ground_image := ground_texture.get_image() if ground_texture != null else null
	if ground_image == null or ground_image.is_empty():
		failures.append("generated ground albedo could not be read")
	else:
		if ground_image.is_compressed() and ground_image.decompress() != OK:
			failures.append("generated ground albedo could not be decompressed")
		else:
			var sample := ground_image.get_pixelv(ground_image.get_size() / 2)
			_expect(absf(sample.r - sample.g) + absf(sample.g - sample.b) > 0.02,
					"generated albedo maps are still grayscale")
	for background in ["main_menu_background.jpeg"]:
		var background_cfg := ConfigFile.new()
		var background_path := "res://assets/%s.import" % background
		if background_cfg.load(background_path) != OK:
			failures.append("Missing import settings for " + background_path)
			continue
		_expect(int(background_cfg.get_value("params", "compress/mode", -1)) == 2,
				"%s is not VRAM compressed" % background)
		_expect(int(background_cfg.get_value("params", "process/size_limit", 0)) == 1280,
				"%s is not capped at 1280 pixels" % background)
	var cookie_texture := load(COOKIE) as Texture2D
	var cookie := cookie_texture.get_image() if cookie_texture != null else null
	if cookie == null or cookie.is_empty() or (cookie.is_compressed() and cookie.decompress() != OK):
		failures.append("Flashlight cookie image could not be read")
	else:
		_expect(cookie.get_pixel(cookie.get_width() / 2, cookie.get_height() / 2).r > 0.8,
				"flashlight cookie hotspot is too dim")
		_expect(cookie.get_pixel(0, 0).r < 0.05,
				"flashlight cookie edge does not fade out")
	_expect(
			FileAccess.file_exists("res://tools/generate_graphics_assets.py"),
			"Texture generator tool is missing")
	_expect(
			FileAccess.file_exists("res://tools/capture_graphics.gd"),
			"Visual capture tool is missing")

func _check_settings_defaults() -> void:
	_expect(settings.get("quality") == "medium", "default quality is not medium")
	_expect(settings.get("render_scale") == 1.0, "default 3D render scale is not native")
	_expect(settings.get("brightness") == 1.0, "default brightness is not 1.0")
	_expect(settings.get("vsync") == true, "default VSync is disabled")
	_expect(settings.get("show_fps") == false, "FPS counter is enabled by default")
	var scales: Array = (load("res://scripts/settings.gd") as Script).get_script_constant_map().get("RENDER_SCALES", [])
	_expect(scales.size() == 3 and scales[0] == 1.0 and scales[1] == 0.75 and scales[2] == 0.5,
			"render scale choices are not [1.0, 0.75, 0.5]")
	var labels: Dictionary = (load("res://scripts/settings.gd") as Script).get_script_constant_map().get("QUALITY_LABELS", {})
	_expect(labels.get("low") == "Baja" and labels.get("medium") == "Media" and labels.get("high") == "Alta",
			"quality labels are not the Spanish Baja/Media/Alta")
	var profile: Dictionary = graphics.get("profile")
	_expect(not profile.is_empty() and int(profile.get("positional_shadow_atlas_size", 0)) == 1024,
			"Graphics did not apply the medium profile at boot")

func _check_settings_video_toggles() -> void:
	settings.call("set_vsync", false)
	settings.call("set_show_fps", true)
	_expect(settings.get("vsync") == false and settings.get("show_fps") == true,
			"VSync/FPS setters did not update their values")
	settings.call("reload")
	_expect(settings.get("vsync") == false and settings.get("show_fps") == true,
			"VSync/FPS settings did not persist")
	settings.call("set_vsync", true)
	settings.call("set_show_fps", false)

func _check_scene_structure() -> void:
	var world_env := main.get_node_or_null("WorldEnvironment") as WorldEnvironment
	if world_env == null or world_env.environment == null:
		failures.append("Main scene has no WorldEnvironment")
	else:
		env = world_env.environment
		_expect(env.sky.sky_material.sky_cover == load(BACKDROP), "Missing night sky texture")
		_expect(int(env.tonemap_mode) == 4, "environment does not use AgX tone mapping")
		_expect(env.glow_enabled and env.glow_hdr_threshold > 1.0,
				"glow is not enabled above the HDR threshold")
		_expect(env.ssao_enabled, "SSAO is not enabled in the medium profile")
		_expect(env.fog_enabled and int(env.fog_mode) == 1,
				"depth fog is not enabled")
		_expect(env.fog_depth_end > env.fog_depth_begin and env.fog_depth_end >= 15.0,
				"depth fog range is too short")
		_expect(not env.volumetric_fog_enabled and env.volumetric_fog_density > 0.0,
				"volumetric fog is enabled in the medium profile")
		_expect(env.adjustment_enabled, "environment adjustments are disabled")
		_expect(env.ambient_light_energy <= 0.2, "ambient light is too strong for the horror mood")

	var moon := main.get_node_or_null("LightingRig/Moonlight") as DirectionalLight3D
	if moon == null:
		failures.append("Missing shadowed moonlight")
	else:
		_expect(moon.shadow_enabled, "moonlight does not cast shadows")
		_expect(moon.light_energy <= 1.5, "moonlight is overbright")
		_expect(moon.light_color.b > moon.light_color.r, "moonlight is not cool-tinted")
		_expect(moon.is_in_group("graphics_quality_light"), "moonlight is not in the quality-light group")

	var window_fill := main.get_node_or_null("LightingRig/WindowFill") as SpotLight3D
	_expect(window_fill != null, "Missing window fill light")
	if window_fill != null:
		_expect(window_fill.spot_range >= 5.0 and window_fill.spot_angle >= 40.0,
				"window fill light does not cover the room")

	var lamp_light := main.get_node_or_null("CeilingLamp/Light") as OmniLight3D
	if lamp_light == null:
		failures.append("Ceiling lamp has no OmniLight3D")
	else:
		_expect(lamp_light.shadow_enabled, "ceiling lamp does not cast shadows")
		_expect(lamp_light.omni_range >= 6.0, "ceiling lamp range is too small")
		_expect(lamp_light.light_color.r > lamp_light.light_color.b + 0.2,
				"ceiling lamp is not warm-tinted")
		_expect(lamp_light.is_in_group("graphics_quality_light"), "ceiling lamp is not in the quality-light group")
	_expect(main.get_node_or_null("CeilingLamp/Shade") != null, "ceiling lamp shade missing")
	_expect(main.get_node_or_null("CeilingLamp/Bulb") != null, "ceiling lamp bulb missing")

	var flash := main.get_node_or_null("Player/CameraPivot/Camera3D/Flashlight") as SpotLight3D
	if flash == null:
		failures.append("Player flashlight missing")
	else:
		_expect(flash.light_projector == load(COOKIE), "flashlight has the wrong cookie texture")
		_expect(flash.shadow_enabled, "flashlight does not cast shadows")
		_expect(flash.light_energy >= 3.8, "flashlight beam energy is too low to read against the ceiling practical")
		_expect(flash.spot_range >= 10.0, "flashlight range is too short")
		_expect(flash.spot_angle <= 40.0, "flashlight cone is too wide")
		_expect(flash.light_color.b >= flash.light_color.r, "flashlight is not neutral-cool")
		_expect(flash.is_in_group("graphics_quality_light"), "flashlight is not in the quality-light group")

	var window := (load("res://scenes/environment/window.tscn") as PackedScene).instantiate()
	for part in ["Glass", "FrameTop", "CasingTop", "Sill"]:
		_expect(window.has_node(part), "Missing window component " + part)
	# The standard window sits in a 1.2 m square opening in a 25 cm wall.
	# The wooden lining must cover the reveals and meet the casing at the corners.
	var top := window.get_node("FrameTop") as MeshInstance3D
	var edge := window.get_node("FrameSideA") as MeshInstance3D
	_expect(top.mesh.size.x > .25 and edge.mesh.size.x > .25
			and top.position.y - top.mesh.size.y/2 < .6 and edge.position.z + edge.mesh.size.z/2 > -.6,
			"Window frame shares the plaster surface")
	var trim := window.get_node("CasingTop") as MeshInstance3D
	var jamb := window.get_node("CasingLeft") as MeshInstance3D
	_expect(is_equal_approx(trim.position.y - trim.mesh.size.y/2, jamb.mesh.size.y/2),
			"Overlapping window trim or gap at the corner")
	window.free()
	for section in ["Window", "FrontWindow", "ChapterOne"]:
		var glass_found := false
		for batch in main.get_node(section).find_children("Batched*", "MeshInstance3D", false, false):
			for surface in batch.mesh.get_surface_count():
				if batch.mesh.surface_get_material(surface) == load("res://materials/glass.tres"):
					glass_found = true
					_expect(batch.cast_shadow == 0, "window glass casts shadows in " + section)
		_expect(glass_found, "missing batched glass in " + section)

	_expect(main.has_node("Exterior/PineTrunks") and main.has_node("Exterior/Yard"),
			"missing real forest and yard outside the windows")
	_expect(main.has_node("FrontWindow/CollisionShape3D") and main.has_node("FrontDoor/CollisionShape3D"),
			"the front window and door must be solid")
	_expect(main.get_node("FrontDoor").has_method("interact"), "front door missing interaction")
	_expect(main.get_node("Exterior/PorchLight").is_in_group("graphics_quality_light"),
			"porch lamp is missing the quality profile")

	probe = main.get_node_or_null("LightingRig/ReflectionProbe") as ReflectionProbe
	if probe == null:
		failures.append("Reflection probe missing")
	else:
		_expect(probe.is_in_group("graphics_reflection_probe"), "reflection probe is not registered")
		_expect(probe.box_projection and probe.interior and not probe.enable_shadows,
				"reflection probe is not configured for an interior box")
		_expect(probe.visible, "reflection probe is hidden in the medium profile")

	var room := main.get_node_or_null("Room")
	_expect(room != null, "procedural room missing")
	if room != null:
		_expect(room.get_node_or_null("SkirtingSouth") is MeshInstance3D,
				"room skirting is missing or should be visual-only")
		var floor_body := room.get_node_or_null("Floor") as StaticBody3D
		if floor_body == null:
			failures.append("room floor collision body missing")
		else:
			var floor_meshes := floor_body.find_children("*", "MeshInstance3D", true, false)
			if floor_meshes.is_empty():
				failures.append("room floor mesh missing")
			else:
				var floor_mesh := (floor_meshes[0] as MeshInstance3D).mesh as ArrayMesh
				if floor_mesh == null:
					failures.append("room floor does not use a generated metre-UV mesh")
				else:
					var arrays := floor_mesh.surface_get_arrays(0)
					var uvs: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
					var tangents: PackedFloat32Array = arrays[Mesh.ARRAY_TANGENT]
					var max_u := 0.0
					for uv: Vector2 in uvs:
						max_u = maxf(max_u, absf(uv.x))
					_expect(max_u > 1.1, "room floor UVs are not measured in metres")
					_expect(tangents.size() == uvs.size() * 4,
							"room floor mesh is missing tangents for normal maps")
		_expect(main.has_node("ChapterOne/Hall floor") and not room.has_node("CorridorEndWall"), "exit corridor is incomplete")

	var post := main.get_node_or_null("PostFX") as CanvasLayer
	if post == null:
		failures.append("PostFX layer missing")
	else:
		_expect(post.layer == 1, "PostFX layer is not between 3D and the HUD")
		var overlay := post.get_node_or_null("Overlay") as ColorRect
		_expect(overlay != null, "PostFX overlay missing")
		if overlay != null:
			post_material = overlay.material as ShaderMaterial
			_expect(post_material != null and post_material.shader != null,
					"PostFX shader material missing")
	var hud := main.get_node_or_null("Player/UI") as CanvasLayer
	_expect(hud != null and hud.layer == 10, "HUD is not on layer 10")
	_expect(main.get_node_or_null("Player/UI/FpsCounter") is Label, "FPS counter label is missing")
	var pause := main.get_node_or_null("PauseMenu") as CanvasLayer
	_expect(pause != null and pause.layer == 20, "pause menu is not on layer 20")

	var light_group := get_nodes_in_group("graphics_quality_light")
	_expect(light_group.size() >= 3, "quality-light group is missing lights")
	if post_material != null:
		_expect(post_material.shader.code.contains("vignette_alpha")
				and not post_material.shader.code.contains("hint_screen_texture"),
				"medium profile did not select the zero-copy vignette shader")
		_expect(float(post_material.get_shader_parameter("vignette_strength")) > 0.0,
				"medium profile removed the vignette")
	var shader := load("res://shaders/post_process.gdshader") as Shader
	if shader == null:
		failures.append("post_process.gdshader failed to load")
	else:
		_expect(shader.code.contains("hint_screen_texture"), "post shader does not sample the screen")
		_expect(not shader.code.contains("TIME"), "post grain must be static, not time-animated")
	var vignette_shader := load("res://shaders/vignette_only.gdshader") as Shader
	if vignette_shader == null:
		failures.append("vignette_only.gdshader failed to load")
	else:
		_expect(not vignette_shader.code.contains("hint_screen_texture"),
				"vignette-only shader still samples/copies the screen")

func _check_materials() -> void:
	for base: String in MATERIAL_BASES + ["lamp_metal", "lamp_shade"]:
		var path := "res://materials/%s.tres" % base
		var material := load(path) as StandardMaterial3D
		if material == null:
			failures.append("Missing material: " + path)
			continue
		var family := "painted_metal" if base.begins_with("lamp_") else base
		var prefix := PBR + "%s/%s_" % [family, family]
		_expect(material.albedo_texture == load(prefix + "albedo.png"), path + " albedo")
		_expect(material.normal_enabled and material.normal_texture == load(prefix + "normal.png"),
				path + " normal map")
		_expect(material.roughness_texture == load(prefix + "roughness.png")
				and material.roughness_texture_channel == 0, path + " roughness")
		_expect(material.ao_texture == load(prefix + "ao.png") and material.ao_texture_channel == 0,
				path + " ambient occlusion")
		_expect(material.heightmap_texture == load(prefix + "height.png") and material.heightmap_scale > 0.0
				and material.heightmap_texture.get_size() == material.normal_texture.get_size()
				and not material.heightmap_flip_texture and not material.heightmap_deep_parallax, path + " relief")
		if family in ["brass", "painted_metal"]:
			_expect(material.metallic_texture == load(prefix + "metallic.png")
					and material.metallic_texture_channel == 0 and material.metallic == 1.0, path + " metal mask")
		else:
			_expect(material.metallic_texture == null and material.metallic == 0.0, path + " should be dielectric")
		_expect(material.texture_filter >= 3,
				"%s does not use linear filtering with mipmaps" % path)
	var glass := load("res://materials/glass.tres") as StandardMaterial3D
	_expect(glass != null and glass.transparency == 1 and glass.roughness <= 0.2,
			"window glass is not transparent and smooth")
	var lamp_metal := load("res://materials/lamp_metal.tres") as StandardMaterial3D
	var lamp_shade := load("res://materials/lamp_shade.tres") as StandardMaterial3D
	_expect(lamp_metal != null and int(lamp_metal.cull_mode) == 0,
			"lamp hardware does not use back-face culling")
	_expect(lamp_shade != null and int(lamp_shade.cull_mode) == 2,
			"lamp shade does not render both faces")

func _check_material_assignments() -> void:
	for section in ["Room", "ChapterOne"]:
		_expect(_tree_uses_material(main.get_node(section), "res://materials/ceiling_boards.tres"),
				"%s missing painted ceiling boards" % section)
		_expect(_tree_uses_material(main.get_node(section), "res://materials/plaster_wall.tres"),
				"%s missing plaster walls" % section)
	for material_name in ["floor_wood", "furniture_wood", "paper", "stone", "brass"]:
		_expect(_tree_uses_material(main, "res://materials/%s.tres" % material_name),
				"main scene does not use %s material" % material_name)
	var packed := load("res://scenes/main/arrival.tscn") as PackedScene
	if packed == null:
		failures.append("arrival.tscn failed to load for material checks")
		return
	var arrival := packed.instantiate()
	root.add_child(arrival)
	for material_name in ["ground", "stone", "plaster_wall", "outdoor_timber", "roof_shingle", "bark", "foliage"]:
		_expect(_tree_uses_material(arrival, "res://materials/%s.tres" % material_name),
				"arrival scene does not use %s material" % material_name)
	arrival.queue_free()

func _tree_uses_material(parent: Node, material_path: String) -> bool:
	var expected := load(material_path) as Material
	if expected == null:
		return false
	for node in parent.find_children("*", "MeshInstance3D", true, false):
		var mesh_instance := node as MeshInstance3D
		if mesh_instance.material_override == expected:
			return true
		if mesh_instance.mesh == null:
			continue
		for surface in mesh_instance.mesh.get_surface_count():
			if mesh_instance.get_active_material(surface) == expected:
				return true
	for node in parent.find_children("*", "MultiMeshInstance3D", true, false):
		var multimesh_instance := node as MultiMeshInstance3D
		if multimesh_instance.material_override == expected:
			return true
	return false

func _check_quality_profiles() -> void:
	var low: Dictionary = QUALITY_PROFILES.get_profile("low")
	var medium: Dictionary = QUALITY_PROFILES.get_profile("medium")
	var high: Dictionary = QUALITY_PROFILES.get_profile("high")
	_expect(int(low["positional_shadow_atlas_size"]) == 1024
			and int(medium["positional_shadow_atlas_size"]) == 1024
			and int(high["positional_shadow_atlas_size"]) == 4096,
			"shadow atlas sizes are not 1024/1024/4096")
	_expect(int(low["msaa_3d"]) == 0 and int(medium["msaa_3d"]) == 0 and int(high["msaa_3d"]) == 0,
			"MSAA is not disabled across low/medium/high")
	_expect(int(low["screen_space_aa"]) == Viewport.SCREEN_SPACE_AA_DISABLED
			and int(medium["screen_space_aa"]) == Viewport.SCREEN_SPACE_AA_FXAA
			and int(high["screen_space_aa"]) == Viewport.SCREEN_SPACE_AA_SMAA,
			"screen-space AA is not off/FXAA/SMAA for low/medium/high")
	_expect(not bool(low["ssao"]) and not bool(low["glow"]) and not bool(low["volumetric_fog"]),
			"low quality still enables expensive effects")
	_expect(bool(medium["ssao"]) and bool(medium["glow"]) and not bool(medium["volumetric_fog"]),
			"medium quality profile has the wrong post effects")
	_expect(bool(high["volumetric_fog"]), "high quality has no volumetric fog")
	_expect(bool(high["reflection_probe"]) and bool(medium["reflection_probe"]),
			"reflection probe is disabled above low")
	_expect(not bool(high["reflection_probe_shadows"]),
			"high profile still enables reflection probe shadows")
	_expect(float(low["grain_strength"]) == 0.0 and float(medium["grain_strength"]) == 0.0,
			"low/medium quality still applies film grain")
	var unknown: Dictionary = QUALITY_PROFILES.get_profile("bogus")
	_expect(int(unknown["positional_shadow_atlas_size"]) == int(medium["positional_shadow_atlas_size"]),
			"unknown quality id does not fall back to medium")

func _check_quality_application() -> void:
	var stone := load("res://materials/stone.tres") as StandardMaterial3D
	var paving := stone.duplicate() as StandardMaterial3D
	var overlay := main.get_node("PostFX/Overlay") as ColorRect
	settings.call("set_quality", "low")
	for surface in [stone, paving]:
		_expect(not surface.ao_enabled and not surface.heightmap_enabled, "Low kept surface effects")
	post_material = overlay.material as ShaderMaterial
	_expect(graphics.get("profile") != null and str(graphics.get("profile").get("label", "")) == "Baja",
			"Graphics profile did not switch to low")
	_expect(root.msaa_3d == Viewport.MSAA_DISABLED, "low profile did not disable MSAA")
	_expect(root.screen_space_aa == Viewport.SCREEN_SPACE_AA_DISABLED, "low profile AA is not disabled")
	_expect(root.scaling_3d_mode == Viewport.SCALING_3D_MODE_BILINEAR,
			"native low profile does not use bilinear scaling")
	_expect(root.positional_shadow_atlas_size == 1024, "low profile shadow atlas is not 1024")
	_expect(root.anisotropic_filtering_level == 0, "low profile anisotropy is not disabled")
	_expect(root.use_debanding, "viewport debanding is disabled")
	_check_environment_switches(false, "low")
	if probe != null:
		_expect(not probe.visible, "low profile leaves the reflection probe visible")
	if post_material != null:
		_expect(post_material.shader.code.contains("vignette_alpha")
				and not post_material.shader.code.contains("hint_screen_texture"),
				"low profile did not select the zero-copy vignette shader")
		_expect(float(post_material.get_shader_parameter("vignette_strength")) > 0.0,
				"low profile removed the vignette")

	settings.call("set_quality", "high")
	for surface in [stone, paving]:
		_expect(surface.ao_enabled and surface.heightmap_enabled and surface.heightmap_deep_parallax, "High lost ambient occlusion or relief")
	post_material = overlay.material as ShaderMaterial
	_expect(root.msaa_3d == Viewport.MSAA_DISABLED, "high profile did not disable MSAA")
	_expect(root.screen_space_aa == Viewport.SCREEN_SPACE_AA_SMAA,
			"high profile did not enable SMAA")
	_expect(root.positional_shadow_atlas_size == 4096, "high profile shadow atlas is not 4096")
	_expect(root.anisotropic_filtering_level == Viewport.ANISOTROPY_8X,
			"high profile anisotropy is not 8x")
	_check_environment_switches(true, "high")
	if probe != null:
		_expect(probe.visible and not probe.enable_shadows,
				"high profile reflection probe state wrong")
	if post_material != null:
		_expect(float(post_material.get_shader_parameter("grain_strength")) > 0.0,
				"high profile did not configure grain")

	settings.call("set_quality", "medium")
	for surface in [stone, paving]:
		_expect(surface.ao_enabled and surface.heightmap_enabled and not surface.heightmap_deep_parallax, "Medium did not restore surface detail")
	post_material = overlay.material as ShaderMaterial
	_expect(root.msaa_3d == Viewport.MSAA_DISABLED and root.positional_shadow_atlas_size == 1024,
			"medium profile did not restore the default viewport settings")
	_expect(root.screen_space_aa == Viewport.SCREEN_SPACE_AA_FXAA,
			"medium profile did not restore FXAA")
	_check_environment_switches(true, "medium")

func _check_environment_switches(enabled: bool, label: String) -> void:
	if env == null:
		failures.append("Cannot check %s environment switches without WorldEnvironment" % label)
		return
	_expect(env.ssao_enabled == enabled, "%s profile SSAO state wrong" % label)
	_expect(env.glow_enabled == enabled, "%s profile glow state wrong" % label)
	_expect(env.volumetric_fog_enabled == (label == "high"),
			"%s profile volumetric fog state wrong" % label)

func _check_render_scale_independence() -> void:
	settings.call("set_quality", "low")
	settings.call("set_render_scale", 0.5)
	_expect(settings.get("quality") == "low", "changing render scale changed the quality preset")
	_expect(is_equal_approx(root.scaling_3d_scale, 0.5), "3D render scale not applied to the viewport")
	_expect(root.scaling_3d_mode == Viewport.SCALING_3D_MODE_FSR,
			"3D upscale is not FSR below native resolution")
	_expect(is_equal_approx(root.content_scale_size.x, 1280.0)
			and is_equal_approx(root.content_scale_size.y, 720.0),
			"3D render scale altered the UI reference size")
	settings.call("set_quality", "high")
	_expect(is_equal_approx(root.scaling_3d_scale, 0.5), "quality change silently altered 3D resolution")
	settings.call("set_render_scale", 1.0)
	settings.call("set_quality", "medium")

func _check_brightness_isolation() -> void:
	if env == null:
		return
	var vignette_before := 0.0
	if post_material != null:
		vignette_before = float(post_material.get_shader_parameter("vignette_strength"))
	settings.call("set_brightness", 1.2)
	_expect(absf(env.adjustment_brightness - 1.2) < 0.001, "brightness did not reach the environment")
	_expect(absf(env.adjustment_contrast - 1.0) < 0.001,
			"brightness changed the authored contrast grade")
	if post_material != null:
		_expect(absf(float(post_material.get_shader_parameter("vignette_strength")) - vignette_before) < 0.0001,
				"brightness altered the post-process profile")
	settings.call("set_brightness", 1.0)

func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)

func _finish() -> void:
	if failures.is_empty():
		print("[graphics] RESULT: PASS (all checks green)")
		quit(0)
	else:
		for failure: String in failures:
			print("[graphics] FAIL: ", failure)
		print("[graphics] RESULT: FAIL (", failures.size(), " problem(s))")
		quit(1)
