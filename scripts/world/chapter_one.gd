extends Node3D
## Chapter one extension. All narrative props use the project's interact(actor)
## contract; chapter flags live here so revisits and repeated inspection are safe.

const InteractableScript = preload("res://scripts/world/chapter_prop.gd")
var flags := {"original_message_heard": false, "first_warning_heard": false,
	"hall_explored": false, "fuse_found": false, "power_restored": false,
	"study_discovered": false, "documents_examined": false, "cassette_played": false,
	"radio_tuning_unlocked": false, "correct_frequency_found": false,
	"hidden_access_revealed": false, "chapter_completed": false}
var power_lights: Array[OmniLight3D] = []
var radio_progress := 0
var end_label: Label

func _ready() -> void:
	_build_wings()
	_add_prop("Phone message", Vector3(3, 1.1, -1.8), "Escuchar el mensaje", "Brian... necesito que vuelvas a la casa de tus padres. Algo pasó ahí. Hay algo que tenés que encontrar.", "original_message_heard")
	_add_prop("Clock", Vector3(1.35, 1.4, -5.1), "Examinar el reloj", "El mecanismo intenta avanzar. Las agujas siguen detenidas.", "hall_explored")
	_add_prop("Family photographs", Vector3(2.55, 1.55, -10.7), "Mirar las fotografías", "Brian entre sus padres. La imagen está desteñida; detrás, alguien anotó una fecha y luego la tachó.", "hall_explored")
	_add_prop("Spare fuse", Vector3(0.25, 0.7, -14.0), "Tomar el fusible", "Un fusible de repuesto, envuelto en papel. Todavía parece utilizable.", "fuse_found")
	_add_prop("Fuse box", Vector3(1.2, 1.5, -14.0), "Revisar la caja de fusibles", "El circuito del estudio está abierto. [E] de nuevo para instalar el repuesto.", "fuse_box")
	_add_prop("Research note 1", Vector3(-1.0, 0.85, -18.4), "Leer la anotación", "NO ES UNA EMISORA. ESTÁ RESPONDIENDO.", "documents_examined")
	_add_prop("Research note 2", Vector3(-1.0, 0.85, -19.0), "Leer el cuaderno", "Las transmisiones cambian según el receptor. No siempre dicen lo mismo.", "documents_examined")
	_add_prop("Research note 3", Vector3(-1.0, 0.85, -19.6), "Leer el recorte", "Si escuchás una voz conocida, no respondas.", "documents_examined")
	_add_prop("Cassette", Vector3(-0.5, 0.8, -20.6), "Reproducir el casete", "[voz grabada, entre estática] No encuentro el origen. La señal llega antes de que... las fechas no coinciden. [respiración femenina breve] ¿Brian? [corte]", "cassette_played")
	_add_prop("Shortwave radio", Vector3(0.5, 0.9, -20.7), "Sintonizar la radio", "Girá el dial con A/D. Frecuencia: 88.7 MHz. Una señal más clara indica proximidad.", "tune_radio")
	_add_prop("Hidden panel", Vector3(1.3, 1.1, -10.0), "Examinar el panel", "Tres golpes sordos resuenan del otro lado. El panel cedió.", "hidden_access_revealed")
	_add_prop("Basement stair", Vector3(1.3, 0.8, -11.1), "Bajar los primeros escalones", "Desde abajo: «Brian... ¿estás ahí?» La radio vuelve a encenderse a tu espalda.\n\nNO DEBERÍAS HABER VUELTO.\n\nFIN DEL CAPÍTULO 1", "chapter_completed")
	_add_phone_intro()

func _process(_delta: float) -> void:
	if radio_progress >= 4 and not flags.correct_frequency_found:
		flags.correct_frequency_found = true
		get_tree().call_group("message_ui", "show_message", "¿Brian? ¿Podés escucharme?\n\nHay algo que todavía no encontraste.\n\n[interferencia] No abras la puerta.", 9.0)
		flags.hidden_access_revealed = true

func _build_wings() -> void:
	# Extension from the original bedroom corridor. Open thresholds keep navigation legible.
	_box("Hall floor", Vector3(2.5,-0.12,-14), Vector3(3,0.24,15), Color(0.16,0.11,0.08))
	_box("Hall ceiling", Vector3(2.5,3.08,-14), Vector3(3,0.2,15), Color(0.13,0.12,0.12))
	_box("Hall west wall", Vector3(1,1.5,-14), Vector3(.12,3,15), Color(0.22,0.2,0.18))
	_box("Hall east wall", Vector3(4,1.5,-14), Vector3(.12,3,15), Color(0.22,0.2,0.18))
	_box("Hall end", Vector3(2.5,1.5,-21.5), Vector3(3,3,.12), Color(0.22,0.2,0.18))
	# Kitchen and study alcoves share the hall; colored practicals lead the player.
	_box("Kitchen floor", Vector3(-2, -.12,-14), Vector3(2.8,.24,5), Color(.14,.12,.09))
	_box("Study floor", Vector3(-2, -.12,-19.2), Vector3(2.8,.24,5.2), Color(.12,.1,.08))
	_box("Kitchen back", Vector3(-2,1.5,-16.5), Vector3(2.8,3,.12), Color(.2,.19,.16))
	_box("Study back", Vector3(-2,1.5,-21.8), Vector3(2.8,3,.12), Color(.16,.13,.1))
	_box("Old table", Vector3(-2,0.72,-13.5), Vector3(1.5,.12,1), Color(.2,.12,.07))
	_box("Desk", Vector3(-2,0.78,-19), Vector3(1.7,.14,.7), Color(.18,.1,.06))
	for p in [Vector3(2.5,2.7,-11), Vector3(2.5,2.7,-15), Vector3(-2,2.7,-14), Vector3(-2,2.7,-19)]:
		var light := OmniLight3D.new(); light.position = p; light.light_color = Color(1,.68,.39); light.light_energy = 0.35; light.omni_range = 5
		add_child(light); power_lights.append(light)

func _box(n: String, p: Vector3, s: Vector3, color: Color) -> void:
	var body := StaticBody3D.new(); body.name=n; body.position=p
	var mesh := MeshInstance3D.new(); var m := BoxMesh.new(); m.size=s; mesh.mesh=m
	var mat := StandardMaterial3D.new(); mat.albedo_color=color; mat.roughness=.95; mesh.material_override=mat; body.add_child(mesh)
	var collision:=CollisionShape3D.new(); var shape:=BoxShape3D.new(); shape.size=s; collision.shape=shape; body.add_child(collision); add_child(body)

func _add_prop(n: String, p: Vector3, prompt: String, message: String, key: String) -> void:
	var prop := StaticBody3D.new(); prop.name=n; prop.position=p; prop.set_script(InteractableScript)
	prop.set_meta("prompt",prompt); prop.set_meta("line",message); prop.set_meta("key",key); prop.set_meta("owner",self)
	var mesh:=MeshInstance3D.new(); var cube:=BoxMesh.new(); cube.size=Vector3(.42,.22,.16); mesh.mesh=cube
	var mat:=StandardMaterial3D.new(); mat.albedo_color=Color(.24,.19,.12); mesh.material_override=mat; prop.add_child(mesh)
	var col:=CollisionShape3D.new(); var shape:=BoxShape3D.new(); shape.size=Vector3(.55,.4,.35); col.shape=shape; prop.add_child(col); add_child(prop)

func handle_prop(key: String, prompt: String, line: String) -> void:
	if key == "fuse_box":
		if flags.fuse_found and not flags.power_restored:
			flags.power_restored=true; flags.study_discovered=true
			for light in power_lights: light.light_energy=1.1
			line="El fusible encaja. Las luces del pasillo y del estudio despiertan con un zumbido eléctrico."
		else: line="Falta un fusible."
	elif key == "tune_radio":
		if not flags.power_restored: line="El receptor no tiene corriente."
		elif not flags.cassette_played: line="El dial cruje. Las notas y el casete podrían orientar la búsqueda."
		else:
			radio_progress=(radio_progress+1)%5
			line="88.%d MHz — %s" % [radio_progress+5, "estática" if radio_progress<3 else "señal acercándose"]
			if radio_progress==4: line="88.7 MHz — señal encontrada."
	elif key == "hidden_access_revealed":
		if not flags.correct_frequency_found: line="El panel parece fijo."
		else: flags.hidden_access_revealed=true; line="Tres golpes responden desde el otro lado. El acceso se abre."
	elif key == "chapter_completed":
		if flags.hidden_access_revealed: flags.chapter_completed=true
		else: line="El acceso todavía no está abierto."
	if key in flags: flags[key]=true
	if key == "documents_examined" and flags.documents_examined: flags.radio_tuning_unlocked=true
	if key == "cassette_played": flags.radio_tuning_unlocked=true
	get_tree().call_group("message_ui","show_message",line,7.0)

func _add_phone_intro() -> void:
	# Minimal opening uses the existing radio HUD; no identity metadata is shown.
	await get_tree().create_timer(1.0).timeout
	if is_inside_tree():
		flags.original_message_heard=true
		get_tree().call_group("message_ui","show_message","Brian... necesito que vuelvas a la casa de tus padres. Algo pasó ahí. Hay algo que tenés que encontrar.",8.0)
