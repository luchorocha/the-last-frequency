extends RefCounted
## Shared fixed camera poses used by visual captures and the performance runner.

## Before adding the scene, keep gameplay, input and pause overlays out of
## the measurement. The storm is a sibling and can still run independently.
static func prepare_scene(scene: Node, window: Window) -> void:
	window.gui_disable_input = true
	scene.get_node("Player").process_mode = Node.PROCESS_MODE_DISABLED
	scene.get_node("Player/UI").hide()
	scene.get_node("ChapterOne").process_mode = Node.PROCESS_MODE_DISABLED
	scene.get_node("PauseMenu").process_mode = Node.PROCESS_MODE_DISABLED
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

const POSES := {
	"lamp_desk": {"position": Vector3(0.8, 0.1, -0.2), "target": Vector3(-3.5, 0.9, -1.0), "flashlight": false},
	"window": {"position": Vector3(0.8, 0.1, 0.8), "target": Vector3(4.1, 1.55, 0.0), "flashlight": false},
	"corridor": {"position": Vector3(2.15, 0.1, .4), "target": Vector3(2.15, 1.2, -5.6), "flashlight": false},
	"moon": {"position": Vector3(-2.0, 0.1, 1.4), "target": Vector3(3.4, 0.3, -0.4), "flashlight": false},
	"lamp": {"position": Vector3(1.1, 0.1, -1.6), "target": Vector3(0.0, 2.65, 0.0), "flashlight": false},
	"flashlight": {"position": Vector3(0.8, 0.1, 1.8), "target": Vector3(-2.5, 1.0, -2.5), "flashlight": true},
	"chapter_hall": {"position": Vector3(2.15, 0.1, -3.1), "target": Vector3(2.15, 1.2, -7.8), "flashlight": false},
	"chapter_kitchen": {"position": Vector3(.7, 0.1, -6.9), "target": Vector3(-.9, 1.1, -4.2), "flashlight": false},
	"chapter_stairs": {"position": Vector3(2.15, .05, -8.7), "target": Vector3(2.15, 4, -14.4), "flashlight": true},
	"chapter_dialer": {"position": Vector3(-4.45, .05, -3.4), "target": Vector3(-4.35, 1.3, -4.8), "flashlight": false},
	"chapter_study": {"position": Vector3(1.5, 3.1, -14.8), "target": Vector3(0, 4.0, -17.2), "flashlight": false},
	"chapter_service": {"position": Vector3(3.7, 0.1, -6.5), "target": Vector3(6.4, -.3, -6.5), "flashlight": false},
}

const ARRIVAL_POSES := {
	"yard": {"position": Vector3(2.15, .1, 14.5), "target": Vector3(1, 1.95, 2.5), "flashlight": false},
	"house": {"position": Vector3(.35, .1, 5.85), "target": Vector3(1.7, 1.5, 2.5), "flashlight": false},
	"path": {"position": Vector3(-4.9, .1, 9), "target": Vector3(0, 1.85, 3.6), "flashlight": true},
	"forest": {"position": Vector3(2.15, .1, 3.3), "target": Vector3(1, 1.1, 14), "flashlight": false},
}
