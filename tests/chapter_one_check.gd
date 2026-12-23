extends SceneTree
## Run with --headless --fixed-fps 60 -s res://tests/chapter_one_check.gd

const AudioTeardown = preload("res://scripts/audio_teardown.gd")
var errors: Array[String] = []

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var intro = load("res://scripts/menu/intro_cinematic.gd")
	for explore in [false, true]:
		intro.recap_pending = explore
		var scene := (load("res://scenes/main/main.tscn") as PackedScene).instantiate()
		root.add_child(scene)
		await process_frame
		var chapter := scene.get_node("ChapterOne")
		var hud := scene.get_node("Player/UI")
		var voice := scene.get_node("Player/ThoughtVoice") as AudioStreamPlayer
		var caption := hud.caption_label as Label
		var screen := root.get_visible_rect()
		_check(hud.caption_label.text.contains("mujer") == explore and not intro.recap_pending, "intro recap")
		if explore:
			chapter.get_node("Keys").interact(null)
			_check(hud.active_message_text.contains("llaves"), "keys")
			_check(hud.caption_label.text.contains("mujer") and voice.playing, "keys interrupted the recap")
			var bounds := caption.get_global_rect()
			_check(caption.horizontal_alignment == HORIZONTAL_ALIGNMENT_CENTER
					and caption.vertical_alignment == VERTICAL_ALIGNMENT_BOTTOM
					and is_equal_approx(bounds.get_center().x, screen.get_center().x)
					and screen.encloses(bounds) and bounds.end.y >= screen.end.y * .9,
					"Recap is not centered at the bottom of the screen")
			_check(hud.prompt_label.get_global_rect().end.y <= bounds.position.y
					and hud.message_label.get_global_rect().end.y <= bounds.position.y,
					"Interaction text overlaps the recap")
			chapter.get_node("Dinner").interact(null)
			_check(hud.active_message_text.contains("platos"), "dinner")
			chapter.get_node("KitchenNotebook").interact(null)
			await create_timer(.6).timeout
			_check(chapter.note_view.readable and _has_text(chapter.note_view, "Café")
					and not hud.message_label.visible and not chapter.state.study_discovered,
					"shopping list displaced dinner or advanced the story")
			_photo_key(KEY_E)
			chapter.get_node("Family photographs").interact(null)
			_check(chapter.photo_view.get_node("Print").texture == chapter.FAMILY_PHOTO, "family preview")
			_photo_key(KEY_E)
			chapter.get_node("Brian photograph").interact(null)
			_check(chapter.photo_view.get_node("Print").texture == chapter.BRIAN_PHOTO, "river preview")
			_check(chapter.photo_view.get_node("Caption").text.contains("tinta"), "matching drawings")
			_photo_key(KEY_ESCAPE)
			chapter.get_node("Research notebook").interact(null)
			await create_timer(.6).timeout
			_check(not chapter.flags.photographs_examined and not chapter.flags.research_note_read, "early exploration")
			_check(chapter.note_view.readable and chapter.note_view.context.text.contains("luz")
					and not _has_text(chapter.note_view, "88,7"), "early notebook exposed frequency")
			chapter._process(90)
			_check(chapter.hint_level == 0, "reading suppressed hints")
			_photo_key(KEY_ESCAPE)
		await create_timer(10).timeout
		chapter.get_node("Fuse box").interact(null)
		_check(not chapter.flags.power_restored, "missing fuse")
		hud.clear_message()
		chapter.hint_elapsed = 44.9
		paused = true
		chapter._process(45)
		await create_timer(.3).timeout
		_check(chapter.hint_level == 0, "pause suspended hints")
		paused = false
		await create_timer(.3).timeout
		_check(chapter.hint_level == 1 and hud.caption_label.text.contains("repuesto"), "first hint")
		if explore:
			voice.stop()
			hud.clear_caption()
			chapter.get_node("Family photographs").interact(null)
			chapter._process(60.0)
			_check(chapter.hint_level == 1 and chapter.hint_elapsed < 1.0, "photo advanced second hint")
			_photo_key(KEY_ESCAPE)
			chapter._process(45.0)
			_check(chapter.hint_level == 2 and hud.caption_label.text.contains("armario"), "second hint")
			voice.stop()
			hud.clear_caption()
			chapter._process(90.0)
			_check(not hud.caption_label.visible, "exhausted hints repeated")
		chapter.get_node("Spare fuse").interact(null)
		await create_timer(.05).timeout
		_check(chapter.hint_objective == "power" and chapter.hint_level == 0, "obsolete hints")
		chapter.get_node("Fuse box").interact(null)
		await create_timer(1.3).timeout
		_check(hud.caption_label.text == "No deberías haber vuelto.", "first warning")
		await create_timer(2.9).timeout
		chapter.get_node("Research notebook").interact(null)
		await create_timer(.6).timeout
		_check(chapter.note_view.readable and _has_text(chapter.note_view, "mamá")
				and _has_text(chapter.note_view, "88,7"), "parents and frequency")
		_photo_key(KEY_ENTER)
		chapter.on_hidden_radio_interacted()
		_check(chapter.radio_open, "tuner unlocked")
		chapter.tuned_frequency = 88.7
		chapter._update_radio_feedback()
		_check(chapter.radio_open and not chapter.state.correct_frequency_found, "Dial skipped the wait")
		await create_timer(.45).timeout
		_check(not voice.playing and hud.caption_label.text.contains("marco"), "transmission interrupts thoughts")
		_check(chapter.hidden_radio.voice_player.stream.resource_path.ends_with("radio_call.wav"), "second audio")
		chapter.get_node("Hidden panel").interact(null)
		_check(not chapter.flags.hidden_access_revealed, "panel bypass")
		chapter.get_node("Passage note").interact(null)
		_check(chapter.note_view == null, "read through closed panel")
		_check(hud.message_label.visible and hud.caption_label.text.contains("marco"), "prop replaced radio line")
		_check(not chapter.hints._think("spare") and not voice.playing, "thought spoke over radio")
		chapter.get_node("Family photographs").interact(null)
		_check(hud.caption_label.is_visible_in_tree() and hud.caption_label.text.contains("marco")
				and hud.get_node("Captions").layer > chapter.photo_view.layer, "photo obscured the radio caption")
		for node in ["Print", "Caption", "Action"]:
			_check(chapter.photo_view.get_node(node).get_global_rect().end.y <= caption.get_global_rect().position.y,
					"Photo %s overlaps the radio caption" % node)
		_photo_key(KEY_ESCAPE)
		_check(not chapter.flags.hidden_button_found and not paused, "cancel frame")
		chapter.get_node("Family photographs").interact(null)
		_photo_key(KEY_E)
		_check(chapter.flags.hidden_button_found, "button exposed")
		chapter.get_node("Hidden button").interact(null)
		await create_timer(.5).timeout
		_check(chapter.flags.hidden_access_revealed and chapter.note_view.page.modulate.a == 0,
				"note covered sliding panel")
		await create_timer(1).timeout
		_check(chapter.note_view.readable and _has_text(chapter.note_view, "apagarla"), "note at stairs")
		_photo_key(KEY_ESCAPE)
		chapter.get_node("Basement stair").interact(null)
		_check(chapter.flags.chapter_completed, "chapter ending")
		scene.queue_free()
		await process_frame
	if not await AudioTeardown.drain(self):
		quit(1)
		return
	for error in errors: push_error(error)
	if errors.is_empty(): print("[chapter1] PASS")
	quit(0 if errors.is_empty() else 1)

func _check(condition: bool, detail: String) -> void:
	if not condition: errors.append(detail)

func _has_text(view: CanvasLayer, fragment: String) -> bool:
	return view.find_children("*", "Label", true, false).any(func(label): return label.text.contains(fragment))

func _photo_key(code: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = true
	root.push_input(event)
	event.pressed = false
	root.push_input(event)
