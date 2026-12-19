extends ApothecaryMenu
class_name RatingMenu

## Shown after a remedy is handed over: the customer's grade (S-F), their
## reaction, and how their Qi changed. "Next customer" brings in a new one.

@export var customer: Customer

@onready var grade_label: Label = %GradeLabel
@onready var reaction_label: Label = %ReactionLabel
@onready var bars_box: VBoxContainer = %Bars
@onready var summary_label: Label = %SummaryLabel
@onready var next_button: Button = %NextButton

var _bars := {}
var _labels := {}


func _ready() -> void:
	super()
	next_button.pressed.connect(_on_next_pressed)

	for key in QiState.BALANCE_KEYS:
		var row := HBoxContainer.new()

		var label := Label.new()
		label.custom_minimum_size = Vector2(150, 0)
		label.add_theme_font_size_override("font_size", 10)
		row.add_child(label)

		var bar := QiBar.create(key)
		bar.custom_minimum_size.x = 210
		bar.show_marker = true
		bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(bar)

		bars_box.add_child(row)
		_bars[key] = bar
		_labels[key] = label


## Gives the remedy to the current customer and shows their rating.
func deliver(remedy: Remedy, p: Node2D) -> void:
	if customer == null or customer.qi == null:
		return

	var rating := Rating.evaluate(customer.qi, remedy)

	grade_label.text = rating.grade
	grade_label.add_theme_color_override("font_color", Rating.GRADE_COLORS[rating.grade])
	reaction_label.text = rating.reaction()

	for key in QiState.BALANCE_KEYS:
		var before: int = rating.before[key]
		var after := roundi(rating.after[key])
		_bars[key].marker_value = before
		_bars[key].value = after
		_labels[key].text = "%s:  %+d  →  %+d" % [QiBar.display_name(key), before, after]

	summary_label.text = "Balance restored: %d%%    Form: %s, %s" % [
		roundi(rating.balance_score * 100), Remedy.FORM_NAMES[rating.chosen_form].to_lower(),
		rating.form_fit_text()]

	open(p)


func close() -> void:
	super.close()
	if customer != null:
		customer.new_customer()


func _on_next_pressed() -> void:
	close()
