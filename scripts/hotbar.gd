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
	
	for i in range(slot_container.get_child_count()):
		var slot = slot_container.get_child(i)
		slot.gui_input.connect(hotbar_slot_gui_input.bind(i))
		
	refresh()
	update_selection(inventory.active_slot_index)

# Displays the first 8 inventory slots
func refresh() -> void:
	for i in range(slot_container.get_child_count()):
		var hotbar_slot = slot_container.get_child(i)

		var item_texture = hotbar_slot.get_node("ItemTexture")
		var quantity_label = hotbar_slot.get_node("QuantityLabel")

		var item = inventory.get_item(i)

		if item == null:
			item_texture.texture = null
			quantity_label.visible = false
			hotbar_slot.tooltip_text = ""

		else:
			item_texture.texture = item.get_icon()
			quantity_label.text = str(item.quantity)
			quantity_label.visible = item.quantity > 1
			hotbar_slot.tooltip_text = item.data.get_tooltip() if item.data else ""

# Update visual selection indicator
func update_selection(index: int) -> void:
	for i in range(slot_container.get_child_count()):
		var slot = slot_container.get_child(i)
		var highlight = slot.get_node("SelectionHighlight")

		highlight.visible = (i == index)

# Handle mouse clicks on hotbar slots
func hotbar_slot_gui_input(event : InputEvent, index : int):
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT && event.pressed:
			if inventory.is_visible_in_tree():
				inventory.slot_gui_input(event, inventory.get_slot(index))
			else:
				inventory.select_hotbar_slot(index)

# Handle mouse wheel selection
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("hotbar_next"):
		# If later I don't want hotbar selection to change with inventory open, add check here
		inventory.select_hotbar_slot(inventory.active_slot_index + 1)
		get_viewport().set_input_as_handled()

	elif event.is_action_pressed("hotbar_prev"):
		# If later I don't want hotbar selection to change with inventory open, add check here
		inventory.select_hotbar_slot(inventory.active_slot_index - 1)
		get_viewport().set_input_as_handled()
