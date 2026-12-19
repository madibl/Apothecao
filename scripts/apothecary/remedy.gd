extends RefCounted
class_name Remedy

## A medicine being made: the chosen herbs (max 3, repeats allowed) and how
## concentrated the preparation is. Form/preparation is added in #19.

const MAX_INGREDIENTS := 3

var herbs: Array[HerbData] = []
var concentration: float = 1.0


func _init(chosen: Array[HerbData] = [], conc: float = 1.0) -> void:
	herbs = chosen.duplicate()
	concentration = conc


## Total change this remedy makes to one Qi balance bar
## (&"qi_quantity", &"thermal_balance" or &"qi_circulation").
func effect(key: StringName) -> float:
	var total := 0.0
	for herb in herbs:
		total += herb.get(key)
	return total * concentration
