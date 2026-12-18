extends ItemData
class_name HoeData

@export var till_radius: int = 0


func use(player: Node2D, target_position: Vector2) -> bool:
	var terrain := player.get("terrain") as FarmTerrain
	
	if terrain == null:
		return false
	
	var cell := terrain.local_to_map(terrain.to_local(target_position))
	
	return terrain.till_tile(cell)

func secondary_use(player: Node2D, target_position: Vector2) -> bool:
	var terrain := player.get("terrain") as FarmTerrain
	
	if terrain == null:
		return false
	
	var cell := terrain.local_to_map(terrain.to_local(target_position))
	
	return terrain.recover_tile(cell)
