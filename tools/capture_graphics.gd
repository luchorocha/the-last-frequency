extends SceneTree
## Windowed visual-capture harness. It renders fixed camera poses for each
## quality preset and writes PNGs plus a basic luminance report, so lighting,
## texture and post-process changes can be reviewed without playing.
##
## Requires a real display/GPU; the headless dummy renderer cannot draw:
##
##   godot --path . --resolution 1280x720 -s res://tools/capture_graphics.gd
##
## Optional user args (after --):
##   --out=user://captures      output folder
##   --presets=low,medium,high  subset of quality presets
##   --width=1280 --height=720  capture window size

const MAIN_SCENE := "res://scenes/main/main.tscn"
const AudioTeardown = preload("res://scripts/audio_teardown.gd")
const GRAPHICS_POSES := preload("res://tools/graphics_poses.gd")
const POSES: Dictionary = GRAPHICS_POSES.POSES
const ARRIVAL_POSES: Dictionary = GRAPHICS_POSES.ARRIVAL_POSES

var arrival := false
var powered := false
var main: Node3D
var player: CharacterBody3D
var camera: Camera3D
var flashlight: SpotLight3D
var settings: Node
var out_dir := "user://captures"
var presets: Array[String] = ["low", "medium", "high"]
var width := 1280
var height := 720
var capture_failed := false

func _initialize() -> void:
	if DisplayServer.get_name() == "headless":
		print("[capture] A real display/GPU is required; run without --headless.")
		quit(2)
		return
	_parse_args()
	_run.call_deferred()

func _run() -> void:
	# Settings._ready applies the user's default window size during startup.
	await process_frame
	settings = root.get_node_or_null("Settings")
	if settings == null:
		print("[capture] Settings autoload missing")
		quit(2)
		return
	settings.call("reset_to_defaults")
	settings.call("set_fullscreen", false)
	settings.call("set_window_size", Vector2i(width, height))
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out_dir))

	var packed: Resource = load("res://scenes/main/arrival.tscn" if arrival else MAIN_SCENE)
	if packed == null or not (packed is PackedScene):
		print("[capture] main.tscn failed to load")
		quit(2)
		return
	main = packed.instantiate()
	GRAPHICS_POSES.prepare_scene(main, root)
	root.add_child(main)
	main.get_node("Storm").freeze_weather(0.0)
	_run_captures()

func _parse_args() -> void:
	for arg: String in OS.get_cmdline_user_args():
		var value := arg.substr(arg.find("=") + 1)
		if arg == "--arrival": arrival = true
		elif arg == "--powered": powered = true
		elif arg.begins_with("--out="):
			out_dir = value
		elif arg.begins_with("--presets="):
			presets.clear()
			for preset: String in value.split(",", false):
				if preset in ["low", "medium", "high"]:
					presets.append(preset)
			if presets.is_empty():
				presets = ["low", "medium", "high"]
		elif arg.begins_with("--width="):
			width = maxi(640, int(value))
		elif arg.begins_with("--height="):
			height = maxi(360, int(value))

func _run_captures() -> void:
	# Let room generation, deferred material import and light setup settle.
	for i in 6:
		await process_frame
	player = main.get_node_or_null("Player") as CharacterBody3D
	if player == null:
		print("[capture] Player missing; cannot place capture cameras")
		quit(2)
		return
	camera = player.get_node_or_null("CameraPivot/Camera3D") as Camera3D
	flashlight = player.get_node_or_null("CameraPivot/Camera3D/Flashlight") as SpotLight3D
	if camera == null:
		print("[capture] Player camera missing")
		quit(2)
		return

	print("[capture] adapter: ", RenderingServer.get_video_adapter_name(),
			" | renderer: ", ProjectSettings.get_setting("rendering/renderer/rendering_method"))
	main.get_node("ChapterOne").call("_set_scene_lighting", powered)
	var shots := POSES.duplicate()
	if arrival:
		shots = ARRIVAL_POSES.duplicate()
	for preset: String in presets:
		settings.call("set_quality", preset)
		for i in 3:
			await process_frame
		for pose_name: String in shots:
			var pose: Dictionary = shots[pose_name]
			for lit in [false,true]:
				_place_camera(pose["position"], pose["target"], lit)
				for i in 3:
					await process_frame
				await RenderingServer.frame_post_draw
				var image := root.get_texture().get_image()
				if image == null or image.is_empty() or image.get_size() != Vector2i(width, height):
					push_error("Missing capture or unexpected image size for %s/%s" % [preset, pose_name])
					capture_failed = true
					continue
				var path := "%s/%s_%s.png" % [out_dir, preset, pose_name + ("_on" if lit else "_off")]
				var err := image.save_png(path)
				var stats := _luminance_stats(image)
				print("[capture] %s/%s -> %s  mean=%.3f p05=%.3f p95=%.3f  (%.0fx%.0f)" % [
						preset, pose_name, path, stats[0], stats[1], stats[2],
						image.get_width(), image.get_height()])
				if err != OK:
					capture_failed = true
					print("[capture]   save failed: ", error_string(err))
	settings.call("reset_to_defaults")
	settings.call("set_fullscreen", false)
	if not await AudioTeardown.drain(self, main):
		capture_failed = true
	print("[capture] done -> ", ProjectSettings.globalize_path(out_dir))
	quit(1 if capture_failed else 0)

func _place_camera(position: Vector3, target: Vector3, flashlight_on: bool) -> void:
	if player == null or camera == null:
		return
	player.global_position = position
	player.velocity = Vector3.ZERO
	var flat_target := Vector3(target.x, position.y, target.z)
	if flat_target.distance_to(position) > 0.01:
		player.look_at(flat_target, Vector3.UP)
	camera.look_at(target, Vector3.UP)
	if flashlight != null:
		flashlight.call("set_enabled", flashlight_on)
		flashlight.call("update_dust", 3.0, 0.0)

## Mean and percentile luminance from a fixed 96x54 sample grid. Used as a
## quick "is the frame black/blown out" signal, not as a colour assertion.
func _luminance_stats(image: Image) -> Array[float]:
	var values: Array[float] = []
	var columns := 96
	var rows := 54
	for row in rows:
		for column in columns:
			var x := int((column + 0.5) * image.get_width() / columns)
			var y := int((row + 0.5) * image.get_height() / rows)
			var colour := image.get_pixel(clampi(x, 0, image.get_width() - 1),
					clampi(y, 0, image.get_height() - 1))
			values.append(0.2126 * colour.r + 0.7152 * colour.g + 0.0722 * colour.b)
	values.sort()
	var total := 0.0
	for value: float in values:
		total += value
	return [total / maxf(1.0, float(values.size())),
			values[int(values.size() * 0.05)],
			values[int(values.size() * 0.95)]]
