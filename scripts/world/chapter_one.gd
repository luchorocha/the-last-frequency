extends Node3D
## Chapter one extension. All narrative props use the project's interact(actor)
## contract; chapter flags live here so revisits and repeated inspection are safe.

const InteractableScript = preload("res://scripts/world/chapter_prop.gd")
const CHAPTER_TRANSMISSION = preload("res://resources/transmissions/chapter_one_call.tres")
var flags := {"original_message_heard": false, "first_warning_heard": false,
	"hall_explored": false, "fuse_found": false, "power_restored": false,
	"study_discovered": false, "documents_examined": false, "cassette_played": false,
	"radio_tuning_unlocked": false, "correct_frequency_found": false,
	"hidden_access_revealed": false, "chapter_completed": false}
var power_lights: Array[OmniLight3D] = []
var radio_progress := 0
var inspected_documents: Dictionary = {}
var radio_open := false
var tuned_frequency := 87.5
var radio_panel: PanelContainer
var radio_readout: Label
var radio_meter: ProgressBar
var hidden_panel_body: StaticBody3D

func _ready() -> void:
	add_to_group("chapter_progression")
	_build_wings()
	_add_prop("Clock", Vector3(3.65, 1.4, -1.5), "Examinar el reloj", "El mecanismo intenta avanzar. Las agujas siguen detenidas.", "hall_explored")
	_add_prop("Family photographs", Vector3(3.65, 1.55, -10.7), "Mirar las fotografías", "Brian entre sus padres. La imagen está desteñida; detrás, alguien anotó una fecha y luego la tachó.", "hall_explored")
	_add_prop("Spare fuse", Vector3(-2.7, 0.7, -14.0), "Tomar el fusible", "Un fusible de repuesto, envuelto en papel. Todavía parece utilizable.", "fuse_found")
	_add_prop("Fuse box", Vector3(-3.0, 1.5, -15.2), "Revisar la caja de fusibles", "El circuito del estudio está abierto. [E] de nuevo para instalar el repuesto.", "fuse_box")
	_add_prop("Research note 1", Vector3(-2.0, 0.85, -18.4), "Leer la anotación", "NO ES UNA EMISORA. ESTÁ RESPONDIENDO.", "document_1")
	_add_prop("Research note 2", Vector3(-2.0, 0.85, -19.0), "Leer el cuaderno", "Las transmisiones cambian según el receptor. No siempre dicen lo mismo. Al margen: 88,7; ahí la señal pierde ruido.", "document_2")
	_add_prop("Research note 3", Vector3(-2.0, 0.85, -19.6), "Leer el recorte", "Si escuchás una voz conocida, no respondas.", "document_3")
	_add_prop("Cassette", Vector3(-0.5, 0.8, -20.6), "Reproducir el casete", "[voz grabada, entre estática] No encuentro el origen. La señal llega antes de que... las fechas no coinciden. [respiración femenina breve] ¿Brian? [corte]", "cassette_played")
	_add_prop("Shortwave radio", Vector3(-1.8, 0.9, -20.7), "Sintonizar la radio", "", "tune_radio")
	hidden_panel_body = _add_prop("Hidden panel", Vector3(4.1, 1.1, -11.0), "Examinar el panel", "", "hidden_access_revealed")
	_add_prop("Basement stair", Vector3(5.1, 0.45, -11.7), "Bajar los primeros escalones", "", "chapter_completed")
	_add_phone_intro()

func _process(_delta: float) -> void:
	if radio_open:
		_update_radio_feedback()

func on_first_warning() -> void:
	if flags.first_warning_heard:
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
	_box("Hall east south", Vector3(4,1.5,-16.9), Vector3(.12,3,9.8), Color(0.22,0.2,0.18))
	_box("Hidden doorway header", Vector3(4,2.55,-11.25), Vector3(.12,.9,1.5), Color(0.22,0.2,0.18))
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
	_box("Service floor", Vector3(5.625,-.12,-10.5), Vector3(3.55,.24,4.4), Color(.12,.11,.09))
	_box("Service ceiling", Vector3(5.625,3.08,-10.5), Vector3(3.55,.2,4.4), Color(.1,.1,.1))
	_box("Service far wall", Vector3(7.35,1.5,-10.5), Vector3(.12,3,4.4), Color(.17,.15,.12))
	_box("Service north wall", Vector3(5.625,1.5,-8.3), Vector3(3.55,3,.12), Color(.17,.15,.12))
	_box("Service south wall", Vector3(5.625,1.5,-12.7), Vector3(3.55,3,.12), Color(.17,.15,.12))
	for step in range(5):
		_box("Descending step %d" % step, Vector3(5.1 + step * .28, .12 - step * .18, -11.15 - step * .28), Vector3(.55,.24,.5), Color(.18,.14,.1))
	_box("Old table", Vector3(-2,0.72,-13.5), Vector3(1.5,.12,1), Color(.2,.12,.07))
	_box("Desk", Vector3(-2,0.78,-19), Vector3(1.7,.14,.7), Color(.18,.1,.06))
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
	light.light_energy=2.4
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
	material.emission_energy_multiplier=2.2
	bulb.material_override=material
	add_child(bulb)

func _add_prop(n: String, p: Vector3, prompt: String, message: String, key: String) -> StaticBody3D:
	var prop := StaticBody3D.new(); prop.name=n; prop.position=p; prop.set_script(InteractableScript)
	prop.set_meta("prompt",prompt); prop.set_meta("line",message); prop.set_meta("key",key); prop.set_meta("owner",self)
	var mesh:=MeshInstance3D.new(); var cube:=BoxMesh.new(); cube.size=Vector3(.42,.22,.16); mesh.mesh=cube
	if key == "hidden_access_revealed": cube.size=Vector3(.35,2.05,1.45)
	var mat:=StandardMaterial3D.new(); mat.albedo_color=Color(.24,.19,.12)
	if key == "hidden_access_revealed": mat.albedo_color=Color(.22,.2,.18)
	mesh.material_override=mat; prop.add_child(mesh)
	var col:=CollisionShape3D.new(); var shape:=BoxShape3D.new(); shape.size=Vector3(.55,.4,.35)
	if key == "hidden_access_revealed": shape.size=Vector3(.45,2.05,1.45)
	col.shape=shape; prop.add_child(col); add_child(prop)
	return prop

func handle_prop(key: String, prompt: String, line: String) -> void:
	if key == "fuse_box":
		if flags.fuse_found and not flags.power_restored:
			flags.power_restored=true; flags.study_discovered=true
			for light in power_lights: light.light_energy=3.2
			line="El fusible encaja. Las luces del pasillo y del estudio despiertan con un zumbido eléctrico."
		else: line="Falta un fusible."
	elif key == "tune_radio":
		if not flags.power_restored: get_tree().call_group("message_ui","show_message","El receptor no tiene corriente.",3.0)
		elif not flags.cassette_played or not flags.documents_examined: get_tree().call_group("message_ui","show_message","Las anotaciones y el casete podrían orientar la búsqueda.",4.0)
		else: _open_radio()
	elif key == "hidden_access_revealed":
		if not flags.correct_frequency_found: line="El panel parece fijo. Tres golpes resuenan en la madera."
		else:
			flags.hidden_access_revealed=true
			line="El panel cede hacia dentro. Del otro lado hay un cuarto técnico y una escalera descendente."
			var collider := hidden_panel_body.get_node_or_null("CollisionShape3D") as CollisionShape3D
			if collider: collider.disabled=true
			var panel_mesh := hidden_panel_body.get_node_or_null("MeshInstance3D") as MeshInstance3D
			if panel_mesh: panel_mesh.visible=false
	elif key == "chapter_completed":
		if flags.hidden_access_revealed:
			flags.chapter_completed=true
			_play_ending()
		else: line="El acceso todavía no está abierto."
	if key.begins_with("document_"):
		inspected_documents[key]=true
		flags.documents_examined=inspected_documents.size() >= 3
	if key in flags: flags[key]=true
	if key == "cassette_played": flags.radio_tuning_unlocked=true
	if not (key == "tune_radio" and (radio_open or not flags.power_restored or not flags.cassette_played or not flags.documents_examined)) and key != "chapter_completed":
		get_tree().call_group("message_ui","show_message",line,7.0)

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
