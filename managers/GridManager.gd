extends Node
class_name GridManager

## GridManager - Handles the 100x100 tile grid system
## Responsible for coordinate conversion and tile data storage

# Tile types enum
enum TileType {
	EMPTY,
	LAND,
	WATER,
	TREE,
	ROAD,
	BRIDGE,
	RESIDENTIAL_ZONE,
	BUILDING
}

# Grid constants
const GRID_WIDTH: int = 100
const GRID_HEIGHT: int = 100

# Isometric tile dimensions (standard 2:1 ratio)
const TILE_WIDTH: int = 64
const TILE_HEIGHT: int = 32

# Grid data - 2D array storing tile information
var grid_data: Array = []

# Building registry - tracks buildings by grid position
var buildings: Dictionary = {}

# Signals
signal tile_changed(grid_pos: Vector2i, old_type: TileType, new_type: TileType)
signal building_placed(grid_pos: Vector2i, building: Node)
signal building_removed(grid_pos: Vector2i)

func _ready() -> void:
	_initialize_grid()

## Initialize the grid with default values
func _initialize_grid() -> void:
	grid_data.clear()
	for x in range(GRID_WIDTH):
		var column: Array = []
		for y in range(GRID_HEIGHT):
			column.append(TileType.LAND)
		grid_data.append(column)
	print("GridManager: Initialized %dx%d grid" % [GRID_WIDTH, GRID_HEIGHT])

## Convert screen position to grid coordinates
func screen_to_grid(screen_pos: Vector2) -> Vector2i:
	# Isometric to grid conversion
	# In isometric view, x moves diagonally down-right, y moves diagonally down-left
	var grid_x: float = (screen_pos.x / (TILE_WIDTH * 0.5) + screen_pos.y / (TILE_HEIGHT * 0.5)) / 2.0
	var grid_y: float = (screen_pos.y / (TILE_HEIGHT * 0.5) - screen_pos.x / (TILE_WIDTH * 0.5)) / 2.0
	return Vector2i(int(floor(grid_x)), int(floor(grid_y)))

## Convert grid coordinates to screen position (center of tile)
func grid_to_screen(grid_pos: Vector2i) -> Vector2:
	# Grid to isometric conversion
	var screen_x: float = (grid_pos.x - grid_pos.y) * (TILE_WIDTH * 0.5)
	var screen_y: float = (grid_pos.x + grid_pos.y) * (TILE_HEIGHT * 0.5)
	return Vector2(screen_x, screen_y)

## Check if grid position is within bounds
func is_valid_position(grid_pos: Vector2i) -> bool:
	return grid_pos.x >= 0 and grid_pos.x < GRID_WIDTH and \
		   grid_pos.y >= 0 and grid_pos.y < GRID_HEIGHT

## Get tile type at position
func get_tile(grid_pos: Vector2i) -> TileType:
	if not is_valid_position(grid_pos):
		return TileType.EMPTY
	return grid_data[grid_pos.x][grid_pos.y]

## Set tile type at position
func set_tile(grid_pos: Vector2i, tile_type: TileType) -> bool:
	if not is_valid_position(grid_pos):
		return false
	var old_type: TileType = grid_data[grid_pos.x][grid_pos.y]
	grid_data[grid_pos.x][grid_pos.y] = tile_type
	tile_changed.emit(grid_pos, old_type, tile_type)
	return true

## Check if a tile can be built upon
func can_build_at(grid_pos: Vector2i) -> bool:
	if not is_valid_position(grid_pos):
		return false
	var tile_type: TileType = get_tile(grid_pos)
	# Can only build on land or cleared land
	return tile_type == TileType.LAND or tile_type == TileType.RESIDENTIAL_ZONE

## Check if a tile has a tree (for bulldozer)
func has_tree(grid_pos: Vector2i) -> bool:
	return get_tile(grid_pos) == TileType.TREE

## Check if a tile is water (for auto-bridge logic)
func is_water(grid_pos: Vector2i) -> bool:
	return get_tile(grid_pos) == TileType.WATER

## Register a building at position
func register_building(grid_pos: Vector2i, building: Node) -> void:
	var key: String = "%d_%d" % [grid_pos.x, grid_pos.y]
	buildings[key] = building
	building_placed.emit(grid_pos, building)

## Remove building registration
func unregister_building(grid_pos: Vector2i) -> void:
	var key: String = "%d_%d" % [grid_pos.x, grid_pos.y]
	if buildings.has(key):
		buildings.erase(key)
		building_removed.emit(grid_pos)

## Get building at position
func get_building_at(grid_pos: Vector2i) -> Node:
	var key: String = "%d_%d" % [grid_pos.x, grid_pos.y]
	return buildings.get(key, null)

## Check if position has a building
func has_building(grid_pos: Vector2i) -> bool:
	var key: String = "%d_%d" % [grid_pos.x, grid_pos.y]
	return buildings.has(key)

## Get all adjacent tiles (4-directional)
func get_adjacent_tiles(grid_pos: Vector2i) -> Array[Vector2i]:
	var adjacent: Array[Vector2i] = []
	var directions: Array[Vector2i] = [
		Vector2i(0, -1),  # North
		Vector2i(1, 0),   # East
		Vector2i(0, 1),   # South
		Vector2i(-1, 0)   # West
	]
	for dir in directions:
		var check_pos: Vector2i = grid_pos + dir
		if is_valid_position(check_pos):
			adjacent.append(check_pos)
	return adjacent

## Check if position is adjacent to a road
func is_adjacent_to_road(grid_pos: Vector2i) -> bool:
	var adjacent: Array[Vector2i] = get_adjacent_tiles(grid_pos)
	for adj_pos in adjacent:
		var tile: TileType = get_tile(adj_pos)
		if tile == TileType.ROAD or tile == TileType.BRIDGE:
			return true
	return false

## Get all tiles within radius (for happiness aura)
func get_tiles_in_radius(center: Vector2i, radius: int) -> Array[Vector2i]:
	var tiles: Array[Vector2i] = []
	for x in range(center.x - radius, center.x + radius + 1):
		for y in range(center.y - radius, center.y + radius + 1):
			var pos: Vector2i = Vector2i(x, y)
			if is_valid_position(pos):
				# Use Manhattan distance for simplicity
				var distance: int = abs(x - center.x) + abs(y - center.y)
				if distance <= radius:
					tiles.append(pos)
	return tiles

## Generate initial terrain with trees and water
func generate_terrain(tree_density: float = 0.3, water_seeds: int = 5) -> void:
	# First, set everything to land
	for x in range(GRID_WIDTH):
		for y in range(GRID_HEIGHT):
			grid_data[x][y] = TileType.LAND
	
	# Generate water bodies (rivers/lakes)
	for _i in range(water_seeds):
		_generate_water_body()
	
	# Generate trees on land tiles
	for x in range(GRID_WIDTH):
		for y in range(GRID_HEIGHT):
			if grid_data[x][y] == TileType.LAND:
				if randf() < tree_density:
					grid_data[x][y] = TileType.TREE
	
	print("GridManager: Terrain generated with %.0f%% tree density" % [tree_density * 100])

## Generate a random water body (river or lake)
func _generate_water_body() -> void:
	# Start at a random edge or position
	var start_x: int = randi() % GRID_WIDTH
	var start_y: int = randi() % GRID_HEIGHT
	
	var current_pos: Vector2i = Vector2i(start_x, start_y)
	var length: int = randi_range(20, 50)
	
	for _j in range(length):
		if is_valid_position(current_pos):
			# Create water with some width
			for dx in range(-1, 2):
				for dy in range(-1, 2):
					var water_pos: Vector2i = current_pos + Vector2i(dx, dy)
					if is_valid_position(water_pos):
						grid_data[water_pos.x][water_pos.y] = TileType.WATER
		
		# Move in a somewhat random direction (favoring one direction for rivers)
		var direction: Vector2i = Vector2i(
			randi_range(-1, 1),
			randi_range(-1, 1)
		)
		current_pos += direction

## Get mouse position converted to grid position
func get_grid_position_from_mouse(camera: Camera2D) -> Vector2i:
	var mouse_pos: Vector2 = camera.get_global_mouse_position()
	return screen_to_grid(mouse_pos)

