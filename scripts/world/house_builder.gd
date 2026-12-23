extends RefCounted
## One-shot construction. Only the handles below survive assembly.
## Keep the original node paths by adding geometry directly to ChapterOne.

const Layout = preload("res://scripts/world/house_layout.gd")
const InteractableScript = preload("res://scripts/world/chapter_prop.gd")
const MAT_FLOOR := preload("res://materials/floor_wood.tres")
const MAT_WALL := preload("res://materials/plaster_wall.tres")
const MAT_CEILING := preload("res://materials/ceiling_boards.tres")
const MAT_WOOD := preload("res://materials/furniture_wood.tres")
const MAT_OUTDOOR_WOOD := preload("res://materials/outdoor_timber.tres")
const MAT_METAL := preload("res://materials/painted_metal.tres")
const MAT_BRASS := preload("res://materials/brass.tres")
const MAT_PAPER := preload("res://materials/paper.tres")
const MAT_STONE := preload("res://materials/stone.tres")
const WINDOW := preload("res://scenes/environment/window.tscn")
const HIDDEN_RADIO_SCENE = preload("res://scenes/interactables/radio.tscn")
const FAMILY_PHOTO := preload("res://assets/photos/family_portrait.png")
const BRIAN_PHOTO := preload("res://assets/photos/brian_river.png")
const MOISTURE := preload("res://assets/textures/wear_moisture.png")
const CHIPS := preload("res://assets/textures/wear_chips.png")
const SCRATCHES := preload("res://assets/textures/wear_scratches.png")

class Handles:
	var windows: Array[StaticBody3D] = []
	var power_lights: Array[OmniLight3D] = []
	var bulb_materials := {}
	var hidden_panel_body: StaticBody3D
	var family_photographs_body: StaticBody3D
	var family_photographs_collision: CollisionShape3D
	var hidden_button_body: StaticBody3D
	var hidden_button_collision: CollisionShape3D
	var flashlight_body: StaticBody3D
	var spare_fuse_body: StaticBody3D
	var hidden_radio: Radio
	var fuse_box: StaticBody3D
	var installed_fuse: Node3D
	var switch_handle: MeshInstance3D

var house := Handles.new()
var chapter: Node3D
static var _cylinder_cache: Dictionary = {}
static var _sphere_cache: Dictionary = {}
static var _box_mesh_cache: Dictionary = {}
var generated_materials: Dictionary = {}
var _wear_materials: Dictionary[Texture2D, StandardMaterial3D] = {}

func _wear(parent: Node3D, mask: Texture2D, pos: Vector3, size: Vector2, yaw := 0.0) -> void:
	if not Engine.is_editor_hint() and not chapter.get_node("/root/Graphics").profile.surface_wear:
		return
	if not _wear_materials.has(mask):
		var material := StandardMaterial3D.new()
		material.albedo_texture = mask
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		material.roughness = .64 if mask == MOISTURE else .91
		_wear_materials[mask] = material
	var patch := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = size
	patch.mesh = quad
	patch.material_override = _wear_materials[mask]
	patch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	patch.position = pos
	patch.rotation.y = yaw
	parent.add_child(patch)

func build(parent: Node3D) -> Handles:
	chapter = parent
	_build_wings()
	if not Engine.is_editor_hint():
		# Batching frees the original meshes, which would strip the saved props
		# from the scene file when the editor saves. Keep every mesh selectable.
		# Finish static geometry before adding any removable or moving props.
		# Partition static geometry by room zone so occlusion and frustum culling
		# can skip unseen rooms in both the main and shadow passes.
		var zone_meshes: Dictionary = {}
		for mesh in chapter.find_children("*", "MeshInstance3D", true, false):
			if not mesh.is_queued_for_deletion() and not mesh.is_in_group("no_batch"):
				var zone := _mesh_zone((mesh as MeshInstance3D).global_position)
				if not zone_meshes.has(zone):
					var bucket: Array[MeshInstance3D] = []
					zone_meshes[zone] = bucket
				(zone_meshes[zone] as Array[MeshInstance3D]).append(mesh as MeshInstance3D)
		for zone: String in zone_meshes:
			StaticMeshBatcher.batch_meshes(chapter, zone_meshes[zone] as Array[MeshInstance3D], "Batched" + zone)
	_build_props()
	return house

func _mesh_zone(p: Vector3) -> String:
	if p.x < -3.15:
		return "Workshop"
	if p.x > 3.15:
		return "Service"
	if p.z < -7.5:
		return "Study"
	if p.x < 1.25:
		return "Kitchen"
	return "Hall"

func _build_props() -> void:
	var entry_desk := chapter.get_node("../Desk") as StaticBody3D
	var clock := _add_prop("Clock", Vector3(-2.69, 2.05, entry_desk.position.z), "Examinar el reloj", "El reloj está detenido. La casa parece llevar mucho tiempo sin electricidad.", "hall_explored")
	clock.rotation.y = PI
	house.family_photographs_body = _add_prop("Family photographs", Vector3(2.88, 1.55, -5.15), "Examinar la foto familiar", "", "photographs_examined")
	_add_prop("Brian photograph", Vector3(2.88, 1.55, -3.65), "Examinar la foto del río", "", "brian_photo")
	house.hidden_button_body = _add_prop("Hidden button", Vector3(2.92, 1.55, -5.15), "Presionar el botón", "", "hidden_button")
	_add_prop("Autodialer", Vector3(-4.47,1.46,-4.82), "Revisar el avisador", "", "dialer")
	_add_prop("Warranty folder", Vector3(-3.86,.941,-4.7), "Abrir la carpeta de garantías", "", "folder")
	house.flashlight_body = _add_prop("Workshop flashlight", Layout.CABINET + Vector3(.10, 1.431, 0),
			"Tomar la linterna", "", "flashlight_found")
	house.spare_fuse_body = _add_prop("Spare fuse", Layout.CABINET + Vector3(.042, .61, -.37), "Tomar el fusible", "", "fuse_found")
	house.fuse_box = _add_prop("Fuse box", Vector3(-2.57, 1.5, -7.1), "Revisar la caja de fusibles", "", "fuse_box")
	_add_prop("Research notebook", Layout.DESK + Vector3(-.2,.835,.35), "Leer el cuaderno", "", "research_note_read")
	house.hidden_radio = HIDDEN_RADIO_SCENE.instantiate() as Radio
	house.hidden_radio.name="HiddenShortwaveRadio"
	house.hidden_radio.position=Layout.DESK + Vector3(.65,.83,-.4)
	chapter.add_child(house.hidden_radio)
	house.hidden_panel_body = _add_prop("Hidden panel", Vector3(3.075, 1.05, -6.5), "Examinar el panel", "", "hidden_access_revealed")
	var note := _add_prop("Passage note", Vector3(3.57, 1.5, -7.18), "Leer la etiqueta", "", "passage_note")
	note.rotation.x = PI / 2
	_add_prop("Basement stair", Vector3(7.1, -0.74, -6.5), "Bajar los últimos escalones", "", "demo_exit")
	_add_prop("Keys", Vector3(2.95, 1.28, 1.25), "Examinar los llaveros", "Las llaves de los dos. Papá nunca salía sin las suyas.", "keys")
	_add_prop("Dinner", Layout.TABLE + Vector3.UP*.865, "Examinar la mesa", "Dos platos. El café está frío. Ni siquiera levantaron la mesa.", "dinner")
	_add_prop("KitchenNotebook", Layout.TABLE + Vector3(.02,.834,-.03), "Leer la lista", "", "kitchen_note")
	house.installed_fuse = Node3D.new()
	house.installed_fuse.visible = false
	house.fuse_box.add_child(house.installed_fuse)
	_build_fuse(house.installed_fuse)

func _wall(n: String, x: float, z: float, w: float, d: float, bottom := 0.0) -> void:
	_box(n, Vector3(x,(Layout.HEIGHT+bottom)/2,z), Vector3(w,Layout.HEIGHT-bottom,d),MAT_WALL)
	if bottom == 0:
		_wall_trim(n, Vector3(x, 0, z), Vector3(w, 0, d))

func _wall_trim(n: String, position: Vector3, footprint: Vector3) -> void:
	for trim in [Vector2(.06,.12),Vector2(2.69,.07)]:
		_add_box_visual(chapter, n + "Trim", position + Vector3.UP * trim.x,
				footprint + Vector3(.04, trim.y, .04), MAT_WOOD)

## The window scene faces out along local +X. Split masonry, collision and
## occluders together so the view stays open even with occlusion culling.
func _window_wall(label: String, center: Vector3, outward: Vector3, start: float, end: float,
		transom_height := 0.0) -> void:
	var window := WINDOW.instantiate() as StaticBody3D
	window.name = label + "Window"
	window.position = center
	window.rotation.y = atan2(-outward.z, outward.x)
	window.set("batch_static_children", false)
	if transom_height > 0:
		_fit_transom(window, transom_height)
	var opening := (window.get_node("CollisionShape3D").shape as BoxShape3D).size
	var axis := Vector3(absf(outward.z), 0, absf(outward.x))
	var depth := outward.abs() * .25
	var origin := outward * center.dot(outward)
	var along := center.dot(axis)
	var left := along - opening.z / 2
	var right := along + opening.z / 2
	var bottom := center.y - opening.y / 2
	var top := center.y + opening.y / 2
	var mid := Vector3.UP * Layout.HEIGHT / 2
	_box(label + " left", origin + axis * (start + left) / 2 + mid,
			axis * (left - start) + depth + Vector3.UP * Layout.HEIGHT, MAT_WALL)
	_box(label + " right", origin + axis * (right + end) / 2 + mid,
			axis * (end - right) + depth + Vector3.UP * Layout.HEIGHT, MAT_WALL)
	_box(label + " below", origin + axis * along + Vector3.UP * bottom / 2,
			axis * opening.z + depth + Vector3.UP * bottom, MAT_WALL)
	_box(label + " above", origin + axis * along + Vector3.UP * (top + Layout.HEIGHT) / 2,
			axis * opening.z + depth + Vector3.UP * (Layout.HEIGHT - top), MAT_WALL)
	_wall_trim(label, origin + axis * (start + end) / 2, axis * (end - start) + depth)
	var sill := center - Vector3.UP * opening.y * .5 - outward * .128
	var yaw := atan2(-outward.x, -outward.z)
	_wear(chapter, MOISTURE, sill - Vector3.UP * .31, Vector2(opening.z, .62), yaw)
	_wear(chapter, CHIPS, sill - outward * .002 - Vector3.UP * .16, Vector2(opening.z, .28), yaw)
	chapter.add_child(window)
	house.windows.append(window)

## Shorten only the vertical pieces. Scaling a physics body would distort
## both the frame profiles and the collision used by the interaction ray.
func _fit_transom(window: StaticBody3D, height: float) -> void:
	var collision := window.get_node("CollisionShape3D") as CollisionShape3D
	var shape := collision.shape.duplicate() as BoxShape3D
	var cut := shape.size.y - height
	shape.size.y = height
	collision.shape = shape
	for part in ["FrameSideA", "FrameSideB", "CasingLeft", "CasingRight", "Glass", "MullionV"]:
		var piece := window.get_node(part) as MeshInstance3D
		var box := piece.mesh.duplicate() as BoxMesh
		box.size.y -= cut
		piece.mesh = box
	for part in ["FrameTop", "CasingTop", "FrameBottom", "CasingBottom", "Sill"]:
		var piece := window.get_node(part) as MeshInstance3D
		piece.position.y -= signf(piece.position.y) * cut / 2
	window.get_node("MullionLeft").free()
	window.get_node("MullionRight").free()
	var drops := window.get_node("Raindrops") as MeshInstance3D
	var pane := drops.mesh.duplicate() as QuadMesh
	pane.size.y -= cut
	drops.mesh = pane

func _slab(n: String, area: Rect2) -> void:
	var center := area.get_center()
	var size := Vector3(area.size.x,.2,area.size.y)
	_box(n+" floor",Vector3(center.x,-.1,center.y),size,MAT_FLOOR)
	_box(n+" ceiling",Vector3(center.x,Layout.HEIGHT+.1,center.y),size,MAT_CEILING)

func _doorway(label: String, center: Vector3, axis: Vector3, start: float, end: float, thickness := .15) -> void:
	var normal := Vector3(axis.z,0,axis.x)
	var span := center.dot(axis)
	for signum in [-1,1]:
		var edge := start if signum < 0 else end
		var length := absf(edge-span)-.5
		var pos: Vector3 = center + axis*signum*(.5+length/2)
		var size := axis*length+normal*thickness
		if length > .001:
			_wall(label+str(signum),pos.x,pos.z,size.x,size.z)
		for face in [-1,1]:
			var jamb: Vector3 = center + axis*signum*.535 + normal*face*(thickness/2 + .015)
			_add_box_visual(chapter,label+"Casing",jamb+Vector3.UP*1.05,axis*.07+normal*.045+Vector3.UP*2.1,MAT_WOOD)
		var lintel: Vector3 = center + normal*signum*(thickness/2 + .015) + Vector3.UP*2.14
		_add_box_visual(chapter,label+"Lintel",lintel,axis*1.14+normal*.045+Vector3.UP*.08,MAT_WOOD)
	var header := axis + normal*thickness
	_wall(label+" header",center.x,center.z,header.x,header.z,2.1)

func _build_workshop() -> void:
	var area := Layout.WORKSHOP
	var center := area.get_center()
	_slab("Workshop", area)
	_window_wall("Workshop", Vector3(area.position.x - .125, 1.6, -3.55), Vector3.LEFT,
			area.position.y - .25, area.end.y + .25)
	_wall("Workshop north", center.x, area.position.y - .125, area.size.x, .25)
	_wall("Workshop south", center.x, area.end.y + .125, area.size.x, .25)
	_doorway("Entry west", Vector3(area.end.x + .125, 0, Layout.WORKSHOP_ENTRY_Z),
			Vector3.BACK, Layout.ENTRY.position.y, Layout.ENTRY.end.y, .25)
	# Only the stretch past the workshop opens onto the west side of the yard.
	var kitchen_jamb := Layout.WORKSHOP_KITCHEN_Z - .5
	_window_wall("Kitchen", Vector3(area.end.x + .125, 1.6, -6.05), Vector3.LEFT,
			Layout.KITCHEN.position.y, kitchen_jamb)
	_doorway("Kitchen west", Vector3(area.end.x + .125, 0, Layout.WORKSHOP_KITCHEN_Z),
			Vector3.BACK, kitchen_jamb, Layout.KITCHEN.end.y, .25)
	_add_practical_light(Vector3(center.x, 2.55, center.y), "other", 3.9)

func _build_upper_floor() -> void:
	# Build the study shell in floor-local coordinates, including window,
	# trim and occluders, then move the whole set before static batching.
	var first := chapter.get_child_count()
	var room := Layout.STUDY
	var local := Rect2(room.position - Vector2(0, Layout.UPPER.z), room.size)
	_slab("Study", local)
	_wall("Study west", -2.175, local.get_center().y, .25, 4.5)
	_window_wall("Study", Vector3(Layout.DESK.x, 1.6, local.position.y - .125),
			Vector3.FORWARD, local.position.x - .25, local.end.x + .25)
	_wall("Study east", 3.075, local.get_center().y, .25, 4.5)
	_wall("Study south", -.35, local.end.y + .125, 3.4, .25)
	for i in range(first, chapter.get_child_count()):
		var part := chapter.get_child(i) as Node3D
		part.position += Layout.UPPER

	_box("Upper landing", Vector3(2.15,-.1,-8.4), Vector3(1.6,.2,1.5), MAT_FLOOR)
	_box("Stair ceiling", Vector3(2.15,5.9,-10.9), Vector3(1.6,.2,6.5), MAT_CEILING)
	_box("Stair front", Vector3(2.15,4.3,-7.575), Vector3(1.6,3,.15), MAT_WALL)
	for side in [-1,1]:
		var x: float = 2.15 + .925 * side
		_box("Stair wall", Vector3(x,2.9,-10.9), Vector3(.25,5.8,6.5), MAT_WALL)
		_add_box_visual(chapter, "Banister", Vector3(2.15+.73*side,2.38,-11.65),
				Vector3(.065,.07,sqrt(34)), MAT_WOOD, Vector3(atan(.6),0,0))
		for i in 6:
			_add_box_visual(chapter, "Rail bracket", Vector3(2.15+.765*side,.81+i*.6,-9.15-i),
					Vector3(.09,.13,.045), MAT_BRASS)
	# Smooth collision under the individual boards avoids capsule snagging.
	var slope := StaticBody3D.new()
	slope.name = "Study flight"
	slope.position = Vector3(2.15,1.45,-11.65)
	slope.rotation.x = atan(.6)
	var col := CollisionShape3D.new()
	var ramp := BoxShape3D.new()
	ramp.size = Vector3(1.6,.09,sqrt(34))
	col.shape = ramp
	slope.add_child(col)
	chapter.add_child(slope)
	for i in 18:
		var z := -9.15 - (i+.5)*5/18
		var y := float(i+1)/6
		_add_box_visual(chapter,"Oak step",Vector3(2.15,y-.09,z),Vector3(1.6,.18,.28),MAT_WOOD)
		_add_box_visual(chapter,"Step lip",Vector3(2.15,y-.018,z+.14),Vector3(1.6,.036,.04),MAT_OUTDOOR_WOOD)
	_add_practical_light(Vector3(2.15,5.55,-11.5), "other", 5.8)

func _build_wings() -> void:
	_slab("Hall",Layout.HALL.grow_side(SIDE_LEFT,.15))
	_slab("Kitchen",Layout.KITCHEN.grow_side(SIDE_LEFT, .25))
	_build_upper_floor()
	_build_workshop()
	_build_tool_cabinet()
	_box("Repair bench",Vector3(-4.32,.86,-4.72),Vector3(1.6,.1,.45),MAT_WOOD)
	for x in [-5.02,-3.62]:
		_box("Bench leg",Vector3(x,.41,-4.72),Vector3(.1,.82,.33),MAT_WOOD)
	# Insulated leads disappear into the wall and reappear above the service passage.
	var cord := _mat(Color(.115,.06,.03),.6)
	_add_box_visual(chapter,"Receiver lead",Vector3(-4.47,2.08,-4.88),Vector3(.024,.94,.024),cord)
	_add_box_visual(chapter,"Workshop line",Vector3(-3.88,2.55,-4.88),Vector3(1.2,.024,.024),cord)
	_add_box_visual(chapter,"Kitchen line",Vector3(-1.07,2.55,-7.47),Vector3(3.95,.024,.024),cord)
	_add_box_visual(chapter,"Phone riser",Vector3(1.38,3.4,-11.65),Vector3(.024,.024,sqrt(34)),cord,Vector3(atan(.6),0,0))
	_add_box_visual(chapter,"Study line",Vector3(1.48,4.38,-18.12),Vector3(.024,1.1,.024),cord)
	_add_box_visual(chapter,"Receiver cable",Vector3(1.02,3.84,-18.12),Vector3(.94,.024,.024),cord)
	_add_box_visual(chapter,"Speaker line",Vector3(5.34,2.18,-7.15),Vector3(4.4,.028,.028),cord)
	_add_box_visual(chapter,"Radio lead",Layout.DESK + Vector3(.65,.86,-.68),Vector3(.02,.02,.55),cord)
	for i in 8:
		_add_box_visual(chapter,"Cable clamp",Vector3(3.55+.54*i,2.18,-7.16),Vector3(.04,.06,.065),MAT_BRASS)
	_wall("Kitchen back",-1.175,-7.575,4.35,.15)
	_doorway("Study",Vector3(Layout.DOOR,0,-7.575),Vector3.RIGHT,.9,2.95)
	_doorway("Kitchen",Vector3(1.275,0,-4.9),Vector3.BACK,-7.5,-2.5)
	_window_wall("Hall", Vector3(Layout.HALL.end.x + .125, 2.27, -4.15), Vector3.RIGHT,
			Layout.SERVICE.end.y, Layout.HALL.end.y, .54)
	_wall("Panel header",3.075,-6.5,.25,1.4,2.1)
	_box("Service landing",Vector3(3.675,-.1,-6.5),Vector3(1.45,.2,1.4),MAT_STONE)
	_box("Service ceiling",Vector3(5.325,2.9,-6.5),Vector3(4.75,.2,1.4),MAT_CEILING)
	_wall("Service north",5.45,-7.325,4.5,.25,-1.1)
	_wall("Service south",5.45,-5.675,4.5,.25,-1.1)
	_wall("Service end",7.825,-6.5,.25,1.9,-1.1)
	# Secondary perimeter behind the exterior masonry.
	for span: Vector4 in [Vector4(-3.35,1.35,.1,2.6),Vector4(-3.35,-6.6,.1,2.5),
			Vector4(-4.8,0,3,.1),Vector4(-6.3,-2.65,.1,5.4),Vector4(-4.8,-5.3,3,.1),
			Vector4(-2.7,-7.85,1.5,.1),Vector4(1,-10.9,.1,6.5),Vector4(.5,-18.6,6,.1),
			Vector4(3.35,-12.9,.1,11.3),Vector4(5.7,-7.55,4.8,.1),Vector4(8,-6.5,.1,2.2),
			Vector4(5.7,-5.45,4.8,.1),Vector4(3.35,-1.45,.1,8.2)]:
		var guard := StaticBody3D.new()
		guard.name = "Perimeter"
		guard.position = Vector3(span.x,2.5,span.y)
		var col := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = Vector3(span.z,7.5,span.w)
		col.shape = shape
		guard.add_child(col)
		chapter.add_child(guard)
		guard.add_to_group("perimeter")
	_build_stairs()
	_build_kitchen_table()
	_build_kitchen_dressing()
	_build_study_desk()
	for seat: Vector3 in [Layout.TABLE+Vector3(.42,0,.83), Layout.TABLE+Vector3(-.42,0,-.77), Layout.DESK+Vector3(-.45,0,1.1)]:
		var chair := preload("res://scenes/environment/chair.tscn").instantiate() as StaticBody3D
		chair.set("batch_static_children", false)
		chair.position = seat
		if seat.z < Layout.TABLE.z and seat.z > -7.5:
			chair.rotation.y = PI
		chapter.add_child(chair)
	_box("Study bookcase",Vector3(-1.86,1,-9.32)+Layout.UPPER,Vector3(.38,2,2.25),MAT_WOOD)
	for shelf in 4:
		for book in 13:
			var h := .25 + .03*((book*7+shelf)%5)
			var pos := Vector3(-1.65,.1+shelf*.47+h*.5,-10.28+book*.155)+Layout.UPPER
			_add_box_visual(chapter,"Journal",pos,Vector3(.13,h,.12),[MAT_WOOD,MAT_PAPER,MAT_OUTDOOR_WOOD][(book+shelf)%3])
		_add_box_visual(chapter,"Shelf",Vector3(-1.64,.08+shelf*.47,-9.32)+Layout.UPPER,Vector3(.19,.04,2.25),MAT_WOOD)
	for p in [Vector3(-1.8,2.55,-4), Vector3(.1,2.55,-6.4)]:
		_add_practical_light(p,"kitchen",3.8)
	_add_practical_light(Vector3(2.15,2.55,-6.4),"hall",3.8)
	for p in [Vector3(-.7,2.55,-10), Vector3(1.85,2.55,-9)]:
		_add_practical_light(p+Layout.UPPER,"other",3.8)
	_add_practical_light(Vector3(4.4,2.55,-6.5),"other",4.8)

func _box_mesh(size: Vector3) -> ArrayMesh:
	var key := Vector3(snappedf(size.x, 0.0005), snappedf(size.y, 0.0005), snappedf(size.z, 0.0005))
	if not _box_mesh_cache.has(key):
		_box_mesh_cache[key] = UVMeshFactory.make_box(size)
	return _box_mesh_cache[key] as ArrayMesh

func _box(n: String, p: Vector3, s: Vector3, material: Material) -> void:
	var body := StaticBody3D.new(); body.name=n; body.position=p
	var mesh := MeshInstance3D.new(); mesh.mesh=_box_mesh(s)
	mesh.material_override=material; body.add_child(mesh)
	if material == MAT_WALL:
		var occluder := OccluderInstance3D.new()
		var box_occluder := BoxOccluder3D.new()
		box_occluder.size=s
		occluder.occluder=box_occluder
		body.add_child(occluder)
	var collision:=CollisionShape3D.new(); var shape:=BoxShape3D.new(); shape.size=s; collision.shape=shape; body.add_child(collision); chapter.add_child(body)

func _add_practical_light(p: Vector3, zone: String, reach: float = 3.8) -> void:
	var light:=OmniLight3D.new()
	light.position=p
	light.light_color=Color(1.0,.69,.42)
	light.light_energy=0.0
	light.omni_range=reach
	light.omni_attenuation=1.35
	light.distance_fade_enabled=true
	light.distance_fade_begin=6.5
	light.distance_fade_length=2.5
	light.shadow_enabled=false
	light.add_to_group("graphics_quality_light")
	chapter.add_child(light)
	house.power_lights.append(light)
	light.set_meta("zone", zone)
	if not house.bulb_materials.has(zone):
		var power_bulb_material: StandardMaterial3D
		power_bulb_material=StandardMaterial3D.new()
		power_bulb_material.albedo_color=Color(1.0,.72,.48)
		power_bulb_material.emission_enabled=true
		power_bulb_material.emission=Color(1.0,.48,.2)
		power_bulb_material.emission_energy_multiplier=0.0
		house.bulb_materials[zone] = power_bulb_material
	var bulb:=MeshInstance3D.new()
	bulb.name="PracticalBulb"
	bulb.position=p
	bulb.mesh=_sphere_mesh(.055,.11,8,6)
	bulb.material_override=house.bulb_materials[zone]
	bulb.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	chapter.add_child(bulb)

func _add_prop(n: String, p: Vector3, prompt: String, message: String, key: String) -> StaticBody3D:
	var prop := StaticBody3D.new(); prop.name=n; prop.position=p; prop.set_script(InteractableScript)
	prop.set_meta("prompt",prompt); prop.set_meta("line",message); prop.set_meta("key",key); prop.set_meta("owner",chapter)
	var shape_size := Vector3(.55,.4,.35)
	var collider_offset := Vector3.ZERO
	match key:
		"dialer":
			shape_size = Vector3(.72,.45,.22)
			_add_box_visual(prop, "Enclosure", Vector3.ZERO, shape_size, MAT_METAL)
			_add_box_visual(prop, "Display", Vector3(-.095,.03,.115), Vector3(.41,.28,.015), _mat(Color(.05,.06,.045)))
			for i in 8:
				_add_box_visual(prop, "Speaker grille", Vector3(.21,.15-i*.032,.116),
						Vector3(.16,.012,.012), _mat(Color(.065,.055,.04)))
			var label := Label3D.new()
			label.position = Vector3(-.095,.03,.126)
			label.pixel_size = .00084
			label.font_size = 39
			label.modulate = Color("efc870")
			label.text = "AVISADOR    /    BAT.\n88,7    ·    MEMORIA\nÚLTIMO   ›   BRIAN"
			prop.add_child(label)
			_add_sphere(prop,"Battery",Vector3(.2,-.14,.12),.018,Color.GREEN).material_override = _mat(Color.GREEN,.3,0,Color(.4,1,.3),1.8)
		"folder":
			shape_size = Vector3(.4,.045,.29)
			_add_box_visual(prop, "Card", Vector3.ZERO, shape_size, MAT_PAPER)
			_add_box_visual(prop, "Band", Vector3(.13,.024,0), Vector3(.015,.005,.29), MAT_WOOD)
			var label := Label3D.new()
			label.position = Vector3(-.03,.024,0)
			label.rotation.x = -PI/2
			label.pixel_size = .00088
			label.font_size = 40
			label.outline_size = 0
			label.modulate = Color("332716")
			label.text = "GARANTÍAS"
			prop.add_child(label)
		"keys":
			shape_size = Vector3(.2, .23, .36)
			_add_box_visual(prop, "Rack", Vector3.ZERO, Vector3(.07,.08,.32), _mat(Color(.24,.13,.06),.8))
			var brass := _mat(Color(.76,.52,.21),.4,.7)
			for side in [-1, 1]:
				var z := float(side) * .075
				_add_cylinder(prop, "Head", Vector3(-.055,0,z), .028, .02, Color(.76,.52,.21), Vector3(0,0,PI/2), .7)
				_add_box_visual(prop, "Stem", Vector3(-.055,-.055,z), Vector3(.012,.09,.012), brass)
				_add_box_visual(prop, "Tooth", Vector3(-.055,-.09,z+.012), Vector3(.012,.018,.025), brass)
		"dinner":
			# Keep the table target below the notebook so both can be inspected.
			shape_size = Vector3(1.4, .03, .9)
			collider_offset.y = -.035
			_add_cylinder(prop, "SecondPlate", Vector3(.43,-.04,.21), .14, .018, Color(.45,.41,.34))
		"kitchen_note":
			shape_size = Vector3(.44,.08,.35)
			prop.collision_layer = 2
			prop.collision_mask = 0
			_add_box_visual(prop, "WornCover", Vector3.ZERO, Vector3(.43,.018,.34), MAT_WOOD)
			_add_box_visual(prop, "PageBlock", Vector3(0,.01,0), Vector3(.405,.012,.32), MAT_PAPER)
			_add_box_visual(prop, "Spine", Vector3(-.201,.01,0), Vector3(.025,.018,.34), MAT_WOOD)
			var ink := _mat(Color(.17,.21,.28), .95)
			for row in 3:
				_add_box_visual(prop, "ListItem", Vector3(-.045,.018,-.09+row*.07),
						Vector3(.18 - row*.024,.002,.006), ink, Vector3(0,.03,0))
		"hall_explored":
			shape_size = Vector3(.12,.55,.5)
			collider_offset = Vector3(.22,0,0)
			_build_clock(prop)
		"photographs_examined", "brian_photo":
			shape_size = Vector3(.1, .5, .64)
			_build_photo(prop, FAMILY_PHOTO if key == "photographs_examined" else BRIAN_PHOTO)
		"hidden_button":
			shape_size=Vector3(.16,.18,.16); _build_hidden_button(prop)
			prop.visible=false
		"flashlight_found":
			shape_size = Vector3(.21, .18, .37)
			_build_flashlight(prop)
		"fuse_found":
			shape_size = Vector3(.21, .12, .18)
			_build_fuse(prop)
		"fuse_box":
			shape_size=Vector3(.3,.62,.5); collider_offset=Vector3(-.35,0,0); _build_fuse_box(prop)
		"research_note_read":
			shape_size=Vector3(.5,.1,.42); _build_document(prop,"research_note")
		"passage_note":
			shape_size = Vector3(.36,.06,.31)
			prop.collision_layer = 2
			prop.collision_mask = 0
			_build_document(prop, "passage_note")
		"hidden_access_revealed":
			shape_size=Vector3(.25,2.1,1.4); _build_hidden_panel(prop)
		"demo_exit":
			shape_size=Vector3(.65,.55,.45)
			prop.collision_layer=2; prop.collision_mask=0
			var marker := MeshInstance3D.new(); marker.mesh=UVMeshFactory.make_box(Vector3(.42,.12,.34))
			marker.material_override=MAT_STONE; prop.add_child(marker)
	var col:=CollisionShape3D.new(); col.name="CollisionShape3D"; var shape:=BoxShape3D.new(); shape.size=shape_size
	col.position=collider_offset; col.shape=shape; prop.add_child(col)
	if key == "photographs_examined":
		house.family_photographs_collision=col
	elif key == "hidden_button":
		house.hidden_button_collision=col
		col.disabled=true
	chapter.add_child(prop)
	return prop

func _build_clock(prop: Node3D) -> void:
	_add_cylinder(prop,"ClockCase",Vector3(.28,0,0),.245,.055,Color(.12,.09,.065),Vector3(0,0,-PI/2),0.0,MAT_WOOD)
	_add_cylinder(prop,"ClockBezel",Vector3(.245,0,0),.221,.018,Color(.48,.34,.17),Vector3(0,0,-PI/2),0.0,MAT_BRASS)
	_add_cylinder(prop,"ClockFace",Vector3(.228,0,0),.202,.012,Color(.65,.56,.39),Vector3(0,0,-PI/2),0.0,MAT_PAPER)
	for i in 12:
		var angle := TAU*float(i)/12.0
		_add_box_visual(prop,"HourMark%d"%i,Vector3(.218,cos(angle)*.166,sin(angle)*.166),Vector3(.012,.035,.009),_mat(Color(.17,.13,.09),.8),Vector3(angle,0,0))
	# The dial is stopped at the same 03:17 mentioned by Brian.
	_clock_hand(prop, "Hour", TAU * (3 + 17.0/60) / 12, .10, .021, .211)
	_clock_hand(prop, "Minute", TAU * 17 / 60, .15, .010, .203)
	_add_sphere(prop,"ClockPin",Vector3(.196,0,0),.022,Color(.58,.39,.17),Vector3(.012,.022,.022))

func _clock_hand(prop: Node3D, label: String, angle: float, length: float, width: float, x: float) -> void:
	var center := Vector3(x, cos(angle) * length/2, sin(angle) * length/2)
	_add_box_visual(prop, label + "Hand", center, Vector3(.006, length, width),
			_mat(Color(.13,.1,.07),.75), Vector3(angle,0,0))

func _build_photo(prop: Node3D, texture: Texture2D) -> void:
	_add_box_visual(prop, "WoodFrame", Vector3(.035,0,0), Vector3(.07,.5,.64), MAT_WOOD)
	var print_mesh := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2(.56, .42)
	print_mesh.mesh = quad
	print_mesh.rotation.y = -PI / 2
	print_mesh.position.x = -.002
	var paper := StandardMaterial3D.new()
	paper.albedo_texture = texture
	paper.roughness = .95
	print_mesh.material_override = paper
	prop.add_child(print_mesh)

func _build_flashlight(prop: Node3D) -> void:
	# Show the yellow casing broadside from the doorway, even with the light off.
	prop.rotation.y = .34
	var axis := Vector3(PI/2, 0, 0)
	var yellow := _mat(Color(1,.8,.045), .52)
	var tape := _mat(Color(.95,.97,.95), .32)
	var grip := _mat(Color(.045,.043,.038), .72)
	var lens := _mat(Color(.28,.3,.31), .12, .7)
	_add_cylinder(prop, "Barrel", Vector3.ZERO, .052, .26, Color.WHITE, axis, 0, yellow)
	_add_cylinder(prop, "Cap", Vector3(0,0,-.135), .073, .04, Color.WHITE, axis, 0, grip)
	for ring in 3:
		_add_cylinder(prop, "Grip", Vector3(0,0,-.095 + ring*.026), .055, .012, Color.WHITE, axis, 0, grip)
	_add_box_visual(prop, "Switch", Vector3(0,.054,.028), Vector3(.034,.015,.05), grip)
	_add_cylinder(prop, "Head", Vector3(0,0,.115), .071, .09, Color.WHITE, axis, 0, yellow)
	_add_cylinder(prop, "Safety band", Vector3(0,0,.105), .072, .023, Color.WHITE, axis, 0, tape)
	_add_cylinder(prop, "Rim", Vector3(0,0,.16), .073, .028, Color.WHITE, axis, 0, grip)
	_add_cylinder(prop, "Lens", Vector3(0,0,.175), .058, .005, Color.WHITE, axis, 0, lens)

func _build_fuse(prop: Node3D) -> void:
	_add_cylinder(prop,"GlassFuse",Vector3.ZERO,.018,.075,Color(.72,.68,.55),Vector3(PI/2,0,0))
	for end in [-1,1]:
		_add_cylinder(prop,"MetalEnd%d"%end,Vector3(0,0,float(end)*.039),.019,.014,Color(.42,.38,.29),Vector3(PI/2,0,0),0.0,MAT_BRASS)
	_add_box_visual(prop,"PaperWrap",Vector3(0,.02,.005),Vector3(.056,.008,.027),_mat(Color(.68,.58,.4),1.0),Vector3(0,.08,0))
	_add_box_visual(prop,"InkMark",Vector3(0,.025,.005),Vector3(.014,.002,.019),_mat(Color(.24,.18,.12),.95))

func _build_fuse_box(prop: Node3D) -> void:
	_add_box_visual(prop,"Cabinet",Vector3(-.38,0,0),Vector3(.1,.55,.4),MAT_METAL)
	_add_box_visual(prop,"DoorInset",Vector3(-.322,0,0),Vector3(.018,.47,.33),MAT_METAL)
	_wear(prop, SCRATCHES, Vector3(-.312,-.1,.08), Vector2(.16,.16), PI/2)
	_add_box_visual(prop,"Label",Vector3(-.309,.13,0),Vector3(.006,.1,.19),MAT_PAPER)
	for i in 4:
		_add_box_visual(prop,"FuseSlot%d"%i,Vector3(-.305,.015,-.105+float(i)*.07),Vector3(.008,.05,.042),_mat(Color(.12,.14,.13),.75,.2))
		_add_sphere(prop,"Fastener%d"%i,Vector3(-.302,-.22 if i<2 else .22,-.14 if i%2==0 else .14),.5,Color(.62,.5,.31),Vector3(.01,.014,.014))
	house.switch_handle = _add_box_visual(prop,"Handle",Vector3(-.29,-.1,.125),Vector3(.018,.11,.035),MAT_BRASS,Vector3(0,0,-.14))

func _build_document(prop: Node3D, key: String) -> void:
	var paper: Material = MAT_PAPER
	var ink := _mat(Color(.19,.16,.12),.96)
	if key=="research_note":
		_add_box_visual(prop,"BackCover",Vector3(0,-.012,0),Vector3(.43,.014,.34),MAT_WOOD)
		_add_box_visual(prop,"LeftPage",Vector3(-.105,.001,0),Vector3(.205,.009,.32),paper,Vector3(-.02,0,.025))
		_add_box_visual(prop,"RightPage",Vector3(.105,.001,0),Vector3(.205,.009,.32),paper,Vector3(.015,0,-.018))
		_add_box_visual(prop,"Spine",Vector3(0,.008,0),Vector3(.025,.014,.34),MAT_WOOD)
		for row in 5:
			_add_box_visual(prop,"LeftWriting%d"%row,Vector3(-.11,.008,-.105+float(row)*.047),Vector3(.14,.002,.004),ink,Vector3(0,0,.035))
			_add_box_visual(prop,"RightWriting%d"%row,Vector3(.105,.008,-.105+float(row)*.047),Vector3(.145,.002,.004),ink,Vector3(0,0,-.025))
		_add_box_visual(prop,"FrequencyCircle",Vector3(.11,.01,-.055),Vector3(.05,.002,.028),_mat(Color(.47,.2,.12),.9),Vector3(0,0,.1))
	else:
		_add_box_visual(prop,"Service tag",Vector3.ZERO,Vector3(.32,.012,.16),MAT_METAL)
		_add_box_visual(prop,"Label",Vector3(0,.008,0),Vector3(.3,.008,.14),paper)
		var text := Label3D.new()
		text.position = Vector3(0,.014,0)
		text.rotation.x = -PI / 2
		text.pixel_size = .00072
		text.font_size = 34
		text.outline_size = 0
		text.modulate = Color("392914")
		text.text = "PARLANTE AUXILIAR\nBANCO DE TRABAJO"
		prop.add_child(text)

func _build_hidden_panel(prop: Node3D) -> void:
	var occluder := OccluderInstance3D.new()
	var box_occluder := BoxOccluder3D.new()
	box_occluder.size=Vector3(.25,2.1,1.4)
	occluder.occluder=box_occluder
	prop.add_child(occluder)
	var visuals := Node3D.new(); visuals.scale=Vector3(.59,1,2.0/3.0); visuals.name="PanelVisuals"; prop.add_child(visuals)
	_add_box_visual(visuals,"PanelCore",Vector3.ZERO,Vector3(.35,2.1,2.1),MAT_OUTDOOR_WOOD)
	for plank in 5:
		_add_box_visual(visuals,"PanelBoard%d"%plank,Vector3(-.185,-.82+float(plank)*.41,0),Vector3(.018,.39,2.0),MAT_OUTDOOR_WOOD)
	for side in [-1,1]:
		_add_box_visual(visuals,"PanelStile%d"%side,Vector3(-.2,0,float(side)*1.0),Vector3(.035,2.05,.07),MAT_OUTDOOR_WOOD)
	for rail in [-1,1]:
		_add_box_visual(visuals,"PanelRail%d"%rail,Vector3(-.2,float(rail)*.99,0),Vector3(.035,.07,2.1),MAT_OUTDOOR_WOOD)
	for row in 5:
		for side in [-1,1]:
			_add_box_visual(visuals,"Nail%d_%d"%[row,side],Vector3(-.222,-.7+float(row)*.35,float(side)*.84),Vector3(.008,.018,.012),_mat(Color(.09,.09,.08),.7,.5))

func _build_hidden_button(prop: Node3D) -> void:
	_add_box_visual(prop,"ButtonPlate",Vector3.ZERO,Vector3(.025,.16,.16),_mat(Color(.12,.11,.1),.78,.25))
	_add_box_visual(prop,"ButtonCap",Vector3(-.022,0,0),Vector3(.03,.065,.065),_mat(Color(.52,.12,.07),.52,.35))
	_add_sphere(prop,"ButtonIndicator",Vector3(-.04,.045,0),.5,Color(.62,.18,.09),Vector3(.008,.012,.012))

func _add_box_visual(parent: Node, node_name: String, pos: Vector3, size: Vector3,
		material: Material, rotation: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var instance := MeshInstance3D.new(); instance.name=node_name; instance.position=pos; instance.rotation=rotation
	instance.mesh=_box_mesh(size); instance.material_override=material
	if minf(size.x, minf(size.y, size.z)) <= 0.01:
		instance.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(instance); return instance

func _add_cylinder(parent: Node, node_name: String, pos: Vector3, radius: float, height: float,
		color: Color, rotation: Vector3 = Vector3.ZERO, metallic: float = 0.0,
		surface_material: Material = null) -> MeshInstance3D:
	var instance := MeshInstance3D.new(); instance.name=node_name; instance.position=pos; instance.rotation=rotation
	var segments := 8 if radius <= 0.025 else (12 if radius <= 0.06 else 16)
	instance.mesh=_cylinder_mesh(radius,height,segments)
	instance.material_override=surface_material if surface_material != null else _mat(color,.7,metallic)
	if radius <= 0.03 or height <= 0.015:
		instance.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(instance); return instance

func _add_sphere(parent: Node, node_name: String, pos: Vector3, radius: float,
		color: Color, scale: Vector3 = Vector3.ONE) -> MeshInstance3D:
	var instance := MeshInstance3D.new(); instance.name=node_name; instance.position=pos; instance.scale=scale
	instance.mesh=_sphere_mesh(radius,radius*2.0,8,6); instance.material_override=_mat(color,.91)
	instance.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(instance); return instance

func _cylinder_mesh(radius: float, height: float, segments: int) -> CylinderMesh:
	var key := "%.4f:%.4f:%d" % [radius,height,segments]
	if not _cylinder_cache.has(key):
		var mesh := CylinderMesh.new()
		mesh.top_radius=radius; mesh.bottom_radius=radius; mesh.height=height; mesh.radial_segments=segments; mesh.rings=1
		_cylinder_cache[key]=mesh
	return _cylinder_cache[key] as CylinderMesh

func _sphere_mesh(radius: float, height: float, segments: int, rings: int) -> SphereMesh:
	var key := "%.4f:%.4f:%d:%d" % [radius,height,segments,rings]
	if not _sphere_cache.has(key):
		var mesh := SphereMesh.new()
		mesh.radius=radius; mesh.height=height; mesh.radial_segments=segments; mesh.rings=rings
		_sphere_cache[key]=mesh
	return _sphere_cache[key] as SphereMesh

func _mat(color: Color, roughness: float = .9, metallic: float = 0.0,
		emission: Color = Color.BLACK, emission_energy: float = 0.0) -> StandardMaterial3D:
	var cache_key := "%s|%.3f|%.3f|%s|%.2f" % [color.to_html(true),roughness,metallic,emission.to_html(true),emission_energy]
	if generated_materials.has(cache_key):
		return generated_materials[cache_key] as StandardMaterial3D
	var material := StandardMaterial3D.new(); material.albedo_color=color; material.roughness=roughness; material.metallic=metallic
	if emission_energy>0.0:
		material.emission_enabled=true; material.emission=emission; material.emission_energy_multiplier=emission_energy
	generated_materials[cache_key]=material
	return material

func _build_tool_cabinet() -> void:
	# The open shelves face the entry. Keep a clear sight line to the lamp
	# at eye level and recess the fuse behind the lip of the parts tray.
	var origin := Layout.CABINET
	var wood := MAT_OUTDOOR_WOOD
	var red := _mat(Color(.42, .09, .045), .62, .28)
	var steel := _mat(Color(.42, .43, .4), .38, .65)
	var rubber := _mat(Color(.045, .04, .03), .8)
	_box("Tool cabinet", origin + Vector3(-.215, 1, 0), Vector3(.05, 2, 1.42), wood)
	for side: int in [-1, 1]:
		_box("Cabinet side", origin + Vector3(0, 1, side*.71), Vector3(.48, 2, .05), MAT_WOOD)
	for height: float in [.55, .96, 1.34, 1.99]:
		_box("Shelf", origin + Vector3(.025, height, 0), Vector3(.45, .036, 1.37), MAT_WOOD)
	_box("Parts drawers", origin + Vector3(.015, .265, 0), Vector3(.41, .53, 1.36), wood)
	for column in 3:
		for row in 2:
			var drawer := origin + Vector3(.235, .15 + row*.25, (column - 1)*.45)
			_add_box_visual(chapter, "Drawer", drawer, Vector3(.03,.226,.426), MAT_WOOD)
			_add_box_visual(chapter, "Pull", drawer + Vector3(.03,0,0), Vector3(.036,.035,.135), MAT_BRASS)

	var rack := origin + Vector3(-.105, 1.61, .39)
	_add_box_visual(chapter, "Tool rack", rack, Vector3(.16,.052,.47), wood)
	for i in 4:
		var grip := rack + Vector3(.03, .105, i*.105 - .16)
		_add_cylinder(chapter, "Screwdriver", grip, .029, .15, Color.WHITE, Vector3.ZERO, 0, red if i%2 else rubber)
		_add_cylinder(chapter, "Shaft", grip - Vector3.UP*.19, .008, .24, Color.WHITE, Vector3.ZERO, 0, steel)
	var hammer := origin + Vector3(-.127, 1.63, -.44)
	_add_box_visual(chapter, "Hammer handle", hammer, Vector3(.05,.44,.04), MAT_WOOD, Vector3(.14,0,0))
	_add_box_visual(chapter, "Hammer head", hammer + Vector3(0,.19,.027), Vector3(.085,.077,.22), steel)
	var chest := origin + Vector3(.01, 1.09, -.25)
	_add_box_visual(chapter, "Toolbox", chest, Vector3(.34,.21,.67), red)
	_add_box_visual(chapter, "Toolbox lid", chest + Vector3.UP*.095, Vector3(.36,.055,.69), red)
	for side: int in [-1, 1]:
		_add_box_visual(chapter, "Latch", chest + Vector3(.19,.053,.218*side), Vector3(.018,.08,.046), steel)
		_add_box_visual(chapter, "Grip end", chest + Vector3(0,.15,.1*side), Vector3(.028,.06,.03), rubber)
	_add_box_visual(chapter, "Grip", chest + Vector3.UP*.18, Vector3(.028,.028,.23), rubber)
	for i in 3:
		var tin := origin + Vector3(.02, .703, .04 + i*.235)
		_add_cylinder(chapter, "Tin", tin, .099, .265, Color.WHITE, Vector3.ZERO, 0, MAT_METAL)
		_add_cylinder(chapter, "Tin lid", tin + Vector3.UP*.136, .104, .018, Color.WHITE, Vector3.ZERO, 0, steel)
		_add_cylinder(chapter, "Paper band", tin, .1, .12, Color.WHITE, Vector3.ZERO, 0, MAT_PAPER)
	var tray := origin + Vector3(.05, .58, -.37)
	_add_box_visual(chapter, "Tray", tray, Vector3(.31,.022,.47), wood)
	_add_box_visual(chapter, "Tray lip", tray + Vector3(.15,.027,0), Vector3(.018,.045,.47), wood)
	for side: int in [-1, 1]:
		_add_box_visual(chapter, "Tray end", tray + Vector3(0,.027,.225*side), Vector3(.28,.045,.02), wood)

func _build_kitchen_table() -> void:
	var table := StaticBody3D.new(); table.name="OldTable"; table.position=Layout.TABLE
	var wood: Material = MAT_WOOD
	_add_box_visual(table,"WornTop",Vector3(0,.77,0),Vector3(1.62,.09,1.08),wood)
	_wear(table, CHIPS, Vector3(.18,.77,.542), Vector2(.93,.09))
	_add_box_visual(table,"ApronFront",Vector3(0,.68,.47),Vector3(1.43,.13,.07),wood)
	_add_box_visual(table,"ApronBack",Vector3(0,.68,-.47),Vector3(1.43,.13,.07),wood)
	for x_side in [-1,1]:
		for z_side in [-1,1]:
			_add_box_visual(table,"Leg%d_%d"%[x_side,z_side],Vector3(float(x_side)*.71,.37,float(z_side)*.46),Vector3(.1,.74,.1),wood)
		_add_box_visual(table,"SideApron%d"%x_side,Vector3(float(x_side)*.69,.68,0),Vector3(.07,.13,.84),wood)
	var collision := CollisionShape3D.new(); var shape := BoxShape3D.new(); shape.size=Vector3(1.62,.09,1.08)
	collision.position=Vector3(0,.77,0); collision.shape=shape; table.add_child(collision); chapter.add_child(table)

func _build_kitchen_dressing() -> void:
	# A worn counter run makes the room read as a kitchen and frames the small table as a place someone used.
	var counter := StaticBody3D.new(); counter.name="KitchenCounter"; counter.position=Vector3(-.9,0,-2.84); chapter.add_child(counter)
	_add_box_visual(counter,"CabinetCarcass",Vector3(0,.39,0),Vector3(4.02,.74,.52),MAT_WOOD)
	_add_box_visual(counter,"StoneWorktop",Vector3(0,.81,.015),Vector3(4.12,.1,.64),MAT_STONE)
	for i in 6:
		var x := -1.67+float(i)*.67
		_add_box_visual(counter,"CabinetDoor%d"%i,Vector3(x,.39,-.278),Vector3(.61,.55,.022),MAT_WOOD)
		_add_box_visual(counter,"DoorInset%d"%i,Vector3(x,.39,-.292),Vector3(.51,.45,.009),MAT_WOOD)
		_add_cylinder(counter,"CabinetKnob%d"%i,Vector3(x+.22,.4,-.3),.015,.02,Color(.48,.38,.23),Vector3(PI/2,0,0),0.0,MAT_BRASS)
	# A shallow steel sink and a simple old gooseneck tap.
	_add_box_visual(counter,"SinkRim",Vector3(-1.22,.865,.0),Vector3(.64,.024,.43),MAT_METAL)
	_add_box_visual(counter,"SinkBasin",Vector3(-1.22,.873,.0),Vector3(.53,.018,.33),MAT_METAL)
	_add_cylinder(counter,"TapBase",Vector3(-1.22,.89,-.015),.052,.025,Color(.42,.43,.39),Vector3.ZERO,0.0,MAT_BRASS)
	_add_cylinder(counter,"TapStem",Vector3(-1.22,.98,-.015),.018,.18,Color(.49,.5,.45),Vector3.ZERO,0.0,MAT_BRASS)
	_add_cylinder(counter,"TapSpout",Vector3(-1.13,1.06,-.015),.014,.16,Color(.49,.5,.45),Vector3(0,0,PI/2),0.0,MAT_BRASS)
	_add_cylinder(counter,"TapOutlet",Vector3(-1.04,1.04,-.015),.012,.045,Color(.43,.44,.4),Vector3.ZERO,0.0,MAT_BRASS)
	# The four-burner enamel hob is stained and slightly out of square.
	_add_box_visual(counter,"Hob",Vector3(.92,.866,0),Vector3(.74,.022,.48),MAT_METAL)
	for row in 2:
		for col in 2:
			var x := .72+float(col)*.38
			var z := -.12+float(row)*.24
			_add_cylinder(counter,"Burner%d_%d"%[row,col],Vector3(x,.883,z),.072,.012,Color(.19,.2,.18),Vector3.ZERO,0.0,MAT_METAL)
			_add_cylinder(counter,"BurnerCap%d_%d"%[row,col],Vector3(x,.891,z),.034,.006,Color(.11,.12,.11),Vector3.ZERO,0.0,MAT_METAL)
	# Two high wall cupboards leave room for the photograph and stains in the plaster.
	for cabinet in 2:
		var x := -1.6+float(cabinet)*1.15
		_add_box_visual(counter,"WallCupboard%d"%cabinet,Vector3(x,1.96,.14),Vector3(1.02,.7,.36),MAT_WOOD)
		_add_box_visual(counter,"WallCupboardDoor%d"%cabinet,Vector3(x,1.96,-.055),Vector3(.9,.58,.03),MAT_WOOD)
		_add_box_visual(counter,"UpperPanel%d"%cabinet,Vector3(x,1.96,-.075),Vector3(.76,.44,.009),MAT_WOOD)
		_add_cylinder(counter,"UpperKnob%d"%cabinet,Vector3(x+.34,1.96,-.095),.016,.022,Color(.47,.35,.19),Vector3(PI/2,0,0),0.0,MAT_BRASS)
	# The kitchen portrait is a small, yellowed print tucked beside the cupboards.
	var photo := Node3D.new(); photo.name="KitchenPolaroid"; photo.position=Vector3(.52,1.72,.3); counter.add_child(photo)
	_add_box_visual(photo,"CreamBorder",Vector3.ZERO,Vector3(.42,.52,.045),MAT_PAPER)
	_add_box_visual(photo,"FadedPrint",Vector3(0,.045,-.03),Vector3(.33,.34,.008),_mat(Color(.27,.28,.24),.98))
	_add_sphere(photo,"FigureA",Vector3(-.055,.03,-.03),.5,Color(.15,.14,.12),Vector3(.035,.16,.012))
	_add_sphere(photo,"FigureB",Vector3(.065,.02,-.03),.5,Color(.18,.16,.13),Vector3(.035,.14,.012))
	_add_sphere(photo,"HeadA",Vector3(-.055,.14,-.03),.5,Color(.2,.18,.15),Vector3(.03,.04,.01))
	_add_sphere(photo,"HeadB",Vector3(.065,.13,-.03),.5,Color(.2,.18,.15),Vector3(.03,.04,.01))
	var counter_collision := CollisionShape3D.new(); var counter_shape := BoxShape3D.new(); counter_shape.size=Vector3(4.12,.86,.64)
	counter_collision.position=Vector3(0,.43,.015); counter_collision.shape=counter_shape; counter.add_child(counter_collision)
	var mug := Node3D.new(); mug.name="KitchenMug"; mug.position=Layout.TABLE + Vector3(.62,.815,-.28); chapter.add_child(mug)
	_add_cylinder(mug,"CeramicCup",Vector3(0,.052,0),.052,.104,Color(.39,.34,.27))
	_add_cylinder(mug,"Coffee",Vector3(0,.105,0),.043,.004,Color(.12,.085,.052))
	_add_cylinder(mug,"GlazedRim",Vector3(0,.107,0),.054,.009,Color(.57,.49,.36),Vector3.ZERO,.08)
	var plate := MeshInstance3D.new(); plate.name="ChippedPlate"; plate.position=Layout.TABLE + Vector3(-.4,.822,.3)
	var plate_mesh := CylinderMesh.new(); plate_mesh.top_radius=.14; plate_mesh.bottom_radius=.14; plate_mesh.height=.018; plate_mesh.radial_segments=16; plate_mesh.rings=1
	plate.mesh=plate_mesh; plate.material_override=_mat(Color(.45,.41,.34),.83); chapter.add_child(plate)
	for i in 5:
		_add_sphere(chapter,"BreadCrumb%d"%i,Layout.TABLE + Vector3(-.36+float(i%3)*.035,.833,.28+float(i/3)*.035),.5,Color(.36,.22,.11),Vector3(.008,.003,.006))

func _build_study_desk() -> void:
	var desk := StaticBody3D.new(); desk.name="StudyDesk"; desk.position=Layout.DESK
	var wood: Material = MAT_WOOD
	_add_box_visual(desk,"DeskTop",Vector3(0,.78,0),Vector3(2.4,.1,1.5),wood)
	_wear(desk, CHIPS, Vector3(-.42,.78,.752), Vector2(1.48,.1))
	_add_box_visual(desk,"FrontApron",Vector3(0,.68,.64),Vector3(2.2,.16,.09),wood)
	for x_side in [-1,1]:
		for z_side in [-1,1]:
			_add_box_visual(desk,"Leg%d_%d"%[x_side,z_side],Vector3(float(x_side)*1.08,.37,float(z_side)*.63),Vector3(.11,.74,.11),wood)
	for drawer in 2:
		var x := -.52+float(drawer)*.55
		_add_box_visual(desk,"Drawer%d"%drawer,Vector3(x,.67,.696),Vector3(.47,.12,.018),MAT_WOOD)
		_wear(desk, SCRATCHES, Vector3(x,.67,.707), Vector2(.16,.11))
		_add_cylinder(desk,"DrawerPull%d"%drawer,Vector3(x,.67,.715),.018,.022,Color(.48,.36,.2),Vector3(PI/2,0,0),0.0,MAT_BRASS)
	var collision := CollisionShape3D.new(); var shape := BoxShape3D.new(); shape.size=Vector3(2.4,.1,1.5)
	collision.position=Vector3(0,.78,0); collision.shape=shape; desk.add_child(collision); chapter.add_child(desk)

func _build_stairs() -> void:
	var tread_material: Material = MAT_FLOOR
	var wear_material: Material = MAT_OUTDOOR_WOOD
	var riser_material: Material = MAT_WOOD
	for step in 6:
		var x := 4.4+float(step)*.4
		var top_y := -float(step)*.16
		var z := -6.5
		_add_box_visual(chapter,"StairTread%d"%step,Vector3(x+(.1 if step==0 else (-.1 if step==5 else 0.0)),top_y-.06,z),Vector3(.2 if step in [0,5] else .4,.12,1.4),tread_material)
		_add_box_visual(chapter,"TreadWear%d"%step,Vector3(x,top_y+.004,z),Vector3(.36,.008,1.12),wear_material)
		if step < 5:
			_add_box_visual(chapter,"StairRiser%d"%step,Vector3(x+.2,top_y-.08,z),Vector3(.035,.16,1.4),riser_material)
	# The visible treads form a normal staircase. A thin sloped collider underneath
	# lets the CharacterBody walk it smoothly instead of catching on each riser.
	var ramp_body := StaticBody3D.new()
	ramp_body.name="WalkableStairSlope"
	ramp_body.position=Vector3(5.4,-.437,-6.5)
	var ramp_collision := CollisionShape3D.new()
	var ramp_shape := BoxShape3D.new()
	ramp_shape.size=Vector3(2.154,.08,1.4)
	ramp_collision.rotation.z=-atan(.4)
	ramp_collision.shape=ramp_shape
	ramp_body.add_child(ramp_collision)
	chapter.add_child(ramp_body)
	_box("Basement landing",Vector3(7.05,-.88,-6.5),Vector3(1.3,.16,1.4),MAT_STONE)
	var rail_material: Material = MAT_WOOD
	for side in [-1,1]:
		var side_z := -6.5+float(side)*.67
		_add_box_visual(chapter,"StairHandrail%d"%side,Vector3(5.4,.4,side_z),Vector3(2.5,.06,.06),rail_material,Vector3(0,0,-.322))
