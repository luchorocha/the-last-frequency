extends SceneTree

## Android touch overlay checks. Run with tools/test.sh mobile_controls.

class CameraProbe extends Node3D:
	var look_delta := Vector2.ZERO
	func apply_look(relative: Vector2) -> void:
		look_delta += relative

const MobileControls = preload("res://scripts/player/mobile_controls.gd")
var errors: Array[String] = []

func _initialize() -> void:
	var actor := Node3D.new()
	var camera := CameraProbe.new()
	camera.name = "CameraPivot"
	actor.add_child(camera)
	var ui := CanvasLayer.new()
	actor.add_child(ui)
	var controls := MobileControls.new()
	ui.add_child(controls)
	root.add_child(actor)
	await process_frame
	if controls.visible != OS.has_feature("android"):
		errors.append("touch controls visibility does not match Android platform detection")
	controls.visible = true
	controls._update_layout()
	var joystick: Vector2 = controls._joystick_center
	controls._input(_touch(1, joystick + Vector2(52, 0), true))
	if not Input.is_action_pressed("move_right"):
		errors.append("right joystick movement did not press move_right")
	var stick_drag := InputEventScreenDrag.new()
	stick_drag.index = 1
	stick_drag.position = joystick + Vector2(0, -52)
	stick_drag.relative = Vector2(-52, -52)
	controls._input(stick_drag)
	if Input.is_action_pressed("move_right") or not Input.is_action_pressed("move_forward"):
		errors.append("joystick direction change did not update movement actions")
	controls._input(_touch(1, joystick, false))
	for action in ["move_left", "move_right", "move_forward", "move_backward"]:
		if Input.is_action_pressed(action): errors.append("joystick release left %s pressed" % action)
	var size := controls.get_viewport_rect().size
	var look_start := Vector2(size.x * 0.7, size.y * 0.35)
	controls._input(_touch(2, look_start, true))
	var drag := InputEventScreenDrag.new()
	drag.index = 2
	drag.position = look_start + Vector2(12, -8)
	drag.relative = Vector2(12, -8)
	controls._input(drag)
	controls._input(_touch(2, drag.position, false))
	if camera.look_delta != Vector2(12, -8) * 1.35:
		errors.append("right side touch drag did not route to camera look")
	controls._update_layout()
	controls._input(_touch(3, controls._interact_center, true))
	if not Input.is_action_pressed("interact"):
		errors.append("interact button did not press interact")
	controls._input(_touch(3, controls._interact_center, false))
	if Input.is_action_pressed("interact"):
		errors.append("interact button did not release interact")
	controls._input(_touch(4, controls._flashlight_center, true))
	if not Input.is_action_pressed("flashlight"):
		errors.append("flashlight button did not press flashlight")
	controls._input(_touch(4, controls._flashlight_center, false))
	if Input.is_action_pressed("flashlight"):
		errors.append("flashlight button did not release flashlight")
	root.remove_child(actor)
	actor.free()
	if errors.is_empty():
		print("[mobile-controls] RESULT: PASS")
	else:
		for error in errors: push_error("[mobile-controls] " + error)
	quit(0 if errors.is_empty() else 1)

func _touch(id: int, pos: Vector2, pressed: bool) -> InputEventScreenTouch:
	var event := InputEventScreenTouch.new()
	event.index = id
	event.position = pos
	event.pressed = pressed
	return event
