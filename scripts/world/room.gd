class_name Room
extends Node3D
## Retro room shell built from native box primitives in _ready(): floor,
## ceiling, four walls, a doorway in the north wall opening onto the exit
## corridor, and a window opening in the east wall. Dimensions are exported
## so the shell can be reused at other sizes.

@export_group("Interior")
@export var width: float = 8.0        # interior extent along x
@export var depth: float = 6.0        # interior extent along z
@export var height: float = 3.0       # interior height

@export_group("Structure")
@export var wall_thickness: float = 0.25

@export_group("Doorway (north wall)")
@export var doorway_left: float = 2.0   # opening starts here (x)
@export var doorway_right: float = 3.0  # opening ends here (x)
@export var doorway_height: float = 2.1
@export var corridor_length: float = 3.0

@export_group("Window (east wall)")
@export var window_center_z: float = 0.0
@export var window_half_width: float = 0.6
@export var window_bottom: float = 1.0
@export var window_top: float = 2.2

@export_group("Palette")
@export var floor_color := Color(0.2, 0.17, 0.14)
@export var wall_color := Color(0.3, 0.28, 0.25)
@export var ceiling_color := Color(0.24, 0.23, 0.21)

func _ready() -> void:
	_build_shell()

func _build_shell() -> void:
	var hw := width * 0.5
	var hd := depth * 0.5
	var t := wall_thickness
	var half_h := height * 0.5
	var doorway_w := doorway_right - doorway_left
	var door_cx := (doorway_left + doorway_right) * 0.5
	var north_z := -(hd + t * 0.5)
	var south_z := hd + t * 0.5
	var west_x := -(hw + t * 0.5)
	var east_x := hw + t * 0.5
	var corridor_cz := -(hd + t + corridor_length * 0.5)
	var corridor_end_z := -(hd + t + corridor_length) - t * 0.5

	# Slabs extend under the walls so there are no gaps at the edges.
	_add_box("Floor", Vector3(0, -0.1, 0),
			Vector3(width + 2.0 * t, 0.2, depth + 2.0 * t), floor_color)
	_add_box("Ceiling", Vector3(0, height + 0.1, 0),
			Vector3(width + 2.0 * t, 0.2, depth + 2.0 * t), ceiling_color)

	# North wall, split around the doorway.
	_add_box("WallNorthLeft", Vector3((doorway_left - hw) * 0.5, half_h, north_z),
			Vector3(doorway_left + hw, height, t), wall_color)
	_add_box("WallNorthRight", Vector3((doorway_right + hw) * 0.5, half_h, north_z),
			Vector3(hw - doorway_right, height, t), wall_color)
	_add_box("WallNorthHeader", Vector3(door_cx, doorway_height + (height - doorway_height) * 0.5, north_z),
			Vector3(doorway_w, height - doorway_height, t), wall_color)

	# South and west walls.
	_add_box("WallSouth", Vector3(0, half_h, south_z), Vector3(width, height, t), wall_color)
	_add_box("WallWest", Vector3(west_x, half_h, 0), Vector3(t, height, depth), wall_color)

	# East wall, split around the window opening.
	var win_near := window_center_z + window_half_width
	var win_far := window_center_z - window_half_width
	var win_size := win_near - win_far
	_add_box("WallEastNorth", Vector3(east_x, half_h, (win_far - hd) * 0.5),
			Vector3(t, height, hd + win_far), wall_color)
	_add_box("WallEastSouth", Vector3(east_x, half_h, (win_near + hd) * 0.5),
			Vector3(t, height, hd - win_near), wall_color)
	_add_box("WallEastBelowWindow", Vector3(east_x, window_bottom * 0.5, window_center_z),
			Vector3(t, window_bottom, win_size), wall_color)
	_add_box("WallEastAboveWindow", Vector3(east_x, window_top + (height - window_top) * 0.5, window_center_z),
			Vector3(t, height - window_top, win_size), wall_color)

	# Exit corridor beyond the doorway (north).
	_add_box("CorridorFloor", Vector3(door_cx, -0.1, corridor_cz),
			Vector3(doorway_w, 0.2, corridor_length), floor_color)
	_add_box("CorridorCeiling", Vector3(door_cx, height + 0.1, corridor_cz),
			Vector3(doorway_w, 0.2, corridor_length), ceiling_color)
	_add_box("CorridorWallWest", Vector3(doorway_left - t * 0.5, half_h, corridor_cz),
			Vector3(t, height, corridor_length), wall_color)
	_add_box("CorridorWallEast", Vector3(doorway_right + t * 0.5, half_h, corridor_cz),
			Vector3(t, height, corridor_length), wall_color)
	_add_box("CorridorEndWall", Vector3(door_cx, half_h, corridor_end_z),
			Vector3(doorway_w + 2.0 * t, height, t), wall_color)

func _add_box(box_name: String, pos: Vector3, size: Vector3, color: Color) -> void:
	var body := StaticBody3D.new()
	body.name = box_name
	body.position = pos
	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_instance.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 1.0
	mesh_instance.material_override = material
	body.add_child(mesh_instance)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	body.add_child(collision)
	add_child(body)
