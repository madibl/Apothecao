extends ApothecaryMenu
class_name WorkbenchMenu

## The crafting bench, in two pages:
##   1. Ingredient selection: move up to 3 herbs from the inventory onto the bench.
##   2. Preparation: use keyboard-region gestures to choose the form (stir /
##      grind / knead) and build up concentration.
## The Qi preview on the right updates live on both pages.

## Emitted when the player finishes a remedy and hands it to the customer.
signal remedy_finished(remedy: Remedy, player: Node2D)

@export var customer: Customer

@onready var title_label: Label = %Title
@onready var status_label: Label = %StatusLabel
@onready var preview_box: VBoxContainer = %Preview

# Selection page
@onready var selection_page: Control = %SelectionPage
@onready var herb_grid: GridContainer = %HerbGrid
@onready var bench_slots: HBoxContainer = %BenchSlots
@onready var exit_button: Button = %ExitButton
@onready var prepare_button: Button = %PrepareButton

# Preparation page
@onready var preparation_page: Control = %PreparationPage
@onready var keyboard_map: KeyboardMap = %KeyboardMap
@onready var form_label: Label = %FormLabel
@onready var concentration_label: Label = %ConcentrationLabel
@onready var concentration_meter: ConcentrationMeter = %ConcentrationMeter
@onready var back_button: Button = %BackButton
@onready var restart_button: Button = %RestartButton
@onready var finish_button: Button = %FinishButton

const BENCH_SLOT_SIZE := Vector2(44, 44)
const HERB_BUTTON_SIZE := Vector2(34, 34)

var inventory: PlayerInventory
var selected: Array[HerbData] = []
var remedy: Remedy
var tracker: GestureTracker

var _preview_bars := {}    # key -> QiBar
var _preview_labels := {}  # key -> Label

# Urgency / persistence aren't changed by herbs, but decide which form fits.
const NEED_KEYS: Array[StringName] = [&"urgency", &"persistence"]
var _need_bars := {}       # key -> QiBar
var _need_labels := {}     # key -> Label


func _ready() -> void:
	super()
	exit_button.pressed.connect(close)
	prepare_button.pressed.connect(_show_preparation)
	back_button.pressed.connect(_show_selection)
	restart_button.pressed.connect(_restart_preparation)
	finish_button.pressed.connect(_on_finish_pressed)

	for i in Remedy.MAX_INGREDIENTS:
		var slot := Button.new()
		slot.custom_minimum_size = BENCH_SLOT_SIZE
		slot.expand_icon = true
		slot.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		slot.pressed.connect(_remove_at.bind(i))
		bench_slots.add_child(slot)

	for key in QiState.BALANCE_KEYS:
		var label := Label.new()
		label.add_theme_font_size_override("font_size", 9)
		preview_box.add_child(label)

		var bar := QiBar.create(key)
		bar.show_marker = true
		preview_box.add_child(bar)

		_preview_labels[key] = label
		_preview_bars[key] = bar

	for key in NEED_KEYS:
		var row := HBoxContainer.new()

		var label := Label.new()
		label.custom_minimum_size = Vector2(70, 0)
		label.add_theme_font_size_override("font_size", 9)
		label.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		row.add_child(label)

		var bar := QiBar.create(key)
		bar.custom_minimum_size.x = 110
		row.add_child(bar)

		preview_box.add_child(row)
		_need_labels[key] = label
		_need_bars[key] = bar


func open(p: Node2D) -> void:
	super.open(p)
	inventory = p.inventory
	if not inventory.inventory_changed.is_connected(refresh):
		inventory.inventory_changed.connect(refresh)

	selected.clear()
	_show_selection()


func close() -> void:
	_return_all_to_inventory()
	Global.keyboard_captured = false
	super.close()


func refresh() -> void:
	if not visible or inventory == null:
		return

	if selection_page.visible:
		_refresh_herb_grid()
		_refresh_bench_slots()
		prepare_button.disabled = selected.is_empty()
	else:
		_refresh_preparation()

	_refresh_preview()


# --- Pages -------------------------------------------------------------------

func _show_selection() -> void:
	Global.keyboard_captured = false
	keyboard_map.set_process(false)
	selection_page.show()
	preparation_page.hide()
	title_label.text = "Ingredient Selection"
	status_label.text = ""
	remedy = Remedy.new(selected)
	refresh()


func _show_preparation() -> void:
	if selected.is_empty():
		return
	Global.keyboard_captured = true
	keyboard_map.set_process(true)
	selection_page.hide()
	preparation_page.show()
	title_label.text = "Preparation"
	# Buttons keep keyboard focus otherwise, and space would press them.
	if get_viewport().gui_get_focus_owner():
		get_viewport().gui_get_focus_owner().release_focus()
	_restart_preparation()


func _restart_preparation() -> void:
	tracker = GestureTracker.new()
	remedy = Remedy.new(selected)
	keyboard_map.clear()
	status_label.text = "Use your whole keyboard: stir, grind, or knead to begin."
	refresh()


# --- Preparation input ---------------------------------------------------------

func _input(event: InputEvent) -> void:
	if not visible or not preparation_page.visible:
		return
	if not event is InputEventKey:
		return

	# While preparing, the keyboard belongs to the bench (no Esc, no
	# inventory, no space-pressing buttons).
	get_viewport().set_input_as_handled()

	var key := event as InputEventKey
	if not key.pressed or key.echo:
		return

	var index := KeyboardLayout.index_of(key)
	if index == -1:
		return

	keyboard_map.flash(index)
	var was_committed := tracker.is_committed()
	if tracker.feed(KeyboardLayout.center_of(index)):
		remedy.form = tracker.form
		remedy.work_steps = tracker.steps
		if not was_committed:
			status_label.text = "You begin making %s." % Remedy.FORM_NAMES[remedy.form].to_lower()
		refresh()


func _refresh_preparation() -> void:
	var prepared := remedy.is_prepared()
	finish_button.disabled = not prepared

	if not prepared:
		form_label.text = "Form: (not started)"
		concentration_label.text = "Concentration: —"
		concentration_meter.steps = 0
		return

	form_label.text = "Form: %s\n%s" % [Remedy.FORM_NAMES[remedy.form],
		Remedy.FORM_DESCRIPTIONS[remedy.form]]
	concentration_meter.steps = remedy.work_steps

	concentration_label.text = "Concentration: %.2f×" % remedy.concentration()
	if remedy.overwork_steps() > 0:
		var bar_name := QiBar.display_name(Remedy.OVERWORK_KEY[remedy.form])
		status_label.text = "Over-prepared! The customer's %s is being pushed off balance." % bar_name


func _on_finish_pressed() -> void:
	if remedy == null or not remedy.is_prepared():
		return
	var finished := remedy
	var p := player
	# The herbs are used up: clear them so close() doesn't return them.
	selected.clear()
	close()
	remedy_finished.emit(finished, p)


# --- Selection ----------------------------------------------------------------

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
	if not has_customer or remedy == null:
		return

	var result := remedy.result_for(customer.qi)
	for key in QiState.BALANCE_KEYS:
		var now: int = customer.qi.get(key)
		var after := roundi(result[key])
		_preview_bars[key].marker_value = now
		_preview_bars[key].value = after
		_preview_labels[key].text = "%s:  %+d  →  %+d" % [QiBar.display_name(key), now, after]

	for key in NEED_KEYS:
		var v: int = customer.qi.get(key)
		_need_bars[key].value = v
		_need_labels[key].text = "%s  %d" % [QiBar.display_name(key), v]


func _add(herb: HerbData) -> void:
	if selected.size() >= Remedy.MAX_INGREDIENTS:
		status_label.text = "A remedy can hold at most %d ingredients." % Remedy.MAX_INGREDIENTS
		return

	if inventory.remove_item(herb, 1) == 1:
		selected.append(herb)
		status_label.text = ""
	remedy = Remedy.new(selected)
	refresh()


func _remove_at(index: int) -> void:
	if index >= selected.size():
		return

	var herb := selected[index]
	selected.remove_at(index)
	inventory.add_item(herb, 1)
	status_label.text = ""
	remedy = Remedy.new(selected)
	refresh()


func _return_all_to_inventory() -> void:
	if inventory == null:
		return

	var herbs := selected.duplicate()
	selected.clear()
	for herb in herbs:
		if inventory.add_item(herb, 1) > 0:
			push_warning("Inventory full: %s could not be returned." % herb.item_name)
