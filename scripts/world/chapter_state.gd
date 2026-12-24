extends RefCounted
## Permanent discoveries belong to one playthrough. Playback attempts live on the receiver.
signal power_changed(powered: bool)

const PLEA := &"msg_01"
const ORDER := &"msg_02"
var entered_house := false
var hall_explored := false
var flashlight_found := false
var fuse_found := false
var study_discovered := false
var research_note_read := false
var heard: Dictionary[StringName, bool] = {}
var evidence: Dictionary[StringName, bool] = {}
var saw_family_photo := false
var saw_river_photo := false
var hidden_button_found := false
var hidden_access_revealed := false
var demo_ended := false
var powered := false:
	set(value):
		if powered != value:
			powered = value
			power_changed.emit(powered)
var plea_pending: bool:
	get: return powered and not heard.has(PLEA) and not demo_ended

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
	powered = true
	return true

func visit_study() -> void:
	study_discovered = true

func read_notebook() -> bool:
	visit_study()
	if not powered or research_note_read:
		return false
	research_note_read = true
	return true

func complete_message(id: StringName) -> bool:
	if not powered or demo_ended or heard.has(id):
		return false
	if id != (ORDER if heard.has(PLEA) else PLEA):
		return false
	heard[id] = true
	return true

func inspect_photo(family: bool) -> void:
	if family:
		saw_family_photo = true
	else:
		saw_river_photo = true

func can_move_frame() -> bool:
	return saw_family_photo and heard.has(ORDER) and not hidden_button_found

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

func end_demo() -> bool:
	if not hidden_access_revealed or demo_ended:
		return false
	demo_ended = true
	return true

func objective() -> String:
	if demo_ended: return ""
	if hidden_access_revealed: return "stairs"
	if hidden_button_found: return "button"
	if heard.has(ORDER): return "photo"
	if not fuse_found: return "fuse"
	if not powered: return "power"
	if plea_pending: return ""
	return "receiver" if study_discovered else "study"

func flags() -> Dictionary:
	return {
		"plea_heard": heard.has(PLEA),
		"order_heard": heard.has(ORDER),
		"hall_explored": hall_explored,
		"flashlight_found": flashlight_found,
		"fuse_found": fuse_found,
		"power_restored": powered,
		"study_discovered": study_discovered,
		"research_note_read": research_note_read,
		"photographs_examined": hidden_button_found,
		"hidden_button_found": hidden_button_found,
		"hidden_access_revealed": hidden_access_revealed,
		"demo_ended": demo_ended,
	}
