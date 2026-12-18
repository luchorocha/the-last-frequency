extends SceneTree
## Prints the real render-target size for windowed vs fullscreen mode.
## Run with: godot --path . -s res://tools/resolution_probe.gd

func _initialize() -> void:
	call_deferred("_probe")

func _probe() -> void:
	await process_frame
	var win := root
	print("[probe] desktop size: ", DisplayServer.screen_get_size())
	print("[probe] screen scale: ", DisplayServer.screen_get_scale())
	print("[probe] window scale: ", win.get_final_transform())
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	DisplayServer.window_set_size(Vector2i(1920, 1080))
	for i in 4:
		await process_frame
	_dump("windowed 1920x1080", win)
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	for i in 6:
		await process_frame
	_dump("fullscreen", win)
	quit(0)

func _dump(label: String, win: Window) -> void:
	print("[probe] %s: window=%s content_scale_factor=%.3f mode=%d viewport_texture=%s" % [
			label, str(win.size), win.content_scale_factor,
			int(win.content_scale_mode),
			str(win.get_texture().get_size())])
