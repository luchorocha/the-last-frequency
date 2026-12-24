@tool
extends Node3D
## Coordinate prop interactions, progression and the connected level.

const Layout = preload("res://scripts/world/house_layout.gd")
const HouseBuilder = preload("res://scripts/world/house_builder.gd")
const ChapterHints = preload("res://scripts/world/chapter_hints.gd")
const FuseBoard = preload("res://scripts/world/fuse_board.gd")
const ChapterState = preload("res://scripts/world/chapter_state.gd")
const Interactions = preload("res://scripts/player/interaction_controller.gd")
const Sequences = preload("res://scripts/world/chapter_sequences.gd")
const RadioTuner = preload("res://scripts/interactables/radio_tuner.gd")
const PLEA = preload("res://resources/transmissions/plea.tres")
const ORDER = preload("res://resources/transmissions/order.tres")
const FAMILY_PHOTO = HouseBuilder.FAMILY_PHOTO
const BRIAN_PHOTO = HouseBuilder.BRIAN_PHOTO
const TUNER_VIEW := preload("res://scenes/interactables/radio_tuner.tscn")
const Sheet = preload("res://scripts/interactables/inspection_sheet.gd")
const PHOTO_VIEW := preload("res://scenes/interactables/photo_view.tscn")
const NOTE_VIEW := preload("res://scenes/interactables/note_view.tscn")

var mixer: DialogueMixer
var interactions: Interactions
var sequences: Sequences
var tuner: RadioTuner
var photo_view: CanvasLayer
var note_view: NoteView
var house: HouseBuilder.Handles
var hints: ChapterHints
var board: FuseBoard
var state := ChapterState.new()
var last_safe := Layout.START
var recoveries := 0
var safeguards := true
@onready var player_body: PlayerController = get_parent().get_node("Player")
@onready var hud: PlayerHud = player_body.get_node("UI")

# Compatibility views for existing chapter checks and capture tools.
var entered_house: bool:
	get: return state.entered_house
var flags: Dictionary:
	get: return state.flags()
var hidden_radio: Radio:
	get: return house.hidden_radio
var power_lights: Array[OmniLight3D]:
	get: return house.power_lights
var hint_elapsed: float:
	get: return hints.hint_elapsed
	set(value): hints.hint_elapsed = value
var hint_level: int:
	get: return hints.hint_level
var hint_objective: String:
	get: return hints.hint_objective
var radio_open: bool:
	get: return tuner.visible
var _warmup := 0.0
var _revealed := false
var reveal: Camera3D:
	get: return sequences.reveal

func _ready() -> void:
	if Engine.is_editor_hint():
		_build_editor_preview()
		return
	add_to_group("chapter_progression")
	house = HouseBuilder.new().build(self)
	mixer = DialogueMixer.new([player_body.get_node("ThoughtVoice"), hidden_radio.voice_player])
	add_child(mixer)
	interactions = Interactions.new(player_body)
	add_child(interactions)
	sequences = Sequences.new(house, interactions)
	add_child(sequences)
	tuner = TUNER_VIEW.instantiate()
	hidden_radio.add_child(tuner)
	tuner.listen.connect(_listen)
	hidden_radio.voice_player.completed.connect(_message_finished)
	tuner.dismissed.connect(_close_radio)
	board = FuseBoard.new(house, get_parent())
	add_child(board)
	interactions.closed.connect(_try_plea)
	state.power_changed.connect(_on_power_changed)
	hints = ChapterHints.new(player_body, state, hidden_radio)
	add_child(hints)
	_set_scene_lighting(false)
	last_safe = player_body.position
	if process_mode == Node.PROCESS_MODE_DISABLED:
		# Fixed graphics poses don't play arrival dialogue or schedule hints.
		return
	if Layout.inside(player_body.position):
		_enter_house()

func _build_editor_preview() -> void:
	## Editor only: assemble the level so props can be placed against real
	## geometry. Interactive state (mixer, hints, tuner, board) stays untouched,
	## and the nodes below are created without an owner, so a save never
	## writes them into the scene file.
	if has_node("Hall floor"):
		return  # The tool script can re-run _ready; the level exists already.
	house = HouseBuilder.new().build(self)

func _enter_house() -> void:
	state.enter_house()
	hints.on_entry.call_deferred()

func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	if not entered_house:
		hints.arrival_guidance(delta)
		return
	if state.demo_ended:
		return
	_warmup = maxf(0, _warmup - delta)
	if not Layout.inside(player_body.position):
		if radio_open:
			_close_radio()
		elif hidden_radio.voice_player.current:
			hidden_radio.voice_player.fade_out()
			sequences.finish_reveal()
		hints.clear_house_guidance()
		return
	_try_plea()
	if Layout.in_study(player_body.position):
		state.visit_study()
	hints.advance(delta)

func _on_power_changed(powered: bool) -> void:
	_warmup = 1.0 if state.plea_pending else 0.0
	if not powered:
		board.set_lighting(false)
		if radio_open:
			_close_radio()
		sequences.finish_reveal()
	hidden_radio.set_powered(powered)
	if powered:
		board.restore_power()
		hidden_radio.reception.power_on()
	_update_receiver_prompt()

func _update_receiver_prompt() -> void:
	if not state.powered:
		hidden_radio.interaction_text = "Examinar el receptor"
	elif state.heard.has(ChapterState.ORDER):
		hidden_radio.interaction_text = "Consultar mensajes"
	else:
		hidden_radio.interaction_text = "Escuchar la radio"

func _try_plea() -> void:
	if not state.plea_pending or _warmup > 0 or interactions.active or hidden_radio.voice_player.current:
		return
	if SceneTransition.transitioning or hud.caption_priority == PlayerHud.Caption.RECAP \
			or not Layout.inside(player_body.position):
		return
	hidden_radio.power_on()
	hidden_radio.voice_player.play_message(PLEA)
	if not _revealed:
		_revealed = true
		sequences.start_reveal()

func _message_finished(id: StringName) -> void:
	if not Layout.inside(player_body.position) or not state.complete_message(id):
		return
	_update_receiver_prompt()
	if radio_open and id == ChapterState.ORDER:
		tuner.finished(ORDER)

func on_hidden_radio_interacted() -> void:
	if interactions.active or state.demo_ended or hidden_radio.voice_player.current:
		return
	state.visit_study()
	if not state.powered:
		hud.show_message("El receptor está apagado.")
	elif state.plea_pending:
		_try_plea()
	elif interactions.open(tuner.handle_input):
		hud.clear_message()
		player_body.stop_thought()
		var history: Array[RecordedMessage] = [PLEA]
		var pending := not state.heard.has(ChapterState.ORDER)
		if not pending:
			history.append(ORDER)
		tuner.open(hidden_radio, history, pending)

func _listen() -> void:
	if not radio_open or not state.powered or state.heard.has(ChapterState.ORDER) or hidden_radio.voice_player.current:
		return
	hidden_radio.voice_player.play_message(ORDER)
	tuner.playing()

func _close_radio() -> void:
	if hidden_radio.voice_player.current:
		hidden_radio.voice_player.fade_out()
	tuner.close()
	interactions.close()

func _physics_process(_delta: float) -> void:
	if Engine.is_editor_hint():
		return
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

func _set_scene_lighting(powered: bool) -> void:
	board.set_lighting(powered)

func _inspect_photo(family: bool) -> void:
	state.inspect_photo(family)
	if family:
		_inspect(&"portrait", FAMILY_PHOTO, "Mamá, papá y yo, antes de irme a estudiar.",
				"En casa, los tres. Mamá escribió la fecha a lápiz.", state.can_move_frame())
	else:
		_inspect(&"river", BRIAN_PHOTO, "El banco bajo los eucaliptos, junto al río.",
				"Balneario del pueblo  ·  Último verano antes de la facultad.")

func _service_label(delay := 0.0) -> void:
	_inspect(&"speaker", null, "Parlante auxiliar   /   Banco de trabajo",
			"Línea de audio   ·   Estudio → Subsuelo", false, delay, Sheet.Kind.SERVICE)

func _inspect(key: StringName, photo: Texture2D, front: String, back: String,
		movable := false, delay := 0.0, format := Sheet.Kind.PHOTO) -> void:
	player_body.stop_thought()
	hud.clear_message()
	photo_view = PHOTO_VIEW.instantiate()
	add_child(photo_view)
	interactions.open(photo_view.handle_input)
	photo_view.dismissed.connect(_close_photo)
	photo_view.face_read.connect(func(reverse: bool):
		state.evidence[StringName(str(key) + ("_back" if reverse else "_front"))] = true)
	photo_view.display(photo, front, back, movable, delay, format)

func _close_photo(move_frame: bool) -> void:
	photo_view = null
	interactions.close()
	if move_frame and state.move_frame():
		sequences.reveal_hidden_button()
		hud.show_message("Hay una marca en la pared, justo donde estaba el marco.")

func _reveal_hidden_access() -> void:
	sequences.reveal_hidden_access()

func _open_note(kind: NoteView.Kind) -> void:
	player_body.stop_thought()
	hud.clear_message()
	note_view = NOTE_VIEW.instantiate()
	add_child(note_view)
	interactions.open(note_view.handle_input)
	note_view.dismissed.connect(_close_note)
	if kind == NoteView.Kind.RESEARCH:
		note_view.revealed.connect(_read_notebook)
	note_view.display(kind)

func _read_notebook() -> void:
	if state.read_notebook():
		hints.read_research()

func _close_note() -> void:
	note_view = null
	interactions.close()

func handle_prop(key: String, _prompt: String, line: String) -> void:
	if state.demo_ended or interactions.active:
		return
	match key:
		"folder":
			_inspect(&"folder", null, "TALLER  /  GARANTÍAS  ·  El elástico está roto. No queda ni un papel.",
					"En el cartón se marcó la presión de una firma. Apenas distingo una B.", false, 0, Sheet.Kind.FOLDER)
			return
		"dialer":
			_inspect(&"dialer", null, "AVISADOR AUTOMÁTICO  ·  Batería de reserva  ·  Último destino: Brian",
					"Entrada: radio del estudio  /  88,7 MHz. Guardar los mensajes. Llamar al primer contacto.",
					false, 0, Sheet.Kind.DIALER)
			return
		"fuse_box":
			board.interact(state, player_body)
			return
		"flashlight_found":
			if not state.take_flashlight(): return
			house.flashlight_body.queue_free()
			player_body.stop_thought()
			player_body.camera_pivot.flashlight.equip()
			hints.teach_flashlight(player_body.camera_pivot.flashlight)
			return
		"fuse_found":
			if not state.take_fuse(): return
			house.spare_fuse_body.queue_free()
			line = "Un fusible de repuesto. El filamento está intacto."
		"kitchen_note":
			_open_note(NoteView.Kind.KITCHEN)
			return
		"research_note_read":
			state.visit_study()
			_open_note(NoteView.Kind.RESEARCH if state.powered else NoteView.Kind.DARK)
			return
		"photographs_examined", "brian_photo":
			_inspect_photo(key == "photographs_examined")
			return
		"hidden_button":
			if not state.press_button(): return
			_reveal_hidden_access()
			_service_label(Sequences.PANEL_SECONDS)
			return
		"passage_note":
			if state.hidden_access_revealed:
				_service_label()
			return
		"hidden_access_revealed":
			line = "Una junta en la madera. No hay cerradura ni manija."
		"demo_exit":
			if not state.end_demo(): return
			player_body.stop_thought()
			mixer.ending = true
			sequences.play_ending()
			return
		"hall_explored":
			state.examine_clock()
	player_body.stop_thought()
	hud.show_message(line)
