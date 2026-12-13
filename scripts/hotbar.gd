extends Control

@export var inventory : PlayerInventory
@onready var slot_container: HBoxContainer = \
	$PanelContainer/MarginContainer/HBoxContainer
	
# hot bar will
# display the first 6 inventory slots
# handle hotbar selection input 
# update visual selection indicator

func _ready() -> void: 
	inventory.inventory_changed.connect(refresh)
	inventory.active_slot_changed.connect(update_selection)
	
	refresh()
	update_selection(inventory.active_slot_index)
	
func refresh() -> void:
	pass
	#for i in range(slot_container.get_child_count()):
		#var slot = slot_container.get_child(i)
		#
		#slot.slot_index = i
		#slot.update_slot(inventory.slots[i])

func update_selection(index: int) -> void:
	for i in range(slot_container.get_child_count()):
		var slot = slot_container.get_child(i)
		var highlight = slot.get_node("SelectionHighlight")

		highlight.visible = (i == index)
		
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("hotbar_next"):
		# If later I don't want hotbar selection to change with inventory open, add check here
		inventory.select_hotbar_slot(inventory.active_slot_index + 1)
		get_viewport().set_input_as_handled()

	elif event.is_action_pressed("hotbar_prev"):
		# If later I don't want hotbar selection to change with inventory open, add check here
		inventory.select_hotbar_slot(inventory.active_slot_index - 1)
		get_viewport().set_input_as_handled()
