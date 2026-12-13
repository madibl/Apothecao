extends ItemData
class_name PotionData

@export var effect_type: String
@export var effect_amount: float


func use(player: Node2D, target_position: Vector2) -> bool:
	print("Attempting to consume: ", item_name)
	print("Effect: ", effect_type)
	print("Amount: ", effect_amount)

	# TODO: Apply potion effect to player

	return false
