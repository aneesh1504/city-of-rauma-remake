extends Node
class_name ToolManager

## ToolManager - Handles tool selection and activation
## Routes input to the appropriate tool based on current selection

# Available tools
enum ToolType {
	NONE,
	SELECT,       # Default selection/info tool
	BULLDOZER,    # Clear trees and demolish buildings
	ROAD,         # Place roads (auto-bridge on water)
	ZONE_RESIDENTIAL,  # Zone for residential
	BUILDING      # Place specific buildings
}

# Current state
var current_tool: ToolType = ToolType.SELECT
var selected_building_type: String = ""  # For BUILDING tool

# Manager references
var grid_manager: GridManager
var resource_manager: ResourceManager
var game_manager: GameManager

# Tool instances
var bulldozer_tool: Node
var road_tool: Node
var building_placer: Node

# Visual feedback
var preview_node: Node2D
var is_previewing: bool = false

# Signals
signal tool_changed(new_tool: ToolType)
signal action_performed(tool: ToolType, position: Vector2i, success: bool)

func _ready() -> void:
	print("ToolManager: Initialized")

## Set manager references
func set_managers(gm: GridManager, rm: ResourceManager, game_m: GameManager) -> void:
	grid_manager = gm
	resource_manager = rm
	game_manager = game_m

## Set tool references
func set_bulldozer_tool(tool: Node) -> void:
	bulldozer_tool = tool

func set_road_tool(tool: Node) -> void:
	road_tool = tool

func set_building_placer(placer: Node) -> void:
	building_placer = placer

## Change current tool
func set_tool(tool: ToolType) -> void:
	if tool != current_tool:
		var old_tool: ToolType = current_tool
		current_tool = tool
		_on_tool_changed(old_tool, tool)
		tool_changed.emit(tool)
		print("ToolManager: Switched to %s" % ToolType.keys()[tool])

## Get current tool
func get_current_tool() -> ToolType:
	return current_tool

## Handle click at grid position
func handle_click(grid_pos: Vector2i, button: int) -> void:
	if not grid_manager or not grid_manager.is_valid_position(grid_pos):
		return
	
	# Left click = primary action
	if button == MOUSE_BUTTON_LEFT:
		_perform_primary_action(grid_pos)
	# Right click = cancel/secondary action
	elif button == MOUSE_BUTTON_RIGHT:
		_perform_secondary_action(grid_pos)

## Handle drag (for roads and zones)
func handle_drag(grid_pos: Vector2i) -> void:
	if not grid_manager or not grid_manager.is_valid_position(grid_pos):
		return
	
	match current_tool:
		ToolType.ROAD:
			if road_tool:
				road_tool.add_to_path(grid_pos)
		ToolType.ZONE_RESIDENTIAL:
			# Expand zone selection
			pass

## Handle drag end
func handle_drag_end(grid_pos: Vector2i) -> void:
	match current_tool:
		ToolType.ROAD:
			if road_tool:
				road_tool.finish_path()

## Primary action based on current tool
func _perform_primary_action(grid_pos: Vector2i) -> void:
	var success: bool = false
	
	match current_tool:
		ToolType.SELECT:
			success = _action_select(grid_pos)
		ToolType.BULLDOZER:
			success = _action_bulldoze(grid_pos)
		ToolType.ROAD:
			success = _action_place_road(grid_pos)
		ToolType.ZONE_RESIDENTIAL:
			success = _action_zone_residential(grid_pos)
		ToolType.BUILDING:
			success = _action_place_building(grid_pos)
	
	action_performed.emit(current_tool, grid_pos, success)

## Secondary action (usually cancel)
func _perform_secondary_action(grid_pos: Vector2i) -> void:
	match current_tool:
		ToolType.ROAD:
			if road_tool:
				road_tool.cancel_path()
		ToolType.BUILDING:
			# Deselect building
			selected_building_type = ""
		_:
			# Default: switch to select tool
			set_tool(ToolType.SELECT)

## Select/info action
func _action_select(grid_pos: Vector2i) -> bool:
	var building: Node = grid_manager.get_building_at(grid_pos)
	if building:
		print("Selected: %s at (%d, %d)" % [building.building_name if building.has_method("get") else "Building", grid_pos.x, grid_pos.y])
		return true
	
	var tile_type: GridManager.TileType = grid_manager.get_tile(grid_pos)
	print("Tile at (%d, %d): %s" % [grid_pos.x, grid_pos.y, GridManager.TileType.keys()[tile_type]])
	return true

## Bulldozer action
func _action_bulldoze(grid_pos: Vector2i) -> bool:
	if bulldozer_tool:
		return bulldozer_tool.bulldoze_at(grid_pos)
	
	# Fallback if no tool instance
	return _fallback_bulldoze(grid_pos)

## Fallback bulldoze logic
func _fallback_bulldoze(grid_pos: Vector2i) -> bool:
	var tile_type: GridManager.TileType = grid_manager.get_tile(grid_pos)
	
	# Can only bulldoze trees or buildings
	if tile_type == GridManager.TileType.TREE:
		# Check Paper Mill economy
		if resource_manager:
			if resource_manager.process_tree_bulldoze():
				grid_manager.set_tile(grid_pos, GridManager.TileType.LAND)
				print("Bulldozed tree at (%d, %d)" % [grid_pos.x, grid_pos.y])
				return true
			else:
				print("Cannot afford to bulldoze tree!")
				return false
	elif tile_type == GridManager.TileType.BUILDING:
		var building: Node = grid_manager.get_building_at(grid_pos)
		if building and building.has_method("destroy"):
			building.destroy()
			return true
	
	return false

## Road placement action
func _action_place_road(grid_pos: Vector2i) -> bool:
	if road_tool:
		return road_tool.place_road_at(grid_pos)
	return false

## Residential zoning action
func _action_zone_residential(grid_pos: Vector2i) -> bool:
	var tile_type: GridManager.TileType = grid_manager.get_tile(grid_pos)
	
	# Can only zone empty land
	if tile_type == GridManager.TileType.LAND:
		grid_manager.set_tile(grid_pos, GridManager.TileType.RESIDENTIAL_ZONE)
		return true
	
	return false

## Building placement action
func _action_place_building(grid_pos: Vector2i) -> bool:
	if building_placer and selected_building_type != "":
		return building_placer.place_building(selected_building_type, grid_pos)
	return false

## Called when tool changes
func _on_tool_changed(_old_tool: ToolType, _new_tool: ToolType) -> void:
	# Cancel any in-progress actions from old tool
	pass

## Update preview at position (for visual feedback)
func update_preview(grid_pos: Vector2i) -> void:
	if not grid_manager.is_valid_position(grid_pos):
		hide_preview()
		return
	
	match current_tool:
		ToolType.BULLDOZER:
			_show_bulldozer_preview(grid_pos)
		ToolType.ROAD:
			if road_tool:
				road_tool.update_preview(grid_pos)
		ToolType.BUILDING:
			_show_building_preview(grid_pos)
		_:
			hide_preview()

func _show_bulldozer_preview(grid_pos: Vector2i) -> void:
	var tile_type: GridManager.TileType = grid_manager.get_tile(grid_pos)
	var can_bulldoze: bool = tile_type in [GridManager.TileType.TREE, GridManager.TileType.BUILDING]
	# Visual feedback would be shown here
	is_previewing = can_bulldoze

func _show_building_preview(grid_pos: Vector2i) -> void:
	if building_placer:
		building_placer.show_preview(selected_building_type, grid_pos)

func hide_preview() -> void:
	is_previewing = false
	if building_placer:
		building_placer.hide_preview()

## Get tool name for UI
func get_tool_name(tool: ToolType) -> String:
	match tool:
		ToolType.NONE:
			return "None"
		ToolType.SELECT:
			return "Select"
		ToolType.BULLDOZER:
			return "Bulldozer"
		ToolType.ROAD:
			return "Road"
		ToolType.ZONE_RESIDENTIAL:
			return "Residential Zone"
		ToolType.BUILDING:
			return "Building"
	return "Unknown"

## Get cost preview for current action at position
func get_action_cost(grid_pos: Vector2i) -> int:
	match current_tool:
		ToolType.BULLDOZER:
			var tile: GridManager.TileType = grid_manager.get_tile(grid_pos)
			if tile == GridManager.TileType.TREE:
				return resource_manager.get_tree_bulldoze_cost()
		ToolType.ROAD:
			if road_tool:
				return road_tool.get_road_cost()
		ToolType.BUILDING:
			if building_placer:
				return building_placer.get_building_cost(selected_building_type)
	return 0

