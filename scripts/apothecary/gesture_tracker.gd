extends RefCounted
class_name GestureTracker

## Turns key positions into preparation gestures.
##
##   Stir  (-> decoction / liquid): circle left, up, right, down (either direction)
##   Grind (-> powder):            alternate left side / right side
##   Knead (-> pills):             zig-zag top-left, top-right, bottom-left, bottom-right
##
## All three gestures are watched at once. The first to complete
## COMMIT_STEPS clean steps in a row decides the form. After that only the
## committed gesture counts, and only while it is being done consistently
## (streak of 2+), so stray presses don't add concentration.

const COMMIT_STEPS := 4

var form: int = -1     # QiState.Form, or -1 until a gesture is recognised
var steps: int = 0     # valid steps of the committed gesture

# Stir state
var _last_cardinal: int = KeyboardLayout.Cardinal.NONE
var _stir_dir: int = 0
var _stir_streak: int = 0

# Grind state
var _last_side: int = 0
var _last_half: int = 0
var _grind_streak: int = 0

# Knead state
var _last_quadrant: int = KeyboardLayout.Quadrant.NONE
var _knead_dir: int = 0
var _knead_streak: int = 0


func is_committed() -> bool:
	return form != -1


## Feed one key press position (key units). Returns true if it counted
## as a preparation step (including the press that commits the form).
func feed(pos: Vector2) -> bool:
	var stirred := _feed_stir(KeyboardLayout.cardinal(pos))
	var ground := _feed_grind(KeyboardLayout.side(pos), KeyboardLayout.half(pos))
	var kneaded := _feed_knead(KeyboardLayout.quadrant(pos))

	if not is_committed():
		# Most specific pattern first.
		if kneaded and _knead_streak >= COMMIT_STEPS:
			return _commit(QiState.Form.PILLS, _knead_streak)
		if stirred and _stir_streak >= COMMIT_STEPS:
			return _commit(QiState.Form.LIQUID, _stir_streak)
		if ground and _grind_streak >= COMMIT_STEPS:
			return _commit(QiState.Form.POWDER, _grind_streak)
		return false

	var counted := false
	match form:
		QiState.Form.LIQUID:
			counted = stirred and _stir_streak >= 2
		QiState.Form.POWDER:
			counted = ground and _grind_streak >= 2
		QiState.Form.PILLS:
			counted = kneaded and _knead_streak >= 2

	if counted:
		steps += 1
	return counted


func _commit(new_form: int, streak: int) -> bool:
	form = new_form
	steps = streak
	return true


# Each _feed_* returns true when this press advanced that gesture.

func _feed_stir(c: int) -> bool:
	if c == KeyboardLayout.Cardinal.NONE:
		_last_cardinal = c
		_stir_streak = 0
		_stir_dir = 0
		return false
	if c == _last_cardinal:
		return false
	if _last_cardinal == KeyboardLayout.Cardinal.NONE:
		_last_cardinal = c
		return false

	var turn := posmod(c - _last_cardinal, 4)   # 1 = clockwise, 3 = counter-clockwise
	var dir := 1 if turn == 1 else (-1 if turn == 3 else 0)
	_last_cardinal = c

	if dir == 0:   # jumped to the opposite side
		_stir_streak = 0
		_stir_dir = 0
		return false
	if dir == _stir_dir:
		_stir_streak += 1
	else:          # started (or reversed) a circle
		_stir_dir = dir
		_stir_streak = 1
	return true


func _feed_grind(s: int, h: int) -> bool:
	if s == 0:
		_last_side = 0
		_grind_streak = 0
		return false
	if s == _last_side:
		_last_half = h
		return false

	var advanced := _last_side != 0 and h == _last_half
	_grind_streak = _grind_streak + 1 if advanced else 0
	_last_side = s
	_last_half = h
	return advanced


func _feed_knead(q: int) -> bool:
	if q == KeyboardLayout.Quadrant.NONE:
		_last_quadrant = q
		_knead_streak = 0
		_knead_dir = 0
		return false
	if q == _last_quadrant:
		return false
	if _last_quadrant == KeyboardLayout.Quadrant.NONE:
		_last_quadrant = q
		return false

	var step := posmod(q - _last_quadrant, 4)   # 1 = forward zig-zag, 3 = backward
	var dir := 1 if step == 1 else (-1 if step == 3 else 0)
	_last_quadrant = q

	if dir == 0:
		_knead_streak = 0
		_knead_dir = 0
		return false
	if dir == _knead_dir:
		_knead_streak += 1
	else:
		_knead_dir = dir
		_knead_streak = 1
	return true
