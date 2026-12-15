class_name PlayerHud
extends CanvasLayer
## Crosshair, contextual interaction prompt and timed narrative messages.
## Registered in the "message_ui" group so interactables can display text
## without knowing anything about the player or HUD internals.

@export var default_message_duration: float = 4.0

@onready var prompt_label: Label = $Prompt
@onready var message_label: Label = $Message

func _ready() -> void:
	add_to_group("message_ui")
	message_label.visible = false
	message_label.text = ""

func set_interaction_prompt(text: String) -> void:
	prompt_label.text = text

## Shows a message for `duration` seconds (negative = default duration).
## Callable from any node via get_tree().call_group("message_ui", ...).
func show_message(text: String, duration: float = -1.0) -> void:
	if duration <= 0.0:
		duration = default_message_duration
	message_label.text = text
	message_label.visible = true
	var timer := get_tree().create_timer(duration)
	timer.timeout.connect(_on_message_timeout.bind(text))

func _on_message_timeout(text: String) -> void:
	# Ignore stale timers if a newer message replaced this one meanwhile.
	if message_label.text == text:
		message_label.visible = false
		message_label.text = ""
