extends Control
## Keep the writing on a separate layer so it comes into focus after the lift.
const PAPER = preload("res://assets/textures/paper_albedo.png")

func _draw() -> void:
	var cover := Rect2(Vector2.ZERO, size).grow(10)
	for i in 5:
		draw_rect(Rect2(cover.position + Vector2(1, 8), cover.size).grow(i * 4), Color(0, 0, 0, .11))
	draw_rect(cover, Color("442b1d"))
	draw_rect(cover.grow(-2), Color("845433"), false, 1)
	draw_rect(cover.grow(-6), Color("98805a"))
	var half := size.x * .5
	_leaf(0, half)
	_leaf(half, half)
	# Use vertex shading so the fold stays smooth at every window scale.
	var shadow := Color(.16, .08, .03, .36)
	var clear := Color(shadow, 0)
	for width: float in [-25.0, 25.0]:
		draw_polygon([Vector2(half, 0), Vector2(half + width, 0), Vector2(half + width, size.y),
				Vector2(half, size.y)], [shadow, clear, clear, shadow])
	for y in range(34, int(size.y), 74):
		draw_line(Vector2(half, y), Vector2(half, y + 18), Color(.8, .73, .55, .65), 2)

func _leaf(x: float, width: float) -> void:
	var leaf := Rect2(x, 0, width, size.y)
	draw_rect(leaf, Color("fff0c7"))
	draw_texture_rect(PAPER, leaf, false, Color(1, 1, 1, .55))
	for y in range(88, int(size.y), 36):
		draw_line(Vector2(x + 8, y), Vector2(x + width - 8, y), Color(.26, .34, .42, .22))
	draw_line(Vector2(x + 43, 0), Vector2(x + 43, size.y), Color(.6, .15, .08, .34))
