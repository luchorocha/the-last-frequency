extends CanvasLayer
## In-game pause menu. Esc opens it and freezes the world (Continuar or
## Esc resumes), Menú principal discards the run and returns to the boot
## menu, Salir quits the game. Runs with PROCESS_MODE_ALWAYS so it keeps
## receiving input while the tree is paused.

const MENU_SCENE := "res://scenes/menu/main_menu.tscn"

@onready var continue_button: Button = $Panel/Center/ContentCenter/Box/ContinueButton

var is_open := false

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		if is_open:
			close()
		else:
			open()
		get_viewport().set_input_as_handled()

func open() -> void:
	if is_open:
		return
	is_open = true
	visible = true
	var player := get_parent().get_node_or_null("Player") as CharacterBody3D
	if player != null:
		player.velocity = Vector3.ZERO
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	continue_button.grab_focus()

func close() -> void:
	if not is_open:
		return
	is_open = false
	visible = false
	get_tree().paused = false
	get_viewport().gui_release_focus()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _on_continue_pressed() -> void:
	close()

func _on_main_menu_pressed() -> void:
	# Unpause first: the menu scene must not inherit the paused state.
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	SceneTransition.change_scene(MENU_SCENE)

func _on_quit_pressed() -> void:
	get_tree().quit()
