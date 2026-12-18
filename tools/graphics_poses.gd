extends RefCounted
## Shared fixed camera poses used by visual captures and the performance runner.

const POSES := {
	"lamp_desk": {"position": Vector3(0.8, 0.1, -0.2), "target": Vector3(-3.5, 0.9, -1.0), "flashlight": false},
	"window": {"position": Vector3(0.8, 0.1, 0.8), "target": Vector3(4.1, 1.55, 0.0), "flashlight": false},
	"corridor": {"position": Vector3(2.5, 0.1, -1.4), "target": Vector3(2.5, 1.2, -5.6), "flashlight": false},
	"moon": {"position": Vector3(-2.0, 0.1, 1.4), "target": Vector3(3.4, 0.3, -0.4), "flashlight": false},
	"lamp": {"position": Vector3(1.8, 0.1, -1.8), "target": Vector3(0.0, 2.65, 0.0), "flashlight": false},
	"flashlight": {"position": Vector3(0.8, 0.1, 1.8), "target": Vector3(-2.5, 1.0, -2.5), "flashlight": true},
	"chapter_hall": {"position": Vector3(2.5, 0.1, -7.2), "target": Vector3(2.5, 1.2, -12.5), "flashlight": false},
	"chapter_kitchen": {"position": Vector3(0.4, 0.1, -11.1), "target": Vector3(-2.0, 1.1, -14.5), "flashlight": false},
	"chapter_study": {"position": Vector3(-0.1, 0.1, -17.8), "target": Vector3(-1.5, 1.0, -20.6), "flashlight": false},
	"chapter_service": {"position": Vector3(4.7, 0.1, -11.2), "target": Vector3(6.4, 1.1, -11.4), "flashlight": false},
}

const ARRIVAL_POSES := {
	"yard": {"position": Vector3(0, 0.1, 5.5), "target": Vector3(0, 2.1, -8.0), "flashlight": false},
	"house": {"position": Vector3(0.7, 0.1, -5.8), "target": Vector3(1.3, 2.3, -8.4), "flashlight": false},
	"path": {"position": Vector3(0.5, 0.1, 2.0), "target": Vector3(-0.2, 0.1, -5.5), "flashlight": true},
	"forest": {"position": Vector3(0, 0.1, 5.5), "target": Vector3(-13.0, 5.0, -23.0), "flashlight": false},
}
