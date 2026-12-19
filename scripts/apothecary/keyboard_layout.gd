class_name KeyboardLayout

## Physical positions of the main keyboard block (US ANSI layout), in key units.
## Gestures use WHERE a key is on the keyboard, not which letter it is, so
## pressing any key in a region signals that region.
##
## x runs 0..15 left to right, y is the row: 0 = number row, 1 = Q row,
## 2 = A row, 3 = Z row, 4 = space bar.

const WIDTH := 15.0
const ROWS := 5
const CENTER_X := 7.0   # middle of the letter keys (between T/Y, G/H, B/N)

enum Cardinal { NONE = -1, LEFT, UP, RIGHT, DOWN }        # clockwise order
enum Quadrant { NONE = -1, TOP_LEFT, TOP_RIGHT, BOTTOM_LEFT, BOTTOM_RIGHT }  # zig-zag order

# Keys within this distance of the centre line count as neither left nor right
# for grinding/kneading.
const SIDE_DEAD_ZONE := 0.5
# For stirring: keys within this distance of the centre on the top/bottom rows
# are "up"/"down"; further out they are "left"/"right".
const CARDINAL_CENTER_HALF_WIDTH := 2.0

# [keycode, label, width, shift location] per row; x is accumulated from widths.
const _ROW_DEFS := [
	[[KEY_QUOTELEFT, "`", 1], [KEY_1, "1", 1], [KEY_2, "2", 1], [KEY_3, "3", 1], [KEY_4, "4", 1],
	 [KEY_5, "5", 1], [KEY_6, "6", 1], [KEY_7, "7", 1], [KEY_8, "8", 1], [KEY_9, "9", 1],
	 [KEY_0, "0", 1], [KEY_MINUS, "-", 1], [KEY_EQUAL, "=", 1], [KEY_BACKSPACE, "⌫", 2]],
	[[KEY_TAB, "tab", 1.5], [KEY_Q, "Q", 1], [KEY_W, "W", 1], [KEY_E, "E", 1], [KEY_R, "R", 1],
	 [KEY_T, "T", 1], [KEY_Y, "Y", 1], [KEY_U, "U", 1], [KEY_I, "I", 1], [KEY_O, "O", 1],
	 [KEY_P, "P", 1], [KEY_BRACKETLEFT, "[", 1], [KEY_BRACKETRIGHT, "]", 1], [KEY_BACKSLASH, "\\", 1.5]],
	[[KEY_CAPSLOCK, "caps", 1.75], [KEY_A, "A", 1], [KEY_S, "S", 1], [KEY_D, "D", 1], [KEY_F, "F", 1],
	 [KEY_G, "G", 1], [KEY_H, "H", 1], [KEY_J, "J", 1], [KEY_K, "K", 1], [KEY_L, "L", 1],
	 [KEY_SEMICOLON, ";", 1], [KEY_APOSTROPHE, "'", 1], [KEY_ENTER, "enter", 2.25]],
	[[KEY_SHIFT, "shift", 2.25, KEY_LOCATION_LEFT], [KEY_Z, "Z", 1], [KEY_X, "X", 1], [KEY_C, "C", 1],
	 [KEY_V, "V", 1], [KEY_B, "B", 1], [KEY_N, "N", 1], [KEY_M, "M", 1], [KEY_COMMA, ",", 1],
	 [KEY_PERIOD, ".", 1], [KEY_SLASH, "/", 1], [KEY_SHIFT, "shift", 2.75, KEY_LOCATION_RIGHT]],
	[[null, "", 3.75], [KEY_SPACE, "", 6.25]],
]

## Every key: { code, location, label, rect (in key units) }
static var keys: Array[Dictionary] = []
static var _lookup := {}


static func _build() -> void:
	if not keys.is_empty():
		return
	for row in ROWS:
		var x := 0.0
		for def in _ROW_DEFS[row]:
			var w: float = def[2]
			if def[0] != null:
				var location: int = def[3] if def.size() > 3 else KEY_LOCATION_UNSPECIFIED
				var entry := {
					"code": def[0], "location": location, "label": def[1],
					"rect": Rect2(x, row, w, 1),
				}
				_lookup[_key_id(def[0], location)] = keys.size()
				keys.append(entry)
			x += w


static func _key_id(code: int, location: int) -> int:
	# Only shift needs its location to tell left from right.
	return code * 4 + (location if code == KEY_SHIFT else 0)


## Index into `keys` for a key event, or -1 if it isn't on the main block.
static func index_of(event: InputEventKey) -> int:
	_build()
	var code := event.physical_keycode
	return _lookup.get(_key_id(code, event.location), -1)


## Centre of the key in key units (x 0..15, y = row index).
static func center_of(index: int) -> Vector2:
	_build()
	var r: Rect2 = keys[index].rect
	return Vector2(r.get_center().x, r.position.y)


static func cardinal(pos: Vector2) -> Cardinal:
	var dx := pos.x - CENTER_X
	if absf(dx) <= CARDINAL_CENTER_HALF_WIDTH:
		if pos.y <= 1:
			return Cardinal.UP
		if pos.y >= 3:
			return Cardinal.DOWN
		return Cardinal.NONE
	return Cardinal.LEFT if dx < 0 else Cardinal.RIGHT


## -1 = left half, 1 = right half, 0 = too close to the centre.
static func side(pos: Vector2) -> int:
	var dx := pos.x - CENTER_X
	if absf(dx) <= SIDE_DEAD_ZONE:
		return 0
	return -1 if dx < 0 else 1


## -1 = top half (number and Q rows), 1 = bottom half (A row and below).
static func half(pos: Vector2) -> int:
	return -1 if pos.y <= 1 else 1


static func quadrant(pos: Vector2) -> Quadrant:
	var s := side(pos)
	if s == 0:
		return Quadrant.NONE
	if half(pos) < 0:
		return Quadrant.TOP_LEFT if s < 0 else Quadrant.TOP_RIGHT
	return Quadrant.BOTTOM_LEFT if s < 0 else Quadrant.BOTTOM_RIGHT
