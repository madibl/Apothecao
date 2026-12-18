extends TileMapLayer

class_name FarmTerrain

@onready var tile_highlight: Polygon2D = $TileHighlight

const COLLISION_SOURCE_ID: int = 1
const COLLISION_ATLAS := Vector2i.ZERO

const TILLED_SOURCE_ID: int = 1
const TILLED_ATLAS := Vector2i(5, 0)

var farm_tiles : Dictionary[Vector2i, FarmTileState] = {}

func _ready() -> void:
	var filled_tiles := get_used_cells()

	for filled_tile: Vector2i in filled_tiles:
		var neighboring_tiles := get_surrounding_cells(filled_tile)

		for neighbor: Vector2i in neighboring_tiles:
			if get_cell_source_id(neighbor) == -1:
				set_cell(neighbor, COLLISION_SOURCE_ID, COLLISION_ATLAS)

	tile_highlight.polygon = PackedVector2Array([Vector2(0, -8), Vector2(16, 0), Vector2(0, 8), Vector2(-16, 0)])
	tile_highlight.hide()

func can_till(cell: Vector2i) -> bool:
	if farm_tiles.has(cell):
		return false

	var tile_data := get_cell_tile_data(cell)

	if tile_data == null:
		return false

	return tile_data.get_custom_data("tillable")

func till_tile(cell: Vector2i) -> bool:
	if not can_till(cell):
		return false

	var state := FarmTileState.new()

	state.original_source_id = get_cell_source_id(cell)
	state.original_atlas_coords = get_cell_atlas_coords(cell)
	state.original_alternative_tile = get_cell_alternative_tile(cell)

	state.tilled = true

	farm_tiles[cell] = state

	set_cell(cell, TILLED_SOURCE_ID, TILLED_ATLAS)

	return true

func can_recover(cell: Vector2i) -> bool:
	if not farm_tiles.has(cell):
		return false

	var state := farm_tiles[cell]

	return state.tilled and state.seed == null

func recover_tile(cell: Vector2i) -> bool:
	if not can_recover(cell):
		return false

	var state := farm_tiles[cell]

	set_cell(
		cell,
		state.original_source_id,
		state.original_atlas_coords,
		state.original_alternative_tile
	)

	farm_tiles.erase(cell)

	return true

func is_tilled(cell: Vector2i) -> bool:
	if not farm_tiles.has(cell):
		return false

	return farm_tiles[cell].tilled

func get_target_cell(world_position : Vector2, facing : Vector2) -> Vector2i:
	var current_cell := local_to_map(to_local(world_position))
	var current_center := to_global(map_to_local(current_cell))

	var best_cell := current_cell
	var best_score: float = -INF

	for neighbor in get_surrounding_cells(current_cell):
		var neighbor_center := to_global(map_to_local(neighbor))

		var neighbor_direction := (
			neighbor_center - current_center
		).normalized()

		var score := facing.normalized().dot(neighbor_direction)

		if score > best_score:
			best_score = score
			best_cell = neighbor

	return best_cell
	
func highlight_tile(cell: Vector2i) -> void:
	tile_highlight.position = map_to_local(cell)

	if can_till(cell) or can_recover(cell):
		tile_highlight.color = Color(0.741, 1.0, 0.247, 0.349)
	else:
		tile_highlight.color = Color(1, 0.2, 0.2, 0.35)

	tile_highlight.show()


func hide_highlight() -> void:
	tile_highlight.hide()
