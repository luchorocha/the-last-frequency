extends SceneTree
## Windowed performance capture for arrival and Chapter One.
## Run with: godot --path . -s res://tools/benchmark_perf.gd -- --size=1280x720 --presets=low,medium,high
## --size selects the measured window resolution (defaults to 1280x720).
## --scale selects the 3D render scale (defaults to 1.0; e.g. 0.75 with FSR).
## --no=ssao,glow forces those quality-profile keys off for the run.
## --set=positional_shadow_atlas_size=1024 overrides profile keys to a value.

const ARRIVAL_SCENE := "res://scenes/main/arrival.tscn"
const AudioTeardown = preload("res://scripts/audio_teardown.gd")
const MAIN_SCENE := "res://scenes/main/main.tscn"
const GRAPHICS_POSES := preload("res://tools/graphics_poses.gd")
const POSES: Dictionary = GRAPHICS_POSES.POSES
const WARMUP_FRAMES := 10
const SAMPLED_FRAMES := 60
const SAMPLE_KEYS := ["frame_times_ms", "cpu_render_ms", "gpu_render_ms", "draw_calls", "objects", "primitives", "video_mem_bytes"]

var _latest_delta := 0.0
var _out_path := "user://perf_report.json"
var _presets: Array[String] = ["low", "medium", "high"]
var _size := Vector2i(1280, 720)
var _render_scale := 1.0
var _disable: Array[String] = []
var _set: Dictionary = {}

func _initialize() -> void:
	_parse_args()
	if DisplayServer.get_name() == "headless":
		push_error("The performance benchmark requires a windowed rendering device.")
		quit(2)
		return
	call_deferred("_run")

func _process(delta: float) -> bool:
	_latest_delta = delta
	return false

func _parse_args() -> void:
	for arg: String in OS.get_cmdline_user_args():
		var value := arg.get_slice("=", 1)
		if arg.begins_with("--out="):
			_out_path = value
		elif arg.begins_with("--presets="):
			_presets.clear()
			for preset: String in value.split(",", false):
				if preset in ["low", "medium", "high"]:
					_presets.append(preset)
			if _presets.is_empty():
				_presets = ["low", "medium", "high"]
		elif arg.begins_with("--size="):
			var width := int(value.get_slice("x", 0))
			var height := int(value.get_slice("x", 1))
			if width >= 320 and height >= 240:
				_size = Vector2i(width, height)
		elif arg.begins_with("--scale="):
			var scale := float(value)
			if scale > 0.0 and scale <= 1.0:
				_render_scale = scale
		elif arg.begins_with("--no="):
			# Force individual quality-profile keys off, e.g. --no=ssao,glow
			_disable.clear()
			for key: String in value.split(",", false):
				if not key.is_empty():
					_disable.append(key)
		elif arg.begins_with("--set="):
			# Override profile keys to a value, e.g. --set=ssao_quality=0
			var pair := value.split("=", false)
			if pair.size() == 2 and not pair[0].is_empty():
				_set[pair[0]] = pair[1]

func _run() -> void:
	await process_frame
	var settings := root.get_node_or_null("Settings")
	if settings == null:
		push_error("Settings autoload missing.")
		quit(2)
		return
	var old_settings := {
		"brightness": settings.get("brightness"),
		"window_size": settings.get("window_size"),
		"render_scale": settings.get("render_scale"),
		"quality": settings.get("quality"),
		"fullscreen": settings.get("fullscreen"),
		"vsync": settings.get("vsync"),
		"show_fps": settings.get("show_fps"),
	}
	settings.call("set_fullscreen", false)
	settings.call("set_window_size", _size)
	settings.call("set_render_scale", _render_scale)
	settings.call("set_show_fps", false)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var viewport_rid := root.get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(viewport_rid, true)
	var report := {
		"format_version": 1,
		"renderer": str(ProjectSettings.get_setting("rendering/renderer/rendering_method", "unknown")),
		"adapter": RenderingServer.get_video_adapter_name(),
		"resolution": {"width": _size.x, "height": _size.y},
		"render_scale": _render_scale,
		"disabled_profile_keys": _disable.duplicate(),
		"profile_overrides": _set.duplicate(),
		"warmup_frames_per_pose": WARMUP_FRAMES,
		"sampled_frames_per_pose": SAMPLED_FRAMES,
		"poses": {
			"arrival": GRAPHICS_POSES.ARRIVAL_POSES.keys(),
			"main": POSES.keys(),
		},
		"scenes": {},
	}
	for preset: String in _presets:
		settings.call("set_quality", preset)
		_apply_profile_overrides()
		for i in 3:
			await process_frame
		var arrival_result := await _benchmark_variant(ARRIVAL_SCENE, "arrival", "dark", viewport_rid)
		_add_variant_report(report, "arrival", preset, "dark", arrival_result)
		var dark_result := await _benchmark_variant(MAIN_SCENE, "main", "dark", viewport_rid)
		_add_variant_report(report, "main", preset, "dark", dark_result)
		var powered_result := await _benchmark_variant(MAIN_SCENE, "main", "powered", viewport_rid)
		_add_variant_report(report, "main", preset, "powered", powered_result)
	_write_report(report)
	settings.call("set_brightness", old_settings["brightness"])
	settings.call("set_quality", old_settings["quality"])
	settings.call("set_render_scale", old_settings["render_scale"])
	settings.call("set_window_size", old_settings["window_size"])
	settings.call("set_fullscreen", old_settings["fullscreen"])
	settings.call("set_vsync", old_settings["vsync"])
	settings.call("set_show_fps", old_settings["show_fps"])
	RenderingServer.viewport_set_measure_render_time(viewport_rid, false)
	print("[benchmark] report -> ", ProjectSettings.globalize_path(_out_path))
	quit(0 if await AudioTeardown.drain(self) else 1)

func _apply_profile_overrides() -> void:
	# Forces the listed quality-profile keys off, and/or sets them to a given
	# value, so individual effects can be priced against each other. Graphics
	# re-derives its profile only on Settings.changed, and later scene nodes
	# inherit it on node add.
	if _disable.is_empty() and _set.is_empty():
		return
	var graphics := root.get_node_or_null("Graphics")
	if graphics == null:
		return
	var profile: Dictionary = (graphics.get("profile") as Dictionary).duplicate()
	for key: String in _disable:
		if not profile.has(key):
			push_warning("Unknown quality-profile key ignored: " + key)
			continue
		var value: Variant = profile[key]
		profile[key] = false if value is bool else 0
	for key: String in _set:
		if not profile.has(key):
			push_warning("Unknown quality-profile key ignored: " + key)
			continue
		var raw := str(_set[key])
		var current: Variant = profile[key]
		if current is bool:
			profile[key] = raw == "true" or raw == "1"
		elif current is int:
			profile[key] = int(raw)
		elif current is float:
			profile[key] = float(raw)
		else:
			push_warning("Cannot override non-numeric quality-profile key: " + key)
	graphics.set("profile", profile)

func _benchmark_variant(scene_path: String, scene_name: String, state: String, viewport_rid: RID) -> Dictionary:
	var started_usec := Time.get_ticks_usec()
	var packed := load(scene_path) as PackedScene
	if packed == null:
		push_error("Failed to load benchmark scene: " + scene_path)
		return {"load_ms": 0.0, "poses": [], "aggregate": _summarize(_new_samples())}
	var scene := packed.instantiate() as Node3D
	root.add_child(scene)
	var load_ms := float(Time.get_ticks_usec() - started_usec) / 1000.0
	for i in 3:
		await process_frame
	var player := scene.get_node_or_null("Player") as CharacterBody3D
	var camera := player.get_node_or_null("CameraPivot/Camera3D") as Camera3D if player != null else null
	var flashlight := player.get_node_or_null("CameraPivot/Camera3D/Flashlight") as SpotLight3D if player != null else null
	if player == null or camera == null:
		push_error("Player camera missing in " + scene_path)
		scene.queue_free()
		return {"load_ms": load_ms, "poses": [], "aggregate": _summarize(_new_samples())}
	player.set_physics_process(false)
	if scene_name == "main":
		var chapter := scene.get_node_or_null("ChapterOne")
		if chapter != null:
			chapter.call("_set_scene_lighting", state == "powered")
		for i in 3:
			await process_frame
	_apply_profile_overrides()
	var pose_results: Array[Dictionary] = []
	var aggregate_samples := _new_samples()
	var poses: Dictionary = GRAPHICS_POSES.ARRIVAL_POSES if scene_name == "arrival" else POSES
	for pose_name: String in poses:
		var pose: Dictionary = poses[pose_name]
		_place_camera(player, camera, flashlight, pose)
		for warmup in WARMUP_FRAMES:
			await process_frame
		var samples := _new_samples()
		for frame in SAMPLED_FRAMES:
			await process_frame
			_record_sample(samples, viewport_rid)
		for key: String in SAMPLE_KEYS:
			aggregate_samples[key].append_array(samples[key])
		var pose_result := _summarize(samples)
		pose_result["pose"] = pose_name
		pose_results.append(pose_result)
		print("[benchmark] %s/%s/%s/%s: %.1f FPS, p99 %.2f ms" % [
				scene_name, state, pose_name, root.get_node("Settings").get("quality"),
				float(pose_result["mean_fps"]), float(pose_result["p99_frame_time_ms"])])
	var result := {
		"load_ms": load_ms,
		"poses": pose_results,
		"aggregate": _summarize(aggregate_samples),
	}
	scene.queue_free()
	await process_frame
	return result

func _place_camera(player: CharacterBody3D, camera: Camera3D, flashlight: SpotLight3D, pose: Dictionary) -> void:
	var position: Vector3 = pose["position"]
	var target: Vector3 = pose["target"]
	player.global_position = position
	player.velocity = Vector3.ZERO
	var flat_target := Vector3(target.x, position.y, target.z)
	if flat_target.distance_to(position) > 0.01:
		player.look_at(flat_target, Vector3.UP)
	camera.look_at(target, Vector3.UP)
	if flashlight != null:
		flashlight.call("set_enabled", bool(pose["flashlight"]))

func _new_samples() -> Dictionary:
	var samples := {}
	for key: String in SAMPLE_KEYS:
		samples[key] = []
	return samples

func _record_sample(samples: Dictionary, viewport_rid: RID) -> void:
	if _latest_delta > 0.0:
		samples["frame_times_ms"].append(_latest_delta * 1000.0)
	samples["cpu_render_ms"].append(RenderingServer.viewport_get_measured_render_time_cpu(viewport_rid))
	samples["gpu_render_ms"].append(RenderingServer.viewport_get_measured_render_time_gpu(viewport_rid))
	samples["draw_calls"].append(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
	samples["objects"].append(Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME))
	samples["primitives"].append(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
	samples["video_mem_bytes"].append(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED))

func _summarize(samples: Dictionary) -> Dictionary:
	var frame_times: Array = samples["frame_times_ms"].duplicate()
	frame_times.sort()
	var mean_frame_time := _mean(frame_times)
	return {
		"sample_count": frame_times.size(),
		"mean_fps": 1000.0 / mean_frame_time if mean_frame_time > 0.0 else 0.0,
		"mean_frame_time_ms": mean_frame_time,
		"p95_frame_time_ms": _percentile(frame_times, 0.95),
		"p99_frame_time_ms": _percentile(frame_times, 0.99),
		"mean_cpu_render_ms": _mean(samples["cpu_render_ms"]),
		"mean_gpu_render_ms": _mean(samples["gpu_render_ms"]),
		"mean_draw_calls": _mean(samples["draw_calls"]),
		"mean_objects": _mean(samples["objects"]),
		"mean_primitives": _mean(samples["primitives"]),
		"mean_video_mem_bytes": _mean(samples["video_mem_bytes"]),
	}

func _mean(values: Array) -> float:
	if values.is_empty():
		return 0.0
	var total := 0.0
	for value in values:
		total += float(value)
	return total / float(values.size())

func _percentile(sorted_values: Array, fraction: float) -> float:
	if sorted_values.is_empty():
		return 0.0
	var index := clampi(int(ceil(float(sorted_values.size()) * fraction)) - 1, 0, sorted_values.size() - 1)
	return float(sorted_values[index])

func _add_variant_report(report: Dictionary, scene_name: String, preset: String, state: String, result: Dictionary) -> void:
	var scenes: Dictionary = report["scenes"]
	if not scenes.has(scene_name):
		scenes[scene_name] = {}
	var scene_report: Dictionary = scenes[scene_name]
	if not scene_report.has(preset):
		scene_report[preset] = {}
	var preset_report: Dictionary = scene_report[preset]
	preset_report[state] = result

func _write_report(report: Dictionary) -> void:
	var absolute_out := ProjectSettings.globalize_path(_out_path)
	DirAccess.make_dir_recursive_absolute(absolute_out.get_base_dir())
	var file := FileAccess.open(_out_path, FileAccess.WRITE)
	if file == null:
		push_error("Cannot write performance report: " + _out_path)
		return
	file.store_string(JSON.stringify(report, "\t"))
	file.close()
