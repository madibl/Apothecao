extends Node

@export var data: ItemData
@export var quantity: int = 1
# Temporary resources for testing
@export var test_items: Array[ItemData]

func _ready() -> void:
	# Randomly assign an item if one hasn't been specified
	if data == null and not test_items.is_empty():
		data = test_items.pick_random()

	if data != null:
		$TextureRect.texture = data.icon


func get_icon() -> Texture2D:
	if data == null:
		return null

	return data.icon


func use(player: Node2D, target_position: Vector2) -> bool:
	if data == null:
		return false

	return data.use(player, target_position)
