extends CanvasLayer
## The chapter commits a move only when the family frame is confirmed.
signal dismissed(move_frame: bool)

var can_move_frame := false

func display(texture: Texture2D, family: bool, compared: bool, movable: bool) -> void:
	$Print.texture = texture
	can_move_frame = movable
	if compared:
		$Caption.text = "La misma tinta azul en las dos fotos. Siempre a mi lado."
	elif family:
		$Caption.text = "Mamá, papá y yo. ¿Quién dibujó a alguien más a mi lado?"
	else:
		$Caption.text = "Ese día en el río estaba solo. Me acuerdo de este banco."
	$Action.text = "[E] Mover el marco     [Esc] Volver" if movable else "[E] Volver"

func handle_input(event: InputEvent) -> bool:
	var confirm := event.is_action_pressed("interact")
	if not confirm and not event.is_action_pressed("ui_cancel"):
		return false
	hide()
	queue_free()
	dismissed.emit(confirm and can_move_frame)
	return true
