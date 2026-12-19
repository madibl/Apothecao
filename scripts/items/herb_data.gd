extends ItemData
class_name HerbData

# Catalog properties (see GitHub issue #18). Positive = more / hotter / more flow.
@export var nature: String
@export var qi_quantity: int = 0
@export var thermal_balance: int = 0
@export var qi_circulation: int = 0


func get_tooltip() -> String:
	return "%s\nNature: %s\nQi Quantity: %s\nThermal Balance: %s\nQi Circulation: %s" % [
		item_name, nature,
		_signed(qi_quantity), _signed(thermal_balance), _signed(qi_circulation)]


static func _signed(v: int) -> String:
	return "0" if v == 0 else "%+d" % v
