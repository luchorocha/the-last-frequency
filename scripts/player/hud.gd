class_name PlayerHud
extends CanvasLayer
## Crosshair, contextual interaction prompt and timed narrative messages.
## Registered in the "message_ui" group so interactables can display text
## without knowing anything about the player or HUD internals.

enum Caption { NONE, HINT, THOUGHT, RECAP, STORY }

const MIN_MESSAGE_DURATION := 2.5
const MAX_MESSAGE_DURATION := 8.5
const BASE_MESSAGE_DURATION := 1.2
const WORDS_PER_SECOND := 3.7

@onready var prompt_label: Label = $Notices/Prompt
@onready var message_label: Label = $Notices/Message
@onready var message_timer: Timer = $MessageDuration
@onready var caption_label: Label = $Captions/Line
@onready var caption_timer: Timer = $Captions/Duration
var caption_priority := Caption.NONE
var _caption_source: Node
@onready var fps_label: Label = $FpsCounter
var active_message_text := ""
var _interaction := ""
var _guidance := ""
var _fps_elapsed := 0.0
var _fps_frames := 0

func _ready() -> void:
	add_to_group("message_ui")
	caption_timer.timeout.connect(clear_caption)
	caption_label.visibility_changed.connect(_layout_notices)
	caption_label.resized.connect(_layout_notices)
	message_timer.timeout.connect(clear_message)
	visibility_changed.connect(_sync_captions)
	message_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	message_label.visible = false
	message_label.text = ""
	get_viewport().size_changed.connect(_on_viewport_size_changed)
	fps_label.visible = Settings.show_fps
	set_process(Settings.show_fps)
	Settings.changed.connect(_on_settings_changed)

func _on_settings_changed() -> void:
	fps_label.visible = Settings.show_fps
	set_process(Settings.show_fps)
	if not Settings.show_fps:
		fps_label.text = ""
		_fps_elapsed = 0.0
		_fps_frames = 0

func _process(delta: float) -> void:
	_fps_elapsed += delta
	_fps_frames += 1
	if _fps_elapsed < 0.25:
		return
	var elapsed := _fps_elapsed
	var frames := _fps_frames
	_fps_elapsed = 0.0
	_fps_frames = 0
	if frames > 0 and elapsed > 0.0:
		var fps := float(frames) / elapsed
		var frame_ms := elapsed * 1000.0 / float(frames)
		fps_label.text = "%d FPS (%.1f ms)" % [roundi(fps), frame_ms]

func set_interaction_prompt(text: String) -> void:
	_interaction = text
	prompt_label.text = _guidance if text.is_empty() else text

func set_guidance(text: String) -> void:
	if text == _guidance:
		return
	_guidance = text
	if _interaction.is_empty():
		prompt_label.text = text

func _sync_captions() -> void:
	$Captions.visible = visible

func _layout_notices() -> void:
	# Keep the prompt and object description together above any wrapped dialogue.
	$Notices.offset_bottom = -caption_label.size.y if caption_label.visible else 0.0

## A single scene-owned timer follows the current line, even through pause.
func show_caption(text: String, duration: float, priority := Caption.STORY) -> bool:
	if priority < caption_priority:
		return false
	_caption_source = null
	caption_priority = priority
	caption_label.text = text
	caption_label.show()
	caption_timer.start(duration)
	return true

func show_radio_caption(text: String, duration: float, source: Node) -> void:
	if show_caption(text, duration):
		_caption_source = source

func clear_caption(source: Node = null) -> void:
	if source != null and source != _caption_source:
		return
	_caption_source = null
	caption_timer.stop()
	caption_priority = Caption.NONE
	caption_label.hide()
	caption_label.text = ""

## Shows a message for `duration` seconds (negative = estimate by reading time).
## Callable from any node via get_tree().call_group("message_ui", ...).
func show_message(text: String, duration: float = -1.0) -> void:
	if duration < 0.0:
		duration = _estimate_duration(text)
	active_message_text = text
	_fit_message(text)
	message_label.visible = true
	message_timer.start(duration)

func _fit_message(text: String) -> void:
	message_label.remove_theme_font_size_override("font_size")
	var font := message_label.get_theme_font("font")
	var base_font_size := message_label.get_theme_font_size("font_size")
	var available_width := message_label.size.x
	if available_width <= 0.0:
		available_width = get_viewport().get_visible_rect().size.x * 0.92
	var available_height := message_label.size.y
	if available_height <= 0.0:
		available_height = 146.0
	var fitted_text := text
	var fitted_font_size := base_font_size
	for candidate_font_size in range(base_font_size, 13, -1):
		var candidate_text := _wrap_message(text, available_width, font, candidate_font_size)
		var line_count := candidate_text.split("\n", true).size()
		var required_height := float(line_count) * (font.get_height(candidate_font_size) + 2.0)
		fitted_text = candidate_text
		fitted_font_size = candidate_font_size
		if required_height <= available_height:
			break
	message_label.add_theme_font_size_override("font_size", fitted_font_size)
	message_label.text = fitted_text

func _wrap_message(text: String, available_width: float, font: Font, font_size: int) -> String:
	var wrapped_paragraphs := PackedStringArray()
	for paragraph in text.replace("\t", " ").split("\n", true):
		var line := ""
		for word in paragraph.split(" ", false):
			var candidate := word if line.is_empty() else line + " " + word
			if not line.is_empty() and font.get_string_size(
				candidate, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x > available_width:
				wrapped_paragraphs.append(line)
				line = word
			else:
				line = candidate
		wrapped_paragraphs.append(line)
	return "\n".join(wrapped_paragraphs)

func _on_viewport_size_changed() -> void:
	if message_label.visible:
		_fit_message.call_deferred(active_message_text)

func _estimate_duration(text: String) -> float:
	var words := text.strip_edges().replace("\n", " ").replace("\t", " ").split(" ", false).size()
	return clampf(BASE_MESSAGE_DURATION + float(words) / WORDS_PER_SECOND,
		MIN_MESSAGE_DURATION, MAX_MESSAGE_DURATION)

func clear_message() -> void:
	message_timer.stop()
	message_label.hide()
	message_label.text = ""
	active_message_text = ""
