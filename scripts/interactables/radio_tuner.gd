extends CanvasLayer
## Tuning, needle and readout are local to the receiver. Progression decides
## whether a lock should start a transmission.
signal locked(transmission: RadioTransmission)
signal dismissed

const MIN_TENTHS := 875
const MAX_TENTHS := 900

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
var _zoom: Tween
var _close_fov: float

@onready var readout: Label = $Readout
@onready var reception: Label = $Reception
@onready var meter: ProgressBar = $Meter
@onready var instructions: Label = $Instructions

func _ready() -> void:
	set_process(false)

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
	show()
	refresh()

func close() -> void:
	hide()
	if _zoom:
		_zoom.kill()
		_zoom = null
		radio.tuning_camera.fov = _close_fov
	radio.dial_player.stop()
	_track(null)
	station = null

func handle_input(event: InputEvent) -> bool:
	var previous := dial_tenths
	if event.is_action_pressed("tune_left"):
		dial_tenths -= 1
	elif event.is_action_pressed("tune_right"):
		dial_tenths += 1
	elif event.is_action_pressed("cancel") or event.is_action_pressed("confirm"):
		dismissed.emit()
		return true
	else:
		return false
	if dial_tenths != previous:
		refresh(true)
	return true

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
		reception.text = "SINTONIZANDO…" if is_processing() else "SEÑAL"
	if adjusted:
		radio.play_dial_step(frequency, strength)
	if is_processing() and _target.dwell_seconds == 0.0:
		_confirm()

## Keep a confirmed target until the dial leaves its lock range. Refreshing
## the readout cannot restart the wait or replay a fragment.
func _track(target: RadioTransmission) -> void:
	if _target == target:
		return
	radio.stop_fragment()
	_target = target
	_elapsed = 0.0
	set_process(_target != null)

func _process(delta: float) -> void:
	if not _eligible.call(_target) or _target.distance_mhz(dial_tenths) > _target.tolerance_mhz:
		refresh()
		return
	_elapsed += delta
	if _elapsed >= _target.dwell_seconds or is_equal_approx(_elapsed, _target.dwell_seconds):
		_confirm()

func _confirm() -> void:
	set_process(false)
	reception.text = "SEÑAL"
	# The chapter can close the tuner before other listeners receive the signal.
	var confirmed := _target
	locked.emit(confirmed)
