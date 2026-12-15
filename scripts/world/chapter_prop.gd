extends StaticBody3D
## Small chapter-specific interactable forwarding narrative state to its owner.
var interaction_text := "Examinar"
func _ready() -> void:
	interaction_text = str(get_meta("prompt", "Examinar"))
func interact(_actor: Node3D) -> void:
	var owner_node: Node = get_meta("owner")
	if is_instance_valid(owner_node):
		owner_node.handle_prop(str(get_meta("key", "")), interaction_text, str(get_meta("line", "")))
