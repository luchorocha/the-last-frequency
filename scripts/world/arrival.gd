extends Node3D
## Playable arrival yard. The side fences funnel the player to the front door,
## whose doorway loads the existing interior start scene.

const INTERIOR_SCENE := "res://scenes/main/main.tscn"
const THOUGHT_RETURN_HOME := preload("res://assets/audio/thoughts/return_home.wav")
const MAT_GROUND := preload("res://materials/ground.tres")
const MAT_STONE := preload("res://materials/stone.tres")
const MAT_WALL := preload("res://materials/plaster_wall.tres")
const MAT_TIMBER := preload("res://materials/outdoor_timber.tres")
const MAT_ROOF := preload("res://materials/roof_shingle.tres")
const MAT_BARK := preload("res://materials/bark.tres")
const MAT_FOLIAGE := preload("res://materials/foliage.tres")

var transition_started := false
var _materials: Dictionary = {}

func _ready() -> void:
	_build_ground_and_path()
	_build_forest()
	_build_house_front()
	_build_fences()
	_build_doorway_trigger()
	_show_arrival_guidance()
	var static_meshes: Array[MeshInstance3D] = []
	for node in find_children("*", "MeshInstance3D", true, false):
		static_meshes.append(node as MeshInstance3D)
	StaticMeshBatcher.batch_meshes(self, static_meshes, "BatchedArrival")

func _build_ground_and_path() -> void:
	_add_box("Yard", Vector3(0, -0.2, 2), Vector3(100, 0.4, 100), Color.WHITE, true, MAT_GROUND)
	# These strips sit almost level with the yard floor and overlap at the porch,
	# leaving a continuous collision surface from the spawn point to the doorway.
	_add_box("Front walk", Vector3(0, -0.005, -0.25), Vector3(2.0, 0.04, 14.5), Color.WHITE, false, MAT_STONE)
	_add_box("Porch", Vector3(0, -0.005, -7.7), Vector3(3.8, 0.04, 1.7), Color.WHITE, true, MAT_TIMBER)
	for index in 6:
		var step_z := 4.4 - float(index) * 1.65
		_add_box("Walk stone %02d" % index, Vector3(0, 0.014, step_z),
				Vector3(1.55, 0.018, 0.9), Color.WHITE, false, MAT_STONE)

func _build_forest() -> void:
	# Keep the immediate yard open while surrounding the house and the approach
	# with uneven rows of low-poly pines.
	var trees: Array[Vector3] = [
		Vector3(-8.5, 0, -12), Vector3(8.5, 0, -12),
		Vector3(-12, 0, -18), Vector3(13, 0, -20),
		Vector3(-18, 0, -12), Vector3(19, 0, -16),
		Vector3(-10, 0, -3), Vector3(11, 0, -2),
		Vector3(-16, 0, 3), Vector3(17, 0, 5),
		Vector3(-9, 0, 13), Vector3(10, 0, 14),
		Vector3(-17, 0, 20), Vector3(16, 0, 19),
		Vector3(-24, 0, -27), Vector3(-17, 0, -31), Vector3(-8, 0, -29),
		Vector3(7, 0, -32), Vector3(17, 0, -28), Vector3(25, 0, -32),
		Vector3(-27, 0, -4), Vector3(27, 0, -10),
		Vector3(-26, 0, 14), Vector3(25, 0, 16),
		Vector3(-25, 0, 31), Vector3(-16, 0, 35), Vector3(-7, 0, 32),
		Vector3(8, 0, 35), Vector3(17, 0, 32), Vector3(26, 0, 36),
	]
	var trunk_transforms: Array = []
	var crown_transforms: Array = [[], [], []]
	for index in trees.size():
		var origin: Vector3 = trees[index]
		var tree_height: float = 8.0 + float((index * 7) % 5)
		var trunk_height := tree_height * 0.48
		trunk_transforms.append(Transform3D(Basis.from_scale(Vector3(1.0, trunk_height, 1.0)),
				Vector3(origin.x, trunk_height * 0.5, origin.z)))
		for tier in 3:
			var cone_height := tree_height * (0.48 - float(tier) * 0.055)
			var radius := tree_height * (0.22 - float(tier) * 0.035)
			var crown_center := tree_height * (0.48 + float(tier) * 0.18) + cone_height * 0.28
			crown_transforms[tier].append(Transform3D(Basis.from_scale(Vector3(radius, cone_height, radius)),
					Vector3(origin.x, crown_center, origin.z)))
	var trunk := CylinderMesh.new()
	trunk.top_radius = 0.13
	trunk.bottom_radius = 0.25
	trunk.height = 1.0
	trunk.radial_segments = 7
	_add_multimesh("PineTrunks", trunk, MAT_BARK, trunk_transforms)
	for tier in 3:
		var crown := CylinderMesh.new()
		crown.top_radius = 0.015
		crown.bottom_radius = 1.0
		crown.height = 1.0
		crown.radial_segments = 7
		_add_multimesh("PineCrowns%d" % tier, crown, MAT_FOLIAGE, crown_transforms[tier],
				GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)

func _add_multimesh(mesh_name: String, mesh: PrimitiveMesh, material: Material,
		transforms: Array, cast_shadow: GeometryInstance3D.ShadowCastingSetting = GeometryInstance3D.SHADOW_CASTING_SETTING_ON) -> MultiMeshInstance3D:
	var multimesh := MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.mesh = mesh
	multimesh.instance_count = transforms.size()
	for index in transforms.size():
		multimesh.set_instance_transform(index, transforms[index] as Transform3D)
	var instance := MultiMeshInstance3D.new()
	instance.name = mesh_name
	instance.multimesh = multimesh
	instance.material_override = material
	instance.cast_shadow = cast_shadow
	add_child(instance)
	return instance

func _build_house_front() -> void:
	# A low, plain facade with the doorway left open so the trigger can be crossed.
	_add_box("Facade left", Vector3(-3.2, 2.0, -8.5), Vector3(4.6, 4.0, 0.38), Color.WHITE, true, MAT_WALL)
	_add_box("Facade right", Vector3(3.2, 2.0, -8.5), Vector3(4.6, 4.0, 0.38), Color.WHITE, true, MAT_WALL)
	_add_box("Facade above doorway", Vector3(0, 3.12, -8.5), Vector3(1.8, 1.76, 0.38), Color.WHITE, true, MAT_WALL)

	# Simple pitched roof silhouette and front eaves.
	_add_visual_box("Roof left", Vector3(-2.65, 4.15, -8.5), Vector3(5.9, 0.28, 0.68),
			Color.WHITE, Vector3(0, 0, -0.31), false, MAT_ROOF)
	_add_visual_box("Roof right", Vector3(2.65, 4.15, -8.5), Vector3(5.9, 0.28, 0.68),
			Color.WHITE, Vector3(0, 0, 0.31), false, MAT_ROOF)
	_add_visual_box("Front eaves", Vector3(0, 3.92, -8.08), Vector3(11.3, 0.22, 0.88), Color.WHITE,
			Vector3.ZERO, false, MAT_TIMBER)

	# Door frame, an ajar leaf on the left, and two dark front windows.
	_add_visual_box("Door jamb left", Vector3(-1.0, 1.1, -8.19), Vector3(0.12, 2.2, 0.12), Color.WHITE,
			Vector3.ZERO, false, MAT_TIMBER)
	_add_visual_box("Door jamb right", Vector3(1.0, 1.1, -8.19), Vector3(0.12, 2.2, 0.12), Color.WHITE,
			Vector3.ZERO, false, MAT_TIMBER)
	_add_visual_box("Door lintel", Vector3(0, 2.22, -8.19), Vector3(2.12, 0.12, 0.12), Color.WHITE,
			Vector3.ZERO, false, MAT_TIMBER)
	_add_visual_box("Dark entry", Vector3(0, 1.08, -9.14), Vector3(1.7, 2.05, 0.04), Color(0.012, 0.012, 0.016))
	_add_visual_box("Open front door", Vector3(-0.91, 1.08, -8.88), Vector3(0.1, 2.08, 1.5), Color.WHITE,
			Vector3.ZERO, false, MAT_TIMBER)
	_add_visual_box("Left window", Vector3(-2.65, 2.15, -8.27), Vector3(1.45, 1.15, 0.045), Color(0.025, 0.035, 0.05))
	_add_visual_box("Right window", Vector3(2.65, 2.15, -8.27), Vector3(1.45, 1.15, 0.045), Color(0.025, 0.035, 0.05))
	_add_visual_box("Left window divider", Vector3(-2.65, 2.15, -8.22), Vector3(0.045, 1.15, 0.04), Color.WHITE,
			Vector3.ZERO, false, MAT_TIMBER)
	_add_visual_box("Right window divider", Vector3(2.65, 2.15, -8.22), Vector3(0.045, 1.15, 0.04), Color.WHITE,
			Vector3.ZERO, false, MAT_TIMBER)

	_add_box("Porch post left", Vector3(-1.55, 1.45, -7.65), Vector3(0.16, 2.9, 0.16), Color.WHITE, true, MAT_TIMBER)
	_add_box("Porch post right", Vector3(1.55, 1.45, -7.65), Vector3(0.16, 2.9, 0.16), Color.WHITE, true, MAT_TIMBER)
	_add_visual_box("Porch lamp", Vector3(1.42, 2.72, -8.16), Vector3(0.22, 0.3, 0.18), Color(0.8, 0.45, 0.2), Vector3.ZERO, true)
	var lamp := OmniLight3D.new()
	lamp.name = "PorchLight"
	lamp.position = Vector3(1.4, 2.65, -7.75)
	lamp.light_color = Color(1.0, 0.62, 0.32)
	lamp.light_energy = 1.6
	lamp.omni_range = 6.0
	lamp.shadow_enabled = true
	lamp.add_to_group("graphics_quality_light")
	add_child(lamp)

func _build_fences() -> void:
	# Continuous collision rails keep the player in the yard lane; spaced posts
	# retain the look of a basic wooden picket fence.
	var post_transforms: Array = []
	var rail_transforms: Array = []
	for side in [-1.0, 1.0]:
		var x: float = float(side) * 3.05
		_add_collision_barrier("Fence boundary", Vector3(x, 0.82, 1.0), Vector3(0.16, 1.64, 19.0))
		for post_index in 20:
			var z := -8.0 + float(post_index) * 0.95
			post_transforms.append(Transform3D(Basis.from_scale(Vector3(0.14, 1.56, 0.14)), Vector3(x, 0.78, z)))
		for rail_y in [0.3, 1.05, 1.46]:
			rail_transforms.append(Transform3D(Basis.from_scale(Vector3(0.12, 0.12, 19.0)), Vector3(x, rail_y, 1.0)))
	# Close the far edge of the yard so the player cannot walk around the ends
	# of the side fences and bypass the house entrance.
	_add_collision_barrier("Back fence boundary", Vector3(0, 0.82, 10.5), Vector3(6.1, 1.64, 0.16))
	for post_index in 7:
		var x := -3.0 + float(post_index) * 1.0
		post_transforms.append(Transform3D(Basis.from_scale(Vector3(0.14, 1.56, 0.14)), Vector3(x, 0.78, 10.5)))
	for rail_y in [0.3, 1.05, 1.46]:
		rail_transforms.append(Transform3D(Basis.from_scale(Vector3(6.1, 0.12, 0.12)), Vector3(0, rail_y, 10.5)))
	var post_mesh := BoxMesh.new()
	post_mesh.size = Vector3.ONE
	var rail_mesh := BoxMesh.new()
	rail_mesh.size = Vector3.ONE
	_add_multimesh("FencePosts", post_mesh, _material(Color(0.12, 0.09, 0.065)), post_transforms)
	_add_multimesh("FenceRails", rail_mesh, _material(Color(0.14, 0.105, 0.075)), rail_transforms)

func _build_doorway_trigger() -> void:
	var doorway := Area3D.new()
	doorway.name = "FrontDoorway"
	doorway.position = Vector3(0, 1.1, -8.45)
	var shape := BoxShape3D.new()
	shape.size = Vector3(1.9, 2.3, 1.4)
	var collision := CollisionShape3D.new()
	collision.shape = shape
	doorway.add_child(collision)
	doorway.body_entered.connect(_on_doorway_body_entered)
	add_child(doorway)

func _on_doorway_body_entered(body: Node3D) -> void:
	if transition_started or body.name != "Player":
		return
	transition_started = true
	SceneTransition.change_scene(INTERIOR_SCENE)

func _show_arrival_guidance() -> void:
	await get_tree().create_timer(0.8).timeout
	if is_inside_tree() and not preload("res://scripts/menu/intro_cinematic.gd").recap_pending:
		get_tree().call_group("player_voice", "narrate_thought", THOUGHT_RETURN_HOME,
			"Nunca pensé que fuera a volver a esta casa.")

func _add_box(box_name: String, pos: Vector3, size: Vector3, color: Color,
		collision_enabled := true, surface_material: Material = null) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = box_name
	body.position = pos
	var instance := MeshInstance3D.new()
	instance.mesh = UVMeshFactory.make_box(size)
	instance.material_override = surface_material if surface_material != null else _material(color)
	if box_name == "Yard" or box_name == "Front walk" or box_name.begins_with("Walk stone"):
		instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	body.add_child(instance)
	if collision_enabled:
		var collision := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		collision.shape = shape
		body.add_child(collision)
	add_child(body)
	return body

func _add_collision_barrier(barrier_name: String, pos: Vector3, size: Vector3) -> void:
	var barrier := StaticBody3D.new()
	barrier.name = barrier_name
	barrier.position = pos
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	barrier.add_child(collision)
	add_child(barrier)

func _add_visual_box(box_name: String, pos: Vector3, size: Vector3, color: Color,
		angles := Vector3.ZERO, emissive := false, surface_material: Material = null) -> void:
	var instance := MeshInstance3D.new()
	instance.name = box_name
	instance.position = pos
	instance.rotation = angles
	instance.mesh = UVMeshFactory.make_box(size)
	instance.material_override = surface_material if surface_material != null else _material(color, emissive)
	if box_name == "Dark entry" or box_name.to_lower().contains("window"):
		instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(instance)

func _material(color: Color, emissive := false) -> StandardMaterial3D:
	var key := "%s:%s" % [color.to_html(true), str(emissive)]
	if _materials.has(key):
		return _materials[key] as StandardMaterial3D
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.94
	if emissive:
		material.emission_enabled = true
		material.emission = color
		material.emission_energy_multiplier = 2.0
	_materials[key] = material
	return material
