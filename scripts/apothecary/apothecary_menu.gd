extends Control
class_name ApothecaryMenu

## Base for full-screen apothecary menus (workbench, customer).
## Opening locks player movement; closing unlocks it.

var player: Node2D


func _ready() -> void:
	hide()


func open(p: Node2D) -> void:
	player = p
	player.controls_locked = true
	show()


func close() -> void:
	if player != null:
		player.controls_locked = false
	hide()


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		close()
		get_viewport().set_input_as_handled()
