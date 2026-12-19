extends Control
class_name QiBar

## Draws one affliction bar. Bipolar bars fill out from the centre (0 = balanced);
## unipolar bars fill from the left (0..100).

@export var bipolar: bool = true
@export var low_label: String = ""
@export var high_label: String = ""
@export var low_color: Color = Color(0.4, 0.6, 1.0)
@export var high_color: Color = Color(1.0, 0.45, 0.35)

const BAR_HEIGHT := 8.0
const CAPTION_SIZE := 8

var value: float = 0.0:
	set(v):
		value = v
		queue_redraw()


func _init() -> void:
	custom_minimum_size = Vector2(220, 20)


func _draw() -> void:
	draw_rect(Rect2(0, 0, size.x, BAR_HEIGHT), Color(0.12, 0.12, 0.12))

	if bipolar:
		var centre := size.x / 2.0
		var width := centre * clampf(value / 100.0, -1.0, 1.0)
		var colour := low_color if value < 0 else high_color
		draw_rect(Rect2(centre + minf(width, 0.0), 0, absf(width), BAR_HEIGHT), colour)
		draw_line(Vector2(centre, -2), Vector2(centre, BAR_HEIGHT + 2), Color.WHITE)
	else:
		var t := clampf(value / 100.0, 0.0, 1.0)
		draw_rect(Rect2(0, 0, size.x * t, BAR_HEIGHT), low_color.lerp(high_color, t))

	var font := get_theme_default_font()
	var caption_y := BAR_HEIGHT + 9
	var grey := Color(0.75, 0.75, 0.75)
	draw_string(font, Vector2(0, caption_y), low_label,
		HORIZONTAL_ALIGNMENT_LEFT, size.x, CAPTION_SIZE, grey)
	draw_string(font, Vector2(0, caption_y), high_label,
		HORIZONTAL_ALIGNMENT_RIGHT, size.x, CAPTION_SIZE, grey)
