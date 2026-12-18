extends AudioStreamPlayer
## Advance by the distance the body actually covered on the floor.
const Layout = preload("res://scripts/world/house_layout.gd")
const WOOD := [
	preload("res://assets/audio/storm/step_wood_0.wav"),
	preload("res://assets/audio/storm/step_wood_1.wav"),
	preload("res://assets/audio/storm/step_wood_2.wav"),
	preload("res://assets/audio/storm/step_wood_3.wav"),
]
const STONE := [
	preload("res://assets/audio/storm/step_stone_0.wav"),
	preload("res://assets/audio/storm/step_stone_1.wav"),
	preload("res://assets/audio/storm/step_stone_2.wav"),
]
const EARTH := [
	preload("res://assets/audio/storm/step_earth_0.wav"),
	preload("res://assets/audio/storm/step_earth_1.wav"),
	preload("res://assets/audio/storm/step_earth_2.wav"),
]
const FIRST_STEP := 0.43
var remaining := FIRST_STEP

func _samples_at(position: Vector3) -> Array:
	var point := Vector2(position.x, position.z)
	if Layout.PATH.has_point(point):
		return STONE
	if Layout.YARD.has_point(point) and not Layout.PORCH.has_point(point):
		return EARTH
	if Layout.SERVICE.has_point(point) and (point.x < 4.4 or point.x > 6.4):
		return STONE
	return WOOD

func advance(player: PlayerController, quiet_db: float) -> void:
	var distance := player.get_position_delta().slide(Vector3.UP).length()
	if not player.is_on_floor() or not player.is_physics_processing() or not player.can_process() \
			or get_tree().has_group("modal_interaction") or distance < 0.001:
		remaining = FIRST_STEP
		return
	remaining -= distance
	if remaining > 0.0:
		return
	var speed := player.get_real_velocity().slide(Vector3.UP).length()
	var sprint := smoothstep(player.walk_speed, player.sprint_speed, speed)
	remaining += lerpf(1.6, 1.78, sprint)
	var samples := _samples_at(player.position)
	var index := randi_range(0, samples.size() - 1)
	if samples[index] == stream:
		index = (index + 1) % samples.size()
	stream = samples[index]
	volume_db = lerpf(-10.0, -7.0, sprint) + quiet_db * 0.65
	pitch_scale = randf_range(0.94, 1.06)
	play()
