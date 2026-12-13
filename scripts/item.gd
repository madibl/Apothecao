extends Node

func _ready() -> void:
	if randi() % 2 == 0:
		$TextureRect.texture = load("res://assets/Seed2.png")
	else:
		$TextureRect.texture = load("res://assets/Seed.png")

func get_icon() -> Texture2D:
	return $TextureRect.texture
	
