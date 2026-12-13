extends CharacterBody2D

@export var speed : float = 200.0
@export var inventory : PlayerInventory
var direction : Vector2 = Vector2.ZERO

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
