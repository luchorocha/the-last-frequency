extends Node
## The current single-feed fuse box owns its feedback, relay and light ramp.
const HouseBuilder = preload("res://scripts/world/house_builder.gd")
const ChapterState = preload("res://scripts/world/chapter_state.gd")

signal warning_due

var house: HouseBuilder.Handles
var main: Node
var relay := AudioStreamPlayer3D.new()
var sequence: Tween

func _init(handles: HouseBuilder.Handles, level: Node) -> void:
	house = handles
	main = level
	relay.stream = preload("res://assets/audio/controls/dial.wav")
	relay.pitch_scale = .72
	relay.bus = &"Room"
	house.fuse_box.add_child(relay)

func interact(state: ChapterState, player: PlayerController) -> void:
	player.stop_thought()
	if state.powered:
		player.hud.show_message("La corriente volvió.")
	elif state.restore_power():
		_restore_power()
		var delay := create_tween()
		delay.tween_interval(1.0)
		delay.tween_callback(warning_due.emit)
	else:
		player.hud.show_message("Falta un fusible. El soporte está vacío.")

func flicker() -> void:
	var lamp:=main.get_node_or_null("CeilingLamp/Light") as OmniLight3D
	if lamp:
		var tween:=create_tween()
		tween.tween_property(lamp,"light_energy",0.15,0.1)
		tween.tween_property(lamp,"light_energy",2.7,0.12).set_delay(0.12)
		tween.tween_property(lamp,"light_energy",0.0,0.08).set_delay(0.4)
		tween.tween_property(lamp,"light_energy",2.7,0.7).set_delay(0.3)

func _restore_power() -> void:
	var fuse := house.installed_fuse
	if not fuse.visible:
		fuse.visible = true
		fuse.position = Vector3(-.14,.015,-.035)
		fuse.rotation.x = PI / 2
	sequence = create_tween()
	sequence.tween_property(fuse, "position:x", -.28, .22)
	sequence.tween_property(house.switch_handle, "rotation:z", .65, .12)
	sequence.tween_callback(relay.play)
	if get_node("/root/Settings").camera_motion:
		sequence.tween_method(_light_level, 0.0, .62, .09)
		sequence.tween_method(_light_level, .62, .13, .11)
		sequence.tween_method(_light_level, .13, 1.0, .38).set_trans(Tween.TRANS_SINE)
	else:
		sequence.tween_method(_light_level, 0.0, 1.0, .58).set_trans(Tween.TRANS_SINE)

func set_lighting(powered: bool) -> void:
	if sequence:
		sequence.kill()
	_light_level(1.0 if powered else 0.0)

func _light_level(level: float) -> void:
	var levels := {"kitchen": level, "hall": smoothstep(.25, 1, level), "other": smoothstep(.65, 1, level)}
	for light in house.power_lights:
		light.light_energy = 3.2 * levels[light.get_meta("zone")]
		light.visible = light.light_energy > 0
	for zone in house.bulb_materials:
		house.bulb_materials[zone].emission_energy_multiplier = 2.2 * levels[zone]
	level = levels.other
	var powered := level > 0.0
	var scene_light_levels := {
		"CeilingLamp/Light": 2.7,
		"Exterior/PorchLight": 2.1,
		"LightingRig/CorridorFill": 1.25,
	}
	for path in scene_light_levels:
		var light := main.get_node_or_null(path) as Light3D
		if light:
			light.light_energy = float(scene_light_levels[path]) * level
			light.visible = light.light_energy > 0
	var environment_node := main.get_node_or_null("WorldEnvironment") as WorldEnvironment
	if environment_node and environment_node.environment:
		var env := environment_node.environment
		env.ambient_light_energy = lerpf(.07, .18, level)
		env.ambient_light_color = Color(.72,.83,1).lerp(Color(.3,.36,.49), level)
		env.tonemap_exposure = lerpf(2.6, 1.25, level)
	_set_emission(main.get_node_or_null("CeilingLamp/Bulb"),powered,5.2 * level)
	_set_emission(main.get_node_or_null("CeilingLamp/Filament"),powered,5.2 * level)
	_set_emission(main.get_node_or_null("LightingRig/CorridorBulb"),powered,4.0 * level)
	_set_emission(main.get_node_or_null("Exterior/PorchGlass"), powered, 3.0 * level)

func _set_emission(node: Node, enabled: bool, energy: float) -> void:
	var mesh := node as MeshInstance3D
	if mesh == null or mesh.mesh == null:
		return
	var source := mesh.material_override as StandardMaterial3D
	if source != null:
		if not mesh.has_meta("_chapter_emission_initialized"):
			source=source.duplicate() as StandardMaterial3D
			mesh.material_override=source
			mesh.set_meta("_chapter_emission_initialized", true)
		source.emission_enabled=enabled
		source.emission_energy_multiplier=energy if enabled else 0.0
		return
	# Scene-authored fixtures use per-surface overrides, so duplicate those too
	# instead of leaving an unpowered bulb visibly glowing at game start.
	for surface in mesh.mesh.get_surface_count():
		var surface_material := mesh.get_surface_override_material(surface) as StandardMaterial3D
		if surface_material == null:
			surface_material=mesh.mesh.surface_get_material(surface) as StandardMaterial3D
		if surface_material == null:
			continue
		if not mesh.has_meta("_chapter_emission_initialized"):
			surface_material=surface_material.duplicate() as StandardMaterial3D
			mesh.set_surface_override_material(surface,surface_material)
		surface_material.emission_enabled=enabled
		surface_material.emission_energy_multiplier=energy if enabled else 0.0
	mesh.set_meta("_chapter_emission_initialized", true)
