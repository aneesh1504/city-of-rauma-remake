extends Node2D
class_name Building

## Building - Base class for all buildings in Project Rauma
## Defines common properties and methods for all building types

# Building data
@export var building_name: String = "Building"
@export var building_cost: int = 100
@export var building_size: Vector2i = Vector2i(1, 1)  # Grid size (width, height)
@export var building_description: String = ""

# Grid position (set when placed)
var grid_position: Vector2i = Vector2i(-1, -1)
var is_placed: bool = false

# Reference to managers
var grid_manager: GridManager
var resource_manager: ResourceManager

# Visual components
var sprite: Sprite2D
var selection_highlight: Node2D

# Signals
signal building_selected(building: Building)
signal building_destroyed(building: Building)

func _ready() -> void:
	_setup_visuals()

## Override in subclasses to setup specific visuals
func _setup_visuals() -> void:
	# Try to load a texture first
	var texture_path: String = _get_texture_path()
	
	if texture_path != "" and ResourceLoader.exists(texture_path):
		# Create sprite with texture
		if not sprite:
			sprite = Sprite2D.new()
			sprite.name = "Sprite"
			add_child(sprite)
		
		var texture: Texture2D = load(texture_path)
		sprite.texture = texture
		
		# Scale sprite to fit building size (adjust as needed)
		var scale_factor: float = (building_size.x * GridManager.TILE_WIDTH * 0.5) / texture.get_width()
		sprite.scale = Vector2(scale_factor, scale_factor)
		
		# Center the sprite
		sprite.position = Vector2.ZERO
	else:
		# Fallback to placeholder visual if no texture found
		_create_placeholder_visual()

## Get the texture path for this building - override in subclasses
func _get_texture_path() -> String:
	# Default implementation - subclasses should override
	# Format: "res://assets/sprites/buildings/[type]/[name].png"
	return ""

## Create a placeholder visual when no texture is available
func _create_placeholder_visual() -> void:
	var placeholder: Polygon2D = Polygon2D.new()
	placeholder.name = "Placeholder"
	
	# Size based on building dimensions
	var width: float = building_size.x * GridManager.TILE_WIDTH * 0.5
	var height: float = building_size.y * GridManager.TILE_HEIGHT * 0.5
	
	# Isometric shape
	placeholder.polygon = PackedVector2Array([
		Vector2(0, -height),
		Vector2(width, 0),
		Vector2(0, height),
		Vector2(-width, 0)
	])
	placeholder.color = Color(0.6, 0.6, 0.6, 0.8)
	add_child(placeholder)

## Place the building at a grid position
func place(gm: GridManager, rm: ResourceManager, pos: Vector2i) -> bool:
	grid_manager = gm
	resource_manager = rm
	grid_position = pos
	
	# Check if placement is valid
	if not _can_place_at(pos):
		return false
	
	# Deduct cost
	if not resource_manager.spend_money(building_cost):
		return false
	
	# Update grid
	_occupy_grid_tiles(pos)
	
	# Set visual position
	position = grid_manager.grid_to_screen(pos)
	
	# Update z-order
	z_index = pos.x + pos.y + 10
	
	is_placed = true
	_on_placed()
	
	return true

## Check if building can be placed at position
func _can_place_at(pos: Vector2i) -> bool:
	if not grid_manager:
		return false
	
	# Check all tiles the building would occupy
	for x in range(building_size.x):
		for y in range(building_size.y):
			var check_pos: Vector2i = pos + Vector2i(x, y)
			if not grid_manager.can_build_at(check_pos):
				return false
			if grid_manager.has_building(check_pos):
				return false
	
	return true

## Mark grid tiles as occupied
func _occupy_grid_tiles(pos: Vector2i) -> void:
	for x in range(building_size.x):
		for y in range(building_size.y):
			var tile_pos: Vector2i = pos + Vector2i(x, y)
			grid_manager.set_tile(tile_pos, GridManager.TileType.BUILDING)
			grid_manager.register_building(tile_pos, self)

## Free grid tiles when destroyed
func _free_grid_tiles() -> void:
	if not grid_manager:
		return
	
	for x in range(building_size.x):
		for y in range(building_size.y):
			var tile_pos: Vector2i = grid_position + Vector2i(x, y)
			grid_manager.set_tile(tile_pos, GridManager.TileType.LAND)
			grid_manager.unregister_building(tile_pos)

## Called after successful placement - override in subclasses
func _on_placed() -> void:
	print("Building '%s' placed at (%d, %d)" % [building_name, grid_position.x, grid_position.y])

## Called on daily tick - override in subclasses
func on_daily_tick() -> void:
	pass

## Destroy the building
func destroy() -> void:
	if is_placed:
		_on_destroyed()
		_free_grid_tiles()
		building_destroyed.emit(self)
		queue_free()

## Called before destruction - override in subclasses
func _on_destroyed() -> void:
	print("Building '%s' destroyed at (%d, %d)" % [building_name, grid_position.x, grid_position.y])

## Get tooltip text for UI
func get_tooltip() -> String:
	return "%s\nCost: $%d\nSize: %dx%d" % [building_name, building_cost, building_size.x, building_size.y]

## Get all grid positions this building occupies
func get_occupied_positions() -> Array[Vector2i]:
	var positions: Array[Vector2i] = []
	for x in range(building_size.x):
		for y in range(building_size.y):
			positions.append(grid_position + Vector2i(x, y))
	return positions

## Set manager references
func set_managers(gm: GridManager, rm: ResourceManager) -> void:
	grid_manager = gm
	resource_manager = rm

## Handle mouse input for selection
func _on_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			building_selected.emit(self)

