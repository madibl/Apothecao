extends CanvasLayer

@onready var inventory : Control = $Inventory

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	inventory.hide()

func _input(event : InputEvent) -> void:
	if Global.keyboard_captured:
		return
	if event.is_action_pressed("inventory"):
		if inventory.holding_item != null:
			return # Prevent closing while dragging an item.
		inventory.visible = not inventory.visible
		get_viewport().set_input_as_handled()
		# Pause game when inventory is open
		get_tree().paused = inventory.visible
