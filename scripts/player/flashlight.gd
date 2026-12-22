class_name PlayerFlashlight
extends SpotLight3D
## Flashlight toggled with F. Light parameters (colour, energy, range, cone
## angle, shadows) use the built-in SpotLight3D inspector properties.

@export var toggle_action: StringName = &"flashlight"
signal toggled

@onready var low_quality_beam: MeshInstance3D = get_node_or_null("LowQualityBeam") as MeshInstance3D

@onready var base_energy := light_energy
@onready var aim := $"../InteractionRay" as RayCast3D
var startup := 1.0

func _ready() -> void:
	## The scene owns the starting state: player.tscn ships the light hidden,
	## so Brian has not found the flashlight yet and F stays dead until the
	## workshop pickup calls equip(). Tick Visible in the inspector to start
	## the game with it already equipped.
	set_process_unhandled_input(visible)
	var graphics := get_node_or_null("/root/Graphics")
	if graphics != null:
		apply_quality_profile(graphics.get("profile"))

func equip() -> void:
	## Hand over the light switched off: only the player's toggle turns it on.
	set_process_unhandled_input(true)
	set_enabled(false)

func _unhandled_input(event: InputEvent) -> void:
	if get_tree().has_group("modal_interaction"):
		return
	if event.is_action_pressed(toggle_action):
		toggle()

func toggle() -> void:
	if not is_processing_unhandled_input():
		return
	set_enabled(not visible)
	if visible:
		startup = 0.0
		light_energy = 0.0
	toggled.emit()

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

func apply_motion(motion: Vector2, delta: float) -> void:
	if not visible:
		return
	startup = minf(1.0, startup + delta / .12)
	rotation = Vector3(motion.x - (1.0 - startup) * .075, motion.y, 0)
	var distance := aim.global_position.distance_to(aim.get_collision_point()) if aim.is_colliding() else 3.0
	var target := base_energy * lerpf(.32, 1.0, smoothstep(.3, 1.65, distance))
	light_energy = lerpf(light_energy, target * startup, 1.0 - exp(-32.0 * delta))

func set_enabled(value: bool) -> void:
	visible = value
	startup = 1.0
	light_energy = base_energy
	rotation = Vector3.ZERO
	_sync_low_quality_beam()
