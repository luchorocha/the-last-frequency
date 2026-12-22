@tool
class_name Room
extends Node3D
## Room shell built from native box primitives in _ready(): floor, ceiling,
## the facade, hall doorway and two window openings. Meshes use metre-scaled UVs and the
## shared material library; collision stays simple box shapes.
##
## Marked @tool so the shell also exists while editing. The children it adds
## have no owner, so saving the scene never writes them into the file.

const MAT_FLOOR := preload("res://materials/floor_wood.tres")
const MAT_WALL := preload("res://materials/plaster_wall.tres")
const MAT_CEILING := preload("res://materials/ceiling_boards.tres")
const MAT_TRIM := preload("res://materials/furniture_wood.tres")

var _shell_visuals: Array[MeshInstance3D] = []
var _trim_visuals: Array[MeshInstance3D] = []

const Layout = preload("res://scripts/world/house_layout.gd")
const width := Layout.ENTRY.size.x
const depth := Layout.ENTRY.size.y
const height := Layout.HEIGHT
const wall_thickness := .25
const doorway_left := Layout.DOOR - .5
const doorway_right := Layout.DOOR + .5
const doorway_height := 2.1

@export_group("Window (east wall)")
@export var window_center_z: float = 0.0
@export var window_half_width: float = 0.6
@export var window_bottom: float = 1.0
@export var window_top: float = 2.2

func _ready() -> void:
	if Engine.is_editor_hint() and has_node("Floor"):
		return  # A tool script can re-run _ready; the shell is already there.
	_build_shell()
	_add_trim()
	StaticMeshBatcher.batch_meshes(self, _shell_visuals, "BatchedRoomShell")
	StaticMeshBatcher.batch_meshes(self, _trim_visuals, "BatchedRoomTrim")

func _build_shell() -> void:
	var hw := width * 0.5
	var hd := depth * 0.5
	var t := wall_thickness
	var half_h := height * 0.5
	var doorway_w := doorway_right - doorway_left
	var door_cx := (doorway_left + doorway_right) * 0.5
	var north_z := -(hd + t * 0.5)
	var south_z := hd + t * 0.5
	var east_x := hw + t * 0.5
	# Slabs extend under the walls so there are no gaps at the edges.
	_add_box("Floor", Vector3(0, -0.1, 0),
			Vector3(width + 2.0 * t, 0.2, depth + 2.0 * t), MAT_FLOOR)
	_add_box("Ceiling", Vector3(0, height + 0.1, 0),
			Vector3(width + 2.0 * t, 0.2, depth + 2.0 * t), MAT_CEILING)

	# North wall, split around the doorway.
	_add_box("WallNorthLeft", Vector3((doorway_left - hw - t) * 0.5, half_h, north_z),
			Vector3(doorway_left + hw + t, height, t), MAT_WALL)
	_add_box("WallNorthRight", Vector3((doorway_right + hw + t) * 0.5, half_h, north_z),
			Vector3(hw + t - doorway_right, height, t), MAT_WALL)
	_add_box("WallNorthHeader", Vector3(door_cx, doorway_height + (height - doorway_height) * 0.5, north_z),
			Vector3(doorway_w, height - doorway_height, t), MAT_WALL)

	# The entry room wall is also the facade. Leave openings for the real
	# front window (x = -1) and the hinged door above the shared floor.
	_add_box("FacadeLeft", Vector3((-hw-t-1.6)/2, half_h, south_z),
			Vector3(hw+t-1.6, height, t), MAT_WALL)
	_add_box("FacadeBelowWindow", Vector3(-1,.5,south_z), Vector3(1.2,1,t), MAT_WALL)
	_add_box("FacadeAboveWindow", Vector3(-1,(height+2.2)/2,south_z), Vector3(1.2,height-2.2,t), MAT_WALL)
	_add_box("FacadeMiddle", Vector3((doorway_left-.4)/2,half_h,south_z),
			Vector3(doorway_left+.4,height,t), MAT_WALL)
	_add_box("FacadeRight", Vector3((doorway_right+hw+t)/2,half_h,south_z),
			Vector3(hw+t-doorway_right,height,t), MAT_WALL)
	_add_box("FacadeHeader", Vector3(door_cx,(height+doorway_height)/2,south_z),
			Vector3(doorway_w,height-doorway_height,t), MAT_WALL)
	# The house builder supplies the shared west wall and workshop opening.

	# East wall, split around the window opening.
	var win_near := window_center_z + window_half_width
	var win_far := window_center_z - window_half_width
	var win_size := win_near - win_far
	_add_box("WallEastNorth", Vector3(east_x, half_h, (win_far - hd) * 0.5),
			Vector3(t, height, hd + win_far), MAT_WALL)
	_add_box("WallEastSouth", Vector3(east_x, half_h, (win_near + hd) * 0.5),
			Vector3(t, height, hd - win_near), MAT_WALL)
	_add_box("WallEastBelowWindow", Vector3(east_x, window_bottom * 0.5, window_center_z),
			Vector3(t, window_bottom, win_size), MAT_WALL)
	_add_box("WallEastAboveWindow", Vector3(east_x, window_top + (height - window_top) * 0.5, window_center_z),
			Vector3(t, height - window_top, win_size), MAT_WALL)

func _add_trim() -> void:
	var hw := width * 0.5
	var hd := depth * 0.5
	var base_h := 0.12
	var base_t := 0.025
	var door_cx := (doorway_left + doorway_right) * 0.5
	# Skirting boards on the inside faces (no collision; purely visual).
	_add_visual_box("SkirtingSouth", Vector3((doorway_left-hw)/2, base_h/2, hd-base_t/2),
			Vector3(hw+doorway_left, base_h, base_t), MAT_TRIM)
	_add_visual_box("SkirtingSouthRight", Vector3((doorway_right+hw)/2, base_h/2, hd-base_t/2),
			Vector3(hw-doorway_right, base_h, base_t), MAT_TRIM)
	_add_visual_box("SkirtingEast", Vector3(hw - base_t * 0.5, base_h * 0.5, 0),
			Vector3(base_t, base_h, depth), MAT_TRIM)
	_add_visual_box("SkirtingNorthLeft",
			Vector3((-hw + doorway_left) * 0.5, base_h * 0.5, -hd + base_t * 0.5),
			Vector3(doorway_left + hw, base_h, base_t), MAT_TRIM)
	_add_visual_box("SkirtingNorthRight",
			Vector3((doorway_right + hw) * 0.5, base_h * 0.5, -hd + base_t * 0.5),
			Vector3(hw - doorway_right, base_h, base_t), MAT_TRIM)
	# Simple door casing around the north doorway.
	var casing := 0.07
	_add_visual_box("DoorCasingLeft",
			Vector3(doorway_left - casing * 0.5, doorway_height * 0.5, -hd + 0.03),
			Vector3(casing, doorway_height, 0.06), MAT_TRIM)
	_add_visual_box("DoorCasingRight",
			Vector3(doorway_right + casing * 0.5, doorway_height * 0.5, -hd + 0.03),
			Vector3(casing, doorway_height, 0.06), MAT_TRIM)
	_add_visual_box("DoorCasingTop",
			Vector3(door_cx, doorway_height + casing * 0.5, -hd + 0.03),
			Vector3(doorway_right - doorway_left + casing * 2.0, casing, 0.06), MAT_TRIM)

	for z in [hd-.03, hd+wall_thickness+.03]:
		for side in [-1,1]:
			_add_visual_box("EntranceJamb",Vector3(door_cx+side*.55,1.05,z),Vector3(.1,2.1,.07),MAT_TRIM)
		_add_visual_box("EntranceHeader",Vector3(door_cx,2.16,z),Vector3(1.2,.12,.07),MAT_TRIM)

	# A chair rail and a shallow cornice break up the large plaster fields and
	# catch the lamp/moonlight without adding collision.
	var rail_y := 0.95
	var rail_h := 0.045
	var rail_d := 0.035
	var crown_y := height - 0.14
	var crown_h := 0.06
	var crown_d := 0.05
	_add_visual_box("ChairRailSouth", Vector3((doorway_left-hw)/2, rail_y, hd-rail_d/2),
			Vector3(hw+doorway_left, rail_h, rail_d), MAT_TRIM)
	_add_visual_box("ChairRailSouthRight", Vector3((doorway_right+hw)/2, rail_y, hd-rail_d/2),
			Vector3(hw-doorway_right, rail_h, rail_d), MAT_TRIM)
	for span: Vector2 in [Vector2(-hd, Layout.WORKSHOP_ENTRY_Z - .5), Vector2(Layout.WORKSHOP_ENTRY_Z + .5, hd)]:
		var z := (span.x + span.y) / 2
		_add_visual_box("ChairRailWest", Vector3(-hw + rail_d/2, rail_y, z),
				Vector3(rail_d, rail_h, span.y - span.x), MAT_TRIM)
	_add_visual_box("ChairRailEast", Vector3(hw - rail_d * 0.5, rail_y, 0),
			Vector3(rail_d, rail_h, depth), MAT_TRIM)
	_add_visual_box("ChairRailNorthLeft",
			Vector3((-hw + doorway_left) * 0.5, rail_y, -hd + rail_d * 0.5),
			Vector3(doorway_left + hw, rail_h, rail_d), MAT_TRIM)
	_add_visual_box("ChairRailNorthRight",
			Vector3((doorway_right + hw) * 0.5, rail_y, -hd + rail_d * 0.5),
			Vector3(hw - doorway_right, rail_h, rail_d), MAT_TRIM)
	_add_visual_box("CorniceSouth", Vector3(0, crown_y, hd - crown_d * 0.5),
			Vector3(width, crown_h, crown_d), MAT_TRIM)
	_add_visual_box("CorniceWest", Vector3(-hw + crown_d * 0.5, crown_y, 0),
			Vector3(crown_d, crown_h, depth), MAT_TRIM)
	_add_visual_box("CorniceEast", Vector3(hw - crown_d * 0.5, crown_y, 0),
			Vector3(crown_d, crown_h, depth), MAT_TRIM)
	_add_visual_box("CorniceNorth", Vector3(0, crown_y, -hd + crown_d * 0.5),
			Vector3(width, crown_h, crown_d), MAT_TRIM)
func _add_box(box_name: String, pos: Vector3, size: Vector3, material: Material) -> void:
	var body := StaticBody3D.new()
	body.name = box_name
	body.position = pos
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.mesh = UVMeshFactory.make_box(size)
	mesh_instance.material_override = material
	body.add_child(mesh_instance)
	if box_name != "Floor":
		_shell_visuals.append(mesh_instance)
	if box_name in ["WallNorthLeft", "WallNorthRight", "FacadeLeft", "FacadeMiddle", "FacadeRight"]:
		var occluder := OccluderInstance3D.new()
		var box_occluder := BoxOccluder3D.new()
		box_occluder.size = size
		occluder.occluder = box_occluder
		body.add_child(occluder)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	body.add_child(collision)
	add_child(body)

func _add_visual_box(box_name: String, pos: Vector3, size: Vector3, material: Material) -> void:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = box_name
	mesh_instance.position = pos
	mesh_instance.mesh = UVMeshFactory.make_box(size)
	mesh_instance.material_override = material
	mesh_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mesh_instance)
	if box_name != "SkirtingSouth":
		_trim_visuals.append(mesh_instance)
