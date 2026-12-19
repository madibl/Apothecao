extends StaticBody2D
class_name Customer

## The customer currently in the shop and their affliction.

signal arrived

var qi: QiState
var dialogue: String

@onready var body_visual: Polygon2D = $Body


func _ready() -> void:
	new_customer()


## Replaces the current customer with a new one with a random affliction.
func new_customer() -> void:
	qi = QiState.random_affliction()
	dialogue = qi.describe()
	body_visual.color = Color.from_hsv(randf(), 0.45, 0.75)
	arrived.emit()
