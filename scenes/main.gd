extends Node2D

## Main Scene Controller
## Connects all managers and handles high-level game flow

# Node references
@onready var grid_manager: GridManager = $GridManager
@onready var camera: CameraController = $Camera2D
@onready var terrain_container: Node2D = $World/Terrain
@onready var buildings_container: Node2D = $World/Buildings
@onready var hover_highlight: Sprite2D = $HoverHighlight
var preview_layer: Node2D

# Managers (created at runtime)
var game_manager: GameManager
var resource_manager: ResourceManager
var tool_manager: ToolManager
var input_handler: InputHandler
var ui_manager: UIManager
var happiness_manager: HappinessManager

# Tools
var bulldozer_tool: BulldozerTool
var road_tool: RoadTool
var building_placer: BuildingPlacer

# Current hovered grid position
var hovered_grid_pos: Vector2i = Vector2i(-1, -1)

func _ready() -> void:
	print("Project Rauma - Initializing...")
	
	# Initialize managers
	_setup_managers()
	
	# Connect camera to grid manager
	camera.set_grid_manager(grid_manager)
	
	# Generate initial terrain
	grid_manager.generate_terrain(0.4, 8)  # 40% trees, 8 water bodies
	
	# Create visual representation of the grid
	_create_terrain_visuals()
	
	# Connect signals
	_connect_signals()
	
	print("Project Rauma - Ready!")
	print("Controls: WASD/Arrows = Camera, 1-5 = Tools, Left Click = Action, Right Click = Cancel")

func _setup_managers() -> void:
	# Create GameManager
	game_manager = GameManager.new()
	game_manager.name = "GameManager"
	add_child(game_manager)
	
	# Create ResourceManager
	resource_manager = ResourceManager.new()
	resource_manager.name = "ResourceManager"
	add_child(resource_manager)
	
	# Create ToolManager
	tool_manager = ToolManager.new()
	tool_manager.name = "ToolManager"
	add_child(tool_manager)
	
	# Create InputHandler
	input_handler = InputHandler.new()
	input_handler.name = "InputHandler"
	add_child(input_handler)
	
	# Create BulldozerTool
	bulldozer_tool = BulldozerTool.new()
	bulldozer_tool.name = "BulldozerTool"
	add_child(bulldozer_tool)
	
	# Create RoadTool
	road_tool = RoadTool.new()
	road_tool.name = "RoadTool"
	add_child(road_tool)
	
	# Create BuildingPlacer
	building_placer = BuildingPlacer.new()
	building_placer.name = "BuildingPlacer"
	add_child(building_placer)
	
	# Shared preview overlay above world
	_ensure_preview_layer()
	
	# Wire up manager references
	game_manager.set_resource_manager(resource_manager)
	game_manager.set_grid_manager(grid_manager)
	
	tool_manager.set_managers(grid_manager, resource_manager, game_manager)
	tool_manager.set_bulldozer_tool(bulldozer_tool)
	tool_manager.set_road_tool(road_tool)
	tool_manager.set_building_placer(building_placer)
	
	bulldozer_tool.set_managers(grid_manager, resource_manager)
	
	road_tool.set_managers(grid_manager, resource_manager)
	road_tool.set_preview_container(preview_layer)
	
	building_placer.set_managers(grid_manager, resource_manager)
	building_placer.set_buildings_container(buildings_container)
	building_placer.set_preview_container(preview_layer)
	
	input_handler.set_managers(grid_manager, tool_manager)
	input_handler.set_camera(camera)
	
	# Create HappinessManager
	happiness_manager = HappinessManager.new()
	happiness_manager.name = "HappinessManager"
	add_child(happiness_manager)
	happiness_manager.set_managers(grid_manager, resource_manager)
	
	# Create UIManager
	ui_manager = UIManager.new()
	ui_manager.name = "UIManager"
	add_child(ui_manager)
	ui_manager.set_managers(resource_manager, tool_manager, game_manager, building_placer)
	
	print("Managers initialized")

func _connect_signals() -> void:
	# Grid signals
	grid_manager.tile_changed.connect(_on_tile_changed)
	
	# Resource signals
	resource_manager.money_changed.connect(_on_money_changed)
	resource_manager.population_changed.connect(_on_population_changed)
	resource_manager.happiness_changed.connect(_on_happiness_changed)
	resource_manager.paper_mill_status_changed.connect(_on_paper_mill_changed)
	
	# Game manager signals
	game_manager.day_tick.connect(_on_day_tick)
	game_manager.day_changed.connect(_on_day_changed)
	
	# Input signals
	input_handler.grid_position_changed.connect(_on_hover_position_changed)
	
	# Tool signals
	tool_manager.tool_changed.connect(_on_tool_changed)

func _process(_delta: float) -> void:
	_update_hover_highlight()

func _update_hover_highlight() -> void:
	if not input_handler:
		return
	
	# Building previews draw their own ghost overlay
	if tool_manager and tool_manager.get_current_tool() == ToolManager.ToolType.BUILDING:
		hover_highlight.visible = false
		return
	
	var mouse_grid: Vector2i = input_handler.get_mouse_grid_position()
	
	if mouse_grid != hovered_grid_pos:
		hovered_grid_pos = mouse_grid
		
		if grid_manager.is_valid_position(mouse_grid):
			hover_highlight.visible = true
			hover_highlight.position = grid_manager.grid_to_screen(mouse_grid)
			
			# Color based on tool and validity
			_update_highlight_color(mouse_grid)
		else:
			hover_highlight.visible = false

func _update_highlight_color(grid_pos: Vector2i) -> void:
	if not tool_manager:
		return
	
	var current_tool: ToolManager.ToolType = tool_manager.get_current_tool()
	var tile_type: GridManager.TileType = grid_manager.get_tile(grid_pos)
	
	match current_tool:
		ToolManager.ToolType.BULLDOZER:
			if tile_type in [GridManager.TileType.TREE, GridManager.TileType.BUILDING]:
				hover_highlight.modulate = Color(1, 0.3, 0.3, 0.6)  # Red = can bulldoze
			else:
				hover_highlight.modulate = Color(0.5, 0.5, 0.5, 0.3)  # Grey = nothing
		ToolManager.ToolType.ROAD:
			if tile_type in [GridManager.TileType.LAND, GridManager.TileType.WATER]:
				hover_highlight.modulate = Color(0.3, 0.3, 1, 0.6)  # Blue = can build
			else:
				hover_highlight.modulate = Color(1, 0.3, 0.3, 0.3)  # Red = blocked
		ToolManager.ToolType.ZONE_RESIDENTIAL:
			if tile_type == GridManager.TileType.LAND:
				hover_highlight.modulate = Color(0.3, 1, 0.3, 0.6)  # Green = can zone
			else:
				hover_highlight.modulate = Color(1, 0.3, 0.3, 0.3)  # Red = blocked
		_:
			hover_highlight.modulate = Color(1, 1, 1, 0.4)  # White = neutral

func _create_terrain_visuals() -> void:
	# Clear existing terrain
	for child in terrain_container.get_children():
		child.queue_free()
	
	# Create visual nodes for each tile
	for x in range(GridManager.GRID_WIDTH):
		for y in range(GridManager.GRID_HEIGHT):
			var grid_pos: Vector2i = Vector2i(x, y)
			var tile_type: GridManager.TileType = grid_manager.get_tile(grid_pos)
			_create_tile_visual(grid_pos, tile_type)

func _create_tile_visual(grid_pos: Vector2i, tile_type: GridManager.TileType) -> void:
	var screen_pos: Vector2 = grid_manager.grid_to_screen(grid_pos)
	
	# Try to load a texture first
	var texture_path: String = _get_tile_texture_path(tile_type)
	
	if texture_path != "" and ResourceLoader.exists(texture_path):
		# Create sprite with texture
		var tile_sprite: Sprite2D = Sprite2D.new()
		tile_sprite.name = "Tile_%d_%d" % [grid_pos.x, grid_pos.y]
		tile_sprite.position = screen_pos
		
		var texture: Texture2D = load(texture_path)
		tile_sprite.texture = texture
		
		# Scale to fit tile size
		var scale_factor: float = GridManager.TILE_WIDTH / texture.get_width()
		tile_sprite.scale = Vector2(scale_factor, scale_factor)
		
		# Z-order based on position
		tile_sprite.z_index = grid_pos.x + grid_pos.y
		
		terrain_container.add_child(tile_sprite)
		
		# Add tree sprite on top if it's a tree tile
		if tile_type == GridManager.TileType.TREE:
			_add_tree_sprite(grid_pos, screen_pos)
		
		# Add road markings
		if tile_type == GridManager.TileType.ROAD:
			_add_road_markings(grid_pos, screen_pos)
	else:
		# Fallback to colored polygon if no texture found
		_create_colored_tile_visual(grid_pos, screen_pos, tile_type)

## Get texture path for a tile type
func _get_tile_texture_path(tile_type: GridManager.TileType) -> String:
	match tile_type:
		GridManager.TileType.LAND:
			# Try multiple possible paths
			var land_paths: Array[String] = [
				"res://assets/sprites/terrain/land/grass_01.png",
				"res://assets/sprites/terrain/land/land.png",
				"res://assets/sprites/terrain/land/grass.png"
			]
			for path in land_paths:
				if ResourceLoader.exists(path):
					return path
		GridManager.TileType.WATER:
			var water_paths: Array[String] = [
				"res://assets/sprites/terrain/water/water_01.png",
				"res://assets/sprites/terrain/water/water.png"
			]
			for path in water_paths:
				if ResourceLoader.exists(path):
					return path
		GridManager.TileType.ROAD:
			var road_paths: Array[String] = [
				"res://assets/sprites/buildings/roads/road.png",
				"res://assets/sprites/terrain/road.png"
			]
			for path in road_paths:
				if ResourceLoader.exists(path):
					return path
		GridManager.TileType.BRIDGE:
			var bridge_paths: Array[String] = [
				"res://assets/sprites/buildings/roads/bridge.png",
				"res://assets/sprites/terrain/bridge.png"
			]
			for path in bridge_paths:
				if ResourceLoader.exists(path):
					return path
	
	return ""

## Create colored polygon tile (fallback when no texture available)
func _create_colored_tile_visual(grid_pos: Vector2i, screen_pos: Vector2, tile_type: GridManager.TileType) -> void:
	var tile_visual: Polygon2D = Polygon2D.new()
	tile_visual.name = "Tile_%d_%d" % [grid_pos.x, grid_pos.y]
	tile_visual.position = screen_pos
	
	# Isometric diamond shape
	var half_w: float = GridManager.TILE_WIDTH * 0.5
	var half_h: float = GridManager.TILE_HEIGHT * 0.5
	tile_visual.polygon = PackedVector2Array([
		Vector2(0, -half_h),      # Top
		Vector2(half_w, 0),       # Right
		Vector2(0, half_h),       # Bottom
		Vector2(-half_w, 0)       # Left
	])
	
	# Set color based on tile type
	match tile_type:
		GridManager.TileType.LAND:
			tile_visual.color = Color(0.4, 0.6, 0.2)  # Green grass
		GridManager.TileType.WATER:
			tile_visual.color = Color(0.2, 0.4, 0.8)  # Blue water
		GridManager.TileType.TREE:
			tile_visual.color = Color(0.2, 0.4, 0.15)  # Dark green forest
		GridManager.TileType.ROAD:
			tile_visual.color = Color(0.4, 0.4, 0.4)  # Grey road
		GridManager.TileType.BRIDGE:
			tile_visual.color = Color(0.6, 0.4, 0.2)  # Brown bridge
		GridManager.TileType.RESIDENTIAL_ZONE:
			tile_visual.color = Color(0.5, 0.7, 0.3)  # Light green zone
		_:
			tile_visual.color = Color(0.5, 0.5, 0.5)  # Default grey
	
	# Add slight variation for visual interest
	var variation: float = randf_range(-0.05, 0.05)
	tile_visual.color = Color(
		clamp(tile_visual.color.r + variation, 0, 1),
		clamp(tile_visual.color.g + variation, 0, 1),
		clamp(tile_visual.color.b + variation, 0, 1)
	)
	
	# Z-order based on position (back tiles behind front tiles)
	tile_visual.z_index = grid_pos.x + grid_pos.y
	
	terrain_container.add_child(tile_visual)
	
	# Add tree sprite on top if it's a tree tile
	if tile_type == GridManager.TileType.TREE:
		_add_tree_sprite(grid_pos, screen_pos)
	
	# Add road markings
	if tile_type == GridManager.TileType.ROAD:
		_add_road_markings(grid_pos, screen_pos)
	
	# Add bridge railings
	if tile_type == GridManager.TileType.BRIDGE:
		_add_bridge_visuals(grid_pos, screen_pos)

func _add_tree_sprite(grid_pos: Vector2i, screen_pos: Vector2) -> void:
	# Simple tree representation using a polygon
	var tree: Polygon2D = Polygon2D.new()
	tree.name = "Tree_%d_%d" % [grid_pos.x, grid_pos.y]
	tree.position = screen_pos + Vector2(0, -8)  # Offset up
	
	# Simple triangle tree shape
	tree.polygon = PackedVector2Array([
		Vector2(0, -20),    # Top
		Vector2(8, 0),      # Bottom right
		Vector2(-8, 0)      # Bottom left
	])
	tree.color = Color(0.1, 0.35, 0.1)  # Dark forest green
	tree.z_index = grid_pos.x + grid_pos.y + 1  # Above tile
	
	terrain_container.add_child(tree)

func _add_road_markings(grid_pos: Vector2i, screen_pos: Vector2) -> void:
	# Add dashed line on road
	var marking: Polygon2D = Polygon2D.new()
	marking.name = "RoadMark_%d_%d" % [grid_pos.x, grid_pos.y]
	marking.position = screen_pos
	
	# Small dash
	marking.polygon = PackedVector2Array([
		Vector2(-4, -2),
		Vector2(4, -2),
		Vector2(4, 2),
		Vector2(-4, 2)
	])
	marking.color = Color(0.9, 0.9, 0.9, 0.5)  # White dashes
	marking.z_index = grid_pos.x + grid_pos.y + 1
	
	terrain_container.add_child(marking)

func _add_bridge_visuals(grid_pos: Vector2i, screen_pos: Vector2) -> void:
	# Add wooden plank texture feel
	var plank: Polygon2D = Polygon2D.new()
	plank.name = "Bridge_%d_%d" % [grid_pos.x, grid_pos.y]
	plank.position = screen_pos
	
	# Railing lines
	var half_w: float = GridManager.TILE_WIDTH * 0.4
	plank.polygon = PackedVector2Array([
		Vector2(-half_w, -4),
		Vector2(half_w, -4),
		Vector2(half_w, -2),
		Vector2(-half_w, -2)
	])
	plank.color = Color(0.4, 0.25, 0.1)  # Dark wood
	plank.z_index = grid_pos.x + grid_pos.y + 1
	
	terrain_container.add_child(plank)

func _on_tile_changed(grid_pos: Vector2i, _old_type: GridManager.TileType, new_type: GridManager.TileType) -> void:
	# Update visual representation when tile changes
	var tile_name: String = "Tile_%d_%d" % [grid_pos.x, grid_pos.y]
	var tree_name: String = "Tree_%d_%d" % [grid_pos.x, grid_pos.y]
	var road_name: String = "RoadMark_%d_%d" % [grid_pos.x, grid_pos.y]
	var bridge_name: String = "Bridge_%d_%d" % [grid_pos.x, grid_pos.y]
	
	# Remove old visuals
	for name in [tile_name, tree_name, road_name, bridge_name]:
		var old_node: Node = terrain_container.get_node_or_null(name)
		if old_node:
			old_node.queue_free()
	
	# Create new visual (deferred to ensure old nodes are freed)
	call_deferred("_create_tile_visual", grid_pos, new_type)

# Signal handlers
func _on_money_changed(new_amount: int, change: int) -> void:
	print("Money: $%d (%s$%d)" % [new_amount, "+" if change >= 0 else "", change])

func _on_population_changed(new_amount: int, change: int) -> void:
	print("Population: %d (%s%d)" % [new_amount, "+" if change >= 0 else "", change])

func _on_happiness_changed(new_amount: float) -> void:
	print("Happiness: %.0f%%" % new_amount)

func _on_paper_mill_changed(has_mill: bool) -> void:
	if has_mill:
		print("*** PAPER MILL ACTIVE - Tax 1.5x, Tree clearing profitable! ***")
	else:
		print("Paper Mill inactive")

func _on_day_tick() -> void:
	# Process daily updates
	resource_manager.process_daily_tick()
	
	# Update happiness
	if happiness_manager:
		happiness_manager.process_daily_tick()

func _on_day_changed(new_day: int) -> void:
	print("=== Day %d ===" % new_day)

func _on_hover_position_changed(new_pos: Vector2i) -> void:
	# Could update UI tooltip here
	pass

func _on_tool_changed(new_tool: ToolManager.ToolType) -> void:
	print("Tool: %s" % tool_manager.get_tool_name(new_tool))

## Get the buildings container for placing building visuals
func get_buildings_container() -> Node2D:
	return buildings_container

## Get the terrain container
func get_terrain_container() -> Node2D:
	return terrain_container

## Ensure preview overlay layer exists (used by road and building ghosts)
func _ensure_preview_layer() -> void:
	if preview_layer and is_instance_valid(preview_layer):
		return
	
	preview_layer = Node2D.new()
	preview_layer.name = "PreviewLayer"
	preview_layer.z_index = 900
	$World.add_child(preview_layer)
