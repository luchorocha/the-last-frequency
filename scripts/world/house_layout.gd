extends RefCounted
## Clear interior footprints (x,z). Shared thresholds belong to the adjoining slab.
const ENTRY := Rect2(-3,-2.25,6,4.5)
const HALL := Rect2(1.35,-7.5,1.6,5)
const KITCHEN := Rect2(-3,-7.5,4.2,5)
const WORKSHOP := Rect2(-5.95, -4.95, 2.7, 4.6)
const WORKSHOP_OVERHANG := .425
const WORKSHOP_ENTRY_Z := -1.3
const WORKSHOP_KITCHEN_Z := -3.95
const CABINET := Vector3(-5.69, 0, -1.34)
const STUDY := Rect2(-2.05,-11.65,5,4)
const SERVICE := Rect2(3.2,-7.2,4.5,1.4)
const SERVICE_ROOF := Rect2(2.96, -7.62, 5.24, 2.24)
const THRESHOLD := Rect2(1.65,2.25,1,.25)
const YARD := Rect2(-6.5,2.5,13,15)
const HEIGHT := 2.8
const DOOR := 2.15
const PORCH := Rect2(-3.25,2.5,6.5,2)
const PATH := Rect2(DOOR-.83,PORCH.end.y,1.66,17*.75)
const TABLE := Vector3(-.9,0,-5.3)
const DESK := Vector3(-.1,0,-10.7)
const START := Vector3(2.15,0,1.45)

static func ground_room(q: Vector2) -> Rect2:
	for area: Rect2 in [ENTRY,HALL,KITCHEN,WORKSHOP,STUDY]:
		if area.grow(.13).has_point(q):
			return area
	return Rect2()

static func inside(p: Vector3) -> bool:
	var q := Vector2(p.x,p.z)
	if SERVICE.grow(.13).has_point(q):
		return p.y >= -.95 and p.y < .5
	return p.y >= -.15 and p.y < .5 and ground_room(q).has_area()

static func playable(p: Vector3) -> bool:
	if inside(p):
		return true
	var q := Vector2(p.x,p.z)
	return p.y >= -.15 and p.y < .5 and (THRESHOLD.has_point(q) or YARD.has_point(q))
