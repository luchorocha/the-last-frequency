extends SceneTree
## Windowed performance capture for the yard and interior, dark and powered.
## godot --path . -s res://tools/benchmark_perf.gd -- --size=1280x720 --presets=low,medium,high
## --scale=0.75 --set=positional_shadow_atlas_size=1024 --no=ssao,glow
## --warmup=30 --samples=600 --seed=317 --out=user://perf_report.json
## Use --live-storm for a separate run with advancing rain and lightning.

const Options = preload("res://tools/benchmark_options.gd")
const AudioTeardown = preload("res://scripts/audio_teardown.gd")
const GraphicsPoses = preload("res://tools/graphics_poses.gd")
const SCENES := {
	"arrival": "res://scenes/main/arrival.tscn",
	"main": "res://scenes/main/main.tscn",
}
const SAMPLE_KEYS := ["frame_times_ms", "cpu_render_ms", "gpu_render_ms", "draw_calls", "objects", "primitives", "video_mem_bytes"]

var options := Options.new()

## The window/viewport texture is the final output, not the internal 3D target
## when scaling. Read the actual scene buffer on the render thread, then
## detach the probe before warm-up so it adds no work to measured frames.
class SizeProbe extends CompositorEffect:
	var render_size := Vector2i.ZERO

	func _render_callback(_type: int, data: RenderData) -> void:
		var buffers := data.get_render_scene_buffers() as RenderSceneBuffersRD
		if buffers:
			set_deferred("render_size", buffers.get_internal_size())

func _initialize() -> void:
	var error := options.parse(OS.get_cmdline_user_args())
	if not error.is_empty():
		push_error(error)
		quit(2)
		return
	if DisplayServer.get_name() == "headless" or RenderingServer.get_rendering_device() == null:
		push_error("The performance benchmark requires a windowed rendering device.")
		quit(2)
		return
	_run.call_deferred()

func _commit() -> String:
	var output := []
	var base := ProjectSettings.globalize_path("res://")
	if OS.execute("git", ["-C", base, "rev-parse", "HEAD"], output) == 0:
		return str(output[0]).strip_edges()
	return OS.get_environment("GITHUB_SHA") if OS.has_environment("GITHUB_SHA") else "unknown"

func _working_tree_status() -> String:
	var output := []
	var base := ProjectSettings.globalize_path("res://")
	if OS.execute("git", ["-C", base, "status", "--porcelain"], output) != 0:
		return "unknown"
	return "clean" if "".join(output).strip_edges().is_empty() else "modified"

func _dimensions(size: Vector2i) -> Dictionary:
	return {"width": size.x, "height": size.y}

func _run() -> void:
	await process_frame
	# Settings isolates all -s entry points in a temporary profile.
	var settings := root.get_node("Settings")
	var graphics := root.get_node("Graphics")
	settings.set_fullscreen(false)
	settings.set_window_size(options.size)
	settings.set_render_scale(options.render_scale)
	settings.set_show_fps(false)
	settings.set_vsync(false)
	graphics.set_profile_overrides(options.overrides)
	for i in 3:
		await process_frame
	var viewport_rid := root.get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(viewport_rid, true)
	var report := {
		"format_version": 2,
		"commit": _commit(),
		"working_tree": _working_tree_status(),
		"godot": Engine.get_version_info().string,
		"renderer": RenderingServer.get_current_rendering_method(),
		"adapter": RenderingServer.get_video_adapter_name(),
		"requested": {
			"args": OS.get_cmdline_user_args(),
			"resolution": _dimensions(options.size),
			"render_scale": options.render_scale,
			"vsync_mode": DisplayServer.VSYNC_DISABLED,
			"presets": options.presets,
		},
		"resolution": _dimensions(DisplayServer.window_get_size()),
		"viewport_size": _dimensions(Vector2i(root.get_texture().get_size())),
		"render_scale": root.scaling_3d_scale,
		"vsync_mode": DisplayServer.window_get_vsync_mode(),
		"seed": options.storm_seed,
		"live_storm": options.live_storm,
		"profile_overrides": options.overrides,
		"effective_profiles": {},
		"warmup_frames_per_pose": options.warmup,
		"sampled_frames_per_pose": options.samples,
		"scenes": {"arrival": {}, "main": {}},
	}
	var success := await _measure(report, viewport_rid)
	graphics.set_profile_overrides({})
	RenderingServer.viewport_set_measure_render_time(viewport_rid, false)
	if success:
		success = _write_report(report)
	if not await AudioTeardown.drain(self):
		success = false
	quit(0 if success else 1)

func _measure(report: Dictionary, viewport_rid: RID) -> bool:
	for preset in options.presets:
		root.get_node("Settings").set_quality(preset)
		report.effective_profiles[preset] = root.get_node("Graphics").profile.duplicate()
		for location: String in SCENES:
			report.scenes[location][preset] = {}
			for state in ["dark", "powered"]:
				var result := await _benchmark_variant(location, state, viewport_rid)
				if result.is_empty():
					return false
				report.scenes[location][preset][state] = result
	return true

func _readback(scene: Node) -> Dictionary:
	var env: Environment = scene.get_node("WorldEnvironment").environment
	var probe := scene.get_node("LightingRig/ReflectionProbe") as ReflectionProbe
	return {
		"positional_shadow_atlas_size": root.positional_shadow_atlas_size,
		"msaa_3d": root.msaa_3d,
		"screen_space_aa": root.screen_space_aa,
		"anisotropic_filtering_level": root.anisotropic_filtering_level,
		"glow": env.glow_enabled,
		"ssao": env.ssao_enabled,
		"volumetric_fog": env.volumetric_fog_enabled,
		"reflection_probe": probe.visible,
		"reflection_probe_shadows": probe.enable_shadows,
		"rain_streaks": scene.get_node("Storm/Rain").multimesh.visible_instance_count,
	}

func _benchmark_variant(location: String, state: String, viewport_rid: RID) -> Dictionary:
	seed(options.storm_seed)
	var started_usec := Time.get_ticks_usec()
	var packed := load(SCENES[location]) as PackedScene
	if packed == null:
		push_error("Failed to load benchmark scene: " + location)
		return {}
	var scene := packed.instantiate() as Node3D
	var storm := scene.get_node("Storm")
	storm.rain_seed = options.storm_seed
	GraphicsPoses.prepare_scene(scene, root)
	root.add_child(scene)
	var load_ms := float(Time.get_ticks_usec() - started_usec) / 1000.0
	var player := scene.get_node("Player") as CharacterBody3D
	var camera := player.get_node("CameraPivot/Camera3D") as Camera3D
	var flashlight := camera.get_node("Flashlight") as SpotLight3D
	var chapter := scene.get_node("ChapterOne")
	chapter._set_scene_lighting(state == "powered")
	if not options.live_storm:
		storm.freeze_weather(0.0)
	var probe := SizeProbe.new()
	camera.compositor = Compositor.new()
	camera.compositor.compositor_effects = [probe]
	for i in 12:
		await process_frame
		if probe.render_size != Vector2i.ZERO:
			break
	camera.compositor = null
	if probe.render_size == Vector2i.ZERO:
		push_error("Could not read back the 3D render size")
		scene.queue_free()
		return {}
	var applied := _readback(scene)
	var profile: Dictionary = root.get_node("Graphics").profile
	for key in applied:
		if applied[key] != profile[key]:
			push_error("Expected %s=%s, measured %s" % [key, profile[key], applied[key]])
			scene.queue_free()
			return {}
	var window_size := DisplayServer.window_get_size()
	var pose_results: Array[Dictionary] = []
	var aggregate_samples := _new_samples()
	var poses: Dictionary = GraphicsPoses.ARRIVAL_POSES if location == "arrival" else GraphicsPoses.POSES
	for pose_name: String in poses:
		_place_camera(player, camera, flashlight, poses[pose_name])
		for warmup in options.warmup:
			await process_frame
		var samples := _new_samples()
		# Measure wall time. Engine deltas can be smoothed or capped.
		var previous := Time.get_ticks_usec()
		for frame in options.samples:
			await process_frame
			var now := Time.get_ticks_usec()
			_record_sample(samples, viewport_rid, now - previous)
			previous = now
		if DisplayServer.window_get_size() != window_size:
			push_error("Window size changed during measurement")
			scene.queue_free()
			return {}
		for key: String in SAMPLE_KEYS:
			aggregate_samples[key].append_array(samples[key])
		var pose_result := _summarize(samples)
		pose_result["pose"] = pose_name
		pose_results.append(pose_result)
		print("[benchmark] %s/%s/%s/%s: %.1f FPS, p99 %.2f ms" % [
				location, state, pose_name, root.get_node("Settings").quality,
				pose_result.mean_fps, pose_result.p99_frame_time_ms])
	var result := {
		"load_ms": load_ms,
		"render_size": _dimensions(probe.render_size),
		"readback": applied,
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
		flashlight.call("update_dust", 3.0, 0.0)

func _new_samples() -> Dictionary:
	var samples := {}
	for key: String in SAMPLE_KEYS:
		samples[key] = []
	return samples

func _record_sample(samples: Dictionary, viewport_rid: RID, elapsed_us: int) -> void:
	samples["frame_times_ms"].append(elapsed_us / 1000.0)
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

func _write_report(report: Dictionary) -> bool:
	var absolute_out := ProjectSettings.globalize_path(options.out_path)
	DirAccess.make_dir_recursive_absolute(absolute_out.get_base_dir())
	var file := FileAccess.open(options.out_path, FileAccess.WRITE)
	if file == null:
		push_error("Cannot write performance report: " + options.out_path)
		return false
	file.store_string(JSON.stringify(report, "\t"))
	file.flush()
	var success := file.get_error() == OK
	file.close()
	if success:
		print("[benchmark] report -> ", absolute_out)
	else:
		push_error("Could not finish writing " + absolute_out)
	return success
