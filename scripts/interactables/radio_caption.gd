extends Resource
class_name RadioCaption
## Offset from the start of the station clip, independent of the game clock.
@export_range(0.0, 60.0, 0.001, "or_greater", "suffix:s") var start_seconds := 0.0
@export_multiline var text := ""
