extends Node
class_name BuildingPlacer

## BuildingPlacer - Handles building placement and validation
## Manages preview, validation, and instantiation of buildings

# Manager references
var grid_manager: GridManager
var resource_manager: ResourceManager

# Building container reference
var buildings_container: Node2D

# Preview state
var preview_node: Node2D
var preview_container: Node2D
var preview_nodes: Array[Node2D] = []
var preview_building_type: String = ""
var preview_valid: bool = false

# Building definitions (type -> factory function)
var building_registry: Dictionary = {}

# Signals
signal building_placed(building: Building, position: Vector2i)
signal placement_failed(reason: String)
signal preview_updated(position: Vector2i, valid: bool)

func _ready() -> void:
	_register_buildings()
	print("BuildingPlacer: Ready with %d building types" % building_registry.size())

## Register all available buildings
func _register_buildings() -> void:
	# Residential buildings
	building_registry["small_house"] = {
		"name": "Small House",
		"cost": 50,
		"size": Vector2i(1, 1),
		"factory": ResidentialBuilding.create_small_house
	}
	building_registry["large_house"] = {
		"name": "Large House",
		"cost": 150,
		"size": Vector2i(2, 2),
		"factory": ResidentialBuilding.create_large_house
	}
	building_registry["apartment"] = {
		"name": "Apartment Block",
		"cost": 200,
		"size": Vector2i(2, 2),
		"factory": ResidentialBuilding.create_apartment
	}
	
	# Service buildings
	building_registry["park"] = {
		"name": "Park",
		"cost": 100,
		"size": Vector2i(2, 2),
		"factory": ServiceBuilding.create_park
	}
	building_registry["playground"] = {
		"name": "Playground",
		"cost": 50,
		"size": Vector2i(1, 1),
		"factory": ServiceBuilding.create_playground
	}
	building_registry["school"] = {
		"name": "School",
		"cost": 300,
		"size": Vector2i(2, 2),
		"factory": ServiceBuilding.create_school
	}
	building_registry["hospital"] = {
		"name": "Hospital",
		"cost": 500,
		"size": Vector2i(3, 3),
		"factory": ServiceBuilding.create_hospital
	}
	building_registry["swimming_pool"] = {
		"name": "Swimming Hall",
		"cost": 250,
		"size": Vector2i(2, 2),
		"factory": ServiceBuilding.create_swimming_pool
	}
	building_registry["sports_field"] = {
		"name": "Sports Field",
		"cost": 200,
		"size": Vector2i(3, 2),
		"factory": ServiceBuilding.create_sports_field
	}
	building_registry["town_hall"] = {
		"name": "Town Hall",
		"cost": 0,
		"size": Vector2i(3, 3),
		"factory": ServiceBuilding.create_town_hall
	}
	
	# Industrial buildings
	building_registry["paper_mill"] = {
		"name": "Paper Mill",
		"cost": 500,
		"size": Vector2i(3, 3),
		"factory": IndustryBuilding.create_paper_mill
	}
	building_registry["factory"] = {
		"name": "Factory",
		"cost": 300,
		"size": Vector2i(2, 2),
		"factory": IndustryBuilding.create_factory
	}
	building_registry["warehouse"] = {
		"name": "Warehouse",
		"cost": 150,
		"size": Vector2i(2, 2),
		"factory": IndustryBuilding.create_warehouse
	}
	building_registry["harbor"] = {
		"name": "Harbor",
		"cost": 400,
		"size": Vector2i(3, 2),
		"factory": IndustryBuilding.create_harbor
	}

## Set manager references
func set_managers(gm: GridManager, rm: ResourceManager) -> void:
	grid_manager = gm
	resource_manager = rm

## Set buildings container
func set_buildings_container(container: Node2D) -> void:
	buildings_container = container

## Set preview container for ghost visuals
func set_preview_container(container: Node2D) -> void:
	preview_container = container

## Place a building of given type at position
func place_building(building_type: String, grid_pos: Vector2i) -> bool:
	if not building_registry.has(building_type):
		placement_failed.emit("Unknown building type: %s" % building_type)
		return false
	
	var building_info: Dictionary = building_registry[building_type]
	var size: Vector2i = building_info["size"]
	var cost: int = building_info["cost"]
	
	# Validate placement
	if not _validate_placement(grid_pos, size):
		placement_failed.emit("Invalid placement location")
		return false
	
	# Check affordability
	if not resource_manager.can_afford(cost):
		placement_failed.emit("Cannot afford building ($%d required)" % cost)
		return false
	
	# Create the building
	var factory: Callable = building_info["factory"]
	var building: Building = factory.call()
	
	if not building:
		placement_failed.emit("Failed to create building")
		return false
	
	# Add to scene
	if buildings_container:
		buildings_container.add_child(building)
	else:
		add_child(building)
	
	# Place the building (this deducts cost)
	if building.place(grid_manager, resource_manager, grid_pos):
		building_placed.emit(building, grid_pos)
		hide_preview()
		return true
	else:
		building.queue_free()
		placement_failed.emit("Building placement failed")
		return false

## Validate if building can be placed at position
func _validate_placement(grid_pos: Vector2i, size: Vector2i) -> bool:
	if not grid_manager:
		return false
	
	# Check all tiles the building would occupy
	for x in range(size.x):
		for y in range(size.y):
			var check_pos: Vector2i = grid_pos + Vector2i(x, y)
			
			if not grid_manager.is_valid_position(check_pos):
				return false
			
			if not grid_manager.can_build_at(check_pos):
				return false
			
			if grid_manager.has_building(check_pos):
				return false
	
	# Check if adjacent to road (for most buildings)
	if not _is_adjacent_to_road(grid_pos, size):
		# Allow placement but maybe warn?
		pass
	
	return true

## Check if any tile of the building footprint is adjacent to a road
func _is_adjacent_to_road(grid_pos: Vector2i, size: Vector2i) -> bool:
	for x in range(size.x):
		for y in range(size.y):
			var check_pos: Vector2i = grid_pos + Vector2i(x, y)
			if grid_manager.is_adjacent_to_road(check_pos):
				return true
	return false

## Show preview for building type at position
func show_preview(building_type: String, grid_pos: Vector2i) -> void:
	_clear_preview_nodes()
	
	if building_type == "" or not grid_manager or not building_registry.has(building_type):
		hide_preview()
		return
	
	preview_building_type = building_type
	var building_info: Dictionary = building_registry[building_type]
	var size: Vector2i = building_info["size"]
	
	preview_valid = _validate_placement(grid_pos, size)
	preview_updated.emit(grid_pos, preview_valid)
	
	if not preview_container:
		return
	
	for x in range(size.x):
		for y in range(size.y):
			var tile_pos: Vector2i = grid_pos + Vector2i(x, y)
			var tile_valid: bool = _can_place_tile(tile_pos)
			_add_preview_tile(tile_pos, tile_valid and preview_valid)

## Hide preview
func hide_preview() -> void:
	preview_building_type = ""
	preview_valid = false
	_clear_preview_nodes()

## Get building cost
func get_building_cost(building_type: String) -> int:
	if building_registry.has(building_type):
		return building_registry[building_type]["cost"]
	return 0

## Get building info
func get_building_info(building_type: String) -> Dictionary:
	return building_registry.get(building_type, {})

## Get all registered building types
func get_all_building_types() -> Array:
	return building_registry.keys()

## Get buildings by category
func get_buildings_by_category(category: String) -> Array:
	var result: Array = []
	
	match category:
		"residential":
			result = ["small_house", "large_house", "apartment"]
		"service":
			result = ["park", "playground", "school", "hospital", "swimming_pool", "sports_field", "town_hall"]
		"industry":
			result = ["paper_mill", "factory", "warehouse", "harbor"]
	
	return result

## Get tooltip for building type
func get_building_tooltip(building_type: String) -> String:
	if not building_registry.has(building_type):
		return ""
	
	var info: Dictionary = building_registry[building_type]
	var tooltip: String = "%s\nCost: $%d\nSize: %dx%d" % [
		info["name"],
		info["cost"],
		info["size"].x,
		info["size"].y
	]
	
	# Add special notes
	if building_type == "paper_mill":
		tooltip += "\n[SPECIAL] Tax +50%, Tree clearing profitable"
	elif building_type in ["small_house", "large_house", "apartment"]:
		tooltip += "\nResidents: 5"  # The quirk!
	
	return tooltip

## Internal helpers -------------------------------------------------------

func _can_place_tile(grid_pos: Vector2i) -> bool:
	if not grid_manager:
		return false
	if not grid_manager.is_valid_position(grid_pos):
		return false
	if grid_manager.has_building(grid_pos):
		return false
	return grid_manager.can_build_at(grid_pos)

func _add_preview_tile(grid_pos: Vector2i, valid: bool) -> void:
	if not preview_container or not grid_manager:
		return
	
	var screen_pos: Vector2 = grid_manager.grid_to_screen(grid_pos)
	var half_w: float = GridManager.TILE_WIDTH * 0.5
	var half_h: float = GridManager.TILE_HEIGHT * 0.5
	
	var tile_poly: Polygon2D = Polygon2D.new()
	tile_poly.position = screen_pos
	tile_poly.polygon = PackedVector2Array([
		Vector2(0, -half_h),
		Vector2(half_w, 0),
		Vector2(0, half_h),
		Vector2(-half_w, 0)
	])
	tile_poly.color = Color(0.3, 0.85, 0.45, 0.45) if valid else Color(0.95, 0.35, 0.35, 0.55)
	tile_poly.z_index = 1200  # Above world visuals
	
	preview_container.add_child(tile_poly)
	preview_nodes.append(tile_poly)

func _clear_preview_nodes() -> void:
	for node in preview_nodes:
		if is_instance_valid(node):
			node.queue_free()
	preview_nodes.clear()

