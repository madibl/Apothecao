extends RefCounted
class_name FarmTileState

var tilled: bool = false
var watered: bool = false

# Future planting functionality
var seed: ItemData = null

# Store the original tile so we can restore it
var original_source_id: int
var original_atlas_coords: Vector2i
var original_alternative_tile: int
