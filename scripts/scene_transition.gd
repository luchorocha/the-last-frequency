extends CanvasLayer

signal transition_finished

const FADE_SECONDS := 0.35
const AudioTeardown = preload("res://scripts/audio_teardown.gd")
var transitioning := false
var quitting := false
var rect: ColorRect

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().auto_accept_quit = false
	get_tree().root.close_requested.connect(quit_game)
	layer = 100
	var overlay := Control.new()
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(overlay)
	rect = ColorRect.new()
	rect.color = Color.BLACK
	rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.modulate.a = 0.0
	overlay.add_child(rect)

func quit_game() -> void:
	if quitting:
		return
	quitting = true
	rect.modulate.a = 1.0
	await AudioTeardown.drain(get_tree(), get_tree().current_scene)
	get_tree().quit()

func change_scene(path: String, fallback: String = "") -> void:
	if transitioning or quitting:
		return
	transitioning = true
	var tween := create_tween()
	tween.tween_property(rect, "modulate:a", 1.0, FADE_SECONDS)
	await tween.finished
	if quitting:
		return
	var error := get_tree().change_scene_to_file(path)
	if error != OK and not fallback.is_empty():
		push_error("Could not load %s. Returning to %s." % [path, fallback])
		error = get_tree().change_scene_to_file(fallback)
	if error != OK:
		_fade_in()
		return
	await get_tree().scene_changed
	_fade_in()

func _fade_in() -> void:
	var tween := create_tween()
	tween.tween_property(rect, "modulate:a", 0.0, FADE_SECONDS)
	await tween.finished
	transitioning = false
	transition_finished.emit()
