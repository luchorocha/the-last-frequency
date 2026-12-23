extends Resource
class_name RadioTransmission
## Data-only definition for a tunable radio signal. Chapter code decides when
## to unlock it; the receiver owns only tuning and presentation.
@export var identifier: StringName
@export_range(50.0, 200.0, 0.1) var frequency_mhz := 88.7
@export_range(0.01, 2.0, 0.01) var tolerance_mhz := 0.08
@export var required_flags: PackedStringArray = []
@export var priority := 0
@export var one_shot := true

@export_group("Reception")
## Distance from the center to the edge of the audible signal, beyond the lock tolerance.
@export_range(0.01, 2.0, 0.01, "suffix:MHz") var reception_width_mhz := 0.5
@export_range(0.0, 5.0, 0.05, "suffix:s") var dwell_seconds := 0.4
@export var clip: AudioStream
## Optional band-limited opening words. Uses the same cue times as the full clip.
@export var filtered_clip: AudioStream
@export var caption_cues: Array[RadioCaption] = []

@export_group("Authoring only")
@export_multiline var source_notes := ""
@export_multiline var payoff_notes := ""

## Compare stepped positions before converting the distance to MHz. This
## keeps equidistant stations tied even when their centers differ by 0.2 MHz.
func distance_mhz(dial_tenths: int) -> float:
	return absi(dial_tenths - roundi(frequency_mhz * 10.0)) / 10.0

## Full transcript for review after the player has heard the call.
var subtitles: String:
	get:
		var lines := PackedStringArray()
		for cue in caption_cues:
			lines.append(cue.text)
		return " ".join(lines)
