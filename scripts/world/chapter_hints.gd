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
var hint_objective := ""
var hint_elapsed := 0.0
var hint_level := 0

var player_body: PlayerController
var hud: PlayerHud
var state: ChapterState
var hidden_radio: Radio

func _init(player: PlayerController, run: ChapterState, radio: Radio) -> void:
	player_body = player
	hud = player.get_node("UI")
	state = run
	hidden_radio = radio

func arrival_guidance() -> void:
	await get_tree().create_timer(.8, false).timeout
	if not state.entered_house and not Intro.recap_pending:
		player_body.narrate_thought(preload("res://assets/audio/thoughts/return_home.wav"),
				"Nunca pensé que fuera a volver a esta casa.")

func show_initial_guidance() -> void:
	if Intro.recap_pending:
		Intro.recap_pending = false
		_think("recap", PlayerHud.Caption.RECAP)
		var recap_stream := THOUGHTS.recap[0] as AudioStream
		var wait_time := maxf(2.5, recap_stream.get_length() + 0.7) if recap_stream else 9.0
		await get_tree().create_timer(wait_time, false).timeout
	else:
		await get_tree().create_timer(0.8, false).timeout
	if Layout.inside(player_body.position) and not state.fuse_found and hud.active_message_text.is_empty():
		hud.show_message("%s para moverte · Mouse para mirar · %s para interactuar" % [
				InputLabels.movement(), InputLabels.for_action("interact")], 4.0)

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

func advance(delta: float) -> void:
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
