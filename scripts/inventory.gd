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

# Items placed into the inventory on start, in slot order (first 8 = hotbar).
# Stackable items start with `starting_stack_size`, others with 1.
@export var starting_items : Array[ItemData] = []
@export var starting_stack_size : int = 10

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for inv_slot in inventory_slots.get_children():
		inv_slot.gui_input.connect(slot_gui_input.bind(inv_slot))

	seed_starting_items()

func seed_starting_items() -> void:
	var slot_count := inventory_slots.get_child_count()

	for i in range(mini(starting_items.size(), slot_count)):
		var data := starting_items[i]
		if data == null:
			continue

		var amount := starting_stack_size if data.max_stack_size > 1 else 1
		get_slot(i).spawn_item(data, mini(amount, data.max_stack_size))

	inventory_changed.emit()
		

func slot_gui_input(event: InputEvent, slot: SlotClass):
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT && event.pressed:

			if holding_item != null:

				# Place item into empty slot
				if !slot.item:
					slot.put_into_slot(holding_item)
					holding_item = null

				# NEW: Merge matching stacks
				elif slot.item.can_stack_with(holding_item):
					var amount_added = slot.item.add_to_stack(
						holding_item.quantity
					)

					holding_item.quantity -= amount_added

					if holding_item.quantity == 0:
						holding_item.queue_free()
						holding_item = null
					else:
						holding_item.update_quantity_label()

				# Swap different items
				else:
					var temp_item = slot.item
					slot.pick_from_slot()
					temp_item.global_position = get_global_mouse_position()
					slot.put_into_slot(holding_item)
					holding_item = temp_item

				inventory_changed.emit()

			# Pick up item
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
	else:
		item.update_quantity_label()

	inventory_changed.emit()
		
func get_active_item():
	return get_item(active_slot_index)

func get_slot(index : int):
	return inventory_slots.get_child(index)
	
func get_item(index : int):
	return get_slot(index).item

# Total quantity of each item across all slots, in slot order.
# Returns { item_id: [ItemData, quantity] }.
func get_item_counts() -> Dictionary:
	var counts := {}

	for slot in inventory_slots.get_children():
		if slot.item == null or slot.item.data == null:
			continue

		var data: ItemData = slot.item.data
		if counts.has(data.item_id):
			counts[data.item_id][1] += slot.item.quantity
		else:
			counts[data.item_id] = [data, slot.item.quantity]

	return counts

# Removes up to `amount` of an item, taking from the last slots first so the
# hotbar keeps its stacks as long as possible. Returns how many were removed.
func remove_item(data: ItemData, amount: int = 1) -> int:
	var removed := 0
	var slots := inventory_slots.get_children()
	slots.reverse()

	for slot in slots:
		if removed >= amount:
			break
		if slot.item == null or slot.item.data == null \
				or slot.item.data.item_id != data.item_id:
			continue

		var item = slot.item
		var take := mini(amount - removed, item.quantity)
		item.quantity -= take
		removed += take

		if item.quantity <= 0:
			slot.pick_from_slot()
			item.queue_free()
		else:
			item.update_quantity_label()

	if removed > 0:
		inventory_changed.emit()

	return removed

# Adds an item, topping up matching stacks first, then using empty slots.
# Returns how many did NOT fit.
func add_item(data: ItemData, amount: int = 1) -> int:
	var slots := inventory_slots.get_children()

	if data.max_stack_size > 1:
		for slot in slots:
			if amount <= 0:
				break
			if slot.item != null and slot.item.data != null \
					and slot.item.data.item_id == data.item_id:
				amount -= slot.item.add_to_stack(amount)

	for slot in slots:
		if amount <= 0:
			break
		if slot.item == null:
			var n := mini(amount, data.max_stack_size)
			slot.spawn_item(data, n)
			amount -= n

	inventory_changed.emit()
	return amount
