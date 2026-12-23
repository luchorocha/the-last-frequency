class_name PlayerFlashlight
extends SpotLight3D
## Flashlight toggled with F. Light parameters (colour, energy, range, cone
## angle, shadows) use the built-in SpotLight3D inspector properties.

@export var toggle_action: StringName = &"flashlight"
signal toggled
const Layout = preload("res://scripts/world/house_layout.gd")
const Quality = preload("res://scripts/graphics/quality_profiles.gd")
var dust := MultiMeshInstance3D.new()
var _dust_material := ShaderMaterial.new()
var _elapsed := 0.0
@onready var _body := $"../../.." as Node3D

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
	var quad := QuadMesh.new()
	quad.size = Vector2(.006, .006)
	var particles := MultiMesh.new()
	particles.transform_format = MultiMesh.TRANSFORM_3D
	particles.mesh = quad
	particles.instance_count = Quality.PROFILES[Quality.HIGH].dust_motes
	_dust_material.shader = preload("res://shaders/flashlight_dust.gdshader")
	dust.multimesh = particles
	dust.material_override = _dust_material
	dust.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	dust.custom_aabb = AABB(Vector3(-2.5,-2.5,-2.5), Vector3(5,5,5))
	dust.hide()
	add_child(dust)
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
	if dust.multimesh:
		dust.multimesh.visible_instance_count = profile.get("dust_motes", 0)
		dust.visible = visible and dust.multimesh.visible_instance_count > 0 and Layout.inside(_body.position)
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
	update_dust(distance, delta)

func update_dust(distance: float, delta: float) -> void:
	dust.visible = visible and dust.multimesh.visible_instance_count > 0 and Layout.inside(_body.position)
	if not dust.visible:
		return
	_elapsed += delta
	var environment := get_world_3d().environment
	var ambient := environment.ambient_light_energy if environment else 0.0
	var contrast := 1.0 - smoothstep(.12, .6, ambient)
	_dust_material.set_shader_parameter("elapsed", _elapsed)
	_dust_material.set_shader_parameter("origin", global_position)
	_dust_material.set_shader_parameter("direction", -global_basis.z)
	_dust_material.set_shader_parameter("reach", clampf(distance - .2, .1, 2.48))
	_dust_material.set_shader_parameter("brightness", .45 * contrast * light_energy / base_energy)

func set_enabled(value: bool) -> void:
	visible = value
	startup = 1.0
	light_energy = base_energy
	rotation = Vector3.ZERO
	_sync_low_quality_beam()
