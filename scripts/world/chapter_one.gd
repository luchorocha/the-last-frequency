extends Node3D
## Chapter one extension. All narrative props use the project's interact(actor)
## contract; chapter flags live here so revisits and repeated inspection are safe.

const InteractableScript = preload("res://scripts/world/chapter_prop.gd")
const CHAPTER_TRANSMISSION = preload("res://resources/transmissions/chapter_one_call.tres")
var flags := {"original_message_heard": false, "first_warning_heard": false,
	"hall_explored": false, "fuse_found": false, "power_restored": false,
	"study_discovered": false, "documents_examined": false, "cassette_played": false,
	"radio_tuning_unlocked": false, "correct_frequency_found": false,
	"photographs_examined": false, "hidden_access_revealed": false, "chapter_completed": false}
var power_lights: Array[OmniLight3D] = []
var power_bulbs: Array[MeshInstance3D] = []
var radio_progress := 0
var inspected_documents: Dictionary = {}
var radio_open := false
var tuned_frequency := 87.5
var radio_panel: PanelContainer
var radio_readout: Label
var radio_meter: ProgressBar
var hidden_panel_body: StaticBody3D
var spare_fuse_body: StaticBody3D
var receiver_display: MeshInstance3D
var generated_materials: Dictionary = {}

func _ready() -> void:
	add_to_group("chapter_progression")
	_build_wings()
	_set_scene_lighting(false)
	_add_prop("Clock", Vector3(3.65, 1.4, -1.5), "Examinar el reloj", "El mecanismo intenta avanzar. Las agujas siguen detenidas.", "hall_explored")
	_add_prop("Family photographs", Vector3(3.65, 1.55, -9.8), "Mirar las fotografías", "Brian entre sus padres. La fecha al dorso está tachada y la luz deja ver una grieta junto al marco.", "photographs_examined")
	spare_fuse_body = _add_prop("Spare fuse", Vector3(-2.7, 0.833, -14.0), "Tomar el fusible", "Un fusible de repuesto, envuelto en papel. Todavía parece utilizable.", "fuse_found")
	_add_prop("Fuse box", Vector3(-3.0, 1.5, -15.2), "Revisar la caja de fusibles", "El circuito del estudio está abierto. [E] de nuevo para instalar el repuesto.", "fuse_box")
	_add_prop("Research note 1", Vector3(-2.35, 0.835, -18.95), "Leer la anotación", "NO ES UNA EMISORA. ESTÁ RESPONDIENDO.", "document_1")
	_add_prop("Research note 2", Vector3(-1.75, 0.835, -19.45), "Leer el cuaderno", "Las transmisiones cambian según el receptor. No siempre dicen lo mismo. Al margen: 88,7; ahí la señal pierde ruido.", "document_2")
	_add_prop("Research note 3", Vector3(-2.45, 0.835, -19.9), "Leer el recorte", "Si escuchás una voz conocida, no respondas.", "document_3")
	_add_prop("Cassette", Vector3(-0.9, 0.84, -20.0), "Reproducir el casete", "[voz grabada, entre estática] No encuentro el origen. La señal llega antes de que... las fechas no coinciden. [respiración femenina breve] ¿Brian? [corte]", "cassette_played")
	_add_prop("Shortwave radio", Vector3(-1.55, 0.95, -20.0), "Sintonizar la radio", "", "tune_radio")
	hidden_panel_body = _add_prop("Hidden panel", Vector3(4.1, 1.05, -11.6), "Examinar el panel", "", "hidden_access_revealed")
	_add_prop("Basement stair", Vector3(6.82, -0.74, -11.6), "Bajar los últimos escalones", "", "chapter_completed")
	_add_phone_intro()

func _process(_delta: float) -> void:
	if radio_open:
		_update_radio_feedback()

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

func _input(event: InputEvent) -> void:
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

func _build_wings() -> void:
	# Extension from the original bedroom corridor. Open thresholds keep navigation legible.
	_box("Hall floor", Vector3(2.5,-0.12,-14.025), Vector3(3,0.24,15.75), Color(0.16,0.11,0.08))
	_box("Hall ceiling", Vector3(2.5,3.08,-14.025), Vector3(3,0.2,15.75), Color(0.13,0.12,0.12))
	# West wall sections leave clear doorways into the kitchen and study.
	_box("Hall west north", Vector3(1,1.5,-8.375), Vector3(.12,3,4.25), Color(0.22,0.2,0.18))
	_box("Hall west middle", Vector3(1,1.5,-16.75), Vector3(.12,3,1.0), Color(0.22,0.2,0.18))
	_box("Hall east north", Vector3(4,1.5,-8.375), Vector3(.12,3,4.25), Color(0.22,0.2,0.18))
	_box("Hall east south", Vector3(4,1.5,-17.25), Vector3(.12,3,9.1), Color(0.22,0.2,0.18))
	_box("Hidden doorway header", Vector3(4,2.55,-11.6), Vector3(.12,.9,2.2), Color(0.22,0.2,0.18))
	_box("Hall end", Vector3(2.5,1.5,-21.8), Vector3(3,3,.12), Color(0.22,0.2,0.18))
	# Kitchen shell; the west, north and south sides close the room. Its east
	# side opens to the hall and its floor overlaps the threshold to avoid seams.
	_box("Kitchen floor", Vector3(-1.22,-.12,-13.875), Vector3(4.56,.24,6.75), Color(.14,.12,.09))
	_box("Kitchen ceiling", Vector3(-1.22,3.08,-13.875), Vector3(4.56,.2,6.75), Color(.13,.12,.11))
	_box("Kitchen west wall", Vector3(-3.5,1.5,-13.875), Vector3(.12,3,6.75), Color(.2,.19,.16))
	_box("Kitchen north wall", Vector3(-1.22,1.5,-10.5), Vector3(4.56,3,.12), Color(.2,.19,.16))
	_box("Kitchen study divider", Vector3(-1.22,1.5,-17.25), Vector3(4.56,3,.12), Color(.2,.19,.16))
	# Study is sealed at its west and far sides, with a flush floor/ceiling join.
	_box("Study floor", Vector3(-1.22,-.12,-19.525), Vector3(4.56,.24,4.55), Color(.12,.1,.08))
	_box("Study ceiling", Vector3(-1.22,3.08,-19.525), Vector3(4.56,.2,4.55), Color(.11,.1,.09))
	_box("Study west wall", Vector3(-3.5,1.5,-19.525), Vector3(.12,3,4.55), Color(.16,.13,.1))
	_box("Study far wall", Vector3(-1.22,1.5,-21.8), Vector3(4.56,3,.12), Color(.16,.13,.1))
	# Small service space behind the newly opened panel; the first steps descend out of sight.
	# Leave a full-width stairwell cutout so the stairs descend below the upper floor.
	_box("Service entry landing", Vector3(4.2,-.12,-10.5), Vector3(.7,.24,4.4), Color(.12,.11,.09))
	_box("Service floor north", Vector3(5.88,-.12,-9.65), Vector3(3.04,.24,2.7), Color(.12,.11,.09))
	_box("Service floor south", Vector3(5.88,-.12,-12.45), Vector3(3.04,.24,.5), Color(.12,.11,.09))
	_box("Service ceiling", Vector3(5.625,3.08,-10.5), Vector3(3.55,.2,4.4), Color(.1,.1,.1))
	_box("Service far wall", Vector3(7.35,.9,-10.5), Vector3(.12,4.2,4.4), Color(.17,.15,.12))
	_box("Service north wall", Vector3(5.625,.9,-8.3), Vector3(3.55,4.2,.12), Color(.17,.15,.12))
	_box("Service south wall", Vector3(5.625,.9,-12.7), Vector3(3.55,4.2,.12), Color(.17,.15,.12))
	_build_stairs()
	_build_kitchen_table()
	_build_kitchen_dressing()
	_build_study_desk()
	for p in [Vector3(2.5,2.76,-8.4), Vector3(2.5,2.76,-13.6), Vector3(2.5,2.76,-19.2),
			Vector3(-1.3,2.76,-12.4), Vector3(-1.3,2.76,-15.6),
			Vector3(-1.3,2.76,-18.4), Vector3(-1.3,2.76,-20.5), Vector3(5.7,2.76,-10.5)]:
		_add_practical_light(p)

func _box(n: String, p: Vector3, s: Vector3, color: Color) -> void:
	var body := StaticBody3D.new(); body.name=n; body.position=p
	var mesh := MeshInstance3D.new(); var m := BoxMesh.new(); m.size=s; mesh.mesh=m
	var mat := StandardMaterial3D.new(); mat.albedo_color=color; mat.roughness=.95; mesh.material_override=mat; body.add_child(mesh)
	var collision:=CollisionShape3D.new(); var shape:=BoxShape3D.new(); shape.size=s; collision.shape=shape; body.add_child(collision); add_child(body)

func _add_practical_light(p: Vector3) -> void:
	var light:=OmniLight3D.new()
	light.position=p
	light.light_color=Color(1.0,.69,.42)
	light.light_energy=0.0
	light.omni_range=7.0
	light.omni_attenuation=1.35
	light.shadow_enabled=false
	light.add_to_group("graphics_quality_light")
	add_child(light)
	power_lights.append(light)
	var bulb:=MeshInstance3D.new()
	bulb.name="PracticalBulb"
	bulb.position=p
	var sphere:=SphereMesh.new(); sphere.radius=.055; sphere.height=.11; bulb.mesh=sphere
	var material:=StandardMaterial3D.new()
	material.albedo_color=Color(1.0,.72,.48)
	material.emission_enabled=true
	material.emission=Color(1.0,.48,.2)
	material.emission_energy_multiplier=0.0
	bulb.material_override=material
	add_child(bulb)
	power_bulbs.append(bulb)

func _set_scene_lighting(powered: bool) -> void:
	for light in power_lights:
		light.light_energy=3.2 if powered else 0.0
	for bulb in power_bulbs:
		var material := bulb.material_override as StandardMaterial3D
		if material:
			material.emission_energy_multiplier=2.2 if powered else 0.0
	var main := get_parent()
	if main == null:
		return
	var scene_light_levels := {
		"CeilingLamp/Light": 2.7,
		"LightingRig/Moonlight": 1.5,
		"LightingRig/WindowFill": 0.8,
		"LightingRig/CorridorFill": 1.25,
	}
	for path in scene_light_levels:
		var light := main.get_node_or_null(path) as Light3D
		if light:
			light.light_energy=float(scene_light_levels[path]) if powered else 0.0
	var environment_node := main.get_node_or_null("WorldEnvironment") as WorldEnvironment
	if environment_node and environment_node.environment:
		environment_node.environment.ambient_light_energy=.16 if powered else 0.0
	_set_emission(main.get_node_or_null("CeilingLamp/Bulb"),powered,5.2)
	_set_emission(main.get_node_or_null("CeilingLamp/Filament"),powered,5.2)
	_set_emission(main.get_node_or_null("LightingRig/CorridorBulb"),powered,4.0)
	_set_emission(main.get_node_or_null("Radio/UVCorrection/PowerIndicator"),powered,1.8)
	if receiver_display:
		var display_material := receiver_display.material_override as StandardMaterial3D
		if display_material:
			display_material.emission_enabled=powered
			display_material.emission=Color(.24,.27,.16)
			display_material.emission_energy_multiplier=.35 if powered else 0.0

func _set_emission(node: Node, enabled: bool, energy: float) -> void:
	var mesh := node as MeshInstance3D
	if mesh == null or mesh.mesh == null:
		return
	var source := mesh.material_override as StandardMaterial3D
	if source != null:
		var material := source.duplicate() as StandardMaterial3D
		material.emission_enabled=enabled
		material.emission_energy_multiplier=energy if enabled else 0.0
		mesh.material_override=material
		return
	# Scene-authored fixtures use per-surface overrides, so duplicate those too
	# instead of leaving an unpowered bulb visibly glowing at game start.
	for surface in mesh.mesh.get_surface_count():
		var surface_source := mesh.get_surface_override_material(surface) as StandardMaterial3D
		if surface_source == null:
			surface_source=mesh.mesh.surface_get_material(surface) as StandardMaterial3D
		if surface_source == null:
			continue
		var surface_material := surface_source.duplicate() as StandardMaterial3D
		surface_material.emission_enabled=enabled
		surface_material.emission_energy_multiplier=energy if enabled else 0.0
		mesh.set_surface_override_material(surface,surface_material)

func _add_prop(n: String, p: Vector3, prompt: String, message: String, key: String) -> StaticBody3D:
	var prop := StaticBody3D.new(); prop.name=n; prop.position=p; prop.set_script(InteractableScript)
	prop.set_meta("prompt",prompt); prop.set_meta("line",message); prop.set_meta("key",key); prop.set_meta("owner",self)
	var shape_size := Vector3(.55,.4,.35)
	var collider_offset := Vector3.ZERO
	match key:
		"hall_explored", "photographs_examined":
			if n == "Clock":
				shape_size=Vector3(.5,.55,.42); _build_clock(prop)
			else:
				shape_size=Vector3(.85,.8,.9); _build_family_photographs(prop)
		"fuse_found":
			shape_size=Vector3(.3,.2,.22); _build_fuse(prop)
		"fuse_box":
			shape_size=Vector3(.3,.62,.5); collider_offset=Vector3(-.35,0,0); _build_fuse_box(prop)
		"document_1", "document_2", "document_3":
			shape_size=Vector3(.5,.1,.42); _build_document(prop,key)
		"cassette_played":
			shape_size=Vector3(.22,.1,.16); _build_cassette(prop)
		"tune_radio":
			shape_size=Vector3(.58,.32,.43); _build_shortwave_radio(prop)
		"hidden_access_revealed":
			shape_size=Vector3(.45,2.05,2.1); _build_hidden_panel(prop)
		"chapter_completed":
			shape_size=Vector3(.65,.55,.45)
			prop.collision_layer=2; prop.collision_mask=0
			var marker := MeshInstance3D.new(); var stone := BoxMesh.new(); stone.size=Vector3(.42,.12,.34)
			marker.mesh=stone; marker.material_override=_mat(Color(.16,.14,.12),.96); prop.add_child(marker)
	var col:=CollisionShape3D.new(); var shape:=BoxShape3D.new(); shape.size=shape_size
	col.position=collider_offset; col.shape=shape; prop.add_child(col); add_child(prop)
	return prop

func _build_clock(prop: Node3D) -> void:
	_add_cylinder(prop,"ClockCase",Vector3(.28,0,0),.245,.055,Color(.12,.09,.065),Vector3(0,0,-PI/2))
	_add_cylinder(prop,"ClockBezel",Vector3(.245,0,0),.221,.018,Color(.48,.34,.17),Vector3(0,0,-PI/2))
	_add_cylinder(prop,"ClockFace",Vector3(.228,0,0),.202,.012,Color(.65,.56,.39),Vector3(0,0,-PI/2))
	for i in 12:
		var angle := TAU*float(i)/12.0
		_add_box_visual(prop,"HourMark%d"%i,Vector3(.218,cos(angle)*.166,sin(angle)*.166),Vector3(.012,.035,.009),_mat(Color(.17,.13,.09),.8),Vector3(angle,0,0))
	_add_box_visual(prop,"ClockHourHand",Vector3(.209,.035,-.01),Vector3(.012,.095,.014),_mat(Color(.13,.1,.07),.75),Vector3(.25,0,0))
	_add_box_visual(prop,"ClockMinuteHand",Vector3(.207,.065,.018),Vector3(.009,.135,.012),_mat(Color(.13,.1,.07),.75),Vector3(-.55,0,0))
	_add_sphere(prop,"ClockPin",Vector3(.196,0,0),.022,Color(.58,.39,.17),Vector3(.012,.022,.022))

func _build_family_photographs(prop: Node3D) -> void:
	for index in 2:
		var frame := Node3D.new(); frame.name="Photograph%d"%index
		frame.position=Vector3(.29,0,-.23 if index==0 else .23); prop.add_child(frame)
		_add_box_visual(frame,"WoodFrame",Vector3.ZERO,Vector3(.045,.56,.39),_mat(Color(.19,.115,.064),.94))
		_add_box_visual(frame,"AgedPhoto",Vector3(-.026,0,0),Vector3(.012,.45,.29),_mat(Color(.27,.25,.19),.98))
		for person in 3:
			var z := (float(person)-1.0)*.078
			var height := .20 if person==1 else .16
			_add_sphere(frame,"Figure%d"%person,Vector3(-.035,-.025,z),.5,Color(.14,.13,.11),Vector3(.012,height,.045))
			_add_sphere(frame,"Head%d"%person,Vector3(-.036,.11 if person==1 else .085,z),.5,Color(.18,.16,.13),Vector3(.012,.045,.034))
		_add_box_visual(frame,"PhotoCaption",Vector3(-.035,-.22,0),Vector3(.009,.025,.2),_mat(Color(.61,.53,.39),1.0))
		_add_box_visual(frame,"PhotoCrack",Vector3(-.035,.0,.11),Vector3(.01,.14,.006),_mat(Color(.48,.42,.31),1.0),Vector3(.18,0,0))

func _build_fuse(prop: Node3D) -> void:
	_add_cylinder(prop,"GlassFuse",Vector3.ZERO,.018,.075,Color(.72,.68,.55),Vector3(PI/2,0,0))
	for end in [-1,1]:
		_add_cylinder(prop,"MetalEnd%d"%end,Vector3(0,0,float(end)*.039),.019,.014,Color(.42,.38,.29),Vector3(PI/2,0,0),.42)
	_add_box_visual(prop,"PaperWrap",Vector3(0,.02,.005),Vector3(.056,.008,.027),_mat(Color(.68,.58,.4),1.0),Vector3(0,.08,0))
	_add_box_visual(prop,"InkMark",Vector3(0,.025,.005),Vector3(.014,.002,.019),_mat(Color(.24,.18,.12),.95))

func _build_fuse_box(prop: Node3D) -> void:
	_add_box_visual(prop,"Cabinet",Vector3(-.38,0,0),Vector3(.1,.55,.4),_mat(Color(.23,.25,.24),.83,.25))
	_add_box_visual(prop,"DoorInset",Vector3(-.322,0,0),Vector3(.018,.47,.33),_mat(Color(.31,.32,.29),.88,.18))
	_add_box_visual(prop,"Label",Vector3(-.309,.13,0),Vector3(.006,.1,.19),_mat(Color(.68,.61,.44),.98))
	for i in 4:
		_add_box_visual(prop,"FuseSlot%d"%i,Vector3(-.305,.015,-.105+float(i)*.07),Vector3(.008,.05,.042),_mat(Color(.12,.14,.13),.75,.2))
		_add_sphere(prop,"Fastener%d"%i,Vector3(-.302,-.22 if i<2 else .22,-.14 if i%2==0 else .14),.5,Color(.62,.5,.31),Vector3(.01,.014,.014))
	_add_box_visual(prop,"Handle",Vector3(-.29,-.1,.125),Vector3(.018,.11,.035),_mat(Color(.14,.15,.14),.78,.35),Vector3(0,0,-.14))

func _build_document(prop: Node3D, key: String) -> void:
	var paper := _mat(Color(.67,.61,.48),.99)
	var ink := _mat(Color(.19,.16,.12),.96)
	if key=="document_2":
		_add_box_visual(prop,"BackCover",Vector3(0,-.012,0),Vector3(.43,.014,.34),_mat(Color(.22,.16,.1),.95))
		_add_box_visual(prop,"LeftPage",Vector3(-.105,.001,0),Vector3(.205,.009,.32),paper,Vector3(-.02,0,.025))
		_add_box_visual(prop,"RightPage",Vector3(.105,.001,0),Vector3(.205,.009,.32),paper,Vector3(.015,0,-.018))
		_add_box_visual(prop,"Spine",Vector3(0,.008,0),Vector3(.025,.014,.34),_mat(Color(.14,.1,.07),.95))
		for row in 5:
			_add_box_visual(prop,"LeftWriting%d"%row,Vector3(-.11,.008,-.105+float(row)*.047),Vector3(.14,.002,.004),ink,Vector3(0,0,.035))
			_add_box_visual(prop,"RightWriting%d"%row,Vector3(.105,.008,-.105+float(row)*.047),Vector3(.145,.002,.004),ink,Vector3(0,0,-.025))
		_add_box_visual(prop,"FrequencyCircle",Vector3(.11,.01,-.055),Vector3(.05,.002,.028),_mat(Color(.47,.2,.12),.9),Vector3(0,0,.1))
	elif key=="document_3":
		_add_box_visual(prop,"Clipping",Vector3(0,0,0),Vector3(.34,.012,.28),_mat(Color(.72,.66,.53),.99),Vector3(0,0,.035))
		for row in 6:
			_add_box_visual(prop,"PrintLine%d"%row,Vector3(0,.008,-.095+float(row)*.033),Vector3(.25 if row%2==0 else .2,.002,.004),ink,Vector3(0,0,.035))
		_add_box_visual(prop,"Headline",Vector3(0,.01,.065),Vector3(.27,.003,.018),_mat(Color(.14,.13,.11),.95))
	else:
		_add_box_visual(prop,"LooseNote",Vector3(0,0,0),Vector3(.29,.01,.25),paper,Vector3(0,0,-.035))
		for row in 4:
			_add_box_visual(prop,"Handwriting%d"%row,Vector3(-.01,.008,-.065+float(row)*.04),Vector3(.19 if row%2==0 else .14,.002,.005),ink,Vector3(0,0,-.05))
		_add_box_visual(prop,"RedUnderline",Vector3(.015,.01,.036),Vector3(.13,.002,.004),_mat(Color(.4,.17,.12),.9),Vector3(0,0,.04))

func _build_cassette(prop: Node3D) -> void:
	_add_box_visual(prop,"CassetteShell",Vector3.ZERO,Vector3(.112,.018,.071),_mat(Color(.48,.49,.44),.66))
	_add_box_visual(prop,"CassetteFace",Vector3(0,.01,0),Vector3(.088,.004,.047),_mat(Color(.69,.65,.53),.94))
	_add_box_visual(prop,"TapeWindow",Vector3(0,.013,-.004),Vector3(.057,.003,.025),_mat(Color(.17,.19,.17),.48,.08))
	_add_box_visual(prop,"TapeRibbon",Vector3(0,.015,.004),Vector3(.027,.002,.003),_mat(Color(.65,.5,.29),.68,.12))
	for side in [-1,1]:
		var x := float(side)*.024
		_add_cylinder(prop,"Reel%d"%side,Vector3(x,.016,-.004),.01,.004,Color(.68,.64,.52))
		_add_cylinder(prop,"ReelHub%d"%side,Vector3(x,.019,-.004),.004,.002,Color(.19,.19,.17))
	for i in 5:
		_add_box_visual(prop,"LabelLine%d"%i,Vector3(-.017,.013,.013+float(i)*.004),Vector3(.025,.001,.0015),_mat(Color(.24,.21,.16),.95))
	_add_box_visual(prop,"ScrewA",Vector3(-.047,.011,-.027),Vector3(.006,.002,.006),_mat(Color(.28,.29,.27),.65,.22))
	_add_box_visual(prop,"ScrewB",Vector3(.047,.011,.027),Vector3(.006,.002,.006),_mat(Color(.28,.29,.27),.65,.22))

func _build_shortwave_radio(prop: Node3D) -> void:
	_add_box_visual(prop,"ReceiverBody",Vector3(0,0,0),Vector3(.48,.24,.32),_mat(Color(.16,.18,.17),.74,.2))
	_add_box_visual(prop,"FrontPlate",Vector3(0,.005,.168),Vector3(.44,.19,.016),_mat(Color(.31,.32,.28),.82,.28))
	_add_box_visual(prop,"Display",Vector3(.055,.052,.181),Vector3(.19,.055,.008),_mat(Color(.1,.13,.11),.52,.12))
	receiver_display=_add_box_visual(prop,"DisplayGlass",Vector3(.055,.052,.186),Vector3(.17,.037,.002),_mat(Color(.1,.13,.11),.52,.12))
	for tick in 11:
		_add_box_visual(prop,"DialTick%d"%tick,Vector3(-.018+float(tick)*.014,.05,.188),Vector3(.002,.012,.002),_mat(Color(.78,.72,.55),.86))
	_add_box_visual(prop,"DialNeedle",Vector3(.05,.05,.19),Vector3(.003,.021,.002),_mat(Color(.7,.35,.16),.65),Vector3(0,0,.38))
	for row in 4:
		for col in 5:
			_add_cylinder(prop,"SpeakerHole%d_%d"%[row,col],Vector3(-.135+float(col)*.026,-.015+float(row)*.025,.187),.004,.003,Color(.09,.1,.09),Vector3(PI/2,0,0))
	_add_cylinder(prop,"TuningKnob",Vector3(.165,-.025,.188),.035,.035,Color(.49,.4,.25),Vector3(PI/2,0,0),.42)
	_add_cylinder(prop,"VolumeKnob",Vector3(.165,.055,.188),.023,.026,Color(.33,.34,.3),Vector3(PI/2,0,0),.36)
	_add_box_visual(prop,"HandleLeft",Vector3(-.17,.135,0),Vector3(.035,.055,.035),_mat(Color(.09,.1,.09),.68,.28))
	_add_box_visual(prop,"HandleRight",Vector3(.17,.135,0),Vector3(.035,.055,.035),_mat(Color(.09,.1,.09),.68,.28))
	_add_box_visual(prop,"CarryGrip",Vector3(0,.17,0),Vector3(.34,.035,.035),_mat(Color(.12,.13,.12),.68,.25))

func _build_hidden_panel(prop: Node3D) -> void:
	var visuals := Node3D.new(); visuals.name="PanelVisuals"; prop.add_child(visuals)
	_add_box_visual(visuals,"PanelCore",Vector3.ZERO,Vector3(.35,2.05,2.1),_mat(Color(.18,.15,.12),.94))
	for plank in 5:
		_add_box_visual(visuals,"PanelBoard%d"%plank,Vector3(-.185,-.82+float(plank)*.41,0),Vector3(.018,.39,2.0),_mat(Color(.22,.19,.16),.96))
	for side in [-1,1]:
		_add_box_visual(visuals,"PanelStile%d"%side,Vector3(-.2,0,float(side)*1.0),Vector3(.035,2.05,.07),_mat(Color(.3,.25,.19),.94))
	for rail in [-1,1]:
		_add_box_visual(visuals,"PanelRail%d"%rail,Vector3(-.2,float(rail)*.99,0),Vector3(.035,.07,2.1),_mat(Color(.3,.25,.19),.94))
	for row in 5:
		for side in [-1,1]:
			_add_box_visual(visuals,"Nail%d_%d"%[row,side],Vector3(-.222,-.7+float(row)*.35,float(side)*.84),Vector3(.008,.018,.012),_mat(Color(.09,.09,.08),.7,.5))

func _add_box_visual(parent: Node, node_name: String, pos: Vector3, size: Vector3,
		material: Material, rotation: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var instance := MeshInstance3D.new(); instance.name=node_name; instance.position=pos; instance.rotation=rotation
	var mesh := BoxMesh.new(); mesh.size=size; instance.mesh=mesh; instance.material_override=material
	parent.add_child(instance); return instance

func _add_cylinder(parent: Node, node_name: String, pos: Vector3, radius: float, height: float,
		color: Color, rotation: Vector3 = Vector3.ZERO, metallic: float = 0.0) -> MeshInstance3D:
	var instance := MeshInstance3D.new(); instance.name=node_name; instance.position=pos; instance.rotation=rotation
	var mesh := CylinderMesh.new(); mesh.top_radius=radius; mesh.bottom_radius=radius; mesh.height=height; mesh.radial_segments=16
	instance.mesh=mesh; instance.material_override=_mat(color,.7,metallic); parent.add_child(instance); return instance

func _add_sphere(parent: Node, node_name: String, pos: Vector3, radius: float,
		color: Color, scale: Vector3 = Vector3.ONE) -> MeshInstance3D:
	var instance := MeshInstance3D.new(); instance.name=node_name; instance.position=pos; instance.scale=scale
	var mesh := SphereMesh.new(); mesh.radius=radius; mesh.height=radius*2.0; mesh.radial_segments=12; mesh.rings=8
	instance.mesh=mesh; instance.material_override=_mat(color,.91); parent.add_child(instance); return instance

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
	var table := StaticBody3D.new(); table.name="OldTable"; table.position=Vector3(-2,0,-13.5)
	var wood := _mat(Color(.2,.12,.07),.94)
	_add_box_visual(table,"WornTop",Vector3(0,.77,0),Vector3(1.62,.09,1.08),wood)
	_add_box_visual(table,"ApronFront",Vector3(0,.68,.47),Vector3(1.43,.13,.07),_mat(Color(.17,.1,.06),.96))
	_add_box_visual(table,"ApronBack",Vector3(0,.68,-.47),Vector3(1.43,.13,.07),_mat(Color(.17,.1,.06),.96))
	for x_side in [-1,1]:
		for z_side in [-1,1]:
			_add_box_visual(table,"Leg%d_%d"%[x_side,z_side],Vector3(float(x_side)*.71,.37,float(z_side)*.46),Vector3(.1,.74,.1),_mat(Color(.18,.105,.06),.96))
		_add_box_visual(table,"SideApron%d"%x_side,Vector3(float(x_side)*.69,.68,0),Vector3(.07,.13,.84),_mat(Color(.17,.1,.06),.96))
	var collision := CollisionShape3D.new(); var shape := BoxShape3D.new(); shape.size=Vector3(1.62,.09,1.08)
	collision.position=Vector3(0,.77,0); collision.shape=shape; table.add_child(collision); add_child(table)

func _build_kitchen_dressing() -> void:
	# A worn counter run makes the room read as a kitchen and frames the small table as a place someone used.
	var counter := StaticBody3D.new(); counter.name="KitchenCounter"; counter.position=Vector3(-1.22,0,-10.88); add_child(counter)
	_add_box_visual(counter,"CabinetCarcass",Vector3(0,.39,0),Vector3(4.02,.74,.52),_mat(Color(.19,.13,.085),.95))
	_add_box_visual(counter,"StoneWorktop",Vector3(0,.81,.015),Vector3(4.12,.1,.64),_mat(Color(.28,.25,.2),.91))
	for i in 6:
		var x := -1.67+float(i)*.67
		_add_box_visual(counter,"CabinetDoor%d"%i,Vector3(x,.39,-.278),Vector3(.61,.55,.022),_mat(Color(.24,.16,.105),.95))
		_add_box_visual(counter,"DoorInset%d"%i,Vector3(x,.39,-.292),Vector3(.51,.45,.009),_mat(Color(.2,.135,.09),.96))
		_add_cylinder(counter,"CabinetKnob%d"%i,Vector3(x+.22,.4,-.3),.015,.02,Color(.48,.38,.23),Vector3(PI/2,0,0),.38)
	# A shallow steel sink and a simple old gooseneck tap.
	_add_box_visual(counter,"SinkRim",Vector3(-1.22,.865,.0),Vector3(.64,.024,.43),_mat(Color(.38,.39,.36),.47,.48))
	_add_box_visual(counter,"SinkBasin",Vector3(-1.22,.873,.0),Vector3(.53,.018,.33),_mat(Color(.1,.12,.115),.39,.4))
	_add_cylinder(counter,"TapBase",Vector3(-1.22,.89,-.015),.052,.025,Color(.42,.43,.39),Vector3.ZERO,.58)
	_add_cylinder(counter,"TapStem",Vector3(-1.22,.98,-.015),.018,.18,Color(.49,.5,.45),Vector3.ZERO,.58)
	_add_cylinder(counter,"TapSpout",Vector3(-1.13,1.06,-.015),.014,.16,Color(.49,.5,.45),Vector3(0,0,PI/2),.58)
	_add_cylinder(counter,"TapOutlet",Vector3(-1.04,1.04,-.015),.012,.045,Color(.43,.44,.4),Vector3.ZERO,.58)
	# The four-burner enamel hob is stained and slightly out of square.
	_add_box_visual(counter,"Hob",Vector3(.92,.866,0),Vector3(.74,.022,.48),_mat(Color(.12,.13,.12),.5,.18))
	for row in 2:
		for col in 2:
			var x := .72+float(col)*.38
			var z := -.12+float(row)*.24
			_add_cylinder(counter,"Burner%d_%d"%[row,col],Vector3(x,.883,z),.072,.012,Color(.19,.2,.18),Vector3.ZERO,.4)
			_add_cylinder(counter,"BurnerCap%d_%d"%[row,col],Vector3(x,.891,z),.034,.006,Color(.11,.12,.11),Vector3.ZERO,.3)
	# Two high wall cupboards leave room for the photograph and stains in the plaster.
	for cabinet in 2:
		var x := -1.6+float(cabinet)*1.15
		_add_box_visual(counter,"WallCupboard%d"%cabinet,Vector3(x,1.96,.14),Vector3(1.02,.7,.36),_mat(Color(.19,.135,.09),.95))
		_add_box_visual(counter,"WallCupboardDoor%d"%cabinet,Vector3(x,1.96,-.055),Vector3(.9,.58,.03),_mat(Color(.25,.17,.11),.93))
		_add_box_visual(counter,"UpperPanel%d"%cabinet,Vector3(x,1.96,-.075),Vector3(.76,.44,.009),_mat(Color(.21,.145,.095),.96))
		_add_cylinder(counter,"UpperKnob%d"%cabinet,Vector3(x+.34,1.96,-.095),.016,.022,Color(.47,.35,.19),Vector3(PI/2,0,0),.45)
	# The kitchen portrait is a small, yellowed print tucked beside the cupboards.
	var photo := Node3D.new(); photo.name="KitchenPolaroid"; photo.position=Vector3(.52,1.72,.3); counter.add_child(photo)
	_add_box_visual(photo,"CreamBorder",Vector3.ZERO,Vector3(.42,.52,.045),_mat(Color(.61,.56,.46),.98))
	_add_box_visual(photo,"FadedPrint",Vector3(0,.045,-.03),Vector3(.33,.34,.008),_mat(Color(.27,.28,.24),.98))
	_add_sphere(photo,"FigureA",Vector3(-.055,.03,-.03),.5,Color(.15,.14,.12),Vector3(.035,.16,.012))
	_add_sphere(photo,"FigureB",Vector3(.065,.02,-.03),.5,Color(.18,.16,.13),Vector3(.035,.14,.012))
	_add_sphere(photo,"HeadA",Vector3(-.055,.14,-.03),.5,Color(.2,.18,.15),Vector3(.03,.04,.01))
	_add_sphere(photo,"HeadB",Vector3(.065,.13,-.03),.5,Color(.2,.18,.15),Vector3(.03,.04,.01))
	var counter_collision := CollisionShape3D.new(); var counter_shape := BoxShape3D.new(); counter_shape.size=Vector3(4.12,.86,.64)
	counter_collision.position=Vector3(0,.43,.015); counter_collision.shape=counter_shape; counter.add_child(counter_collision)
	# An open pocket notebook, an old coffee mug and a chipped plate share the table with the fuse.
	var notebook := Node3D.new(); notebook.name="KitchenNotebook"; notebook.position=Vector3(-1.98,.834,-13.53); add_child(notebook)
	_build_document(notebook,"document_2")
	var mug := Node3D.new(); mug.name="KitchenMug"; mug.position=Vector3(-1.38,.815,-13.78); add_child(mug)
	_add_cylinder(mug,"CeramicCup",Vector3(0,.052,0),.052,.104,Color(.39,.34,.27))
	_add_cylinder(mug,"Coffee",Vector3(0,.105,0),.043,.004,Color(.12,.085,.052))
	_add_cylinder(mug,"GlazedRim",Vector3(0,.107,0),.054,.009,Color(.57,.49,.36),Vector3.ZERO,.08)
	var plate := MeshInstance3D.new(); plate.name="ChippedPlate"; plate.position=Vector3(-2.4,.822,-13.2)
	var plate_mesh := CylinderMesh.new(); plate_mesh.top_radius=.14; plate_mesh.bottom_radius=.14; plate_mesh.height=.018; plate_mesh.radial_segments=24
	plate.mesh=plate_mesh; plate.material_override=_mat(Color(.45,.41,.34),.83); add_child(plate)
	for i in 5:
		_add_sphere(self,"BreadCrumb%d"%i,Vector3(-2.36+float(i%3)*.035,.833,-13.22+float(i/3)*.035),.5,Color(.36,.22,.11),Vector3(.008,.003,.006))

func _build_study_desk() -> void:
	var desk := StaticBody3D.new(); desk.name="StudyDesk"; desk.position=Vector3(-1.8,0,-19.55)
	var wood := _mat(Color(.16,.095,.055),.94)
	_add_box_visual(desk,"DeskTop",Vector3(0,.78,0),Vector3(2.4,.1,1.5),wood)
	_add_box_visual(desk,"FrontApron",Vector3(0,.68,.64),Vector3(2.2,.16,.09),wood)
	for x_side in [-1,1]:
		for z_side in [-1,1]:
			_add_box_visual(desk,"Leg%d_%d"%[x_side,z_side],Vector3(float(x_side)*1.08,.37,float(z_side)*.63),Vector3(.11,.74,.11),wood)
	for drawer in 2:
		var x := -.52+float(drawer)*.55
		_add_box_visual(desk,"Drawer%d"%drawer,Vector3(x,.67,.696),Vector3(.47,.12,.018),_mat(Color(.24,.15,.09),.9))
		_add_cylinder(desk,"DrawerPull%d"%drawer,Vector3(x,.67,.715),.018,.022,Color(.48,.36,.2),Vector3(PI/2,0,0),.48)
	var collision := CollisionShape3D.new(); var shape := BoxShape3D.new(); shape.size=Vector3(2.4,.1,1.5)
	collision.position=Vector3(0,.78,0); collision.shape=shape; desk.add_child(collision); add_child(desk)

func _build_stairs() -> void:
	var tread_material := _mat(Color(.2,.15,.11),.96)
	var wear_material := _mat(Color(.25,.19,.14),.98)
	var riser_material := _mat(Color(.13,.11,.09),.97)
	for step in 6:
		var x := 4.55+float(step)*.4
		var top_y := -float(step)*.16
		var z := -11.6
		_add_box_visual(self,"StairTread%d"%step,Vector3(x,top_y-.06,z),Vector3(.4,.12,1.2),tread_material)
		_add_box_visual(self,"TreadWear%d"%step,Vector3(x,top_y+.004,z),Vector3(.36,.008,1.12),wear_material)
		if step < 5:
			_add_box_visual(self,"StairRiser%d"%step,Vector3(x+.2,top_y-.08,z),Vector3(.035,.16,1.2),riser_material)
	# The visible treads form a normal staircase. A thin sloped collider underneath
	# lets the CharacterBody walk it smoothly instead of catching on each riser.
	var ramp_body := StaticBody3D.new()
	ramp_body.name="WalkableStairSlope"
	ramp_body.position=Vector3(5.55,-.437,-11.6)
	var ramp_collision := CollisionShape3D.new()
	var ramp_shape := BoxShape3D.new()
	ramp_shape.size=Vector3(2.154,.08,1.2)
	ramp_collision.rotation.z=-atan(.4)
	ramp_collision.shape=ramp_shape
	ramp_body.add_child(ramp_collision)
	add_child(ramp_body)
	_box("Basement landing",Vector3(6.81,-.88,-11.6),Vector3(.58,.16,1.6),Color(.13,.11,.09))
	var rail_material := _mat(Color(.12,.09,.065),.96)
	for side in [-1,1]:
		var side_z := -11.6+float(side)*.67
		_add_box_visual(self,"StairHandrail%d"%side,Vector3(5.55,.4,side_z),Vector3(2.5,.06,.06),rail_material,Vector3(0,0,-.322))

func handle_prop(key: String, prompt: String, line: String) -> void:
	var allow_flag_update := true
	var show_generic_message := true
	if key == "fuse_box":
		if flags.power_restored:
			line="El fusible está bien colocado. Las luces de la casa siguen encendidas."
		elif flags.fuse_found:
			flags.power_restored=true
			flags.study_discovered=true
			_set_scene_lighting(true)
			line="El fusible encaja. Las luces de la casa despiertan con un zumbido eléctrico."
		else:
			line="Falta un fusible de repuesto."
	elif key == "fuse_found":
		line="Guardás el fusible de repuesto. Ahora podés colocarlo en la caja eléctrica de la cocina."
		if spare_fuse_body:
			spare_fuse_body.queue_free()
	elif key == "photographs_examined":
		if not flags.power_restored:
			line="Está demasiado oscuro para distinguir las caras o leer la fecha."
			allow_flag_update=false
		else:
			flags.photographs_examined=true
			line="La fecha tachada coincide con una marca en la pared. El panel cede y deja libre el paso a la escalera."
			_reveal_hidden_access()
	elif key == "tune_radio":
		show_generic_message=false
		if not flags.power_restored:
			get_tree().call_group("message_ui","show_message","El receptor no tiene corriente.",3.0)
		elif not flags.cassette_played or not flags.documents_examined:
			get_tree().call_group("message_ui","show_message","Las anotaciones y el casete podrían orientar la búsqueda.",4.0)
		else:
			_open_radio()
	elif key == "hidden_access_revealed":
		if not flags.power_restored:
			line="La caja eléctrica sigue sin corriente."
			allow_flag_update=false
		elif not flags.photographs_examined:
			line="La fotografía puede revelar cómo abrir este panel."
			allow_flag_update=false
		else:
			_reveal_hidden_access()
			line="El panel ya está abierto. El acceso a las escaleras está despejado."
	elif key == "chapter_completed":
		show_generic_message=false
		if flags.power_restored and flags.photographs_examined and flags.hidden_access_revealed:
			flags.chapter_completed=true
			_play_ending()
		else:
			line="La escalera sigue bloqueada. Restablecé la corriente y revisá las fotografías."
			allow_flag_update=false
	if key.begins_with("document_"):
		inspected_documents[key]=true
		flags.documents_examined=inspected_documents.size() >= 3
	if key in flags and allow_flag_update:
		flags[key]=true
	if key == "cassette_played": flags.radio_tuning_unlocked=true
	if show_generic_message and key != "chapter_completed":
		get_tree().call_group("message_ui","show_message",line,7.0)

func _reveal_hidden_access() -> void:
	if flags.hidden_access_revealed:
		return
	flags.hidden_access_revealed=true
	if hidden_panel_body == null:
		return
	var collider := hidden_panel_body.get_node_or_null("CollisionShape3D") as CollisionShape3D
	if collider:
		collider.disabled=true
	var panel_visuals := hidden_panel_body.get_node_or_null("PanelVisuals") as Node3D
	if panel_visuals:
		panel_visuals.visible=false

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
	radio_panel=PanelContainer.new(); radio_panel.set_anchors_preset(Control.PRESET_CENTER); radio_panel.position=Vector2(-230,-120); radio_panel.size=Vector2(460,240); radio_panel.visible=false; layer.add_child(radio_panel)
	var box:=VBoxContainer.new(); box.add_theme_constant_override("separation",16); radio_panel.add_child(box)
	var title:=Label.new(); title.text="RECEPTOR DE ONDA CORTA"; title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; box.add_child(title)
	radio_readout=Label.new(); radio_readout.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; radio_readout.add_theme_font_size_override("font_size",28); box.add_child(radio_readout)
	radio_meter=ProgressBar.new(); radio_meter.max_value=100; radio_meter.show_percentage=false; box.add_child(radio_meter)
	var controls:=Label.new(); controls.text="← / → o A / D: sintonizar     Enter / Esc: cerrar"; controls.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; box.add_child(controls)

func _update_radio_feedback() -> void:
	if not radio_panel: return
	var distance:=absf(tuned_frequency-float(CHAPTER_TRANSMISSION.get("frequency_mhz")))
	var strength:=clampf(1.0-distance/0.75,0.0,1.0)
	var locked:=distance <= float(CHAPTER_TRANSMISSION.get("tolerance_mhz"))
	radio_meter.value=strength*100.0
	radio_readout.text="%.1f MHz   •   %s" % [tuned_frequency, "SEÑAL" if locked else ("INTERFERENCIA" if strength>0.15 else "ESTÁTICA")]
	if locked and not flags.correct_frequency_found and _transmission_conditions_met():
		flags.correct_frequency_found=true
		get_tree().call_group("message_ui","show_message",str(CHAPTER_TRANSMISSION.get("subtitles")),9.0)
		_close_radio()

func _transmission_conditions_met() -> bool:
	for flag in CHAPTER_TRANSMISSION.get("required_flags") as PackedStringArray:
		if not bool(flags.get(flag, false)):
			return false
	return true

func _play_ending() -> void:
	var layer:=CanvasLayer.new(); layer.layer=30; add_child(layer)
	var black:=ColorRect.new(); black.color=Color(0,0,0,0); black.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); layer.add_child(black)
	var reveal:=Label.new(); reveal.text="Desde abajo: «Brian... ¿estás ahí?»\n\nLa radio se enciende a tu espalda.\n\nNO DEBERÍAS HABER VUELTO."; reveal.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; reveal.vertical_alignment=VERTICAL_ALIGNMENT_CENTER; reveal.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); layer.add_child(reveal)
	await get_tree().create_timer(3.0).timeout
	var tween:=create_tween(); tween.tween_property(black,"color:a",1.0,2.5)
	await tween.finished
	await get_tree().create_timer(2.0).timeout
	reveal.text="FIN DEL CAPÍTULO 1"; reveal.modulate.a=1.0

func _add_phone_intro() -> void:
	# Minimal opening uses the existing radio HUD; no identity metadata is shown.
	await get_tree().create_timer(1.0).timeout
	if is_inside_tree():
		flags.original_message_heard=true
		get_tree().call_group("message_ui","show_message","Brian... necesito que vuelvas a la casa de tus padres. Algo pasó ahí. Hay algo que tenés que encontrar.",8.0)
