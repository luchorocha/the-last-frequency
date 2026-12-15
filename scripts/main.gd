extends Node3D

const PlayerScript = preload("res://scripts/player.gd")

func _ready() -> void:
	_setup_environment()
	_build_station()
	_spawn_player()

func _setup_environment() -> void:
	var world := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.008, 0.009, 0.015)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.13, 0.14, 0.19)
	env.ambient_light_energy = 0.22
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.fog_enabled = true
	env.fog_light_color = Color(0.035, 0.04, 0.06)
	env.fog_density = 0.035
	world.environment = env
	add_child(world)

	var moon := DirectionalLight3D.new()
	moon.rotation_degrees = Vector3(-48, -28, 0)
	moon.light_color = Color(0.38, 0.43, 0.58)
	moon.light_energy = 0.18
	moon.shadow_enabled = true
	add_child(moon)

func _build_station() -> void:
	# A narrow, deliberately simple corridor and two side rooms.
	_add_box("Floor", Vector3(0, -0.15, -10), Vector3(8, 0.3, 30), Color(0.12, 0.12, 0.13))
	_add_box("Ceiling", Vector3(0, 3.4, -10), Vector3(8, 0.25, 30), Color(0.055, 0.055, 0.065))
	_add_box("LeftWall", Vector3(-4, 1.6, -10), Vector3(0.25, 3.5, 30), Color(0.16, 0.14, 0.13))
	_add_box("RightWall", Vector3(4, 1.6, -10), Vector3(0.25, 3.5, 30), Color(0.13, 0.14, 0.15))
	_add_box("EndWall", Vector3(0, 1.6, -25), Vector3(8, 3.5, 0.25), Color(0.12, 0.12, 0.14))
	_add_box("NearWallLeft", Vector3(-2.8, 1.6, 4), Vector3(2.4, 3.5, 0.25), Color(0.13, 0.12, 0.12))
	_add_box("NearWallRight", Vector3(2.8, 1.6, 4), Vector3(2.4, 3.5, 0.25), Color(0.13, 0.12, 0.12))

	# Cross beams and a few environmental props give the corridor scale.
	for z in [-2.0, -8.0, -14.0, -20.0]:
		_add_box("CeilingBeam", Vector3(0, 3.12, z), Vector3(7.8, 0.22, 0.28), Color(0.075, 0.07, 0.065))
	_add_box("Cabinet", Vector3(-2.6, 0.9, -8), Vector3(1.1, 1.8, 0.8), Color(0.12, 0.085, 0.06))
	_add_box("Crate", Vector3(2.7, 0.45, -15), Vector3(1.0, 0.9, 1.0), Color(0.19, 0.13, 0.075))
	_add_box("Desk", Vector3(1.9, 0.8, -21), Vector3(2.1, 0.15, 0.9), Color(0.10, 0.075, 0.055))

	_add_light(Vector3(-1.2, 2.9, -5), Color(0.55, 0.12, 0.08), 0.65, 5.0)
	_add_light(Vector3(1.4, 2.9, -13), Color(0.16, 0.28, 0.48), 0.55, 4.5)
	_add_light(Vector3(-1.2, 2.9, -22), Color(0.55, 0.12, 0.08), 0.45, 4.0)

	_create_radio(Vector3(1.9, 0.95, -21))

func _add_box(label: String, pos: Vector3, dimensions: Vector3, color: Color) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = label
	body.position = pos
	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	mesh_instance.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 1.0
	mesh_instance.material_override = material
	body.add_child(mesh_instance)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = dimensions
	collision.shape = shape
	body.add_child(collision)
	add_child(body)
	return body

func _add_light(pos: Vector3, color: Color, energy: float, radius: float) -> void:
	var light := OmniLight3D.new()
	light.position = pos
	light.light_color = color
	light.light_energy = energy
	light.omni_range = radius
	light.shadow_enabled = true
	add_child(light)

func _create_radio(pos: Vector3) -> void:
	var radio := StaticBody3D.new()
	radio.name = "Radio"
	radio.position = pos
	radio.set_script(load("res://scripts/radio.gd"))
	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.8, 0.42, 0.32)
	mesh_instance.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.16, 0.12, 0.09)
	material.roughness = 0.9
	mesh_instance.material_override = material
	radio.add_child(mesh_instance)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = mesh.size
	collision.shape = shape
	radio.add_child(collision)
	add_child(radio)

func _spawn_player() -> void:
	var player := CharacterBody3D.new()
	player.name = "Player"
	player.set_script(PlayerScript)
	player.position = Vector3(0, 0.05, 1.5)
	add_child(player)
