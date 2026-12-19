extends ApothecaryMenu

## Shows the customer's dialogue and their Qi diagnosis bars.

@export var customer: Customer

@onready var dialogue_label: Label = $Panel/Body
@onready var bars_box: VBoxContainer = $Panel/Bars

# key, display name, bipolar, low label, high label, low colour, high colour
const ROWS := [
	[&"qi_quantity", "Qi Quantity", true, "Deficit", "Abundance", Color(0.65, 0.6, 0.55), Color(1.0, 0.85, 0.3)],
	[&"thermal_balance", "Thermal", true, "Cold", "Hot", Color(0.4, 0.6, 1.0), Color(1.0, 0.4, 0.3)],
	[&"qi_circulation", "Circulation", true, "Stagnant", "Flowing", Color(0.6, 0.4, 0.75), Color(0.4, 0.9, 0.5)],
	[&"urgency", "Urgency", false, "Low", "High", Color(0.9, 0.85, 0.4), Color(1.0, 0.35, 0.25)],
	[&"persistence", "Persistence", false, "Brief", "Lingering", Color(0.5, 0.75, 0.9), Color(0.35, 0.35, 0.85)],
]

var _bars := {}    # key -> QiBar
var _names := {}   # key -> Label


func _ready() -> void:
	super()
	for row in ROWS:
		var line := HBoxContainer.new()

		var name_label := Label.new()
		name_label.custom_minimum_size = Vector2(130, 0)
		name_label.add_theme_font_size_override("font_size", 11)
		line.add_child(name_label)

		var bar := QiBar.new()
		bar.bipolar = row[2]
		bar.low_label = row[3]
		bar.high_label = row[4]
		bar.low_color = row[5]
		bar.high_color = row[6]
		bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		line.add_child(bar)

		bars_box.add_child(line)
		_bars[row[0]] = bar
		_names[row[0]] = name_label


func open(p: Node2D) -> void:
	refresh()
	super.open(p)


func refresh() -> void:
	if customer == null or customer.qi == null:
		return

	dialogue_label.text = customer.dialogue

	for row in ROWS:
		var key: StringName = row[0]
		var v: int = customer.qi.get(key)
		_bars[key].value = v
		_names[key].text = "%s  (%+d)" % [row[1], v] if row[2] else "%s  (%d)" % [row[1], v]
