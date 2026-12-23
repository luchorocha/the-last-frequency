class_name DialogueMixer
extends Node
## One mixer per playable scene or intro. Dedicated gain effects keep the
## listener's bus levels and the spatial mix at each source independent.

var _voices: Array[Node]
var _target_db: float
var ending := false
var _silence_left := 0.0
@onready var _ambience := AudioServer.get_bus_effect(AudioServer.get_bus_index("Ambience"), 0) as AudioEffectAmplify
@onready var _effects := AudioServer.get_bus_effect(AudioServer.get_bus_index("Effects"), 0) as AudioEffectAmplify

func _init(voices: Array[Node], target_db := -11.0) -> void:
	_voices = voices
	_target_db = target_db

func needs_quiet() -> bool:
	if ending or _silence_left > 0.0 or get_tree().has_group("modal_interaction"):
		return true
	for voice in _voices:
		if voice.playing:
			return true
	return false

## Cue a pause in room sounds around a recording. A zero duration cancels it.
## Only the scene-owned gain changes, so user levels and speech are preserved.
func silence_room(seconds: float) -> void:
	_silence_left = maxf(0.0, seconds)

func _process(delta: float) -> void:
	if _silence_left > 0.0:
		_silence_left = maxf(0.0, _silence_left - delta)
		_ambience.volume_db = move_toward(_ambience.volume_db, -60, delta * 240)
		_effects.volume_db = move_toward(_effects.volume_db, -60, delta * 240)
		return
	var quiet := needs_quiet()
	var target := _target_db if quiet else 0.0
	var speed := 90.0 if _ambience.volume_db < _target_db else (75.0 if quiet else 13.0)
	_ambience.volume_db = move_toward(_ambience.volume_db, target, delta * speed)
	_effects.volume_db = move_toward(_effects.volume_db, target * .65, delta * speed)

func _exit_tree() -> void:
	_ambience.volume_db = 0.0
	_effects.volume_db = 0.0
