extends CanvasLayer

const FADE_SECONDS := 0.35
var transitioning := false
var rect: ColorRect

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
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

func change_scene(path: String) -> void:
	if transitioning:
		return
	transitioning = true
	var tween := create_tween()
	tween.tween_property(rect, "modulate:a", 1.0, FADE_SECONDS)
	await tween.finished
	var error := get_tree().change_scene_to_file(path)
	if error != OK:
		transitioning = false
		_fade_in()
		return
	await get_tree().scene_changed
	_fade_in()

func _fade_in() -> void:
	var tween := create_tween()
	tween.tween_property(rect, "modulate:a", 0.0, FADE_SECONDS)
	await tween.finished
	transitioning = false
