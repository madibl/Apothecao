extends Interactable
class_name Door

## Teleports the player's feet to the first node in `destination_group`.
## Used to move between the farm and the apothecary interior scene.

@export var destination_group: StringName


func interact(player: Node2D) -> void:
	var destination := get_tree().get_first_node_in_group(destination_group) as Node2D

	if destination == null:
		push_warning("Door has no destination in group '%s'" % destination_group)
		return

	player.teleport_feet_to(destination.global_position)
	super.interact(player)
