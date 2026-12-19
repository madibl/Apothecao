extends Panel

var default_tex = preload("res://assets/ui/inventory_slot.png")
var empty_tex = preload("res://assets/ui/inventory_slot_empty.png")

var default_style : StyleBoxTexture = null
var empty_style : StyleBoxTexture = null

var ItemClass = preload("res://scenes/item.tscn")
var item = null

func _ready() -> void:
	default_style = StyleBoxTexture.new()
	empty_style = StyleBoxTexture.new()
	default_style.texture = default_tex
	empty_style.texture = empty_tex
	refresh_style()

func refresh_style():
	tooltip_text = item.data.get_tooltip() if item != null and item.data != null else ""

	if item == null:
		add_theme_stylebox_override("panel", empty_style)
	else:
		add_theme_stylebox_override("panel", default_style)

func pick_from_slot():
	remove_child(item)
	var inventoryNode = find_parent("Inventory")
	inventoryNode.add_child(item)
	item = null
	refresh_style()
	
func put_into_slot(new_item):
	item = new_item
	item.position = Vector2(0, 0)
	var inventoryNode = find_parent("Inventory")
	inventoryNode.remove_child(item)
	add_child(item)
	refresh_style()

# Creates a new item in this (empty) slot. Used to seed the starting inventory.
func spawn_item(data: ItemData, quantity: int = 1) -> void:
	item = ItemClass.instantiate()
	item.data = data
	item.quantity = quantity
	add_child(item)
	item.update_quantity_label()
	refresh_style()
