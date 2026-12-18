extends Line2D
class_name InteractionRange

@export var radius: float = 48.0
@export var segments: int = 64

func _ready() -> void:
	generate_circle()
	hide()

func generate_circle() -> void:
	clear_points()

	for i in range(segments):
		var angle := TAU * float(i) / segments
		add_point(Vector2.from_angle(angle) * radius)
	
	default_color = Color(1.0, 1.0, 1.0, 0.5)
	width = 1.0
	closed = true

func contains(world_position: Vector2) -> bool:
	return to_local(world_position).length() <= radius
