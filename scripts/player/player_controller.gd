class_name PlayerController
extends CharacterBody3D
## First-person player controller: WASD movement with acceleration,
## gravity, mouse capture handling and interaction dispatch.
## All tuning parameters are exported for inspector editing.

@export_group("Movement")
@export var walk_speed: float = 3.0
@export var sprint_speed: float = 4.8
@export var acceleration: float = 12.0
@export var deceleration: float = 14.0
@export var gravity: float = 18.0

@export_group("Body")
## Total capsule height in metres (feet to head).
@export var player_height: float = 1.7
## Height of the camera pivot above the player origin (feet level).
@export var camera_height: float = 1.58

@onready var collision_shape: CollisionShape3D = $CollisionShape3D
@onready var camera_pivot: Node3D = $CameraPivot
@onready var camera: Camera3D = $CameraPivot/Camera3D
@onready var interaction_ray: RayCast3D = $CameraPivot/Camera3D/InteractionRay
@onready var hud: PlayerHud = $UI
@onready var thought_voice: AudioStreamPlayer = $ThoughtVoice
var _last_prompt_text := ""

func _ready() -> void:
	add_to_group("player_voice")
	_apply_body_dimensions()
	if can_process():
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func narrate_thought(stream: AudioStream, subtitles: String, priority := PlayerHud.Caption.THOUGHT) -> bool:
	if stream == null or not hud.show_caption(subtitles, maxf(2.5, stream.get_length() + 0.5), priority):
		return false
	thought_voice.stop()
	thought_voice.stream = stream
	thought_voice.play()
	return true

func stop_thought(interrupt_recap := false) -> void:
	if hud.caption_priority == PlayerHud.Caption.RECAP and not interrupt_recap:
		return
	thought_voice.stop()
	if hud.caption_priority != PlayerHud.Caption.STORY:
		hud.clear_caption()

func _apply_body_dimensions() -> void:
	var capsule := collision_shape.shape as CapsuleShape3D
	if capsule != null:
		capsule.height = player_height
	collision_shape.position.y = player_height * 0.5
	camera_pivot.position.y = camera_height

func _physics_process(delta: float) -> void:
	var modal_active := get_tree().has_group("modal_interaction")
	if interaction_ray.enabled == modal_active:
		interaction_ray.enabled = not modal_active
	if modal_active:
		velocity = Vector3.ZERO
		_set_interaction_prompt("")
		return
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = 0.0

	# get_vector already clamps to a unit circle, so diagonals stay normalized.
	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	var direction := (transform.basis * Vector3(input_dir.x, 0.0, input_dir.y)).normalized()
	var target_speed := sprint_speed if Input.is_action_pressed("run") else walk_speed
	var target_velocity := direction * target_speed
	var rate := acceleration if direction != Vector3.ZERO else deceleration

	velocity.x = move_toward(velocity.x, target_velocity.x, rate * delta)
	velocity.z = move_toward(velocity.z, target_velocity.z, rate * delta)

	move_and_slide()
	_update_interaction_prompt()

func _unhandled_input(event: InputEvent) -> void:
	if get_tree().has_group("modal_interaction"):
		return
	# Esc is owned by the pause menu (it opens the menu and releases the
	# cursor); this controller only recaptures the mouse on click.
	if event is InputEventMouseButton and event.pressed \
			and event.button_index == MOUSE_BUTTON_LEFT \
			and Input.mouse_mode == Input.MOUSE_MODE_VISIBLE:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		return
	# Event-driven dispatch: is_action_pressed() ignores key echo events, so a
	# single prolonged key press triggers exactly one interaction.
	if event.is_action_pressed("interact"):
		_try_interact()

func _try_interact() -> void:
	var target := _get_interact_target()
	if target != null:
		target.interact(self)

## Duck-typed check: any collider exposing interact() qualifies, so the player
## never depends on concrete interactable classes.
func _get_interact_target() -> Node:
	if not interaction_ray.is_colliding():
		return null
	var collider := interaction_ray.get_collider()
	if collider != null and collider.has_method("interact"):
		return collider
	return null

func _update_interaction_prompt() -> void:
	var target := _get_interact_target()
	if target == null:
		_set_interaction_prompt("")
		return
	var label := "Interactuar"
	if "interaction_text" in target:
		label = str(target.get("interaction_text"))
	if label.is_empty():
		_set_interaction_prompt("")
		return
	_set_interaction_prompt("[%s] %s" % [InputLabels.for_action("interact"), label])

func _set_interaction_prompt(text: String) -> void:
	if text == _last_prompt_text:
		return
	_last_prompt_text = text
	hud.set_interaction_prompt(text)
