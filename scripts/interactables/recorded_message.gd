class_name RecordedMessage
extends Resource
## One stored recording, independent of its playback device.
@export var identifier: StringName
@export var clip: AudioStream
@export var caption_cues: Array[RadioCaption] = []
@export_multiline var source_notes := ""

var subtitles: String:
	get:
		var lines := PackedStringArray()
		for cue in caption_cues:
			lines.append(cue.text)
		return " ".join(lines)
