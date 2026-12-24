extends SceneTree
const AudioTeardown = preload("res://scripts/audio_teardown.gd")

func _initialize() -> void:
	_run.call_deferred()

func _key(code: Key) -> void:
	var key := InputEventKey.new()
	key.keycode = code
	key.physical_keycode = code
	key.pressed = true
	root.push_input(key)
	key.pressed = false
	root.push_input(key)

func _run() -> void:
	change_scene_to_file("res://scenes/main/main.tscn")
	await scene_changed
	await physics_frame
	var chapter := current_scene.get_node("ChapterOne")
	var state = chapter.state
	for pair in [["Autodialer", "dialer"], ["Warranty folder", "folder"], ["Brian photograph", "river"], ["Family photographs", "portrait"]]:
		var prop := chapter.get_node(pair[0]) as StaticBody3D
		var pose := prop.transform
		prop.interact(null)
		var preview := chapter.photo_view as CanvasLayer
		assert(state.evidence.has(pair[1] + "_front") and not state.evidence.has(pair[1] + "_back"))
		_key(KEY_F)
		assert(preview.flipped and state.evidence.has(pair[1] + "_back"))
		for i in 12:
			preview._scale(.2)
			_key(KEY_RIGHT)
		assert(preview.zoom == 1.8 and preview.angle == .65)
		for i in 12:
			preview._scale(-.2)
			_key(KEY_LEFT)
		assert(preview.zoom == .7 and preview.angle == -.65)
		_key(KEY_R)
		assert(preview.zoom == 1 and preview.angle == 0)
		_key(KEY_ESCAPE)
		assert(not chapter.interactions.active and pose == prop.transform and not paused)
		await physics_frame
	assert(not state.hidden_button_found and not state.research_note_read)
	if not await AudioTeardown.drain(self, current_scene):
		quit(1)
		return
	print("[inspection] PASS")
	quit()
