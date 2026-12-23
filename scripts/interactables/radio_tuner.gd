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
var readout := Label.new()
var meter := ProgressBar.new()
var instructions := Label.new()

func _ready() -> void:
	layer = 20
	set_process(false)
	hide()
	var panel := PanelContainer.new()
	add_child(panel)
	panel.size = Vector2(500, 280)
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER, Control.PRESET_MODE_KEEP_SIZE)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 16)
	panel.add_child(box)
	var title := Label.new()
	title.text = "RECEPTOR DE ONDA CORTA"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)
	readout.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	readout.add_theme_font_size_override("font_size", 28)
	box.add_child(readout)
	meter.show_percentage = false
	box.add_child(meter)
	instructions.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(instructions)

func open(receiver: Radio, catalog: RadioCatalog, eligible: Callable) -> void:
	radio = receiver
	_catalog = catalog
	_eligible = eligible
	instructions.text = "%s  ·  %s   Sintonizar\n%s / %s   Cerrar" % [
			InputLabels.for_action("tune_left", true), InputLabels.for_action("tune_right", true),
			InputLabels.for_action("confirm"), InputLabels.for_action("cancel")]
	show()
	refresh()

func close() -> void:
	hide()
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
	var reception := "INTERFERENCIA" if strength > 0.15 else "ESTÁTICA"
	if in_range:
		reception = "SINTONIZANDO…" if is_processing() else "SEÑAL"
	readout.text = "%.1f MHz   •   %s" % [frequency, reception]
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
	readout.text = "%.1f MHz   •   SEÑAL" % frequency
	# The chapter can close the tuner before other listeners receive the signal.
	var confirmed := _target
	locked.emit(confirmed)
