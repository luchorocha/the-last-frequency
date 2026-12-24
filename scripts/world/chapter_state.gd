extends RefCounted
## One instance per playthrough. Only successful transitions produce world effects.

signal power_changed(powered: bool)

# Discoveries survive returning to rooms or inspecting the same prop again.
var entered_house := false
var hall_explored := false
var flashlight_found := false
var fuse_found := false
var first_warning_heard := false
var study_discovered := false
var research_note_read := false
var heard_stations: Dictionary[StringName, bool] = {}
var correct_frequency_found: bool:
	get: return heard_stations.has(&"chapter_one_call")
var evidence: Dictionary[StringName, bool] = {}
var saw_family_photo := false
var saw_river_photo := false
var hidden_button_found := false
var hidden_access_revealed := false
var chapter_completed := false

# The prototype has a single power feed and one delayed event.
var powered := false:
	set(value):
		if powered == value:
			return
		powered = value
		if not powered:
			warning_pending = false
		power_changed.emit(powered)
var warning_pending := false

func enter_house() -> void:
	entered_house = true

func examine_clock() -> void:
	hall_explored = true

func take_flashlight() -> bool:
	if flashlight_found:
		return false
	flashlight_found = true
	return true

func take_fuse() -> bool:
	if fuse_found:
		return false
	fuse_found = true
	return true

func restore_power() -> bool:
	if not fuse_found or powered:
		return false
	warning_pending = not first_warning_heard
	powered = true
	return true

func hear_warning() -> bool:
	if not powered or not warning_pending:
		return false
	warning_pending = false
	first_warning_heard = true
	return true

func visit_study() -> void:
	study_discovered = true

func read_notebook() -> bool:
	visit_study()
	if not first_warning_heard or research_note_read:
		return false
	research_note_read = true
	return true

func can_receive(transmission: RadioTransmission) -> bool:
	if transmission.one_shot and heard_stations.has(transmission.identifier):
		return false
	var current := flags()
	for key in transmission.required_flags:
		if not current.get(key, false):
			return false
	return true

func receive_call(transmission: RadioTransmission) -> bool:
	if not can_receive(transmission):
		return false
	heard_stations[transmission.identifier] = true
	return true

func inspect_photo(family: bool) -> void:
	if family:
		saw_family_photo = true
	else:
		saw_river_photo = true

func can_move_frame() -> bool:
	return saw_family_photo and correct_frequency_found and not hidden_button_found

func move_frame() -> bool:
	if not can_move_frame():
		return false
	hidden_button_found = true
	return true

func press_button() -> bool:
	if not hidden_button_found or hidden_access_revealed:
		return false
	hidden_access_revealed = true
	return true

func finish() -> bool:
	if not hidden_access_revealed or chapter_completed:
		return false
	chapter_completed = true
	return true

func objective() -> String:
	if chapter_completed: return ""
	if not fuse_found: return "fuse"
	if not powered: return "power"
	if not first_warning_heard: return ""
	if not study_discovered: return "study"
	if not research_note_read: return "notes"
	if not correct_frequency_found: return "tune"
	if not hidden_button_found: return "photo"
	if not hidden_access_revealed: return "button"
	return "stairs"

## Legacy names used by the transmission resource and scene probes. In the
## current chapter the notebook unlocks tuning and moving the frame finds the button.
func flags() -> Dictionary:
	return {
		"first_warning_heard": first_warning_heard,
		"hall_explored": hall_explored,
		"flashlight_found": flashlight_found,
		"fuse_found": fuse_found,
		"power_restored": powered,
		"study_discovered": study_discovered,
		"research_note_read": research_note_read,
		"radio_tuning_unlocked": research_note_read,
		"correct_frequency_found": correct_frequency_found,
		"photographs_examined": hidden_button_found,
		"hidden_button_found": hidden_button_found,
		"hidden_access_revealed": hidden_access_revealed,
		"chapter_completed": chapter_completed,
	}
