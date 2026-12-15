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
const POSES := {
	"lamp_desk": {"position": Vector3(0.8, 0.1, -0.2), "target": Vector3(-3.5, 0.9, -1.0), "flashlight": false},
	"window": {"position": Vector3(0.8, 0.1, 0.8), "target": Vector3(4.1, 1.55, 0.0), "flashlight": false},
	"corridor": {"position": Vector3(2.5, 0.1, -1.4), "target": Vector3(2.5, 1.2, -5.6), "flashlight": false},
	"moon": {"position": Vector3(-2.0, 0.1, 1.4), "target": Vector3(3.4, 0.3, -0.4), "flashlight": false},
	"lamp": {"position": Vector3(1.8, 0.1, -1.8), "target": Vector3(0.0, 2.65, 0.0), "flashlight": false},
	"flashlight": {"position": Vector3(0.8, 0.1, 1.8), "target": Vector3(-2.5, 1.0, -2.5), "flashlight": true},
	"chapter_hall": {"position": Vector3(2.5, 0.1, -7.2), "target": Vector3(2.5, 1.2, -12.5), "flashlight": false},
	"chapter_kitchen": {"position": Vector3(0.4, 0.1, -11.1), "target": Vector3(-2.0, 1.1, -14.5), "flashlight": false},
	"chapter_study": {"position": Vector3(-0.1, 0.1, -17.8), "target": Vector3(-1.5, 1.0, -20.6), "flashlight": false},
	"chapter_service": {"position": Vector3(4.7, 0.1, -11.2), "target": Vector3(6.4, 1.1, -11.4), "flashlight": false},
}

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
	settings = root.get_node_or_null("Settings")
	if settings == null:
		print("[capture] Settings autoload missing")
		quit(2)
		return
	settings.call("reset_to_defaults")
	DisplayServer.window_set_size(Vector2i(width, height))
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out_dir))

	var packed: Resource = load(MAIN_SCENE)
	if packed == null or not (packed is PackedScene):
		print("[capture] main.tscn failed to load")
		quit(2)
		return
	main = packed.instantiate()
	root.add_child(main)
	_run_captures()

func _parse_args() -> void:
	for arg: String in OS.get_cmdline_user_args():
		var value := arg.get_slice("=", 1)
		if arg.begins_with("--out="):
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
	var hud := main.get_node_or_null("Player/UI") as CanvasLayer
	if hud != null:
		hud.visible = false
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
	for preset: String in presets:
		settings.call("set_quality", preset)
		for i in 3:
			await process_frame
		for pose_name: String in POSES:
			var pose: Dictionary = POSES[pose_name]
			_place_camera(pose["position"], pose["target"], bool(pose["flashlight"]))
			for i in 3:
				await process_frame
			await RenderingServer.frame_post_draw
			var image := root.get_texture().get_image()
			if image == null or image.is_empty():
				print("[capture] ", preset, "/", pose_name, ": no image (renderer unavailable)")
				capture_failed = true
				continue
			var path := "%s/%s_%s.png" % [out_dir, preset, pose_name]
			var err := image.save_png(path)
			var stats := _luminance_stats(image)
			print("[capture] %s/%s -> %s  mean=%.3f p05=%.3f p95=%.3f  (%.0fx%.0f)" % [
					preset, pose_name, path, stats[0], stats[1], stats[2],
					image.get_width(), image.get_height()])
			if err != OK:
				capture_failed = true
				print("[capture]   save failed: ", error_string(err))
	settings.call("reset_to_defaults")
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
		flashlight.visible = flashlight_on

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
