extends Area2D
class_name Interactable

## Something the player can click on when standing close enough.
## Needs a CollisionShape2D child that defines the clickable area.
## The player looks for these under the mouse on left click (see player.gd).

signal interacted(player: Node2D)

@export var interact_range: float = 40.0
@export var prompt_text: String = "Click"
@export var prompt_offset: Vector2 = Vector2(0, -24)

var _prompt: Label


func _ready() -> void:
	monitoring = false

	_prompt = Label.new()
	_prompt.text = prompt_text
	_prompt.add_theme_font_size_override("font_size", 8)
	_prompt.add_theme_color_override("font_outline_color", Color.BLACK)
	_prompt.add_theme_constant_override("outline_size", 3)
	_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_prompt.size = Vector2(100, 12)
	_prompt.position = prompt_offset - Vector2(50, 6)
	_prompt.z_index = 20
	_prompt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_prompt.hide()
	add_child(_prompt)


func _process(_delta: float) -> void:
	var player := get_tree().get_first_node_in_group("player") as Node2D
	_prompt.visible = player != null \
		and not player.controls_locked \
		and is_in_range(player)


func is_in_range(player: Node2D) -> bool:
	return player.feet.global_position.distance_to(global_position) \
		<= interact_range


func interact(player: Node2D) -> void:
	interacted.emit(player)
