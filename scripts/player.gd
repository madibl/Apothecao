extends CharacterBody2D

@export var speed : float = 150.0
@export var inventory : PlayerInventory
@export var terrain: FarmTerrain

@onready var feet: Marker2D = $FeetMarker
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var interaction_circle: InteractionRange = $FeetMarker/InteractionCircle

var direction: Vector2 = Vector2.DOWN
var target_cell: Vector2i

func read_input():
	velocity = Vector2()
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

	if inventory.is_visible_in_tree():
		return

	if event.is_action_pressed("use_item"):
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
	# Hide by default
	interaction_circle.hide()

	if terrain == null:
		return

	terrain.hide_highlight()

	if inventory == null or inventory.is_visible_in_tree():
		return

	var item = inventory.get_active_item()

	if item == null or item.data == null:
		return

	if not item.data.requires_tile_target:
		return

	# Only show for items that require tile targeting
	interaction_circle.show()

	target_cell = terrain.get_target_cell(
		get_global_mouse_position()
	)

	if terrain.get_cell_source_id(target_cell) == -1:
		return

	var target_position := terrain.get_cell_world_position(
		target_cell
	)

	var valid: bool = (
		is_tile_in_reach(target_cell)
		and item.can_target(self, target_position)
	)

	terrain.highlight_tile(target_cell, valid)

func is_tile_in_reach(cell: Vector2i) -> bool:
	return interaction_circle.contains(
		terrain.get_cell_world_position(cell)
	)
