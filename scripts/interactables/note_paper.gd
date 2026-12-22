extends Control
## Keep the writing on a separate layer so it comes into focus after the lift.
const PAPER = preload("res://assets/textures_pbr/paper/paper_albedo.png")
var single_sheet := false

func use_single_sheet() -> void:
	single_sheet = true
	offset_left = -320
	offset_right = 320
	pivot_offset.x = 320
	queue_redraw()

func _draw() -> void:
	var cover := Rect2(Vector2.ZERO, size).grow(0 if single_sheet else 10)
	for i in 5:
		draw_rect(Rect2(cover.position + Vector2(1, 8), cover.size).grow(i * 4), Color(0, 0, 0, .11))
	if single_sheet:
		_leaf(0, size.x)
		# Torn binding holes and a crease where the page was folded.
		for y in range(20, int(size.y), 40):
			draw_circle(Vector2(18, y), 6.5, Color("4a3521"), true, -1, true)
			draw_line(Vector2(0, y - 1), Vector2(18, y), Color("4a3521"), 1.8)
		draw_line(Vector2(0, 220), Vector2(size.x, 217), Color(.25, .1, .0, .16), 2)
		draw_line(Vector2(0, 222), Vector2(size.x, 219), Color(1, .94, .8, .35), 2)
		return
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
