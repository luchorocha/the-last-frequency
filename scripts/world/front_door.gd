extends "res://scripts/world/uv_box_auto.gd"
## The door mesh and its solid leaf rotate together about the left hinge.
const SPEED := PI * 1.15
var interaction_text := "Abrir la puerta principal"
var open_angle := 0.0
var target := 0.0

@onready var player: CharacterBody3D = $"../Player"
@onready var capsule := player.get_node("CollisionShape3D").shape as CapsuleShape3D
@onready var leaf := $CollisionShape3D.shape as BoxShape3D

func _ready() -> void:
	super()
	set_physics_process(false)

func interact(actor: Node3D) -> void:
	if is_physics_processing():
		return
	if is_zero_approx(rotation.y):
		# Push away from the person approaching, on either side of the porch.
		open_angle = PI/2 if actor.global_position.z > global_position.z else -PI/2
		target = open_angle
	else:
		target = 0.0
	set_physics_process(true)

func _physics_process(delta: float) -> void:
	var next := move_toward(rotation.y, target, SPEED * delta)
	# Reopen if the player stepped into the sweep after pressing E.
	# When the leaf is already touching them, allow movement away.
	var distance := _clearance(next)
	if distance < capsule.radius + player.safe_margin and distance < _clearance(rotation.y):
		if is_zero_approx(target):
			target = open_angle
		return
	rotation.y = next
	if is_equal_approx(next, target):
		interaction_text = "Abrir la puerta principal" if is_zero_approx(target) else "Cerrar la puerta principal"
		set_physics_process(false)

func _clearance(angle: float) -> float:
	var local := (player.global_position - global_position).rotated(Vector3.UP, -angle)
	var nearest := Vector2(clampf(local.x, 0, leaf.size.x), clampf(local.z, -leaf.size.z/2, leaf.size.z/2))
	return Vector2(local.x, local.z).distance_to(nearest)
