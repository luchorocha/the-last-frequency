extends Node3D
## Chapter one extension. All narrative props use the project's interact(actor)
## contract; chapter flags live here so revisits and repeated inspection are safe.

const Layout = preload("res://scripts/world/house_layout.gd")
var last_safe := Layout.START
var entered_house := false
var recoveries := 0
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
const HIDDEN_RADIO_SCENE = preload("res://scenes/interactables/radio.tscn")
const CHAPTER_TRANSMISSION = preload("res://resources/transmissions/chapter_one_call.tres")
const Intro := preload("res://scripts/menu/intro_cinematic.gd")
const THOUGHTS := {
	"recap": [preload("res://assets/audio/thoughts/recap.wav"), "Esa mujer no dijo quién era, pero sabía mi nombre. Me pidió que viniera a la casa... que hay algo que tengo que encontrar."],
	"spare": [preload("res://assets/audio/thoughts/spare.wav"), "Ni una luz en toda la casa. Si saltó un fusible, papá siempre dejaba alguno de repuesto."],
	"spare_room": [preload("res://assets/audio/thoughts/spare_room.wav"), "En el cuarto de la entrada había un escritorio... tal vez quedó alguno ahí."],
	"kitchen": [preload("res://assets/audio/thoughts/kitchen.wav"), "Creo que la caja de fusibles estaba en la cocina."],
	"sound": [preload("res://assets/audio/thoughts/sound.wav"), "Esa voz salió de una radio... venía del fondo."],
	"study": [preload("res://assets/audio/thoughts/study.wav"), "Al final del pasillo está el estudio de papá. Debe haber salido de ahí."],
	"notes": [preload("res://assets/audio/thoughts/notes.wav"), "Si estaban buscando algo en esa radio, papá seguro lo dejó anotado."],
	"notebook": [preload("res://assets/audio/thoughts/notebook.wav"), "Sobre el escritorio había un cuaderno abierto... tal vez anotaron algo ahí."],
	"parents": [preload("res://assets/audio/thoughts/parents.wav"), "Esta es la letra de papá. Y estas notas al margen son de mamá... los dos estaban siguiendo la misma señal."],
	"number": [preload("res://assets/audio/thoughts/number.wav"), "¿Por qué anotaron los dos exactamente la misma frecuencia?"],
	"photo": [preload("res://assets/audio/thoughts/photo.wav"), "¿Cómo puede saber que esa foto sigue colgada en el pasillo?"],
	"seen": [preload("res://assets/audio/thoughts/seen.wav"), "Esa foto... la acabo de ver colgada en el pasillo."],
	"frame": [preload("res://assets/audio/thoughts/frame.wav"), "¿Qué podría haber escondido detrás de un marco en el pasillo?"],
	"switch": [preload("res://assets/audio/thoughts/switch.wav"), "Había un botón escondido detrás del marco..."],
	"stairs": [preload("res://assets/audio/thoughts/stairs.wav"), "Nunca supe que hubiera algo detrás de esa pared..."],
	"descend": [preload("res://assets/audio/thoughts/descend.wav"), "Si escondieron esta bajada así, lo que buscaban tiene que estar abajo."],
	"power_hint": [preload("res://assets/audio/thoughts/power_hint.wav"), "Esto debería servir. Solo falta encontrar la caja de fusibles."],
	"frequency_hint": [preload("res://assets/audio/thoughts/frequency_hint.wav"), "Habría que probar en el dial ese ochenta y ocho coma siete que marcaron."],
	"button_hint": [preload("res://assets/audio/thoughts/button_hint.wav"), "Ese botón no está puesto por nada... tendría que probar qué acciona."],
}
const HINTS := {
	"fuse": ["spare", "spare_room"],
	"power": ["power_hint", "kitchen"],
	"study": ["sound", "study"],
	"notes": ["notes", "notebook"],
	"tune": ["number", "frequency_hint"],
	"photo": ["photo", "frame"],
	"button": ["switch", "button_hint"],
	"stairs": ["stairs", "descend"],
}
var hint_objective := ""
var hint_elapsed := 0.0
var hint_level := 0
const FAMILY_PHOTO := preload("res://assets/photos/family_photo_1.png")
const BRIAN_PHOTO := preload("res://assets/photos/brian_photo_1.png")
const PHOTO_VIEW := preload("res://scenes/interactables/photo_view.tscn")
var photo_view: CanvasLayer
var can_move_frame := false
var saw_brian_photo := false
var saw_photo := false
@onready var player_body: PlayerController = get_parent().get_node("Player")
@onready var hud: PlayerHud = player_body.get_node("UI")

static var _cylinder_cache: Dictionary = {}
static var _sphere_cache: Dictionary = {}
static var _box_mesh_cache: Dictionary = {}
var flags := {"first_warning_heard": false,
	"hall_explored": false, "fuse_found": false, "power_restored": false,
	"study_discovered": false, "research_note_read": false,
	"radio_tuning_unlocked": false, "correct_frequency_found": false,
	"photographs_examined": false, "hidden_button_found": false,
	"hidden_access_revealed": false, "chapter_completed": false}
var power_lights: Array[OmniLight3D] = []
var bulb_materials := {}
var static_batch_meshes: Array[MeshInstance3D] = []
var _batching_static_visuals := true
var radio_open := false
var tuned_frequency := 87.5
var radio_panel: PanelContainer
var radio_readout: Label
var radio_meter: ProgressBar
var hidden_panel_body: StaticBody3D
var family_photographs_body: StaticBody3D
var family_photographs_collision: CollisionShape3D
var hidden_button_body: StaticBody3D
var hidden_button_collision: CollisionShape3D
var spare_fuse_body: StaticBody3D
var hidden_radio: Radio
var generated_materials: Dictionary = {}

func _ready() -> void:
	add_to_group("chapter_progression")
	_build_wings()
	StaticMeshBatcher.batch_meshes(self, static_batch_meshes, "BatchedChapterOne")
	static_batch_meshes.clear()
	_batching_static_visuals = false
	_set_scene_lighting(false)
	_add_prop("Clock", Vector3(2.65, 1.4, -1.5), "Examinar el reloj", "El reloj está detenido. La casa parece llevar mucho tiempo sin electricidad.", "hall_explored")
	family_photographs_body = _add_prop("Family photographs", Vector3(2.88, 1.55, -5.15), "Examinar la foto familiar", "", "photographs_examined")
	_add_prop("Brian photograph", Vector3(2.88, 1.55, -3.65), "Examinar la foto del río", "", "brian_photo")
	hidden_button_body = _add_prop("Hidden button", Vector3(2.92, 1.55, -5.15), "Presionar el botón", "", "hidden_button")
	spare_fuse_body = _add_prop("Spare fuse", Vector3(-2.68, 0.798, -1.0), "Tomar el fusible", "", "fuse_found")
	_add_prop("Fuse box", Vector3(-2.57, 1.5, -6.6), "Revisar la caja de fusibles", "", "fuse_box")
	_add_prop("Research notebook", Layout.DESK + Vector3(-.2,.835,.35), "Leer el cuaderno", "", "research_note_read")
	hidden_radio = HIDDEN_RADIO_SCENE.instantiate() as Radio
	hidden_radio.name="HiddenShortwaveRadio"
	hidden_radio.position=Layout.DESK + Vector3(.65,.83,-.4)
	add_child(hidden_radio)
	hidden_panel_body = _add_prop("Hidden panel", Vector3(3.075, 1.05, -6.5), "Examinar el panel", "", "hidden_access_revealed")
	_add_prop("Basement stair", Vector3(7.1, -0.74, -6.5), "Bajar los últimos escalones", "", "chapter_completed")
	_add_prop("Keys", Vector3(2.95, 1.28, 1.25), "Examinar los llaveros", "Las llaves de los dos. Papá nunca salía sin las suyas.", "keys")
	_add_prop("Dinner", Layout.TABLE + Vector3.UP*.865, "Examinar la mesa", "Dos platos. El café está frío. Ni siquiera levantaron la mesa.", "dinner")
	last_safe = player_body.position
	if Layout.inside(player_body.position):
		_enter_house()
	else:
		_arrival_guidance()

func _arrival_guidance() -> void:
	await get_tree().create_timer(.8, false).timeout
	if not entered_house and not Intro.recap_pending:
		player_body.narrate_thought(preload("res://assets/audio/thoughts/return_home.wav"),
				"Nunca pensé que fuera a volver a esta casa.")

func _enter_house() -> void:
	entered_house = true
	_show_initial_guidance.call_deferred()

func _show_initial_guidance() -> void:
	if Intro.recap_pending:
		Intro.recap_pending = false
		_think("recap")
		var recap_stream := THOUGHTS.recap[0] as AudioStream
		var wait_time := maxf(2.5, recap_stream.get_length() + 0.7) if recap_stream else 9.0
		await get_tree().create_timer(wait_time, false).timeout
	else:
		await get_tree().create_timer(0.8, false).timeout
	if Layout.inside(player_body.position) and not flags.fuse_found and hud.active_message_text.is_empty():
		hud.show_message("WASD: moverte · mouse: mirar · F: linterna · E: interactuar.", 4.0)

func _think(key: String) -> void:
	var thought: Array = THOUGHTS[key]
	player_body.narrate_thought(thought[0], thought[1])

func _objective() -> String:
	if not flags.fuse_found: return "fuse"
	if not flags.power_restored: return "power"
	if not flags.first_warning_heard: return ""
	if not flags.study_discovered: return "study"
	if not flags.research_note_read: return "notes"
	if not flags.correct_frequency_found: return "tune"
	if not flags.photographs_examined: return "photo"
	if not flags.hidden_access_revealed: return "button"
	return "stairs"

func _process(delta: float) -> void:
	if flags.chapter_completed or not entered_house or not Layout.inside(player_body.position):
		return
	if Layout.STUDY.has_point(Vector2(player_body.position.x, player_body.position.z)):
		flags.study_discovered = true
	var objective := _objective()
	if objective != hint_objective:
		hint_objective = objective
		hint_elapsed = 0.0
		hint_level = 0
	if photo_view or objective.is_empty() or hint_level >= 2 or is_instance_valid(reveal):
		return
	if not hud.active_message_text.is_empty() or hidden_radio.voice_player.playing or player_body.thought_voice.playing:
		return
	hint_elapsed += delta
	if hint_elapsed >= 45.0:
		var key: String = HINTS[objective][hint_level]
		_think("seen" if key == "photo" and saw_photo else key)
		hint_elapsed = 0.0
		hint_level += 1

func on_first_warning() -> void:
	if flags.first_warning_heard or not flags.power_restored:
		return
	flags.first_warning_heard=true
	var lamp:=get_parent().get_node_or_null("CeilingLamp/Light") as OmniLight3D
	if lamp:
		var tween:=create_tween()
		tween.tween_property(lamp,"light_energy",0.15,0.1)
		tween.tween_property(lamp,"light_energy",2.7,0.12).set_delay(0.12)
		tween.tween_property(lamp,"light_energy",0.0,0.08).set_delay(0.4)
		tween.tween_property(lamp,"light_energy",2.7,0.7).set_delay(0.3)

func _play_first_warning_after_power() -> void:
	await get_tree().create_timer(1.0, false).timeout
	if not is_inside_tree() or not flags.power_restored or flags.first_warning_heard:
		return
	if is_instance_valid(hidden_radio):
		hidden_radio.play_first_warning()
		_start_reveal()

func on_hidden_radio_interacted() -> void:
	flags.study_discovered = true
	if not flags.power_restored:
		hud.show_message("El receptor está apagado.")
	elif not flags.first_warning_heard:
		hud.show_message("Se oye un zumbido.")
	elif not flags.research_note_read:
		hud.show_message("Hay marcas a lápiz en el dial. ¿Dónde anotaron las frecuencias?")
	elif flags.correct_frequency_found:
		hud.show_message("La señal se perdió." if flags.photographs_examined else CHAPTER_TRANSMISSION.subtitles)
	else:
		_open_radio()

func _input(event: InputEvent) -> void:
	if photo_view:
		if event.is_action_pressed("interact") or event.is_action_pressed("ui_cancel"):
			_close_photo(event.is_action_pressed("interact"))
			get_viewport().set_input_as_handled()
		return
	if is_instance_valid(reveal):
		if event is InputEventKey and event.pressed and event.keycode in [KEY_SPACE, KEY_ENTER]:
			_finish_reveal()
			get_viewport().set_input_as_handled()
		return
	if not radio_open:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_LEFT or event.keycode == KEY_A:
			tuned_frequency = maxf(87.5, tuned_frequency - 0.1)
			_update_radio_feedback()
			get_viewport().set_input_as_handled()
		elif event.keycode == KEY_RIGHT or event.keycode == KEY_D:
			tuned_frequency = minf(90.0, tuned_frequency + 0.1)
			_update_radio_feedback()
			get_viewport().set_input_as_handled()
		elif event.keycode == KEY_ESCAPE or event.keycode == KEY_ENTER:
			_close_radio()
			get_viewport().set_input_as_handled()

var safeguards := true

func _physics_process(_delta: float) -> void:
	if not entered_house and Layout.ENTRY.has_point(Vector2(player_body.position.x, player_body.position.z)):
		_enter_house()
	if not safeguards:
		return
	if not Layout.playable(player_body.position):
		recoveries += 1
		push_warning("Outside house at %s" % player_body.position)
		player_body.position = last_safe
		player_body.velocity = Vector3.ZERO
	elif player_body.is_on_floor():
		last_safe = player_body.position

func _wall(n: String, x: float, z: float, w: float, d: float, bottom := 0.0) -> void:
	_box(n, Vector3(x,(Layout.HEIGHT+bottom)/2,z), Vector3(w,Layout.HEIGHT-bottom,d),MAT_WALL)
	if bottom != 0:
		return
	for trim in [Vector2(.06,.12),Vector2(2.69,.07)]:
		_add_box_visual(self,n+"Trim",Vector3(x,trim.x,z),Vector3(w+.04,trim.y,d+.04),MAT_WOOD)

func _slab(n: String, area: Rect2) -> void:
	var center := area.get_center()
	var size := Vector3(area.size.x,.2,area.size.y)
	_box(n+" floor",Vector3(center.x,-.1,center.y),size,MAT_FLOOR)
	_box(n+" ceiling",Vector3(center.x,Layout.HEIGHT+.1,center.y),size,MAT_CEILING)

func _doorway(label: String, center: Vector3, axis: Vector3, start: float, end: float) -> void:
	var normal := Vector3(axis.z,0,axis.x)
	var span := center.dot(axis)
	for signum in [-1,1]:
		var edge := start if signum < 0 else end
		var length := absf(edge-span)-.5
		var pos: Vector3 = center + axis*signum*(.5+length/2)
		var size := axis*length+normal*.15
		_wall(label+str(signum),pos.x,pos.z,size.x,size.z)
		for face in [-1,1]:
			var jamb: Vector3 = center + axis*signum*.535 + normal*face*.09
			_add_box_visual(self,label+"Casing",jamb+Vector3.UP*1.05,axis*.07+normal*.045+Vector3.UP*2.1,MAT_WOOD)
		var lintel: Vector3 = center + normal*signum*.09 + Vector3.UP*2.14
		_add_box_visual(self,label+"Lintel",lintel,axis*1.14+normal*.045+Vector3.UP*.08,MAT_WOOD)
	var header := axis + normal*.15
	_wall(label+" header",center.x,center.z,header.x,header.z,2.1)

func _build_wings() -> void:
	_slab("Hall",Layout.HALL.grow_side(SIDE_LEFT,.15))
	_slab("Kitchen",Layout.KITCHEN)
	_slab("Study",Layout.STUDY.grow_side(SIDE_BOTTOM,.15))
	_wall("Kitchen west",-3.125,-5,.25,5)
	_wall("Kitchen back",-1.175,-7.575,4.15,.15)
	_wall("Study west",-2.175,-9.725,.25,4.15)
	_wall("Study back",.45,-11.775,5.5,.25)
	_wall("Study east",3.075,-9.425,.25,4.45)
	_doorway("Study",Vector3(Layout.DOOR,0,-7.575),Vector3.RIGHT,.9,2.95)
	_doorway("Kitchen",Vector3(1.275,0,-4.9),Vector3.BACK,-7.5,-2.5)
	_wall("Gallery",3.075,-4.15,.25,3.3)
	_wall("Panel header",3.075,-6.5,.25,1.4,2.1)
	_box("Service landing",Vector3(3.675,-.1,-6.5),Vector3(1.45,.2,1.4),MAT_STONE)
	_box("Service ceiling",Vector3(5.325,2.9,-6.5),Vector3(4.75,.2,1.4),MAT_CEILING)
	_wall("Service north",5.45,-7.325,4.5,.25,-1.1)
	_wall("Service south",5.45,-5.675,4.5,.25,-1.1)
	_wall("Service end",7.825,-6.5,.25,1.9,-1.1)
	# Secondary perimeter behind the exterior masonry.
	for span: Vector4 in [Vector4(-3.35,-2.6,.1,10.5),
			Vector4(-2.7,-7.85,1.5,.1),Vector4(-2.4,-10,.1,4.4),Vector4(.5,-12,6,.1),
			Vector4(3.35,-9.7,.1,4.7),Vector4(5.7,-7.55,4.8,.1),Vector4(8,-6.5,.1,2.2),
			Vector4(5.7,-5.45,4.8,.1),Vector4(3.35,-1.45,.1,8.2)]:
		var guard := StaticBody3D.new()
		guard.name = "Perimeter"
		guard.position = Vector3(span.x,.8,span.y)
		var col := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = Vector3(span.z,4,span.w)
		col.shape = shape
		guard.add_child(col)
		add_child(guard)
		guard.add_to_group("perimeter")
	_build_stairs()
	_build_kitchen_table()
	_build_kitchen_dressing()
	_build_study_desk()
	for seat: Vector3 in [Layout.TABLE+Vector3(.42,0,.83), Layout.TABLE+Vector3(-.42,0,-.77), Layout.DESK+Vector3(-.45,0,1.1)]:
		var chair := preload("res://scenes/environment/chair.tscn").instantiate() as StaticBody3D
		chair.position = seat
		if seat.z < Layout.TABLE.z and seat.z > -7.5:
			chair.rotation.y = PI
		add_child(chair)
	_box("Study bookcase",Vector3(-1.86,1,-9.32),Vector3(.38,2,2.25),MAT_WOOD)
	for shelf in 4:
		for book in 13:
			var h := .25 + .03*((book*7+shelf)%5)
			var pos := Vector3(-1.65,.1+shelf*.47+h*.5,-10.28+book*.155)
			_add_box_visual(self,"Journal",pos,Vector3(.13,h,.12),[MAT_WOOD,MAT_PAPER,MAT_OUTDOOR_WOOD][(book+shelf)%3])
		_add_box_visual(self,"Shelf",Vector3(-1.64,.08+shelf*.47,-9.32),Vector3(.19,.04,2.25),MAT_WOOD)
	for p in [Vector3(-1.8,2.55,-4), Vector3(.1,2.55,-6.4)]:
		_add_practical_light(p,"kitchen")
	_add_practical_light(Vector3(2.15,2.55,-6.4),"hall")
	for p in [Vector3(-.7,2.55,-10), Vector3(1.85,2.55,-9), Vector3(4.4,2.55,-6.5)]:
		_add_practical_light(p,"other")
	for mesh in find_children("*", "MeshInstance3D", true, false):
		var instance := mesh as MeshInstance3D
		if instance != null and _batching_static_visuals and not static_batch_meshes.has(instance):
			static_batch_meshes.append(instance)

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
	if _batching_static_visuals:
		static_batch_meshes.append(mesh)
	var collision:=CollisionShape3D.new(); var shape:=BoxShape3D.new(); shape.size=s; collision.shape=shape; body.add_child(collision); add_child(body)

func _add_practical_light(p: Vector3, zone: String) -> void:
	var light:=OmniLight3D.new()
	light.position=p
	light.light_color=Color(1.0,.69,.42)
	light.light_energy=0.0
	light.omni_range=4.6
	light.omni_attenuation=1.35
	light.distance_fade_enabled=true
	light.distance_fade_begin=9.0
	light.distance_fade_length=3.0
	light.shadow_enabled=false
	light.add_to_group("graphics_quality_light")
	add_child(light)
	power_lights.append(light)
	light.set_meta("zone", zone)
	if not bulb_materials.has(zone):
		var power_bulb_material: StandardMaterial3D
		power_bulb_material=StandardMaterial3D.new()
		power_bulb_material.albedo_color=Color(1.0,.72,.48)
		power_bulb_material.emission_enabled=true
		power_bulb_material.emission=Color(1.0,.48,.2)
		power_bulb_material.emission_energy_multiplier=0.0
		bulb_materials[zone] = power_bulb_material
	var bulb:=MeshInstance3D.new()
	bulb.name="PracticalBulb"
	bulb.position=p
	bulb.mesh=_sphere_mesh(.055,.11,8,6)
	bulb.material_override=bulb_materials[zone]
	bulb.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(bulb)
	if _batching_static_visuals:
		static_batch_meshes.append(bulb)

func _set_scene_lighting(powered: bool) -> void:
	_light_level(1.0 if powered else 0.0)

func _light_level(level: float) -> void:
	var levels := {"kitchen": level, "hall": smoothstep(.25, 1, level), "other": smoothstep(.65, 1, level)}
	for light in power_lights:
		light.light_energy = 3.2 * levels[light.get_meta("zone")]
		light.visible = light.light_energy > 0
	for zone in bulb_materials:
		bulb_materials[zone].emission_energy_multiplier = 2.2 * levels[zone]
	level = levels.other
	var powered := level > 0.0
	var main := get_parent()
	if main == null:
		return
	var scene_light_levels := {
		"CeilingLamp/Light": 2.7,
		"Exterior/PorchLight": 2.1,
		"LightingRig/Moonlight": 1.5,
		"LightingRig/WindowFill": 0.8,
		"LightingRig/CorridorFill": 1.25,
	}
	for path in scene_light_levels:
		var light := main.get_node_or_null(path) as Light3D
		if light:
			var minimum := .35 if path == "LightingRig/Moonlight" else 0.0
			light.light_energy = lerpf(minimum, float(scene_light_levels[path]), level)
			light.visible = light.light_energy > 0
	var environment_node := main.get_node_or_null("WorldEnvironment") as WorldEnvironment
	if environment_node and environment_node.environment:
		var env := environment_node.environment
		env.ambient_light_energy = lerpf(.07, .18, level)
		env.ambient_light_color = Color(.72,.83,1).lerp(Color(.3,.36,.49), level)
		env.tonemap_exposure = lerpf(2.6, 1.25, level)
	_set_emission(main.get_node_or_null("CeilingLamp/Bulb"),powered,5.2 * level)
	_set_emission(main.get_node_or_null("CeilingLamp/Filament"),powered,5.2 * level)
	_set_emission(main.get_node_or_null("LightingRig/CorridorBulb"),powered,4.0 * level)
	_set_emission(main.get_node_or_null("Exterior/PorchGlass"), powered, 3.0 * level)

func _set_emission(node: Node, enabled: bool, energy: float) -> void:
	var mesh := node as MeshInstance3D
	if mesh == null or mesh.mesh == null:
		return
	var source := mesh.material_override as StandardMaterial3D
	if source != null:
		if not mesh.has_meta("_chapter_emission_initialized"):
			source=source.duplicate() as StandardMaterial3D
			mesh.material_override=source
			mesh.set_meta("_chapter_emission_initialized", true)
		source.emission_enabled=enabled
		source.emission_energy_multiplier=energy if enabled else 0.0
		return
	# Scene-authored fixtures use per-surface overrides, so duplicate those too
	# instead of leaving an unpowered bulb visibly glowing at game start.
	for surface in mesh.mesh.get_surface_count():
		var surface_material := mesh.get_surface_override_material(surface) as StandardMaterial3D
		if surface_material == null:
			surface_material=mesh.mesh.surface_get_material(surface) as StandardMaterial3D
		if surface_material == null:
			continue
		if not mesh.has_meta("_chapter_emission_initialized"):
			surface_material=surface_material.duplicate() as StandardMaterial3D
			mesh.set_surface_override_material(surface,surface_material)
		surface_material.emission_enabled=enabled
		surface_material.emission_energy_multiplier=energy if enabled else 0.0
	mesh.set_meta("_chapter_emission_initialized", true)

func _add_prop(n: String, p: Vector3, prompt: String, message: String, key: String) -> StaticBody3D:
	var prop := StaticBody3D.new(); prop.name=n; prop.position=p; prop.set_script(InteractableScript)
	prop.set_meta("prompt",prompt); prop.set_meta("line",message); prop.set_meta("key",key); prop.set_meta("owner",self)
	var shape_size := Vector3(.55,.4,.35)
	var collider_offset := Vector3.ZERO
	match key:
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
			shape_size = Vector3(1.4, .1, .9)
			_add_cylinder(prop, "SecondPlate", Vector3(.43,-.04,.21), .14, .018, Color(.45,.41,.34))
		"hall_explored":
			shape_size = Vector3(.5,.55,.42)
			_build_clock(prop)
		"photographs_examined", "brian_photo":
			shape_size = Vector3(.1, .5, .64)
			_build_photo(prop, FAMILY_PHOTO if key == "photographs_examined" else BRIAN_PHOTO)
		"hidden_button":
			shape_size=Vector3(.16,.18,.16); _build_hidden_button(prop)
			prop.visible=false
		"fuse_found":
			shape_size=Vector3(.3,.2,.22); _build_fuse(prop)
		"fuse_box":
			shape_size=Vector3(.3,.62,.5); collider_offset=Vector3(-.35,0,0); _build_fuse_box(prop)
		"research_note_read":
			shape_size=Vector3(.5,.1,.42); _build_document(prop,"research_note")
		"hidden_access_revealed":
			shape_size=Vector3(.25,2.1,1.4); _build_hidden_panel(prop)
		"chapter_completed":
			shape_size=Vector3(.65,.55,.45)
			prop.collision_layer=2; prop.collision_mask=0
			var marker := MeshInstance3D.new(); marker.mesh=UVMeshFactory.make_box(Vector3(.42,.12,.34))
			marker.material_override=MAT_STONE; prop.add_child(marker)
	var col:=CollisionShape3D.new(); col.name="CollisionShape3D"; var shape:=BoxShape3D.new(); shape.size=shape_size
	col.position=collider_offset; col.shape=shape; prop.add_child(col)
	if key == "photographs_examined":
		family_photographs_collision=col
	elif key == "hidden_button":
		hidden_button_collision=col
		col.disabled=true
	add_child(prop)
	return prop

func _build_clock(prop: Node3D) -> void:
	_add_cylinder(prop,"ClockCase",Vector3(.28,0,0),.245,.055,Color(.12,.09,.065),Vector3(0,0,-PI/2),0.0,MAT_WOOD)
	_add_cylinder(prop,"ClockBezel",Vector3(.245,0,0),.221,.018,Color(.48,.34,.17),Vector3(0,0,-PI/2),0.0,MAT_BRASS)
	_add_cylinder(prop,"ClockFace",Vector3(.228,0,0),.202,.012,Color(.65,.56,.39),Vector3(0,0,-PI/2),0.0,MAT_PAPER)
	for i in 12:
		var angle := TAU*float(i)/12.0
		_add_box_visual(prop,"HourMark%d"%i,Vector3(.218,cos(angle)*.166,sin(angle)*.166),Vector3(.012,.035,.009),_mat(Color(.17,.13,.09),.8),Vector3(angle,0,0))
	_add_box_visual(prop,"ClockHourHand",Vector3(.209,.035,-.01),Vector3(.012,.095,.014),_mat(Color(.13,.1,.07),.75),Vector3(.25,0,0))
	_add_box_visual(prop,"ClockMinuteHand",Vector3(.207,.065,.018),Vector3(.009,.135,.012),_mat(Color(.13,.1,.07),.75),Vector3(-.55,0,0))
	_add_sphere(prop,"ClockPin",Vector3(.196,0,0),.022,Color(.58,.39,.17),Vector3(.012,.022,.022))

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

func _inspect_photo(family: bool) -> void:
	player_body.stop_thought()
	add_to_group("modal_interaction")
	photo_view = PHOTO_VIEW.instantiate()
	add_child(photo_view)
	photo_view.get_node("Print").texture = FAMILY_PHOTO if family else BRIAN_PHOTO
	can_move_frame = family and flags.correct_frequency_found and not flags.hidden_button_found
	var caption := ""
	if family:
		saw_photo = true
		caption = "Mamá, papá y yo. ¿Quién dibujó a alguien más a mi lado?"
	else:
		saw_brian_photo = true
		caption = "Ese día en el río estaba solo. Me acuerdo de este banco."
	if saw_photo and saw_brian_photo:
		caption = "La misma tinta azul en las dos fotos. Siempre a mi lado."
	photo_view.get_node("Caption").text = caption
	photo_view.get_node("Action").text = "[E] Mover el marco     [Esc] Volver" if can_move_frame else "[E] Volver"

func _close_photo(confirm: bool) -> void:
	photo_view.queue_free()
	photo_view = null
	remove_from_group("modal_interaction")
	if confirm and can_move_frame:
		flags.photographs_examined = true
		_reveal_hidden_button()
		hud.show_message("Hay una marca en la pared, justo donde estaba el marco.")

func _build_fuse(prop: Node3D) -> void:
	_add_cylinder(prop,"GlassFuse",Vector3.ZERO,.018,.075,Color(.72,.68,.55),Vector3(PI/2,0,0))
	for end in [-1,1]:
		_add_cylinder(prop,"MetalEnd%d"%end,Vector3(0,0,float(end)*.039),.019,.014,Color(.42,.38,.29),Vector3(PI/2,0,0),0.0,MAT_BRASS)
	_add_box_visual(prop,"PaperWrap",Vector3(0,.02,.005),Vector3(.056,.008,.027),_mat(Color(.68,.58,.4),1.0),Vector3(0,.08,0))
	_add_box_visual(prop,"InkMark",Vector3(0,.025,.005),Vector3(.014,.002,.019),_mat(Color(.24,.18,.12),.95))

func _build_fuse_box(prop: Node3D) -> void:
	_add_box_visual(prop,"Cabinet",Vector3(-.38,0,0),Vector3(.1,.55,.4),MAT_METAL)
	_add_box_visual(prop,"DoorInset",Vector3(-.322,0,0),Vector3(.018,.47,.33),MAT_METAL)
	_add_box_visual(prop,"Label",Vector3(-.309,.13,0),Vector3(.006,.1,.19),MAT_PAPER)
	for i in 4:
		_add_box_visual(prop,"FuseSlot%d"%i,Vector3(-.305,.015,-.105+float(i)*.07),Vector3(.008,.05,.042),_mat(Color(.12,.14,.13),.75,.2))
		_add_sphere(prop,"Fastener%d"%i,Vector3(-.302,-.22 if i<2 else .22,-.14 if i%2==0 else .14),.5,Color(.62,.5,.31),Vector3(.01,.014,.014))
	_add_box_visual(prop,"Handle",Vector3(-.29,-.1,.125),Vector3(.018,.11,.035),MAT_BRASS,Vector3(0,0,-.14))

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
		_add_box_visual(prop,"LooseNote",Vector3(0,0,0),Vector3(.29,.01,.25),paper,Vector3(0,0,-.035))
		for row in 4:
			_add_box_visual(prop,"Handwriting%d"%row,Vector3(-.01,.008,-.065+float(row)*.04),Vector3(.19 if row%2==0 else .14,.002,.005),ink,Vector3(0,0,-.05))
		_add_box_visual(prop,"RedUnderline",Vector3(.015,.01,.036),Vector3(.13,.002,.004),_mat(Color(.4,.17,.12),.9),Vector3(0,0,.04))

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
	instance.mesh=_cylinder_mesh(radius,height,16)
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
		mesh.top_radius=radius; mesh.bottom_radius=radius; mesh.height=height; mesh.radial_segments=segments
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

func _build_kitchen_table() -> void:
	var table := StaticBody3D.new(); table.name="OldTable"; table.position=Layout.TABLE
	var wood: Material = MAT_WOOD
	_add_box_visual(table,"WornTop",Vector3(0,.77,0),Vector3(1.62,.09,1.08),wood)
	_add_box_visual(table,"ApronFront",Vector3(0,.68,.47),Vector3(1.43,.13,.07),wood)
	_add_box_visual(table,"ApronBack",Vector3(0,.68,-.47),Vector3(1.43,.13,.07),wood)
	for x_side in [-1,1]:
		for z_side in [-1,1]:
			_add_box_visual(table,"Leg%d_%d"%[x_side,z_side],Vector3(float(x_side)*.71,.37,float(z_side)*.46),Vector3(.1,.74,.1),wood)
		_add_box_visual(table,"SideApron%d"%x_side,Vector3(float(x_side)*.69,.68,0),Vector3(.07,.13,.84),wood)
	var collision := CollisionShape3D.new(); var shape := BoxShape3D.new(); shape.size=Vector3(1.62,.09,1.08)
	collision.position=Vector3(0,.77,0); collision.shape=shape; table.add_child(collision); add_child(table)

func _build_kitchen_dressing() -> void:
	# A worn counter run makes the room read as a kitchen and frames the small table as a place someone used.
	var counter := StaticBody3D.new(); counter.name="KitchenCounter"; counter.position=Vector3(-.9,0,-2.84); add_child(counter)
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
	# The second plate is part of the optional dinner interaction.
	var notebook := Node3D.new(); notebook.name="KitchenNotebook"; notebook.position=Layout.TABLE + Vector3(.02,.834,-.03); add_child(notebook)
	_add_box_visual(notebook,"WornCover",Vector3.ZERO,Vector3(.43,.018,.34),MAT_WOOD)
	_add_box_visual(notebook,"PageBlock",Vector3(0,.01,0),Vector3(.405,.012,.32),MAT_PAPER)
	_add_box_visual(notebook,"Spine",Vector3(0,.01,-.165),Vector3(.025,.018,.34),MAT_WOOD)
	var mug := Node3D.new(); mug.name="KitchenMug"; mug.position=Layout.TABLE + Vector3(.62,.815,-.28); add_child(mug)
	_add_cylinder(mug,"CeramicCup",Vector3(0,.052,0),.052,.104,Color(.39,.34,.27))
	_add_cylinder(mug,"Coffee",Vector3(0,.105,0),.043,.004,Color(.12,.085,.052))
	_add_cylinder(mug,"GlazedRim",Vector3(0,.107,0),.054,.009,Color(.57,.49,.36),Vector3.ZERO,.08)
	var plate := MeshInstance3D.new(); plate.name="ChippedPlate"; plate.position=Layout.TABLE + Vector3(-.4,.822,.3)
	var plate_mesh := CylinderMesh.new(); plate_mesh.top_radius=.14; plate_mesh.bottom_radius=.14; plate_mesh.height=.018; plate_mesh.radial_segments=24
	plate.mesh=plate_mesh; plate.material_override=_mat(Color(.45,.41,.34),.83); add_child(plate)
	for i in 5:
		_add_sphere(self,"BreadCrumb%d"%i,Layout.TABLE + Vector3(-.36+float(i%3)*.035,.833,.28+float(i/3)*.035),.5,Color(.36,.22,.11),Vector3(.008,.003,.006))

func _build_study_desk() -> void:
	var desk := StaticBody3D.new(); desk.name="StudyDesk"; desk.position=Layout.DESK
	var wood: Material = MAT_WOOD
	_add_box_visual(desk,"DeskTop",Vector3(0,.78,0),Vector3(2.4,.1,1.5),wood)
	_add_box_visual(desk,"FrontApron",Vector3(0,.68,.64),Vector3(2.2,.16,.09),wood)
	for x_side in [-1,1]:
		for z_side in [-1,1]:
			_add_box_visual(desk,"Leg%d_%d"%[x_side,z_side],Vector3(float(x_side)*1.08,.37,float(z_side)*.63),Vector3(.11,.74,.11),wood)
	for drawer in 2:
		var x := -.52+float(drawer)*.55
		_add_box_visual(desk,"Drawer%d"%drawer,Vector3(x,.67,.696),Vector3(.47,.12,.018),MAT_WOOD)
		_add_cylinder(desk,"DrawerPull%d"%drawer,Vector3(x,.67,.715),.018,.022,Color(.48,.36,.2),Vector3(PI/2,0,0),0.0,MAT_BRASS)
	var collision := CollisionShape3D.new(); var shape := BoxShape3D.new(); shape.size=Vector3(2.4,.1,1.5)
	collision.position=Vector3(0,.78,0); collision.shape=shape; desk.add_child(collision); add_child(desk)

func _build_stairs() -> void:
	var tread_material: Material = MAT_FLOOR
	var wear_material: Material = MAT_OUTDOOR_WOOD
	var riser_material: Material = MAT_WOOD
	for step in 6:
		var x := 4.4+float(step)*.4
		var top_y := -float(step)*.16
		var z := -6.5
		_add_box_visual(self,"StairTread%d"%step,Vector3(x+(.1 if step==0 else (-.1 if step==5 else 0.0)),top_y-.06,z),Vector3(.2 if step in [0,5] else .4,.12,1.4),tread_material)
		_add_box_visual(self,"TreadWear%d"%step,Vector3(x,top_y+.004,z),Vector3(.36,.008,1.12),wear_material)
		if step < 5:
			_add_box_visual(self,"StairRiser%d"%step,Vector3(x+.2,top_y-.08,z),Vector3(.035,.16,1.4),riser_material)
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
	add_child(ramp_body)
	_box("Basement landing",Vector3(7.05,-.88,-6.5),Vector3(1.3,.16,1.4),MAT_STONE)
	var rail_material: Material = MAT_WOOD
	for side in [-1,1]:
		var side_z := -6.5+float(side)*.67
		_add_box_visual(self,"StairHandrail%d"%side,Vector3(5.4,.4,side_z),Vector3(2.5,.06,.06),rail_material,Vector3(0,0,-.322))

func handle_prop(key: String, _prompt: String, line: String) -> void:
	if flags.chapter_completed:
		return
	match key:
		"fuse_box":
			if flags.power_restored:
				line = "La corriente volvió."
			elif flags.fuse_found:
				player_body.stop_thought()
				flags.power_restored = true
				_restore_power()
				_play_first_warning_after_power()
				return
			else:
				line = "Falta un fusible. El soporte está vacío."
		"fuse_found":
			if flags.fuse_found: return
			flags.fuse_found = true
			spare_fuse_body.queue_free()
			line = "Un fusible de repuesto. El filamento está intacto."
		"research_note_read":
			flags.study_discovered = true
			if not flags.first_warning_heard:
				line = "Reconozco la letra de los dos. Con esta luz apenas distingo las cifras."
			elif not flags.research_note_read:
				flags.research_note_read = true
				flags.radio_tuning_unlocked = true
				_think("parents")
				hud.show_message(THOUGHTS.parents[1] + "\n«03:17 — 88,7 MHz» · «Otra vez a las 03:17 — 88,7 MHz»", maxf(9.0, player_body.thought_voice.stream.get_length() + 0.5))
				return
			else:
				line = "Dos fechas distintas. La misma hora y la misma señal. 03:17 — 88,7 MHz."
		"photographs_examined", "brian_photo":
			_inspect_photo(key == "photographs_examined")
			return
		"hidden_button":
			if not flags.hidden_button_found or flags.hidden_access_revealed: return
			_reveal_hidden_access()
			line = "Una nota pegada al panel dice «Ya no podemos apagarla»."
		"hidden_access_revealed":
			line = "Una junta en la madera. No hay cerradura ni manija."
		"chapter_completed":
			if not flags.hidden_access_revealed: return
			flags.chapter_completed = true
			player_body.stop_thought()
			_play_ending()
			return
		"hall_explored":
			flags.hall_explored = true
	player_body.stop_thought()
	hud.show_message(line)

func _reveal_hidden_access() -> void:
	flags.hidden_access_revealed=true
	if is_instance_valid(hidden_button_body):
		hidden_button_body.collision_layer=0
		hidden_button_body.collision_mask=0
		hidden_button_body.queue_free()
		hidden_button_body=null
		hidden_button_collision=null
	if not is_instance_valid(hidden_panel_body):
		hidden_panel_body=null
		return
	# Keep a stationary barrier until the sliding leaf clears the opening.
	var gate := StaticBody3D.new()
	gate.position = hidden_panel_body.position
	add_child(gate)
	hidden_panel_body.get_node("CollisionShape3D").reparent(gate)
	var panel_to_move := hidden_panel_body
	hidden_panel_body=null
	var open_position := panel_to_move.position + Vector3(0, 0, -1.45)
	var tween := create_tween()
	tween.tween_property(panel_to_move, "position", open_position, 0.85) \
		.set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_IN_OUT)
	tween.tween_callback(panel_to_move.queue_free)
	tween.tween_callback(gate.queue_free)

func _reveal_hidden_button() -> void:
	if flags.hidden_button_found:
		return
	flags.hidden_button_found=true
	if is_instance_valid(family_photographs_collision):
		family_photographs_collision.disabled=true
	if is_instance_valid(family_photographs_body):
		var shifted_position := family_photographs_body.position + Vector3(0, 0, 0.55)
		var tween := create_tween()
		tween.tween_property(family_photographs_body, "position:z", -.018, .12).as_relative()
		tween.tween_property(family_photographs_body, "position", shifted_position + Vector3(0,0,.025), 0.45) \
			.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tween.tween_property(family_photographs_body, "position", shifted_position, .14)
	if is_instance_valid(hidden_button_body):
		hidden_button_body.visible=true
	if is_instance_valid(hidden_button_collision):
		hidden_button_collision.disabled=false

func _open_radio() -> void:
	if radio_panel == null:
		_build_radio_ui()
	radio_open=true
	radio_panel.visible=true
	add_to_group("modal_interaction")
	_update_radio_feedback()

func _close_radio() -> void:
	radio_open=false
	if radio_panel: radio_panel.visible=false
	remove_from_group("modal_interaction")

func _build_radio_ui() -> void:
	var layer:=CanvasLayer.new(); layer.layer=20; add_child(layer)
	radio_panel=PanelContainer.new(); radio_panel.set_anchors_preset(Control.PRESET_CENTER); radio_panel.position=Vector2(-250,-140); radio_panel.size=Vector2(500,280); radio_panel.visible=false; layer.add_child(radio_panel)
	var box:=VBoxContainer.new(); box.add_theme_constant_override("separation",16); radio_panel.add_child(box)
	var title:=Label.new(); title.text="RECEPTOR DE ONDA CORTA"; title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; box.add_child(title)
	radio_readout=Label.new(); radio_readout.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; radio_readout.add_theme_font_size_override("font_size",28); box.add_child(radio_readout)
	radio_meter=ProgressBar.new(); radio_meter.max_value=100; radio_meter.show_percentage=false; box.add_child(radio_meter)
	var controls:=Label.new(); controls.text="← / → o A / D: sintonizar\nEnter / Esc: cerrar"; controls.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; box.add_child(controls)

func _update_radio_feedback() -> void:
	if not radio_panel: return
	hidden_radio.set_frequency(tuned_frequency)
	var distance:=absf(tuned_frequency-float(CHAPTER_TRANSMISSION.get("frequency_mhz")))
	var strength:=clampf(1.0-distance/0.75,0.0,1.0)
	var locked:=distance <= float(CHAPTER_TRANSMISSION.get("tolerance_mhz"))
	radio_meter.value=strength*100.0
	radio_readout.text="%.1f MHz   •   %s" % [tuned_frequency, "SEÑAL" if locked else ("INTERFERENCIA" if strength>0.15 else "ESTÁTICA")]
	if locked and not flags.correct_frequency_found and _transmission_conditions_met():
		flags.correct_frequency_found=true
		if is_instance_valid(hidden_radio):
			hidden_radio.play_transmission(str(CHAPTER_TRANSMISSION.get("subtitles")))
		_close_radio()

func _transmission_conditions_met() -> bool:
	for flag in CHAPTER_TRANSMISSION.get("required_flags") as PackedStringArray:
		if not bool(flags.get(flag, false)):
			return false
	return true

func _play_ending() -> void:
	var player := get_parent().get_node("Player")
	player.process_mode = Node.PROCESS_MODE_DISABLED
	player.get_node("UI").hide()
	var layer := CanvasLayer.new()
	layer.name = "ChapterEnding"
	layer.layer = 19 # Keep pause controls above the ending.
	add_child(layer)
	var black := ColorRect.new()
	black.color = Color(0, 0, 0, 0)
	black.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(black)
	var message := Label.new()
	message.text = "Desde abajo: «Brian... ¿estás ahí?»\n\nLa radio se enciende a tu espalda.\n\nNO DEBERÍAS HABER VUELTO."
	message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	message.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	message.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(message)

	var sequence := create_tween()
	sequence.tween_interval(3.0)
	sequence.tween_property(black, "color:a", 1.0, 2.5)
	sequence.tween_interval(2.0)
	sequence.tween_callback(message.hide)
	sequence.tween_callback(get_parent().get_node("PauseMenu").show_chapter_end)

var reveal: Camera3D
var reveal_tween: Tween

func _restore_power() -> void:
	var box := get_node("Fuse box")
	var fuse := Node3D.new()
	box.add_child(fuse)
	_build_fuse(fuse)
	fuse.position = Vector3(-.14,.015,-.035)
	fuse.rotation.x = PI / 2
	var sequence := create_tween()
	sequence.tween_property(fuse, "position:x", -.28, .22)
	sequence.tween_property(box.get_node("Handle"), "rotation:z", .65, .12)
	sequence.tween_method(_light_level, 0.0, .62, .09)
	sequence.tween_method(_light_level, .62, .13, .11)
	sequence.tween_method(_light_level, .13, 1.0, .38).set_trans(Tween.TRANS_SINE)

func _start_reveal() -> void:
	add_to_group("modal_interaction")
	var player := get_parent().get_node("Player")
	player.get_node("UI/Crosshair").hide()
	player.get_node("UI/Prompt").hide()
	reveal = Camera3D.new()
	reveal.fov = 40
	hidden_radio.add_child(reveal)
	reveal.position = Vector3(.15,.29,.73)
	reveal.look_at(hidden_radio.global_position + Vector3(0,.125,.08))
	reveal.make_current()
	hidden_radio.animate_start()
	reveal_tween = create_tween()
	if get_node("/root/Settings").get("camera_motion"):
		reveal_tween.tween_property(reveal, "position", Vector3(.12,.257,.60), 2).set_trans(Tween.TRANS_SINE)
	else:
		reveal_tween.tween_interval(2)
	reveal_tween.tween_callback(_finish_reveal)

func _finish_reveal() -> void:
	if not is_instance_valid(reveal):
		return
	reveal_tween.kill()
	hidden_radio.finish_start()
	var player := get_parent().get_node("Player")
	player.get_node("CameraPivot/Camera3D").make_current()
	player.get_node("UI/Crosshair").show()
	player.get_node("UI/Prompt").show()
	reveal.queue_free()
	reveal = null
	remove_from_group("modal_interaction")
