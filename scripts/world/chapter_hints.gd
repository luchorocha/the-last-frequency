extends Node
## Pause-aware narration and escalating hints scoped to this run.
const Layout = preload("res://scripts/world/house_layout.gd")
const ChapterState = preload("res://scripts/world/chapter_state.gd")
const Intro := preload("res://scripts/menu/intro_cinematic.gd")
const THOUGHTS := {
	"recap": [preload("res://assets/audio/thoughts/recap.wav"), "Esa mujer no dijo quién era, pero sabía mi nombre. Me pidió que viniera a la casa... que hay algo que tengo que encontrar."],
	"spare": [preload("res://assets/audio/thoughts/spare.wav"), "Ni una luz en toda la casa. Si saltó un fusible, papá siempre dejaba alguno de repuesto."],
	"spare_room": [null, "¿Y en el armario del cuarto de herramientas? Debería revisar el estante de abajo."],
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
const POWER_OUT_TIP := "No hay luz. Buscá una linterna por la casa."
var hint_objective := ""
var hint_elapsed := 0.0
var hint_level := 0
var _yard_elapsed := 0.0
var _moved := false
var _looked := false
var _house_tip_ready := false

var player_body: PlayerController
var hud: PlayerHud
var state: ChapterState
var hidden_radio: Radio

func _init(player: PlayerController, run: ChapterState, radio: Radio) -> void:
	player_body = player
	hud = player.get_node("UI")
	state = run
	hidden_radio = radio

func arrival_guidance(delta: float) -> void:
	if get_tree().has_group("modal_interaction") or SceneTransition.transitioning:
		return
	_moved = _moved or player_body.velocity.slide(Vector3.UP).length_squared() > .001
	_looked = _looked or absf(player_body.rotation.y) > .003 or absf(player_body.camera_pivot.rotation.x) > .003
	var previous := _yard_elapsed
	_yard_elapsed += delta
	if previous < .8 and _yard_elapsed >= .8 and not Intro.recap_pending:
		player_body.narrate_thought(preload("res://assets/audio/thoughts/return_home.wav"),
				"Nunca pensé que fuera a volver a esta casa.")
	var tips := PackedStringArray()
	if not _moved and _yard_elapsed >= 3.5:
		tips.append("[%s] Seguí el sendero hasta la puerta" % InputLabels.movement())
	if not _looked and _yard_elapsed >= 3.5 and player_body.position.z > Layout.PORCH.end.y:
		tips.append("Mouse para mirar")
	hud.set_guidance("  ·  ".join(tips))

func on_entry() -> void:
	hud.set_guidance("")
	_house_tip_ready = false
	if Intro.recap_pending:
		Intro.recap_pending = false
		_think("recap", PlayerHud.Caption.RECAP)

func clear_house_guidance() -> void:
	if not _house_tip_ready:
		return
	_house_tip_ready = false
	hud.set_guidance("")

func teach_flashlight(flashlight: PlayerFlashlight) -> void:
	_house_tip_ready = false
	hud.set_guidance("")
	var tip := "Linterna. [%s] Encender o apagar." % InputLabels.for_action(flashlight.toggle_action)
	hud.show_message(tip)
	flashlight.toggled.connect(func():
		if hud.active_message_text == tip:
			hud.clear_message()
	, CONNECT_ONE_SHOT)

func _think(key: String, priority := PlayerHud.Caption.THOUGHT) -> bool:
	if hidden_radio.voice_player.playing or state.warning_pending or state.chapter_completed:
		return false
	var thought: Array = THOUGHTS[key]
	if thought[0] == null:
		return hud.show_caption(thought[1], 6.0, priority)
	return player_body.narrate_thought(thought[0], thought[1], priority)

func read_research() -> void:
	_think("parents")
	hud.show_message("Apuntes de papá y mamá\n«03:17 — 88,7 MHz» · «Otra vez a las 03:17 — 88,7 MHz»", 9.0)

func _update_house_guidance() -> void:
	if state.flashlight_found or state.powered:
		clear_house_guidance()
		return
	if _house_tip_ready:
		return
	if hud.caption_label.visible or get_tree().has_group("modal_interaction") \
			or SceneTransition.transitioning:
		return
	_house_tip_ready = true
	hud.set_guidance(POWER_OUT_TIP)

func advance(delta: float) -> void:
	_update_house_guidance()
	var objective := state.objective()
	if objective != hint_objective:
		hint_objective = objective
		hint_elapsed = 0.0
		hint_level = 0
	if objective.is_empty() or hint_level >= 2 or not can_process() or SceneTransition.transitioning \
			or get_tree().has_group("modal_interaction"):
		return
	if hud.caption_label.visible or hud.message_label.visible or hidden_radio.voice_player.playing or player_body.thought_voice.playing:
		return
	hint_elapsed += delta
	if hint_elapsed >= 45.0:
		var key: String = HINTS[objective][hint_level]
		if key == "photo" and state.saw_family_photo:
			key = "seen"
		if _think(key, PlayerHud.Caption.HINT):
			hint_elapsed = 0.0
			hint_level += 1
