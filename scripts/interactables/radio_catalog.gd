extends Resource
class_name RadioCatalog
## The catalog is shared. Eligibility and listening history belong to each run.
@export var stations: Array[RadioTransmission] = []

func nearest(dial_tenths: int, eligible: Callable) -> RadioTransmission:
	var best: RadioTransmission
	var best_distance := INF
	for candidate in stations:
		var distance := candidate.distance_mhz(dial_tenths)
		if distance >= candidate.reception_width_mhz or not eligible.call(candidate):
			continue
		if distance < best_distance or (distance == best_distance and _wins_tie(candidate, best)):
			best = candidate
			best_distance = distance
	return best

func _wins_tie(candidate: RadioTransmission, current: RadioTransmission) -> bool:
	if candidate.priority != current.priority:
		return candidate.priority > current.priority
	return String(candidate.identifier) < String(current.identifier)
