extends Node
class_name RoadTool

## RoadTool - Handles road placement with automatic bridge detection
## CRITICAL QUIRK: Roads placed over water automatically become bridges!

# Manager references
var grid_manager: GridManager
var resource_manager: ResourceManager

# Road costs
const ROAD_COST: int = 5
const BRIDGE_COST: int = 15  # Bridges cost more

# Path building
var is_building_path: bool = false
var current_path: Array[Vector2i] = []
var preview_nodes: Array[Node2D] = []

# Visual container reference
var preview_container: Node2D

# Signals
signal road_placed(position: Vector2i, is_bridge: bool)
signal path_completed(path: Array[Vector2i], total_cost: int)
signal path_cancelled()

func _ready() -> void:
	print("RoadTool: Ready")

## Set manager references
func set_managers(gm: GridManager, rm: ResourceManager) -> void:
	grid_manager = gm
	resource_manager = rm

## Set preview container
func set_preview_container(container: Node2D) -> void:
	preview_container = container

## Place a single road/bridge at position
func place_road_at(grid_pos: Vector2i) -> bool:
	if not grid_manager or not resource_manager:
		return false
	
	if not grid_manager.is_valid_position(grid_pos):
		return false
	
	var tile_type: GridManager.TileType = grid_manager.get_tile(grid_pos)
	
	# Determine if this will be a road or bridge
	var is_water: bool = tile_type == GridManager.TileType.WATER
	var cost: int = BRIDGE_COST if is_water else ROAD_COST
	var new_tile: GridManager.TileType = GridManager.TileType.BRIDGE if is_water else GridManager.TileType.ROAD
	
	# Check if we can place here
	if not _can_place_road_at(grid_pos, tile_type):
		return false
	
	# Check if we can afford
	if not resource_manager.can_afford(cost):
		print("Cannot afford road! Need $%d" % cost)
		return false
	
	# Place the road/bridge
	resource_manager.spend_money(cost)
	grid_manager.set_tile(grid_pos, new_tile)
	
	road_placed.emit(grid_pos, is_water)
	print("Placed %s at (%d, %d) - Cost: $%d" % [
		"bridge" if is_water else "road",
		grid_pos.x, grid_pos.y, cost
	])
	
	return true

## Check if road can be placed at position
func _can_place_road_at(grid_pos: Vector2i, tile_type: GridManager.TileType) -> bool:
	match tile_type:
		GridManager.TileType.LAND:
			return true  # Can always place on land
		GridManager.TileType.WATER:
			return true  # AUTO-BRIDGE: Roads on water become bridges!
		GridManager.TileType.RESIDENTIAL_ZONE:
			return true  # Can place road through zone
		_:
			return false  # Can't place on trees, buildings, existing roads

## Start building a path
func start_path(start_pos: Vector2i) -> void:
	if not grid_manager.is_valid_position(start_pos):
		return
	
	is_building_path = true
	current_path.clear()
	current_path.append(start_pos)
	_update_preview()

## Add position to current path
func add_to_path(grid_pos: Vector2i) -> void:
	if not is_building_path:
		start_path(grid_pos)
		return
	
	if not grid_manager.is_valid_position(grid_pos):
		return
	
	# Don't add duplicates
	if current_path.size() > 0 and current_path[-1] == grid_pos:
		return
	
	# Add intermediate points for diagonal movement
	if current_path.size() > 0:
		var last_pos: Vector2i = current_path[-1]
		var path_to_new: Array[Vector2i] = _get_path_between(last_pos, grid_pos)
		for pos in path_to_new:
			if not current_path.has(pos):
				current_path.append(pos)
	else:
		current_path.append(grid_pos)
	
	_update_preview()

## Get path between two adjacent-ish points
func _get_path_between(from: Vector2i, to: Vector2i) -> Array[Vector2i]:
	var path: Array[Vector2i] = []
	var current: Vector2i = from
	
	# Simple pathfinding - move in straight lines
	while current != to:
		var dx: int = sign(to.x - current.x)
		var dy: int = sign(to.y - current.y)
		
		# Prefer moving in X first, then Y
		if dx != 0:
			current.x += dx
		elif dy != 0:
			current.y += dy
		else:
			break
		
		path.append(current)
		
		# Safety limit
		if path.size() > 100:
			break
	
	return path

## Finish the current path and place all roads
func finish_path() -> void:
	if not is_building_path or current_path.size() == 0:
		return
	
	var total_cost: int = 0
	var placed_positions: Array[Vector2i] = []
	
	# Calculate total cost first
	for pos in current_path:
		var tile_type: GridManager.TileType = grid_manager.get_tile(pos)
		if _can_place_road_at(pos, tile_type):
			var is_water: bool = tile_type == GridManager.TileType.WATER
			total_cost += BRIDGE_COST if is_water else ROAD_COST
	
	# Check if we can afford the whole path
	if not resource_manager.can_afford(total_cost):
		print("Cannot afford path! Need $%d, have $%d" % [total_cost, resource_manager.money])
		cancel_path()
		return
	
	# Place all roads
	for pos in current_path:
		if place_road_at(pos):
			placed_positions.append(pos)
	
	path_completed.emit(placed_positions, total_cost)
	
	# Clear path state
	is_building_path = false
	current_path.clear()
	_clear_preview()

## Cancel the current path
func cancel_path() -> void:
	is_building_path = false
	current_path.clear()
	_clear_preview()
	path_cancelled.emit()

## Update visual preview
func update_preview(grid_pos: Vector2i) -> void:
	if is_building_path:
		add_to_path(grid_pos)
	else:
		# Single tile preview
		_show_single_preview(grid_pos)

func _update_preview() -> void:
	_clear_preview()
	
	if not preview_container:
		return
	
	for pos in current_path:
		_create_preview_at(pos)

func _show_single_preview(grid_pos: Vector2i) -> void:
	_clear_preview()
	
	if not preview_container or not grid_manager:
		return
	
	if grid_manager.is_valid_position(grid_pos):
		_create_preview_at(grid_pos)

func _create_preview_at(grid_pos: Vector2i) -> void:
	if not preview_container or not grid_manager:
		return
	
	var screen_pos: Vector2 = grid_manager.grid_to_screen(grid_pos)
	var tile_type: GridManager.TileType = grid_manager.get_tile(grid_pos)
	
	var preview: Polygon2D = Polygon2D.new()
	preview.position = screen_pos
	
	var half_w: float = GridManager.TILE_WIDTH * 0.5
	var half_h: float = GridManager.TILE_HEIGHT * 0.5
	
	preview.polygon = PackedVector2Array([
		Vector2(0, -half_h),
		Vector2(half_w, 0),
		Vector2(0, half_h),
		Vector2(-half_w, 0)
	])
	
	# Color based on validity and type
	var can_place: bool = _can_place_road_at(grid_pos, tile_type)
	var is_water: bool = tile_type == GridManager.TileType.WATER
	
	if can_place:
		if is_water:
			preview.color = Color(0.6, 0.4, 0.2, 0.5)  # Brown for bridge
		else:
			preview.color = Color(0.4, 0.4, 0.4, 0.5)  # Grey for road
	else:
		preview.color = Color(1, 0.2, 0.2, 0.5)  # Red for invalid
	
	preview.z_index = 1000
	preview_container.add_child(preview)
	preview_nodes.append(preview)

func _clear_preview() -> void:
	for node in preview_nodes:
		if is_instance_valid(node):
			node.queue_free()
	preview_nodes.clear()

## Get road cost
func get_road_cost() -> int:
	return ROAD_COST

## Get bridge cost
func get_bridge_cost() -> int:
	return BRIDGE_COST

## Get cost for placing at specific position
func get_cost_at(grid_pos: Vector2i) -> int:
	if not grid_manager:
		return ROAD_COST
	
	var tile_type: GridManager.TileType = grid_manager.get_tile(grid_pos)
	return BRIDGE_COST if tile_type == GridManager.TileType.WATER else ROAD_COST

## Get total cost for current path
func get_path_cost() -> int:
	var total: int = 0
	for pos in current_path:
		total += get_cost_at(pos)
	return total

