extends CharacterBody2D

@export var speed : float = 150.0
@export var inventory : PlayerInventory
@export var terrain: FarmTerrain
@export var interaction_radius: float = 48.0

@onready var feet: Marker2D = $FeetMarker
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var interaction_circle: Line2D = $FeetMarker/InteractionCircle

var direction: Vector2 = Vector2.DOWN
var target_cell: Vector2i

# Set by menus (e.g. the workbench) to freeze movement and item use.
var controls_locked: bool = false

func _ready() -> void:
	add_to_group("player")

func read_input():
	velocity = Vector2()
	if controls_locked:
		move_and_slide()
		return

	if Input.is_action_pressed("up"):
		velocity.y -= 1
		
	if Input.is_action_pressed("down"):
		velocity.y += 1
		
	if Input.is_action_pressed("left"):
		velocity.x -= 1
		
	if Input.is_action_pressed("right"):
		velocity.x += 1
		
	if velocity != Vector2.ZERO:
		velocity = velocity.normalized()
		direction = velocity
		velocity *= speed

	move_and_slide()
	
func _physics_process(delta):
	read_input()
	update_animation()
	update_tile_target()
	setup_interaction_circle()

func use_active_item(secondary: bool = false) -> void:
	if inventory == null:
		return

	var item = inventory.get_active_item()

	if item == null or item.data == null:
		return

	var target_position := get_global_mouse_position()

	if item.data.requires_tile_target:
		if terrain == null:
			return

		target_cell = terrain.get_target_cell(target_position)

		if not is_tile_in_reach(target_cell):
			return
		
		target_position = terrain.get_cell_world_position(target_cell)

	# Face direction you till in
	var facing := target_position - feet.global_position

	if not facing.is_zero_approx():
		direction = Vector2.from_angle(
			snappedf(facing.angle(), PI / 4.0)
		).round()

		update_animation()
	
	var success: bool

	if secondary:
		success = item.secondary_use(self, target_position)
	else:
		success = item.use(self, target_position)

	if success and item.data.consumable:
		inventory.consume_active_item()

	update_tile_target()

func _unhandled_input(event: InputEvent) -> void:
	if inventory == null:
		return

	if inventory.is_visible_in_tree() or controls_locked:
		return

	if event.is_action_pressed("use_item"):
		if not try_interact():
			use_active_item()
		get_viewport().set_input_as_handled()

	elif event.is_action_pressed("use_item_secondary"):
		use_active_item(true)
		get_viewport().set_input_as_handled()
		
func update_animation() -> void:
	var prefix: String
	var suffix: String

	if velocity == Vector2.ZERO:
		prefix = "idle_"
	else:
		prefix = "walk_"

	animated_sprite.flip_h = direction.x < 0

	if direction.y > 0:
		if direction.x == 0:
			suffix = "down"
		else:
			suffix = "side_down"

	elif direction.y < 0:
		if direction.x == 0:
			suffix = "up"
		else:
			suffix = "side_up"

	else:
		suffix = "side"

	animated_sprite.play(prefix + suffix)

func update_tile_target() -> void:
	if terrain == null:
		return

	if inventory == null or inventory.is_visible_in_tree() or controls_locked:
		terrain.hide_highlight()
		return

	var item = inventory.get_active_item()

	if item == null or item.data == null:
		terrain.hide_highlight()
		return

	if not item.data.requires_tile_target:
		terrain.hide_highlight()
		return

	interaction_circle.show()
	target_cell = terrain.get_target_cell(get_global_mouse_position())

	# Do not highlight empty space
	if terrain.get_cell_source_id(target_cell) == -1:
		terrain.hide_highlight()
		return

	terrain.highlight_tile(target_cell, is_tile_in_reach(target_cell))

func is_tile_in_reach(cell: Vector2i) -> bool:
	var tile_position := terrain.get_cell_world_position(cell)

	return feet.global_position.distance_to(tile_position) \
		<= interaction_radius
		
func setup_interaction_circle() -> void:
	interaction_circle.clear_points()

	for i in range(64):
		var angle := TAU * float(i) / 64
		var point := Vector2.from_angle(angle) * (interaction_radius / 2)
		interaction_circle.add_point(point)

	interaction_circle.closed = true
	interaction_circle.width = 1.0
	interaction_circle.default_color = Color(1, 1, 1, 0.5)
	interaction_circle.z_index = 10
	interaction_circle.show()

# Clicks an Interactable under the mouse (doors, workbench, customer).
# Returns true if the click landed on one, even if out of reach,
# so the click does not also fall through to using the held item.
func try_interact() -> bool:
	var query := PhysicsPointQueryParameters2D.new()
	query.position = get_global_mouse_position()
	query.collide_with_areas = true
	query.collide_with_bodies = false

	for hit in get_world_2d().direct_space_state.intersect_point(query):
		var interactable := hit.collider as Interactable

		if interactable == null:
			continue

		if interactable.is_in_range(self):
			interactable.interact(self)

		return true

	return false

# Moves the player so their feet land on `world_position`.
func teleport_feet_to(world_position: Vector2) -> void:
	global_position = world_position - feet.position
	velocity = Vector2.ZERO

	var camera := get_node_or_null("Camera2D") as Camera2D
	if camera != null:
		camera.reset_smoothing()
