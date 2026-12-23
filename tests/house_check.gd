extends SceneTree

const Layout = preload("res://scripts/world/house_layout.gd")
const AudioTeardown = preload("res://scripts/audio_teardown.gd")
var player: CharacterBody3D
var errors: Array[String] = []

func _initialize() -> void:
	_run.call_deferred()

func _walk(action: String, frames: int) -> void:
	Input.action_press(action)
	Input.action_press("run")
	for i in frames:
		await physics_frame
		if not Layout.inside(player.position):
			errors.append("Escaped at %s" % player.position)
			break
	Input.action_release(action)
	Input.action_release("run")
	player.velocity = Vector3.ZERO

func _use_door(door: StaticBody3D) -> void:
	var ray := player.interaction_ray as RayCast3D
	ray.look_at(door.get_node("CollisionShape3D").global_position)
	ray.force_raycast_update()
	if ray.get_collider() != door:
		errors.append("Could not aim at %s from %s" % [door.name, player.position])
		return
	var action := InputEventAction.new()
	action.action = "interact"
	action.pressed = true
	root.push_input(action)
	action.pressed = false
	root.push_input(action)
	ray.rotation = Vector3.ZERO

func _check_door(door: StaticBody3D) -> void:
	var start := door.transform
	for side: int in [1, -1]:
		var approach := start.basis.z * side
		player.position = start * Vector3(.5, 0, 0) + approach * .82
		await physics_frame
		if not player.test_move(player.transform, -approach * .9):
			errors.append(door.name + " did not block the opening")
		_use_door(door)
		await create_timer(.55).timeout
		if not is_equal_approx(door.swing, side * PI/2) or not door.interaction_text.begins_with("Cerrar"):
			errors.append(door.name + " did not swing away from the player")
		var hit := KinematicCollision3D.new()
		if player.test_move(player.transform, -approach * 1.6, hit):
			errors.append("%s blocked by %s from %s" % [door.name, hit.get_collider().name, player.position])
		_use_door(door)
		await create_timer(.55).timeout
		if not door.transform.is_equal_approx(start) or not door.interaction_text.begins_with("Abrir"):
			errors.append(door.name + " failed to return to the jamb")

func _check_entry_desk(scene: Node) -> void:
	var desk := scene.get_node("Desk") as StaticBody3D
	var shape := desk.get_node("CollisionShape3D") as CollisionShape3D
	var half := (shape.shape as BoxShape3D).size / 2
	var gap := shape.global_position.z - half.z - (Layout.WORKSHOP_ENTRY_Z + .5)
	if gap < 1.2:
		errors.append("Entry desk crowds the workshop door (%.2f m clear)" % gap)
	var wall_gap := shape.global_position.x - half.x - Layout.ENTRY.position.x
	var front_gap := Layout.ENTRY.end.y - (shape.global_position.z + half.z)
	if not is_zero_approx(wall_gap) or front_gap < 0 or front_gap > .08:
		errors.append("Entry desk is not tucked into the southwest corner")
	for path in ["Chair", "ChapterOne/Clock"]:
		var prop := scene.get_node(path) as Node3D
		if not is_equal_approx(prop.global_position.z, desk.global_position.z):
			errors.append(path + " is not aligned with the entry desk")

func _check_window(window: StaticBody3D, space: PhysicsDirectSpaceState3D) -> void:
	var outward := window.global_basis.x
	var along := window.global_basis.z
	var half := (window.get_node("CollisionShape3D").shape as BoxShape3D).size / 2
	for side: int in [-1, 1]:
		for row: int in [-1, 1]:
			var pane := window.global_position + (along * half.z * side + Vector3.UP * half.y * row) / 2
			var query := PhysicsRayQueryParameters3D.create(pane - outward * .35, pane + outward * .35,
					1, [player.get_rid()])
			if space.intersect_ray(query).get("collider") != window:
				errors.append("No solid glass at %s on %s" % [pane, window.name])
			query.exclude = [player.get_rid(), window.get_rid()]
			if not space.intersect_ray(query).is_empty():
				errors.append("Wall behind %s at %s" % [window.name, pane])
		for edge: Vector3 in [along * (half.z + .04), Vector3.UP * (half.y + .04)]:
			var wall := window.global_position + edge * side
			var query := PhysicsRayQueryParameters3D.create(wall - outward * .2, wall + outward * .2,
					1, [player.get_rid(), window.get_rid()])
			if space.intersect_ray(query).is_empty():
				errors.append("Gap around %s at %s" % [window.name, wall])

func _run() -> void:
	var scene := (load("res://scenes/main/main.tscn") as PackedScene).instantiate()
	root.add_child(scene)
	var chapter := scene.get_node("ChapterOne")
	player = scene.get_node("Player")
	chapter.safeguards = false
	for guard in get_nodes_in_group("perimeter"):
		guard.collision_layer = 0
		guard.collision_mask = 0
	await physics_frame
	await physics_frame
	var space := player.get_world_3d().direct_space_state
	_check_entry_desk(scene)
	for room in ["Workshop", "Kitchen", "Hall", "Study"]:
		_check_window(chapter.get_node(room + "Window"), space)
	# Query the capsule's travel fraction directly. At the exact joint of a
	# wall and a door, test_move can miss the contact when resolving a slide.
	var body := player.get_node("CollisionShape3D") as CollisionShape3D
	var sweep := PhysicsShapeQueryParameters3D.new()
	sweep.shape = body.shape
	sweep.exclude = [player.get_rid()]
	sweep.collision_mask = player.collision_mask
	for area: Rect2 in [Layout.ENTRY,Layout.HALL,Layout.STUDY,Layout.KITCHEN,Layout.WORKSHOP,Layout.SERVICE]:
		for ix in roundi(area.size.x*5):
			for iz in roundi(area.size.y*5):
				var q := area.position + Vector2(ix+.5,iz+.5)*.2
				var height := 3.0 if area == Layout.STUDY else 0.0
				var foot := Vector3(q.x,height+.04,q.y)
				var top := Vector3(q.x,height+2.72,q.y)
				for segment in [[foot,foot-Vector3.UP*1.1],[top,top+Vector3.UP*.2]]:
					var query := PhysicsRayQueryParameters3D.create(segment[0],segment[1],1,[player.get_rid()])
					if space.intersect_ray(query).is_empty():
						errors.append("Missing slab at %s" % segment[0])
		# Probe each edge and both corners with the real player capsule.
		for normal: Vector2 in [Vector2.LEFT,Vector2.RIGHT,Vector2.UP,Vector2.DOWN]:
			sweep.motion = Vector3(normal.x, 0, normal.y) * .8
			var tangent := normal.orthogonal()
			var length := absf(tangent.dot(area.size))
			for i in ceili(length*10)+1:
				var offset := clampf(i*.1,.31,length-.31)-length/2
				var q: Vector2 = area.get_center()+normal*(absf(normal.dot(area.size))/2-.4)+tangent*offset
				# Every doorway starts closed, including both ends of the workshop.
				var y := clampf((4.4-q.x)*.4,-.8,0) if area == Layout.SERVICE else 0.0
				if area == Layout.STUDY:
					if normal == Vector2.DOWN and q.x > 1.34:
						continue # Opening onto stairs
					y = 3.0
				sweep.transform = body.transform.translated(Vector3(q.x, y+.03, q.y))
				if space.cast_motion(sweep)[0] >= 1.0:
					errors.append("Unsealed edge %s" % q)
	for path in ["Door", "KitchenDoor", "StudyDoor", "WorkshopEntryDoor", "WorkshopKitchenDoor"]:
		await _check_door(scene.get_node(path))
	# Walk the shortcut both ways with the hall doors shut and recovery off.
	player.position = Vector3(-1.2, 0, Layout.WORKSHOP_ENTRY_Z)
	await physics_frame
	_use_door(scene.get_node("WorkshopEntryDoor"))
	await create_timer(.55).timeout
	await _walk("move_left", 49)
	if player.position.x > -3.7: errors.append("Entry to workshop blocked")
	await _walk("move_forward", 45)
	_use_door(scene.get_node("WorkshopKitchenDoor"))
	await create_timer(.55).timeout
	await _walk("move_right", 38)
	if player.position.x < -2.6: errors.append("Workshop to kitchen blocked")
	await _walk("move_left", 38)
	await _walk("move_backward", 45)
	await _walk("move_right", 49)
	if player.position.x < -1.6: errors.append("Workshop return blocked")
	# Verify interaction lines of sight from standing height with the actual ray.
	var ray := player.get_node("CameraPivot/Camera3D/InteractionRay") as RayCast3D
	var stations := {
		"Workshop flashlight": Vector3(-4.35,0,-1.3),
		"Spare fuse": Vector3(-4.35,0,-1.3), "Keys": Vector3(2,0,1),
		"Autodialer": Vector3(-4.45,0,-3.45), "Warranty folder": Vector3(-3.95,0,-3.5),
		"Clock": Vector3(-1.1,0,1.5), "Dinner": Vector3(.64,0,-5),
		"KitchenNotebook": Vector3(.64,0,-5),
		"Fuse box": Vector3(-1.8,0,-6.7), "Research notebook": Vector3(.45,3,-15.7),
		"HiddenShortwaveRadio": Vector3(.65,3,-15.75),
		"Family photographs": Vector3(2,0,-5.15), "Brian photograph": Vector3(2,0,-3.65),
		"Hidden panel": Vector3(2.15,0,-6.5)
	}
	for key in stations:
		var target := chapter.get_node(key) as Node3D
		player.position = stations[key]
		var shape := target.find_children("*","CollisionShape3D",true,false)[0] as CollisionShape3D
		ray.look_at(target.get_node("SecondPlate").global_position if key == "Dinner" else shape.global_position)
		ray.force_raycast_update()
		if ray.get_collider() != target: errors.append("Cannot reach %s" % key)
	ray.rotation = Vector3.ZERO
	player.position = Vector3(2.15,0,-6.5)
	await _walk("move_right",60)
	if player.position.x > 2.95: errors.append("Closed panel bypass")
	chapter._reveal_hidden_access()
	await _walk("move_right",20)
	if player.position.x > 2.95: errors.append("Moving panel bypass")
	await create_timer(1).timeout
	for i in 2:
		await _walk("move_right",110)
		if player.position.x < 7 or player.position.y > -.7: errors.append("Descent %s" % player.position)
		await _walk("move_left",110)
		if player.position.x > 2.95: errors.append("Ascent %s" % player.position)
	for side in ["move_left","move_right"]:
		player.position = Vector3(2.15,0,-3.15)
		Input.action_press(side)
		await _walk("move_backward",50)
		Input.action_release(side)
	player.position = Layout.START
	var hall_door := scene.get_node("Door")
	await _walk("move_forward", 65)
	if player.position.z < -2.1: errors.append("Closed hall door bypass")
	hall_door.interact(player)
	await create_timer(.6).timeout
	await _walk("move_forward", 62)
	scene.get_node("StudyDoor").interact(player)
	await create_timer(.6).timeout
	await _walk("move_forward", 245)
	if not Layout.in_study(player.position): errors.append("Study unreachable %s" % player.position)
	if Layout.room_at(player.position) != Layout.STUDY or Layout.room_at(player.position - Vector3.UP * 3).has_area():
		errors.append("Study detection ignored floor height")
	await _walk("move_backward",365)
	if player.position.z < 0: errors.append("Return blocked")
	hall_door.interact(player)
	await create_timer(.6).timeout
	if not is_zero_approx(hall_door.swing): errors.append("Could not close hall door")
	chapter.safeguards = true
	player.position.y = -4
	await physics_frame
	await physics_frame
	if chapter.recoveries != 1 or not Layout.inside(player.position): errors.append("Recovery failed")
	if not await AudioTeardown.drain(self, scene):
		errors.append("Audio did not finish")
	for message in errors: push_error(message)
	if errors.is_empty(): print("[house] PASS")
	quit(int(not errors.is_empty()))
