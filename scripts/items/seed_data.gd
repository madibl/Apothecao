extends ItemData
class_name SeedData

@export var plant_type: String

func use(player: Node2D, target_position: Vector2) -> bool:
	print("Attempting to plant: ", plant_type)
	print("Target position: ", target_position)

	# TODO: Check if soil is valid
	# TODO: Place the appropriate plant

	return false
