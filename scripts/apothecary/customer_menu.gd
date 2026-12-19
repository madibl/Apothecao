extends ApothecaryMenu

## Shows the customer's dialogue and their Qi diagnosis bars.

@export var customer: Customer

@onready var dialogue_label: Label = $Panel/Body
@onready var bars_box: VBoxContainer = $Panel/Bars

const KEYS: Array[StringName] = [&"qi_quantity", &"thermal_balance", &"qi_circulation", &"urgency", &"persistence"]

var _bars := {}    # key -> QiBar
var _names := {}   # key -> Label


func _ready() -> void:
	super()
	for key in KEYS:
		var line := HBoxContainer.new()

		var name_label := Label.new()
		name_label.custom_minimum_size = Vector2(130, 0)
		name_label.add_theme_font_size_override("font_size", 11)
		line.add_child(name_label)

		var bar := QiBar.create(key)
		bar.custom_minimum_size.x = 220
		bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		line.add_child(bar)

		bars_box.add_child(line)
		_bars[key] = bar
		_names[key] = name_label


func open(p: Node2D) -> void:
	refresh()
	super.open(p)


func refresh() -> void:
	if customer == null or customer.qi == null:
		return

	dialogue_label.text = customer.dialogue

	for key in KEYS:
		var v: int = customer.qi.get(key)
		var bipolar: bool = QiBar.INFO[key][1]
		_bars[key].value = v
		_names[key].text = "%s  (%s)" % [QiBar.display_name(key), ("%+d" % v) if bipolar else str(v)]
