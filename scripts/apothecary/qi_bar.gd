extends Control
class_name QiBar

## Draws one affliction bar. Bipolar bars fill out from the centre (0 = balanced);
## unipolar bars fill from the left (0..100).
## Optionally draws a white tick at `marker_value` (e.g. the customer's
## current Qi, while the fill shows the Qi after a remedy).

# Display info for each QiState property:
# key -> [display name, bipolar, low label, high label, low colour, high colour]
const INFO := {
	&"qi_quantity": ["Qi Quantity", true, "Deficit", "Abundance", Color(0.65, 0.6, 0.55), Color(1.0, 0.85, 0.3)],
	&"thermal_balance": ["Thermal", true, "Cold", "Hot", Color(0.4, 0.6, 1.0), Color(1.0, 0.4, 0.3)],
	&"qi_circulation": ["Circulation", true, "Stagnant", "Flowing", Color(0.6, 0.4, 0.75), Color(0.4, 0.9, 0.5)],
	&"urgency": ["Urgency", false, "Low", "High", Color(0.9, 0.85, 0.4), Color(1.0, 0.35, 0.25)],
	&"persistence": ["Persistence", false, "Brief", "Lingering", Color(0.5, 0.75, 0.9), Color(0.35, 0.35, 0.85)],
}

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

var show_marker: bool = false:
	set(v):
		show_marker = v
		queue_redraw()

var marker_value: float = 0.0:
	set(v):
		marker_value = v
		queue_redraw()


func _init() -> void:
	custom_minimum_size = Vector2(180, 20)


## Creates a bar set up for one QiState property (see INFO).
static func create(key: StringName) -> QiBar:
	var info: Array = INFO[key]
	var bar := QiBar.new()
	bar.bipolar = info[1]
	bar.low_label = info[2]
	bar.high_label = info[3]
	bar.low_color = info[4]
	bar.high_color = info[5]
	return bar


static func display_name(key: StringName) -> String:
	return INFO[key][0]


func _value_to_x(v: float) -> float:
	if bipolar:
		return size.x / 2.0 * (1.0 + clampf(v / 100.0, -1.0, 1.0))
	return size.x * clampf(v / 100.0, 0.0, 1.0)


func _draw() -> void:
	draw_rect(Rect2(0, 0, size.x, BAR_HEIGHT), Color(0.12, 0.12, 0.12))

	if bipolar:
		var centre := size.x / 2.0
		var x := _value_to_x(value)
		var colour := low_color if value < 0 else high_color
		draw_rect(Rect2(minf(centre, x), 0, absf(x - centre), BAR_HEIGHT), colour)
		draw_line(Vector2(centre, -2), Vector2(centre, BAR_HEIGHT + 2), Color(1, 1, 1, 0.5))
	else:
		var t := clampf(value / 100.0, 0.0, 1.0)
		draw_rect(Rect2(0, 0, _value_to_x(value), BAR_HEIGHT), low_color.lerp(high_color, t))

	if show_marker:
		var mx := _value_to_x(marker_value)
		draw_line(Vector2(mx, -3), Vector2(mx, BAR_HEIGHT + 3), Color.WHITE, 2.0)

	var font := get_theme_default_font()
	var caption_y := BAR_HEIGHT + 9
	var grey := Color(0.75, 0.75, 0.75)
	draw_string(font, Vector2(0, caption_y), low_label,
		HORIZONTAL_ALIGNMENT_LEFT, size.x, CAPTION_SIZE, grey)
	draw_string(font, Vector2(0, caption_y), high_label,
		HORIZONTAL_ALIGNMENT_RIGHT, size.x, CAPTION_SIZE, grey)
