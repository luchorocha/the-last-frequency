class_name DialogueMixer
extends Node
## One mixer per playable scene or intro. Dedicated gain effects keep the
## listener's bus levels and the spatial mix at each source independent.

var _voices: Array[Node]
var _target_db: float
var ending := false
@onready var _ambience := AudioServer.get_bus_effect(AudioServer.get_bus_index("Ambience"), 0) as AudioEffectAmplify
@onready var _effects := AudioServer.get_bus_effect(AudioServer.get_bus_index("Effects"), 0) as AudioEffectAmplify

func _init(voices: Array[Node], target_db := -11.0) -> void:
	_voices = voices
	_target_db = target_db

func needs_quiet() -> bool:
	if ending or get_tree().has_group("modal_interaction"):
		return true
	for voice in _voices:
		if voice.playing:
			return true
	return false

func _process(delta: float) -> void:
	var quiet := needs_quiet()
	var target := _target_db if quiet else 0.0
	if _ambience.volume_db == target:
		return
	_set_gain(move_toward(_ambience.volume_db, target, delta * (75.0 if quiet else 13.0)))

func _set_gain(db: float) -> void:
	_ambience.volume_db = db
	_effects.volume_db = db * 0.65

func _exit_tree() -> void:
	_set_gain(0.0)
