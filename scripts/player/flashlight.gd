class_name PlayerFlashlight
extends SpotLight3D
## Flashlight toggled with F. Light parameters (colour, energy, range, cone
## angle, shadows) use the built-in SpotLight3D inspector properties.

@export var toggle_action: StringName = &"flashlight"
@export var starts_on: bool = true

func _ready() -> void:
	visible = starts_on

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(toggle_action):
		toggle()

func toggle() -> void:
	visible = not visible
