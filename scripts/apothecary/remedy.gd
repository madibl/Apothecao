extends RefCounted
class_name Remedy

## A medicine being made: the chosen herbs (max 3, repeats allowed), the form
## chosen by the preparation gesture, and how long it was worked.
##
## Working it longer raises concentration (herb strength) from MIN to MAX
## over SWEET_SPOT_STEPS. Past that, each extra step pushes the form's
## "overwork" bar further off balance.

const MAX_INGREDIENTS := 3

const MIN_CONCENTRATION := 0.5
const MAX_CONCENTRATION := 1.5
const SWEET_SPOT_STEPS := 24          # = 6 full stirs / zig-zags
const OVERWORK_PER_STEP := 1.5        # Qi pushed off balance per extra step

# Which bar over-preparing each form throws off.
const OVERWORK_KEY := {
	QiState.Form.LIQUID: &"thermal_balance",   # over-boiled decoction
	QiState.Form.POWDER: &"qi_quantity",       # over-ground powder scatters Qi
	QiState.Form.PILLS: &"qi_circulation",     # over-kneaded pills are dense, stagnating
}

const FORM_NAMES := {
	QiState.Form.LIQUID: "Decoction (liquid)",
	QiState.Form.POWDER: "Powder",
	QiState.Form.PILLS: "Pills",
}

const FORM_DESCRIPTIONS := {
	QiState.Form.LIQUID: "fast-acting, short-lasting",
	QiState.Form.POWDER: "moderate speed and duration",
	QiState.Form.PILLS: "slow-acting, long-lasting",
}

var herbs: Array[HerbData] = []
var form: int = -1          # QiState.Form, or -1 before preparation
var work_steps: int = -1    # -1 = unprepared (concentration 1.0, used for previews)


func _init(chosen: Array[HerbData] = []) -> void:
	herbs = chosen.duplicate()


func is_prepared() -> bool:
	return form != -1


func concentration() -> float:
	if work_steps < 0:
		return 1.0
	var t := clampf(float(work_steps) / SWEET_SPOT_STEPS, 0.0, 1.0)
	return lerpf(MIN_CONCENTRATION, MAX_CONCENTRATION, t)


func overwork_steps() -> int:
	return maxi(0, work_steps - SWEET_SPOT_STEPS)


func overwork_penalty() -> float:
	return overwork_steps() * OVERWORK_PER_STEP


## Herb change to one Qi balance bar, scaled by concentration (no overwork).
func effect(key: StringName) -> float:
	var total := 0.0
	for herb in herbs:
		total += herb.get(key)
	return total * concentration()


## The customer's Qi balance bars after taking this remedy.
## Returns { key: value } for QiState.BALANCE_KEYS.
func result_for(qi: QiState) -> Dictionary:
	var out := {}
	var penalty_key: StringName = OVERWORK_KEY.get(form, &"")
	for key in QiState.BALANCE_KEYS:
		var v: float = qi.get(key) + effect(key)
		if key == penalty_key:
			# Always pushes away from balance.
			v += overwork_penalty() if v >= 0 else -overwork_penalty()
		out[key] = clampf(v, -100.0, 100.0)
	return out
