class_name NoteView
extends CanvasLayer
## One inspection owns its page, input and animation for the entire read.
signal revealed
signal dismissed

enum Kind { DARK, RESEARCH, PASSAGE, KITCHEN }

const HAND = preload("res://fonts/free-handstyle.otf")
const PENCIL := Color("3a3025")
const BLUE := Color("203964")
const RED := Color("903c2c")

@onready var page: Control = $Page
@onready var ink: Control = $Page/Ink
@onready var context: Label = $Footer/Context
@onready var action: Label = $Footer/Action
var readable := false
var _animation: Tween

func display(kind: Kind, delay := 0.0) -> void:
	match kind:
		Kind.DARK, Kind.RESEARCH:
			_research(kind == Kind.RESEARCH)
		Kind.PASSAGE:
			page.use_single_sheet()
			context.text = "Una nota detrás del panel."
			_write("Ya no podemos", 332, 153, 65, PENCIL, HAND, -.045)
			_write("apagarla.", 339, 283, 90, PENCIL, HAND, -.065)
			ink.draw.connect(_underline)
		Kind.KITCHEN:
			page.use_single_sheet()
			context.text = "La lista que dejaron en la mesa de la cocina."
			_write("Compras", 316, 66, 48, PENCIL, HAND, -.04)
			_write("Pan", 205, 173, 55, BLUE, HAND, -.025)
			_write("Café", 224, 249, 55, BLUE, HAND, -.05)
			_write("Azúcar", 250, 323, 55, BLUE, HAND, -.035)
			ink.draw.connect(_shopping_list)
	action.text = "[%s] / [%s] / [%s]  Volver" % [
			InputLabels.for_action("inspect"), InputLabels.for_action("confirm"), InputLabels.for_action("cancel")]
	_lift(delay)

func _underline() -> void:
	ink.draw_polyline([Vector2(157, 357), Vector2(260, 345), Vector2(495, 327),
			Vector2(350, 346), Vector2(194, 356)], RED, 3, true)

func _shopping_list() -> void:
	for y: int in [170, 246, 320]:
		ink.draw_rect(Rect2(96, y - 10, 22, 22), BLUE, false, 2.0)
		if y < 320:
			ink.draw_polyline([Vector2(99, y - 3), Vector2(108, y + 6), Vector2(126, y - 19)], BLUE, 3, true)
	for radius in [84, 87, 88, 90]:
		ink.draw_arc(Vector2(492, 283), radius, -.45, 5.2, 64, Color(.34,.17,.06,.12), 3.0, true)

func _research(lit: bool) -> void:
	context.text = "Apuntes de papá y mamá. Dos fechas distintas, la misma señal." if lit else \
			"Reconozco la letra de los dos. Con esta luz apenas distingo las cifras."
	_write("Registro de radio", 240, 67, 34, PENCIL, HAND, -.025)
	_write("Otra vez a las", 700, 67, 36, BLUE, HAND, -.035)
	_write("Frecuencia", 240, 246, 32, PENCIL, HAND, -.018)
	_write("La misma señal", 700, 246, 34, BLUE, HAND, .015)
	if not lit:
		page.self_modulate = Color(.65, .68, .75)
		ink.draw.connect(_faint_marks)
		return
	_write("03:17", 240, 160, 49, PENCIL)
	_write("88,7 MHz", 240, 326, 50, PENCIL)
	_write("03:17", 700, 162, 67, BLUE, HAND, -.045)
	_write("88,7 MHz", 700, 327, 62, BLUE, HAND, -.04)
	ink.draw.connect(_circle_frequency)

func _write(line: String, x: int, y: int, height: int, color: Color, font: Font = null, tilt := 0.0) -> void:
	var label := Label.new()
	label.text = line
	if font:
		label.add_theme_font_override("font", font)
	label.add_theme_font_size_override("font_size", height)
	label.add_theme_color_override("font_color", color)
	ink.add_child(label)
	label.reset_size()
	label.pivot_offset = label.size * .5
	label.position = Vector2(x, y) - label.pivot_offset
	label.rotation = tilt

func _circle_frequency() -> void:
	ink.draw_polyline([Vector2(111, 365), Vector2(264, 362), Vector2(362, 365), Vector2(155, 371)],
			Color(PENCIL, .62), 1.5, true)
	var oval := PackedVector2Array()
	for i in 86:
		var a := i * TAU / 80.0
		oval.append(Vector2(698 + 165 * cos(a), 328 + 56 * sin(a) - 7 * cos(a) + 1.7 * sin(3*a)))
	ink.draw_polyline(oval, RED, 3, true)

func _faint_marks() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 317
	for x in [240, 700]:
		for y in [161, 326]:
			var marks := PackedVector2Array()
			for i in 130:
				var height := rng.randf_range(6, 17)
				marks.append(Vector2(x + (i - 65) * 1.5 + 4 * sin(i), y + height * cos(i * .67)))
			ink.draw_polyline(marks, Color(.13, .12, .15, .13), 9, true)
			ink.draw_polyline(marks, Color(.13, .12, .15, .24), 3, true)

func _lift(delay: float) -> void:
	$Shade.modulate.a = 0
	$Footer.modulate.a = 0
	page.modulate.a = 0
	ink.modulate.a = 0
	_animation = create_tween().set_parallel()
	if delay > 0:
		_animation.tween_interval(delay)
		_animation.chain()
	var motion := bool(get_node("/root/Settings").camera_motion)
	if motion:
		page.scale = Vector2(.28, .42)
		page.rotation = -.12
		page.position.y += 300
		_animation.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		_animation.tween_property(page, "position:y", page.position.y - 300, .36)
		_animation.tween_property(page, "scale", Vector2.ONE, .36)
		_animation.tween_property(page, "rotation", 0.0, .36)
	_animation.tween_property($Shade, "modulate:a", 1.0, .24 if motion else .1)
	_animation.tween_property(page, "modulate:a", 1.0, .2 if motion else .1)
	_animation.chain().tween_property(ink, "modulate:a", 1.0, .14)
	_animation.tween_property($Footer, "modulate:a", 1.0, .14)
	_animation.chain().tween_callback(_on_revealed)

func _on_revealed() -> void:
	readable = true
	revealed.emit()

func handle_input(event: InputEvent) -> bool:
	if not (event.is_action_pressed("cancel") or event.is_action_pressed("inspect") \
			or event.is_action_pressed("confirm")):
		return false
	_animation.kill()
	hide()
	queue_free()
	dismissed.emit()
	return true
