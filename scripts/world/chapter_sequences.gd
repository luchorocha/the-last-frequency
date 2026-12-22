extends Node
## World animations run on the chapter clock and pause with the scene.
const HouseBuilder = preload("res://scripts/world/house_builder.gd")
const Interactions = preload("res://scripts/player/interaction_controller.gd")
const PANEL_SECONDS := .85

var house: HouseBuilder.Handles
var interactions: Interactions
var reveal: Camera3D
var reveal_tween: Tween

func _init(handles: HouseBuilder.Handles, controller: Interactions) -> void:
	house = handles
	interactions = controller

func reveal_hidden_access() -> void:
	if is_instance_valid(house.hidden_button_body):
		house.hidden_button_body.collision_layer=0
		house.hidden_button_body.collision_mask=0
		house.hidden_button_body.queue_free()
		house.hidden_button_body=null
		house.hidden_button_collision=null
	if not is_instance_valid(house.hidden_panel_body):
		house.hidden_panel_body=null
		return
	# Keep a stationary barrier until the sliding leaf clears the opening.
	var gate := StaticBody3D.new()
	gate.position = house.hidden_panel_body.position
	add_child(gate)
	house.hidden_panel_body.get_node("CollisionShape3D").reparent(gate)
	var panel_to_move := house.hidden_panel_body
	house.hidden_panel_body=null
	var open_position := panel_to_move.position + Vector3(0, 0, -1.45)
	var tween := create_tween()
	tween.tween_property(panel_to_move, "position", open_position, PANEL_SECONDS) \
		.set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_IN_OUT)
	tween.tween_callback(panel_to_move.queue_free)
	tween.tween_callback(gate.queue_free)

func reveal_hidden_button() -> void:
	if is_instance_valid(house.family_photographs_collision):
		house.family_photographs_collision.disabled=true
	if is_instance_valid(house.family_photographs_body):
		var shifted_position := house.family_photographs_body.position + Vector3(0, 0, 0.55)
		var tween := create_tween()
		tween.tween_property(house.family_photographs_body, "position:z", -.018, .12).as_relative()
		tween.tween_property(house.family_photographs_body, "position", shifted_position + Vector3(0,0,.025), 0.45) \
			.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tween.tween_property(house.family_photographs_body, "position", shifted_position, .14)
	if is_instance_valid(house.hidden_button_body):
		house.hidden_button_body.visible=true
	if is_instance_valid(house.hidden_button_collision):
		house.hidden_button_collision.disabled=false

func play_ending() -> void:
	var player := interactions.player
	player.process_mode = Node.PROCESS_MODE_DISABLED
	player.get_node("UI").hide()
	var layer := CanvasLayer.new()
	layer.name = "ChapterEnding"
	layer.layer = 19 # Keep pause controls above the ending.
	get_parent().add_child(layer)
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
	sequence.tween_callback(player.get_parent().get_node("PauseMenu").show_chapter_end)

func start_reveal() -> void:
	if not interactions.open(_handle_reveal_input):
		return
	reveal = Camera3D.new()
	reveal.fov = 40
	house.hidden_radio.add_child(reveal)
	reveal.position = Vector3(.15,.29,.73)
	reveal.look_at(house.hidden_radio.global_position + Vector3(0,.125,.08))
	reveal.make_current()
	house.hidden_radio.animate_start()
	reveal_tween = create_tween()
	if get_node("/root/Settings").get("camera_motion"):
		reveal_tween.tween_property(reveal, "position", Vector3(.12,.257,.60), 2).set_trans(Tween.TRANS_SINE)
	else:
		reveal_tween.tween_interval(2)
	reveal_tween.tween_callback(_finish_reveal)

func _handle_reveal_input(event: InputEvent) -> bool:
	if event.is_action_pressed("skip") or event.is_action_pressed("cancel"):
		_finish_reveal()
		return true
	return false

func _finish_reveal() -> void:
	if not is_instance_valid(reveal):
		return
	reveal_tween.kill()
	house.hidden_radio.finish_start()
	reveal.queue_free()
	reveal = null
	interactions.close()
