class_name InputLabels
extends RefCounted
## Resolve prompts from the same InputMap events that handle the action.

static func for_action(action: StringName, alternatives := false) -> String:
	var labels := PackedStringArray()
	for event in InputMap.action_get_events(action):
		var label := _key_label(event) if event is InputEventKey else event.as_text()
		if not alternatives:
			return label
		labels.append(label)
	return " / ".join(labels) if not labels.is_empty() else "Sin asignar"

static func _key_label(event: InputEventKey) -> String:
	var code := event.keycode
	if event.physical_keycode != KEY_NONE:
		code = event.physical_keycode
		if DisplayServer.get_name() != "headless":
			var mapped := DisplayServer.keyboard_get_keycode_from_physical(code)
			if mapped != KEY_NONE:
				code = mapped
	if event.get_modifiers_mask() == 0:
		match code:
			KEY_LEFT: return "←"
			KEY_RIGHT: return "→"
			KEY_UP: return "↑"
			KEY_DOWN: return "↓"
			KEY_ESCAPE: return "Esc"
			KEY_SPACE: return "Espacio"
	return OS.get_keycode_string(code | event.get_modifiers_mask())

static func movement() -> String:
	return "%s %s %s %s" % [for_action("move_forward"), for_action("move_left"),
			for_action("move_backward"), for_action("move_right")]
