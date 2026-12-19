extends ApothecaryMenu
class_name WorkbenchMenu

## Ingredient selection: move up to 3 herbs from the inventory onto the bench,
## preview how they would change the customer's Qi, then continue to preparation.

## Emitted when the player confirms their ingredients (preparation is #19).
signal ingredients_confirmed(herbs: Array[HerbData])

@export var customer: Customer

@onready var herb_grid: GridContainer = %HerbGrid
@onready var bench_slots: HBoxContainer = %BenchSlots
@onready var preview_box: VBoxContainer = %Preview
@onready var status_label: Label = %StatusLabel
@onready var exit_button: Button = %ExitButton
@onready var prepare_button: Button = %PrepareButton

const BENCH_SLOT_SIZE := Vector2(44, 44)
const HERB_BUTTON_SIZE := Vector2(34, 34)

var inventory: PlayerInventory
var selected: Array[HerbData] = []

var _preview_bars := {}    # key -> QiBar
var _preview_labels := {}  # key -> Label


func _ready() -> void:
	super()
	exit_button.pressed.connect(close)
	prepare_button.pressed.connect(_on_prepare_pressed)

	for i in Remedy.MAX_INGREDIENTS:
		var slot := Button.new()
		slot.custom_minimum_size = BENCH_SLOT_SIZE
		slot.expand_icon = true
		slot.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		slot.pressed.connect(_remove_at.bind(i))
		bench_slots.add_child(slot)

	for key in QiState.BALANCE_KEYS:
		var label := Label.new()
		label.add_theme_font_size_override("font_size", 10)
		preview_box.add_child(label)

		var bar := QiBar.create(key)
		bar.show_marker = true
		preview_box.add_child(bar)

		_preview_labels[key] = label
		_preview_bars[key] = bar


func open(p: Node2D) -> void:
	super.open(p)
	inventory = p.inventory
	if not inventory.inventory_changed.is_connected(refresh):
		inventory.inventory_changed.connect(refresh)

	selected.clear()
	status_label.text = ""
	refresh()


func close() -> void:
	_return_all_to_inventory()
	super.close()


func refresh() -> void:
	if not visible or inventory == null:
		return

	_refresh_herb_grid()
	_refresh_bench_slots()
	_refresh_preview()
	prepare_button.disabled = selected.is_empty()


func _refresh_herb_grid() -> void:
	for child in herb_grid.get_children():
		child.queue_free()

	for entry in inventory.get_item_counts().values():
		var data: ItemData = entry[0]
		if data is HerbData:
			herb_grid.add_child(_make_herb_button(data, entry[1]))


func _make_herb_button(herb: HerbData, quantity: int) -> Button:
	var button := Button.new()
	button.custom_minimum_size = HERB_BUTTON_SIZE
	button.icon = herb.icon
	button.expand_icon = true
	button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	button.tooltip_text = herb.get_tooltip()
	button.pressed.connect(_add.bind(herb))

	var count := Label.new()
	count.text = str(quantity)
	count.add_theme_font_size_override("font_size", 8)
	count.add_theme_color_override("font_outline_color", Color.BLACK)
	count.add_theme_constant_override("outline_size", 3)
	count.mouse_filter = Control.MOUSE_FILTER_IGNORE
	count.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	count.size = Vector2(HERB_BUTTON_SIZE.x - 3, 10)
	count.position = Vector2(0, HERB_BUTTON_SIZE.y - 12)
	button.add_child(count)

	return button


func _refresh_bench_slots() -> void:
	for i in Remedy.MAX_INGREDIENTS:
		var slot: Button = bench_slots.get_child(i)
		if i < selected.size():
			slot.icon = selected[i].icon
			slot.tooltip_text = selected[i].get_tooltip() + "\n(click to remove)"
		else:
			slot.icon = null
			slot.tooltip_text = "Empty — click a herb to add it"


func _refresh_preview() -> void:
	var has_customer := customer != null and customer.qi != null
	preview_box.visible = has_customer
	if not has_customer:
		return

	var remedy := Remedy.new(selected)
	for key in QiState.BALANCE_KEYS:
		var now: int = customer.qi.get(key)
		var after := roundi(now + remedy.effect(key))
		_preview_bars[key].marker_value = now
		_preview_bars[key].value = after
		_preview_labels[key].text = "%s:  %+d  →  %+d" % [QiBar.display_name(key), now, after]


func _add(herb: HerbData) -> void:
	if selected.size() >= Remedy.MAX_INGREDIENTS:
		status_label.text = "A remedy can hold at most %d ingredients." % Remedy.MAX_INGREDIENTS
		return

	if inventory.remove_item(herb, 1) == 1:
		selected.append(herb)
		status_label.text = ""
	refresh()


func _remove_at(index: int) -> void:
	if index >= selected.size():
		return

	var herb := selected[index]
	selected.remove_at(index)
	inventory.add_item(herb, 1)
	status_label.text = ""
	refresh()


func _return_all_to_inventory() -> void:
	if inventory == null:
		return

	var herbs := selected.duplicate()
	selected.clear()
	for herb in herbs:
		if inventory.add_item(herb, 1) > 0:
			push_warning("Inventory full: %s could not be returned." % herb.item_name)


func _on_prepare_pressed() -> void:
	status_label.text = "(Preparation comes in #19.)"
	ingredients_confirmed.emit(selected.duplicate())
