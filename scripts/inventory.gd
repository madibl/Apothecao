extends Control
class_name PlayerInventory

const SlotClass = preload("res://scripts/slot.gd")
@onready var inventory_slots = $GridContainer
var holding_item = null 

# variables and signals for hotbars
signal active_slot_changed(index : int)
signal inventory_changed

const HOTBAR_SIZE : int = 8
var active_slot_index : int = 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for inv_slot in inventory_slots.get_children():
		inv_slot.gui_input.connect(slot_gui_input.bind(inv_slot))
		

func slot_gui_input(event: InputEvent, slot : SlotClass):
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT && event.pressed:
			if holding_item != null:
				if !slot.item: 
					# Place holding item to slot
					slot.put_into_slot(holding_item)
					holding_item = null
					
					inventory_changed.emit()
				else: 
					# Swap holding item with item in slot
					var temp_item = slot.item
					slot.pick_from_slot()
					temp_item.global_position = event.global_position
					slot.put_into_slot(holding_item)
					holding_item = temp_item
					
					inventory_changed.emit()
			elif slot.item:
				holding_item = slot.item
				slot.pick_from_slot()
				holding_item.global_position = get_global_mouse_position()
				
				inventory_changed.emit()

func _input(event):
	if holding_item:
		holding_item.global_position = get_global_mouse_position()
		
func select_hotbar_slot(index : int) -> void:
	var new_index = posmod(index, HOTBAR_SIZE)
	
	if new_index == active_slot_index:
		return
		
	else:
		active_slot_index = new_index
		active_slot_changed.emit(active_slot_index)
		
func consume_active_item() -> void:
	var slot = get_slot(active_slot_index)
	var item = slot.item

	if item == null:
		return

	item.quantity -= 1

	if item.quantity <= 0:
		slot.pick_from_slot()
		item.queue_free()

	inventory_changed.emit()
		
func get_active_item():
	return get_item(active_slot_index)

func get_slot(index : int):
	return inventory_slots.get_child(index)
	
func get_item(index : int):
	return get_slot(index).item
