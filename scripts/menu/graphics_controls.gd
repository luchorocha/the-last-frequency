extends HBoxContainer
## Shared layout for the title screen and the paused game.
const CHOICES := {
	"rain_streaks": ["Lluvia", ["Sin gotas", "Mínima", "Ligera", "Baja", "Media", "Alta"]],
	"screen_space_aa": ["Suavizado de bordes", ["Desactivado", "FXAA", "SMAA"]],
	"anisotropic_filtering_level": ["Filtro anisotrópico", ["Desactivado", "2×", "4×", "8×", "16×"]],
	"relief": ["Relieve", ["Desactivado", "Simple", "Profundo"]],
}
const SWITCHES := {
	"shadows": "Sombras", "ssao": "Oclusión ambiental (SSAO)",
	"glow": "Resplandor", "volumetric_fog": "Niebla volumétrica",
	"material_ao": "Oclusión de materiales", "reflection_probe": "Reflejos",
}

var controls := {}
var _font: Font
var _preset: OptionButton

func setup(box: VBoxContainer, preset: OptionButton) -> void:
	_preset = preset
	_font = preset.get_theme_font("font")
	preset.allow_reselect = true
	box.add_theme_constant_override("separation", 8)
	box.draw.connect(func():
		box.draw_rect(Rect2(Vector2.ZERO, box.size).grow_individual(36, 16, 36, 16),
				Color(0.035, 0.042, 0.042, 0.90)))
	add_theme_constant_override("separation", 36)
	var general := _column("Pantalla y juego", 16)
	var advanced := _column("Gráficos avanzados", 5)
	# Keep the scene's title, spacer and Volver button outside both columns.
	box.add_child(self)
	box.move_child(self, 1)
	for row in box.get_children():
		if row is HBoxContainer and row != self:
			row.reparent(general, false)
	for key: String in CHOICES:
		var option := OptionButton.new()
		for text: String in CHOICES[key][1]:
			option.add_item(text)
		option.add_theme_font_override("font", _font)
		option.add_theme_font_size_override("font_size", 18)
		option.item_selected.connect(_select.bind(key))
		_add_row(advanced, key, CHOICES[key][0], option)
	for key: String in SWITCHES:
		var toggle := CheckButton.new()
		toggle.toggled.connect(_toggle.bind(key))
		_add_row(advanced, key, SWITCHES[key], toggle)
	Settings.changed.connect(_sync)
	_sync()

func _column(title: String, gap: int) -> VBoxContainer:
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", gap)
	add_child(column)
	var heading := _label(title, 23)
	heading.add_theme_color_override("font_color", Color(0.88, 0.78, 0.59))
	column.add_child(heading)
	return column

func _label(text: String, font_size: int) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_override("font", _font)
	label.add_theme_font_size_override("font_size", font_size)
	return label

func _add_row(column: VBoxContainer, key: String, title: String, button: BaseButton) -> void:
	var row := HBoxContainer.new()
	column.add_child(row)
	var label := _label(title, 20)
	label.custom_minimum_size.x = 270
	row.add_child(label)
	button.name = key
	button.custom_minimum_size = Vector2(208 if button is OptionButton else 0, 40)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL if button is OptionButton else Control.SIZE_SHRINK_BEGIN
	row.add_child(button)
	controls[key] = button

func _select(index: int, key: String) -> void:
	Settings.set_graphics_option(key, Settings.ADVANCED_VALUES[key][index])

func _toggle(enabled: bool, key: String) -> void:
	Settings.set_graphics_option(key, enabled)

func _sync() -> void:
	var profile := Settings.graphics_profile()
	for i in Settings.QUALITY_IDS.size():
		var id := Settings.QUALITY_IDS[i]
		var customized := id == Settings.quality and not Settings.advanced_overrides.is_empty()
		_preset.set_item_text(i, Settings.QUALITY_LABELS[id] + (" (personalizada)" if customized else ""))
	for key: String in CHOICES:
		controls[key].select(Settings.ADVANCED_VALUES[key].find(profile[key]))
	for key: String in SWITCHES:
		controls[key].set_pressed_no_signal(profile[key])
