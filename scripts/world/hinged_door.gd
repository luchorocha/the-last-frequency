extends "res://scripts/world/uv_box_auto.gd"
## The authored transform is the closed pose. The +X edge swings about the hinge.
const SPEED := PI * 1.15

@export var door_name := "la puerta principal"
var interaction_text: String:
	get:
		if is_physics_processing():
			return ""
		return ("Abrir " if is_zero_approx(swing) else "Cerrar ") + door_name

var swing := 0.0
var open_angle := 0.0
var target := 0.0

@onready var closed_yaw := rotation.y
@onready var player: CharacterBody3D = $"../Player"
@onready var capsule := player.get_node("CollisionShape3D").shape as CapsuleShape3D
@onready var leaf := $CollisionShape3D.shape as BoxShape3D

func _ready() -> void:
	super()
	set_physics_process(false)

func interact(actor: Node3D) -> void:
	if is_physics_processing():
		return
	if is_zero_approx(swing):
		open_angle = PI/2 if to_local(actor.global_position).z > 0 else -PI/2
		target = open_angle
	else:
		target = 0.0
	set_physics_process(true)

func _physics_process(delta: float) -> void:
	var next := move_toward(swing, target, SPEED * delta)
	# Reopen if someone steps into the closing arc. Always allow the leaf
	# to move away from a player already touching it.
	var local := to_local(player.global_position)
	var distance := _clearance(local.rotated(Vector3.UP, swing - next))
	if distance < capsule.radius + player.safe_margin and distance < _clearance(local):
		if is_zero_approx(target):
			target = open_angle
		return
	swing = next
	rotation.y = closed_yaw + swing
	if is_equal_approx(swing, target):
		set_physics_process(false)

func _clearance(local: Vector3) -> float:
	var nearest := Vector2(clampf(local.x, 0, leaf.size.x), clampf(local.z, -leaf.size.z/2, leaf.size.z/2))
	return Vector2(local.x, local.z).distance_to(nearest)
