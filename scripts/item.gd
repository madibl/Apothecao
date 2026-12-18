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

func secondary_use(player: Node2D, target_position: Vector2) -> bool:
	if data == null:
		return false

	return data.secondary_use(player, target_position)
	
func update_quantity_label() -> void:
	$TextureRect/QuantityLabel.text = str(quantity)
	$TextureRect/QuantityLabel.visible = quantity > 1

func can_stack_with(other) -> bool:
	if data == null or other == null:
		return false

	if other.data == null:
		return false

	return data.item_id == other.data.item_id \
		and data.max_stack_size > 1
		
func add_to_stack(amount: int) -> int:
	var available_space = data.max_stack_size - quantity
	var amount_added = mini(amount, available_space)

	quantity += amount_added
	update_quantity_label()

	return amount_added

func can_target(player: Node2D, target_position: Vector2) -> bool:
	if data == null:
		return false

	return data.can_target(player, target_position)
