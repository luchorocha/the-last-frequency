extends CanvasLayer
## Tuning, needle and readout are local to the receiver. Progression decides
## whether a lock should start a transmission.
signal locked(transmission: RadioTransmission)
signal dismissed

const MIN_TENTHS := 875
const MAX_TENTHS := 900
const REPEAT_DELAY := .28
const REPEAT_INTERVAL := .1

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
var _elapsed := 0.0
var _waiting := false
var _held_direction := 0
var _repeat_in := 0.0
var _zoom: Tween
var _close_fov: float

@onready var readout: Label = $Readout
@onready var reception: Label = $Reception
@onready var meter: ProgressBar = $Meter
@onready var instructions: Label = $Instructions

func _ready() -> void:
	set_process(false)

func _notification(what: int) -> void:
	if what == NOTIFICATION_PAUSED or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		_held_direction = 0

func open(receiver: Radio, catalog: RadioCatalog, eligible: Callable) -> void:
	radio = receiver
	_catalog = catalog
	_eligible = eligible
	instructions.text = "[%s]   [%s]   Sintonizar          [%s / %s]   Cerrar" % [
			InputLabels.for_action("tune_left", true), InputLabels.for_action("tune_right", true),
			InputLabels.for_action("confirm"), InputLabels.for_action("cancel")]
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
	_held_direction = 0
	hide()
	if _zoom:
		_zoom.kill()
		_zoom = null
		radio.tuning_camera.fov = _close_fov
	radio.dial_player.stop()
	_track(null)
	station = null

func handle_input(event: InputEvent) -> bool:
	if event.is_action_pressed("cancel") or event.is_action_pressed("confirm"):
		dismissed.emit()
		return true
	var direction := int(event.is_action("tune_right")) - int(event.is_action("tune_left"))
	if direction == 0:
		return false
	if event.is_echo():
		return true
	if event.is_pressed():
		_held_direction = direction
		_repeat_in = REPEAT_DELAY
		_tune_to(dial_tenths + direction)
	elif _held_direction == direction:
		_held_direction = 0
	return true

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
	var strength := 0.0
	var in_range := false
	if station:
		var distance := station.distance_mhz(dial_tenths)
		strength = 1.0 - smoothstep(0.0, station.reception_width_mhz, distance)
		in_range = distance <= station.tolerance_mhz
	radio.set_frequency(frequency, strength)
	meter.value = strength * 100.0
	_track(station if in_range else null)
	readout.text = "%.1f MHz" % frequency
	reception.text = "INTERFERENCIA" if strength > 0.15 else "ESTÁTICA"
	if in_range:
		reception.text = "SINTONIZANDO…" if _waiting else "SEÑAL"
	if adjusted:
		radio.play_dial_step(frequency, strength)
	if _waiting and _target.dwell_seconds == 0.0:
		_confirm()

## Keep a confirmed target until the dial leaves its lock range. Refreshing
## the readout cannot restart the wait or replay a fragment.
func _track(target: RadioTransmission) -> void:
	if _target == target:
		return
	radio.stop_fragment()
	_target = target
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
	if not _eligible.call(_target) or _target.distance_mhz(dial_tenths) > _target.tolerance_mhz:
		refresh()
		return
	_elapsed += delta
	if _elapsed >= _target.dwell_seconds or is_equal_approx(_elapsed, _target.dwell_seconds):
		_confirm()

func _confirm() -> void:
	_waiting = false
	reception.text = "SEÑAL"
	# The chapter can close the tuner before other listeners receive the signal.
	var confirmed := _target
	locked.emit(confirmed)
