extends CharacterBody2D

@export var speed : float = 200.0
@export var inventory : PlayerInventory

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D

var direction: Vector2 = Vector2.DOWN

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

func use_active_item() -> void:
	var item = inventory.get_active_item()

	if item == null:
		return

	var target_position = get_global_mouse_position()
	var success = item.use(self, target_position)

	if success and item.data.consumable:
		inventory.consume_active_item()

func _unhandled_input(event : InputEvent) -> void:
	if event.is_action_pressed("use_item"):
		if inventory.is_visible_in_tree():
			return

		use_active_item()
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
