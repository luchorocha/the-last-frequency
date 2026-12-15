class_name Interactable
extends StaticBody3D
## Base class for the interaction contract. Any node exposing
## `interact(actor: Node3D) -> void` can be used by the player, which detects
## it duck-typed via has_method("interact") - no coupling either way.

## Text shown in the player's contextual prompt while looking at this object.
@export var interaction_text: String = "Interactuar"

## Override in subclasses. `actor` is the node performing the interaction
## (the player), so interactables can react relative to it without holding a
## reference.
func interact(_actor: Node3D) -> void:
	push_warning("%s: interact() not overridden" % name)
