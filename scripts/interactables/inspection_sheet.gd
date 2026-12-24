extends Control
## A flat face in the inspector. Only the preview uses this artwork.
enum Kind { PHOTO, LETTER, CARBON, SLEEVE, FOLDER, SERVICE, DIALER }
const PAPER := preload("res://assets/textures_pbr/paper/paper_albedo.png")
const HAND := preload("res://fonts/free-handstyle.otf")
const STOCK := {
	Kind.PHOTO: Color("ffefcd"),
	Kind.LETTER: Color("fff3dc"),
	Kind.CARBON: Color("bac8d9"),
	Kind.SLEEVE: Color("ddd9bd"),
	Kind.FOLDER: Color("daa465"),
	Kind.SERVICE: Color("f4e4b6"),
	Kind.DIALER: Color("767562"),
}

var kind := Kind.PHOTO
var reverse := false
@onready var ink: Label = $Text

func present(format: Kind, back: bool, text: String) -> void:
	kind = format
	reverse = back
	var handwritten := kind in [Kind.PHOTO, Kind.LETTER]
	var display := kind == Kind.DIALER and not back
	if handwritten:
		ink.add_theme_font_override("font", HAND)
	else:
		ink.remove_theme_font_override("font")
	ink.add_theme_font_size_override("font_size", 42 if handwritten else 26)
	ink.add_theme_color_override("font_color", Color("ffd884") if display else Color("292432"))
	ink.anchor_right = .71 if display else .91
	ink.text = text
	queue_redraw()

func _draw() -> void:
	var face := Rect2(Vector2.ZERO, size)
	var brown := Color("583c2b")
	var faded := Color(brown, .32)
	var stock: Color = STOCK[kind]
	for i in 5:
		draw_rect(Rect2(Vector2(2, 7), size).grow(3.0 * i), Color(0, 0, 0, .1))
	if kind == Kind.FOLDER:
		draw_rect(Rect2(12, -19, size.x * .34, 21), stock.darkened(.15))
	draw_rect(face, stock)
	draw_texture_rect(PAPER, face, false, Color(1, 1, 1, .45))
	draw_rect(face, faded, false, 2)
	match kind:
		Kind.DIALER:
			if reverse:
				draw_rect(face.grow(-30), Color("e8dcb9"))
				draw_rect(face.grow(-34), brown, false, 2)
			else:
				var screen := Rect2(32, 39, size.x * .70, size.y - 78)
				draw_rect(screen.grow(6), Color("453d31"))
				draw_rect(screen, Color("151e19"))
				for i in 9:
					draw_rect(Rect2(size.x * .80, size.y * (.18 + .055 * i), size.x * .14, 8), Color("25221c"))
				draw_circle(size * Vector2(.87, .78), 12, Color("263627"))
				draw_circle(size * Vector2(.87, .78), 8, Color("bbef82"))
			_rivets(15)
		Kind.SERVICE:
			draw_rect(face.grow(-16), brown, false, 2)
			draw_rect(Rect2(20, 21, size.x - 40, 17), Color("943625"))
			_rivets(9)
		Kind.FOLDER:
			draw_line(Vector2(19, 0), Vector2(19, size.y), faded, 3)
			draw_line(Vector2(26, 0), Vector2(26, size.y), faded, 2)
			for edge in [0.0, size.y]:
				var pin := Vector2(size.x - 34, edge)
				draw_line(pin, pin + Vector2(-10, 72 if edge == 0 else -97), brown, 9)
		Kind.LETTER, Kind.CARBON:
			for y in range(41, int(size.y), 39):
				draw_line(Vector2(15, y), Vector2(size.x - 15, y), Color(.14, .22, .34, .16))
			draw_line(Vector2(39, 0), Vector2(39, size.y), Color(.6, .2, .12, .3))
		Kind.SLEEVE:
			for i in 3:
				draw_rect(Rect2(0, 12 + 9 * i, size.x, 8), [Color("7c3025"), Color("b98e49"), brown][i])
			draw_line(Vector2(0, size.y - 40), Vector2(size.x, size.y - 40), faded, 3)
		Kind.PHOTO:
			draw_rect(face.grow(-9), faded, false, 1)

func _rivets(margin: float) -> void:
	for x in [margin, size.x - margin]:
		for y in [margin, size.y - margin]:
			var p := Vector2(x, y)
			draw_circle(p, 5, Color("413c32"))
			draw_line(p - Vector2(3, 2), p + Vector2(3, 2), Color("aea990"), 2)
