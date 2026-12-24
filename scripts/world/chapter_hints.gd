extends Node
## Pause-aware narration and escalating hints scoped to this run.
const Layout = preload("res://scripts/world/house_layout.gd")
const ChapterState = preload("res://scripts/world/chapter_state.gd")
const Intro := preload("res://scripts/menu/intro_cinematic.gd")
const THOUGHTS := {
	"receiver": [preload("res://assets/audio/v3/receiver.wav"), "Esa luz en la radio... parece que quedó otro mensaje."],
	"memory": [preload("res://assets/audio/v3/memory.wav"), "Tengo que escuchar el mensaje que quedó en el receptor del escritorio."],
	"recap": [preload("res://assets/audio/v3/recap.wav"), "Una mujer me llamó desde la casa de mis viejos. Me pidió que volviera. Necesita ayuda."],
	"spare": [preload("res://assets/audio/thoughts/spare.wav"), "Ni una luz en toda la casa. Si saltó un fusible, papá siempre dejaba alguno de repuesto."],
	"spare_room": [preload("res://assets/audio/v3/spare_room.wav"), "¿Y en el armario del cuarto de herramientas? Debería revisar el estante de abajo."],
	"kitchen": [preload("res://assets/audio/thoughts/kitchen.wav"), "Creo que la caja de fusibles estaba en la cocina."],
	"sound": [preload("res://assets/audio/thoughts/sound.wav"), "Esa voz salió de una radio... venía del fondo."],
	"study": [preload("res://assets/audio/v3/study.wav"), "La radio está arriba, en el estudio de papá. La escalera está al fondo del pasillo."],
	"parents": [preload("res://assets/audio/thoughts/parents.wav"), "Esta es la letra de papá. Y estas notas al margen son de mamá... los dos estaban siguiendo la misma señal."],
	"photo": [preload("res://assets/audio/thoughts/photo.wav"), "¿Cómo puede saber que esa foto sigue colgada en el pasillo?"],
	"seen": [preload("res://assets/audio/thoughts/seen.wav"), "Esa foto... la acabo de ver colgada en el pasillo."],
	"frame": [preload("res://assets/audio/thoughts/frame.wav"), "¿Qué podría haber escondido detrás de un marco en el pasillo?"],
	"switch": [preload("res://assets/audio/thoughts/switch.wav"), "Había un botón escondido detrás del marco..."],
	"stairs": [preload("res://assets/audio/thoughts/stairs.wav"), "Nunca supe que hubiera algo detrás de esa pared..."],
	"descend": [preload("res://assets/audio/v3/below.wav"), "El cable sigue por la escalera. Tengo que encontrarla."],
	"power_hint": [preload("res://assets/audio/thoughts/power_hint.wav"), "Esto debería servir. Solo falta encontrar la caja de fusibles."],
	"button_hint": [preload("res://assets/audio/thoughts/button_hint.wav"), "Ese botón no está puesto por nada... tendría que probar qué acciona."],
}
const HINTS := {
	"receiver": ["receiver", "memory"],
	"fuse": ["spare", "spare_room"],
	"power": ["power_hint", "kitchen"],
	"study": ["sound", "study"],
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
	if hidden_radio.voice_player.playing or state.plea_pending or state.demo_ended:
		return false
	var thought: Array = THOUGHTS[key]
	return player_body.narrate_thought(thought[0], thought[1], priority)

func read_research() -> void:
	_think("parents")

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
