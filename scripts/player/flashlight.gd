class_name PlayerFlashlight
extends SpotLight3D
## Flashlight toggled with F. Light parameters (colour, energy, range, cone
## angle, shadows) use the built-in SpotLight3D inspector properties.

@export var toggle_action: StringName = &"flashlight"
@export var starts_on: bool = true

@onready var low_quality_beam: MeshInstance3D = get_node_or_null("LowQualityBeam") as MeshInstance3D

func _ready() -> void:
	visible = starts_on
	var graphics := get_node_or_null("/root/Graphics")
	if graphics != null:
		apply_quality_profile(graphics.get("profile"))

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(toggle_action):
		toggle()

func toggle() -> void:
	visible = not visible
	_sync_low_quality_beam()

func apply_quality_profile(profile: Dictionary) -> void:
	if low_quality_beam == null:
		return
	low_quality_beam.visible = visible and not bool(profile.get("volumetric_fog", true))

func _sync_low_quality_beam() -> void:
	if low_quality_beam == null:
		return
	var graphics := get_node_or_null("/root/Graphics")
	if graphics != null:
		apply_quality_profile(graphics.get("profile"))
