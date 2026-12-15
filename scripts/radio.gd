extends StaticBody3D

var interaction_text := "Escuchar la transmisión"
var has_played := false

func interact() -> void:
	if has_played:
		interaction_text = "La radio solo emite estática."
		return
	has_played = true
	interaction_text = "Una voz susurra: 'No tendrías que haber vuelto.'"
	print("RADIO: [static] ... no tendrías que haber vuelto ... [static]")
