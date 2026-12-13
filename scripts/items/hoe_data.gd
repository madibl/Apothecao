extends ItemData
class_name HoeData

@export var till_radius: int = 0


func use(player: Node2D, target_position: Vector2) -> bool:
	print("Attempting to till soil at: ", target_position)

	# TODO: Check if tile can be tilled
	# TODO: Till the ground

	return false
