extends Node
class_name BulldozerTool

## BulldozerTool - Handles tree clearing and building demolition
## CRITICAL: Paper Mill economy affects tree bulldozing costs/rewards

# Manager references
var grid_manager: GridManager
var resource_manager: ResourceManager

# Costs (without Paper Mill)
const TREE_CLEAR_COST: int = 5
const BUILDING_DEMOLISH_REFUND_PERCENT: float = 0.25  # 25% refund

# Rewards (with Paper Mill)
const TREE_CLEAR_REWARD: int = 3

# Signals
signal tree_cleared(position: Vector2i, cost: int)
signal building_demolished(position: Vector2i, building_name: String)
signal action_failed(position: Vector2i, reason: String)

func _ready() -> void:
	print("BulldozerTool: Ready")

## Set manager references
func set_managers(gm: GridManager, rm: ResourceManager) -> void:
	grid_manager = gm
	resource_manager = rm

## Main bulldoze action at position
func bulldoze_at(grid_pos: Vector2i) -> bool:
	if not grid_manager or not resource_manager:
		push_error("BulldozerTool: Managers not set!")
		return false
	
	if not grid_manager.is_valid_position(grid_pos):
		action_failed.emit(grid_pos, "Invalid position")
		return false
	
	var tile_type: GridManager.TileType = grid_manager.get_tile(grid_pos)
	
	match tile_type:
		GridManager.TileType.TREE:
			return _bulldoze_tree(grid_pos)
		GridManager.TileType.BUILDING:
			return _demolish_building(grid_pos)
		GridManager.TileType.ROAD, GridManager.TileType.BRIDGE:
			return _remove_road(grid_pos)
		_:
			action_failed.emit(grid_pos, "Nothing to bulldoze")
			return false

## Bulldoze a tree tile
## PAPER MILL QUIRK: With Paper Mill, this GRANTS money instead of costing!
func _bulldoze_tree(grid_pos: Vector2i) -> bool:
	var has_paper_mill: bool = resource_manager.has_paper_mill
	
	if has_paper_mill:
		# Paper Mill exists: GAIN money for logging!
		resource_manager.add_money(TREE_CLEAR_REWARD)
		grid_manager.set_tile(grid_pos, GridManager.TileType.LAND)
		tree_cleared.emit(grid_pos, -TREE_CLEAR_REWARD)  # Negative = reward
		print("Tree cleared at (%d, %d) - Earned $%d (Paper Mill logging)" % [
			grid_pos.x, grid_pos.y, TREE_CLEAR_REWARD
		])
		return true
	else:
		# No Paper Mill: Must PAY to clear
		if resource_manager.can_afford(TREE_CLEAR_COST):
			resource_manager.spend_money(TREE_CLEAR_COST)
			grid_manager.set_tile(grid_pos, GridManager.TileType.LAND)
			tree_cleared.emit(grid_pos, TREE_CLEAR_COST)
			print("Tree cleared at (%d, %d) - Cost $%d" % [
				grid_pos.x, grid_pos.y, TREE_CLEAR_COST
			])
			return true
		else:
			action_failed.emit(grid_pos, "Cannot afford tree clearing ($%d required)" % TREE_CLEAR_COST)
			print("Cannot afford to clear tree! Need $%d" % TREE_CLEAR_COST)
			return false

## Demolish a building
func _demolish_building(grid_pos: Vector2i) -> bool:
	var building: Node = grid_manager.get_building_at(grid_pos)
	
	if not building:
		action_failed.emit(grid_pos, "No building found")
		return false
	
	# Get building info before destroying
	var building_name: String = "Building"
	var building_cost: int = 0
	
	if building.has_method("get") or "building_name" in building:
		building_name = building.building_name
	if "building_cost" in building:
		building_cost = building.building_cost
	
	# Calculate refund
	var refund: int = int(building_cost * BUILDING_DEMOLISH_REFUND_PERCENT)
	
	# Destroy the building
	if building.has_method("destroy"):
		building.destroy()
	else:
		building.queue_free()
	
	# Give refund
	if refund > 0:
		resource_manager.add_money(refund)
		print("Demolished %s - Refund: $%d" % [building_name, refund])
	else:
		print("Demolished %s" % building_name)
	
	building_demolished.emit(grid_pos, building_name)
	return true

## Remove a road tile
func _remove_road(grid_pos: Vector2i) -> bool:
	var tile_type: GridManager.TileType = grid_manager.get_tile(grid_pos)
	
	# Determine what to revert to
	var new_type: GridManager.TileType = GridManager.TileType.LAND
	if tile_type == GridManager.TileType.BRIDGE:
		new_type = GridManager.TileType.WATER
	
	grid_manager.set_tile(grid_pos, new_type)
	print("Road removed at (%d, %d)" % [grid_pos.x, grid_pos.y])
	return true

## Get the cost/reward for bulldozing at position
func get_bulldoze_cost(grid_pos: Vector2i) -> int:
	if not grid_manager:
		return 0
	
	var tile_type: GridManager.TileType = grid_manager.get_tile(grid_pos)
	
	match tile_type:
		GridManager.TileType.TREE:
			if resource_manager and resource_manager.has_paper_mill:
				return -TREE_CLEAR_REWARD  # Negative = reward
			return TREE_CLEAR_COST
		GridManager.TileType.BUILDING:
			var building: Node = grid_manager.get_building_at(grid_pos)
			if building and "building_cost" in building:
				return -int(building.building_cost * BUILDING_DEMOLISH_REFUND_PERCENT)
			return 0
		_:
			return 0

## Check if can bulldoze at position
func can_bulldoze_at(grid_pos: Vector2i) -> bool:
	if not grid_manager:
		return false
	
	var tile_type: GridManager.TileType = grid_manager.get_tile(grid_pos)
	
	match tile_type:
		GridManager.TileType.TREE:
			if resource_manager:
				return resource_manager.has_paper_mill or resource_manager.can_afford(TREE_CLEAR_COST)
			return false
		GridManager.TileType.BUILDING, GridManager.TileType.ROAD, GridManager.TileType.BRIDGE:
			return true
		_:
			return false

## Get tooltip text for position
func get_tooltip(grid_pos: Vector2i) -> String:
	if not grid_manager:
		return ""
	
	var tile_type: GridManager.TileType = grid_manager.get_tile(grid_pos)
	var cost: int = get_bulldoze_cost(grid_pos)
	
	match tile_type:
		GridManager.TileType.TREE:
			if cost < 0:
				return "Clear Tree\nReward: $%d" % abs(cost)
			else:
				return "Clear Tree\nCost: $%d" % cost
		GridManager.TileType.BUILDING:
			var building: Node = grid_manager.get_building_at(grid_pos)
			var name: String = building.building_name if building and "building_name" in building else "Building"
			if cost < 0:
				return "Demolish %s\nRefund: $%d" % [name, abs(cost)]
			return "Demolish %s" % name
		GridManager.TileType.ROAD:
			return "Remove Road"
		GridManager.TileType.BRIDGE:
			return "Remove Bridge"
		_:
			return "Nothing to bulldoze"

