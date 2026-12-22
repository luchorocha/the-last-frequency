extends "res://tools/benchmark_perf.gd"
## Exercise the actual parser and renderer settings without timing a dummy GPU.

var failures: Array[String] = []

func _initialize() -> void:
	_check_benchmark.call_deferred()

func _check(ok: bool, message: String) -> void:
	if not ok:
		failures.append(message)

func _check_arguments() -> void:
	var args := PackedStringArray(["--presets=medium", "--set=positional_shadow_atlas_size=1024", "--no=glow"])
	_check(options.parse(args).is_empty(), "Rejected valid overrides")
	_check(options.presets == PackedStringArray(["medium"]), "Incorrect presets")
	_check(options.overrides == {"positional_shadow_atlas_size": 1024, "glow": false},
			"Lost the override after the second '='")
	var custom := Options.new()
	var error := custom.parse(["--out=user://a=b.json", "--scale=0.75", "--size=960x540",
			"--warmup=30", "--samples=600", "--seed=42", "--live-storm",
			"--set=grain_strength=0.003", "--set=shadows=true", "--no=ssao,glow"])
	_check(error.is_empty(), error)
	_check(custom.out_path == "user://a=b.json" and custom.render_scale == 0.75 and
			custom.size == Vector2i(960, 540), "Invalid output configuration")
	_check(custom.warmup == 30 and custom.samples == 600 and custom.storm_seed == 42 and
			custom.live_storm, "Lost timing or weather arguments")
	_check(custom.overrides == {"grain_strength": 0.003, "shadows": true, "ssao": false,
			"glow": false}, "Incorrect override types")
	for arg in ["--set=glow", "--set=glow=yes", "--set=ssao_quality=999", "--set=label=1",
			"--set=shadow_softness=-1", "--set=msaa_3d=1.5", "--set=grain_strength=NaN",
			"--set=positional_shadow_atlas_size=999", "--set=rain_streaks=7601",
			"--no=glow,typo", "--no=ssao,ssao", "--samples=0", "--warmup=-1", "--seed=x",
			"--presets=low,high,wrong", "--size=1280x720h", "--scale=0.8", "--typo=1"]:
		_check(not Options.new().parse([arg]).is_empty(), "Silently accepted " + arg)
	_check(not Options.new().parse(["--set=glow=true", "--no=glow"]).is_empty(),
			"Accepted conflicting overrides")

func _check_benchmark() -> void:
	_check_arguments()
	var settings := root.get_node("Settings")
	var graphics := root.get_node("Graphics")
	settings.set_quality("medium")
	graphics.set_profile_overrides(options.overrides)
	var scene := (load(SCENES.main) as PackedScene).instantiate()
	GraphicsPoses.prepare_scene(scene, root)
	root.add_child(scene)
	var storm := scene.get_node("Storm")
	storm.freeze_weather(2.5)
	await process_frame
	await process_frame
	var player := scene.get_node("Player")
	_check(root.gui_disable_input and not player.can_process() and not player.get_node("UI").visible
			and not scene.get_node("PauseMenu").can_process() and Input.mouse_mode == Input.MOUSE_MODE_VISIBLE,
			"Fixed graphics poses allowed gameplay or captured the pointer")
	_check(not scene.get_node("ChapterOne").entered_house, "Fixed pose started arrival guidance")
	_check(storm.elapsed == 2.5 and not storm.lightning.visible, "Fixed weather drifted")
	_check(graphics.profile.positional_shadow_atlas_size == 1024 and not graphics.profile.glow,
			"Overrides lost from profile")
	var applied := _readback(scene)
	_check(applied.positional_shadow_atlas_size == 1024 and not applied.glow,
			"Viewport or newly added environment missed the override")
	var timings := _new_samples()
	for i in range(600, 0, -1):
		timings.frame_times_ms.append(float(i))
	var summary := _summarize(timings)
	_check(summary.sample_count == 600 and summary.p95_frame_time_ms == 570.0 and
			summary.p99_frame_time_ms == 594.0, "Incorrect percentile for a release run")
	settings.set_quality("high")
	applied = _readback(scene)
	_check(applied.positional_shadow_atlas_size == 1024 and not applied.glow and applied.volumetric_fog,
			"Preset change lost overrides or retained old preset values")
	settings.set_quality("medium")
	graphics.set_profile_overrides({"reflection_probe": false, "shadows": false,
			"rain_streaks": 100, "grain_strength": 0.0, "vignette_strength": 0.0})
	var overlay := scene.get_node("PostFX/Overlay") as ColorRect
	var moon := scene.get_node("LightingRig/Moonlight") as DirectionalLight3D
	applied = _readback(scene)
	_check(not applied.reflection_probe and not moon.shadow_enabled and not overlay.visible and
			applied.rain_streaks == 100, "Existing scene ignored temporary graphics settings")
	graphics.set_profile_overrides({})
	settings.reload()
	applied = _readback(scene)
	_check(applied.positional_shadow_atlas_size == 1024 and applied.glow and applied.reflection_probe
			and moon.shadow_enabled and overlay.visible and applied.rain_streaks == 5200,
			"Ordinary Medium settings changed after the run")
	if not await AudioTeardown.drain(self, scene):
		failures.append("Audio did not finish")
	for failure in failures:
		push_error(failure)
	if failures.is_empty():
		print("[benchmark] PASS")
	quit(0 if failures.is_empty() else 1)
