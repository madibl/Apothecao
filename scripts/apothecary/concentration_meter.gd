extends Control
class_name ConcentrationMeter

## Shows how far the remedy has been worked: fills toward the sweet spot
## (maximum strength), and turns red past it (over-prepared).

const BAR_HEIGHT := 8.0

var steps: int = 0:
	set(v):
		steps = v
		queue_redraw()


func _init() -> void:
	custom_minimum_size = Vector2(180, 12)


func _draw() -> void:
	var sweet := float(Remedy.SWEET_SPOT_STEPS)
	var max_steps := sweet * 1.5
	var sweet_x := size.x * sweet / max_steps

	draw_rect(Rect2(0, 0, size.x, BAR_HEIGHT), Color(0.12, 0.12, 0.12))
	draw_rect(Rect2(sweet_x, 0, size.x - sweet_x, BAR_HEIGHT), Color(0.45, 0.1, 0.1, 0.6))

	var fill_x := size.x * clampf(steps / max_steps, 0.0, 1.0)
	var colour := Color(0.45, 0.85, 0.45) if steps <= sweet else Color(1.0, 0.3, 0.25)
	draw_rect(Rect2(0, 0, fill_x, BAR_HEIGHT), colour)

	draw_line(Vector2(sweet_x, -2), Vector2(sweet_x, BAR_HEIGHT + 2), Color.WHITE, 2.0)
