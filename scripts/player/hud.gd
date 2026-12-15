class_name PlayerHud
extends CanvasLayer
## Crosshair, contextual interaction prompt and timed narrative messages.
## Registered in the "message_ui" group so interactables can display text
## without knowing anything about the player or HUD internals.

const MIN_MESSAGE_DURATION := 2.5
const MAX_MESSAGE_DURATION := 8.5
const BASE_MESSAGE_DURATION := 1.2
const WORDS_PER_SECOND := 3.7

@onready var prompt_label: Label = $Prompt
@onready var message_label: Label = $Message
var active_message_id := 0

func _ready() -> void:
	add_to_group("message_ui")
	message_label.visible = false
	message_label.text = ""

func set_interaction_prompt(text: String) -> void:
	prompt_label.text = text

## Shows a message for `duration` seconds (negative = estimate by reading time).
## Callable from any node via get_tree().call_group("message_ui", ...).
func show_message(text: String, duration: float = -1.0) -> void:
	if duration < 0.0:
		duration = _estimate_duration(text)
	active_message_id += 1
	var message_id := active_message_id
	message_label.text = text
	message_label.visible = true
	var timer := get_tree().create_timer(duration)
	timer.timeout.connect(_on_message_timeout.bind(message_id))

func _estimate_duration(text: String) -> float:
	var words := text.strip_edges().replace("\n", " ").replace("\t", " ").split(" ", false).size()
	return clampf(BASE_MESSAGE_DURATION + float(words) / WORDS_PER_SECOND,
		MIN_MESSAGE_DURATION, MAX_MESSAGE_DURATION)

func _on_message_timeout(message_id: int) -> void:
	# Ignore stale timers if a newer message replaced this one meanwhile.
	if message_id == active_message_id:
		message_label.visible = false
		message_label.text = ""
