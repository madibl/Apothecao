extends Resource
class_name ItemData

@export var item_id : String
@export var item_name : String
@export var description : String
@export var icon : Texture2D

@export var max_stack_size : int = 1
@export var consumable : bool = false

func use(player : Node2D, target_postion : Vector2) -> bool:
	return false
