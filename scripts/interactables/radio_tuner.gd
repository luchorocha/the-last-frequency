extends CanvasLayer
## Tuning, needle and readout are local to the receiver. Progression decides
## whether a lock should start a transmission.
signal locked(transmission: RadioTransmission)
signal dismissed

enum Drag { NONE, SCALE, KNOB }

const MIN_TENTHS := 875
const MAX_TENTHS := 900
const INTERFERENCE_THRESHOLD := .15
const REPEAT_DELAY := .28
const REPEAT_INTERVAL := .1
const KNOB_STEP_METRES := .0065
const MOUSE := -1

var dial_tenths := MIN_TENTHS:
	set(value):
		dial_tenths = clampi(value, MIN_TENTHS, MAX_TENTHS)

## The needle, readout and chapter tools use MHz.
var frequency: float:
	get: return dial_tenths / 10.0
	set(value): dial_tenths = roundi(value * 10.0)

var radio: Radio
var _catalog: RadioCatalog
var _eligible: Callable
var station: RadioTransmission
var _target: RadioTransmission
var _target_tenths := MIN_TENTHS
var _strength := 0.0
var _elapsed := 0.0
var _waiting := false
var _held_direction := 0
var _repeat_in := 0.0
var _drag := Drag.NONE
var _pointer := MOUSE
var _start_x := 0.0
var _start_tenths := 0
var _zoom: Tween
var _close_fov: float

@onready var readout: Label = $Readout
@onready var reception: Label = $Reception
@onready var meter: ProgressBar = $Meter
@onready var instructions: Label = $Controls/Instructions
@onready var close_button: Button = $Controls/Close

func _ready() -> void:
	set_process(false)
	close_button.pressed.connect(dismissed.emit)

func _notification(what: int) -> void:
	if what == NOTIFICATION_PAUSED or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		_reset_input()

func _reset_input() -> void:
	_held_direction = 0
	_drag = Drag.NONE

func open(receiver: Radio, catalog: RadioCatalog, eligible: Callable) -> void:
	radio = receiver
	_catalog = catalog
	_eligible = eligible
	instructions.text = "Arrastrá la perilla o la escala"
	close_button.text = "Cerrar"
	if not OS.has_feature("android"):
		instructions.text = "[ %s ]   [ %s ]     ·     %s" % [
				InputLabels.for_action("tune_left", true), InputLabels.for_action("tune_right", true), instructions.text]
		close_button.text += "   [%s / %s]" % [InputLabels.for_action("confirm"), InputLabels.for_action("cancel")]
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var camera := radio.tuning_camera
	camera.make_current()
	if get_node("/root/Settings").camera_motion:
		_close_fov = camera.fov
		_zoom = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		_zoom.tween_property(camera, "fov", _close_fov, .25).from(_close_fov + 4.0)
	set_process(true)
	show()
	refresh()

func close() -> void:
	set_process(false)
	_reset_input()
	hide()
	if _zoom:
		_zoom.kill()
		_zoom = null
		radio.tuning_camera.fov = _close_fov
	radio.reception.fade_out()
	radio.dial_player.stop()
	_track(null)
	station = null

func handle_input(event: InputEvent) -> bool:
	if event.is_action_pressed("cancel") or event.is_action_pressed("confirm"):
		dismissed.emit()
		return true
	if event is InputEventScreenTouch:
		return _pointer_button(event.index, event.position, event.pressed and not event.canceled)
	if event is InputEventScreenDrag:
		return _move_pointer(event.index, event.position)
	if event is InputEventMouse and event.device == InputEvent.DEVICE_ID_EMULATION:
		return true # A touch is already handled above.
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		return _pointer_button(MOUSE, event.position, event.pressed)
	if event is InputEventMouseMotion:
		return _move_pointer(MOUSE, event.position)
	var direction := int(event.is_action("tune_right")) - int(event.is_action("tune_left"))
	if direction == 0:
		return false
	if event.is_echo():
		return true
	if event.is_pressed():
		_drag = Drag.NONE
		_held_direction = direction
		_repeat_in = REPEAT_DELAY
		_tune_to(dial_tenths + direction)
	elif _held_direction == direction:
		_held_direction = 0
	return true

func _hit(point: Vector3) -> Drag:
	if radio.tuning_window.get_aabb().grow(.006).has_point(point - radio.tuning_window.position):
		return Drag.SCALE
	var offset := point - radio.knob.position
	if Vector2(offset.x, offset.y).length() < .035:
		return Drag.KNOB
	return Drag.NONE

func _pointer_button(id: int, screen: Vector2, pressed: bool) -> bool:
	if _drag != Drag.NONE:
		if not pressed and id == _pointer:
			_drag = Drag.NONE
			return true
		return pressed
	if not pressed:
		return false
	if id != MOUSE and close_button.get_global_rect().has_point(screen):
		dismissed.emit()
		return true
	var point := radio.point_on_face(screen)
	_drag = _hit(point)
	if _drag == Drag.NONE:
		return false
	_held_direction = 0
	_pointer = id
	_start_x = point.x
	_start_tenths = dial_tenths
	_adjust_drag(point.x)
	return true

func _move_pointer(id: int, screen: Vector2) -> bool:
	if _drag == Drag.NONE and id != MOUSE:
		return false
	if _drag != Drag.NONE and id != _pointer:
		return true
	var point := radio.point_on_face(screen)
	if _drag == Drag.NONE:
		$Shade.mouse_default_cursor_shape = Control.CURSOR_ARROW if _hit(point) == Drag.NONE else Control.CURSOR_HSIZE
		return false
	_adjust_drag(point.x)
	return true

func _adjust_drag(x: float) -> void:
	if _drag == Drag.SCALE:
		_tune_to(roundi(remap(x, Radio.SCALE_LEFT, Radio.SCALE_RIGHT, MIN_TENTHS, MAX_TENTHS)))
	else:
		# Grab the knob anywhere without jumping to a different frequency.
		_tune_to(_start_tenths + roundi((x - _start_x) / KNOB_STEP_METRES))

func _tune_to(value: int) -> void:
	var previous := dial_tenths
	dial_tenths = value
	if dial_tenths == MIN_TENTHS or dial_tenths == MAX_TENTHS:
		_held_direction = 0
	if dial_tenths != previous:
		refresh(true)

func refresh(adjusted := false) -> void:
	if not visible:
		return
	station = _catalog.nearest(dial_tenths, _eligible)
	_strength = 0.0
	var in_range := false
	if station:
		var distance := station.distance_mhz(dial_tenths)
		_strength = 1.0 - smoothstep(0.0, station.reception_width_mhz, distance)
		in_range = distance <= station.tolerance_mhz
	radio.set_frequency(frequency, _strength)
	radio.reception.tune(_strength)
	meter.value = _strength * 100.0
	var interference := _strength > INTERFERENCE_THRESHOLD
	var preview := interference and station.filtered_clip != null
	_track(station if in_range or preview else null)
	readout.text = "%.1f MHz" % frequency
	reception.text = "INTERFERENCIA" if interference else "ESTÁTICA"
	if in_range:
		reception.text = "SINTONIZANDO…" if _waiting else "SEÑAL"
	if adjusted:
		radio.play_dial_step(frequency, _strength)
	if _waiting and _target.dwell_seconds == 0.0:
		_confirm()

## A new step restarts the wait even if the same station is still closest.
## Refreshing a stationary dial cannot replay a fragment.
func _track(target: RadioTransmission) -> void:
	if _target == target and _target_tenths == dial_tenths:
		return
	radio.voice_player.stop_fragment()
	_target = target
	_target_tenths = dial_tenths
	_elapsed = 0.0
	_waiting = _target != null

func _process(delta: float) -> void:
	if _held_direction:
		_repeat_in -= delta
		if _repeat_in <= 0.0:
			# Keep fractional time, but never catch up with a burst after a slow frame.
			_repeat_in = REPEAT_INTERVAL + fmod(_repeat_in, REPEAT_INTERVAL)
			_tune_to(dial_tenths + _held_direction)
			return
	if not _waiting:
		return
	if dial_tenths != _target_tenths or not _eligible.call(_target):
		refresh()
		return
	_elapsed += delta
	if _elapsed >= _target.dwell_seconds or is_equal_approx(_elapsed, _target.dwell_seconds):
		_confirm()

func _confirm() -> void:
	_waiting = false
	if _target.distance_mhz(dial_tenths) > _target.tolerance_mhz:
		radio.play_interference(_target, _strength)
		return
	reception.text = "SEÑAL"
	# The chapter can close the tuner before other listeners receive the signal.
	var confirmed := _target
	locked.emit(confirmed)
