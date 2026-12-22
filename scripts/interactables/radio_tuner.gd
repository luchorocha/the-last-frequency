extends CanvasLayer
## Tuning, needle and readout are local to the receiver. Progression decides
## whether a lock should start a transmission.
signal locked
signal dismissed

var frequency := 87.5
var radio: Radio
var station: RadioTransmission
var readout := Label.new()
var meter := ProgressBar.new()
var instructions := Label.new()

func _ready() -> void:
	layer = 20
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

func open(receiver: Radio, transmission: RadioTransmission) -> void:
	radio = receiver
	station = transmission
	instructions.text = "%s  ·  %s   Sintonizar\n%s / %s   Cerrar" % [
			InputLabels.for_action("tune_left", true), InputLabels.for_action("tune_right", true),
			InputLabels.for_action("confirm"), InputLabels.for_action("cancel")]
	show()
	refresh()

func handle_input(event: InputEvent) -> bool:
	var previous := frequency
	if event.is_action_pressed("tune_left"):
		frequency = maxf(87.5, frequency - 0.1)
	elif event.is_action_pressed("tune_right"):
		frequency = minf(90.0, frequency + 0.1)
	elif event.is_action_pressed("cancel") or event.is_action_pressed("confirm"):
		dismissed.emit()
		return true
	else:
		return false
	if not is_equal_approx(frequency, previous):
		refresh(true)
	return true

func refresh(adjusted := false) -> void:
	if not visible:
		return
	radio.set_frequency(frequency)
	var distance := absf(frequency - station.frequency_mhz)
	var strength := clampf(1.0 - distance / 0.75, 0.0, 1.0)
	var in_range := distance <= station.tolerance_mhz
	meter.value = strength * 100.0
	var reception := "INTERFERENCIA" if strength > 0.15 else "ESTÁTICA"
	readout.text = "%.1f MHz   •   %s" % [frequency, "SEÑAL" if in_range else reception]
	if in_range:
		locked.emit()
	elif adjusted:
		radio.play_dial_step(frequency, strength)
