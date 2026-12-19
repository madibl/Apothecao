extends Control
class_name KeyboardMap

## A small drawing of the keyboard that lights up the keys you press, so the
## player can see the shape their gesture makes. Faint lines mark the
## left/right and top/bottom halves.

const FADE_TIME := 0.8

var _flash := {}   # key index -> seconds of glow left


func flash(index: int) -> void:
	_flash[index] = FADE_TIME
	queue_redraw()


func clear() -> void:
	_flash.clear()
	queue_redraw()


func _process(delta: float) -> void:
	if _flash.is_empty():
		return
	for index in _flash.keys():
		_flash[index] -= delta
		if _flash[index] <= 0.0:
			_flash.erase(index)
	queue_redraw()


func _draw() -> void:
	KeyboardLayout._build()
	var unit := size.x / KeyboardLayout.WIDTH
	var font := get_theme_default_font()
	var font_size := maxi(6, int(unit * 0.5))

	for i in KeyboardLayout.keys.size():
		var key: Dictionary = KeyboardLayout.keys[i]
		var r: Rect2 = key.rect
		var rect := Rect2(r.position * unit + Vector2.ONE, r.size * unit - Vector2(2, 2))

		var glow: float = _flash.get(i, 0.0) / FADE_TIME
		var colour := Color(0.22, 0.22, 0.25).lerp(Color(1.0, 0.8, 0.3), glow)
		draw_rect(rect, colour)

		var label: String = key.label
		if label.length() <= 2:
			draw_string(font, Vector2(rect.position.x, rect.get_center().y + font_size * 0.35),
				label, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, font_size,
				Color(0.85, 0.85, 0.85, 0.8))

	# Region guides: centre line (left/right) and top/bottom split.
	var guide := Color(1, 1, 1, 0.35)
	var cx := KeyboardLayout.CENTER_X * unit
	draw_line(Vector2(cx, 0), Vector2(cx, KeyboardLayout.ROWS * unit), guide)
	draw_line(Vector2(0, 2 * unit), Vector2(size.x, 2 * unit), guide)
