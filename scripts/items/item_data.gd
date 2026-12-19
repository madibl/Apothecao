extends Resource
class_name ItemData

@export var item_id : String
@export var item_name : String
@export var description : String
@export var icon : Texture2D

@export var max_stack_size : int = 1
@export var consumable : bool = false
@export var requires_tile_target: bool = false

func use(player : Node2D, target_postion : Vector2) -> bool:
	return false
	
func secondary_use(player: Node2D, target_position: Vector2) -> bool:
	return false

## Text shown when hovering this item in the inventory, hotbar or workbench.
func get_tooltip() -> String:
	if description.is_empty():
		return item_name
	return "%s\n%s" % [item_name, description]
