extends RefCounted
## Release the last scene before quitting. Stopped voices (including
## ones replaced earlier in the frame) are released on the mixer thread.
## With --fixed-fps, SceneTree timers can expire before a single real mix.
static func drain(tree: SceneTree, last_scene: Node = null) -> bool:
	if last_scene != null:
		last_scene.queue_free()
		await tree.process_frame
	var start := Time.get_ticks_usec()
	while Time.get_ticks_usec() - start < 1_000_000:
		var elapsed := (Time.get_ticks_usec() - start) / 1_000_000.0
		if AudioServer.get_time_since_last_mix() < elapsed:
			# Let the main thread collect the mixer's retired playbacks.
			await tree.process_frame
			return true
		OS.delay_msec(1)
		await tree.process_frame
	push_error("Audio mixer did not advance after scene teardown")
	return false
