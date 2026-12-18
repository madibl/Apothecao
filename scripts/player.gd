extends CharacterBody2D

@export var speed : float = 200.0
@export var inventory : PlayerInventory
@export var terrain: FarmTerrain

@onready var feet: Marker2D = $FeetMarker

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D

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

		target_cell = terrain.get_target_cell(
			feet.global_position,
			direction
		)

		target_position = terrain.to_global(
			terrain.map_to_local(target_cell)
		)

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
	if terrain == null:
		return

	if inventory == null:
		terrain.hide_highlight()
		return

	if inventory.is_visible_in_tree():
		terrain.hide_highlight()
		return

	var item = inventory.get_active_item()

	if item == null or item.data == null:
		terrain.hide_highlight()
		return

	if not item.data.requires_tile_target:
		terrain.hide_highlight()
		return

	target_cell = terrain.get_target_cell(
		feet.global_position,
		direction
	)

	terrain.highlight_tile(target_cell)
