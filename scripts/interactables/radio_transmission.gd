extends Resource
class_name RadioTransmission
## Data-only definition for a tunable radio signal. Chapter code decides when
## to unlock it; the receiver owns only tuning and presentation.
@export var identifier: StringName
@export_range(50.0, 200.0, 0.1) var frequency_mhz := 88.7
@export_range(0.01, 2.0, 0.01) var tolerance_mhz := 0.08
@export_multiline var subtitles := ""
@export var required_flags: PackedStringArray = []
@export var priority := 0
@export var one_shot := true
