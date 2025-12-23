extends Camera2D
class_name CameraController

## CameraController - Implements the "Wonky" camera movement
## CRITICAL QUIRK: Movement is NOT normalized!
## When pressing Up+Right, the camera moves significantly faster diagonally
## Input maps directly to X/Y axis speed (no vector normalization)

# Camera movement speed (pixels per second)
@export var move_speed: float = 500.0

# Camera bounds (based on grid size)
@export var bound_margin: float = 200.0

# Reference to GridManager for bounds calculation
var grid_manager: GridManager

# Calculated bounds
var min_bound: Vector2 = Vector2.ZERO
var max_bound: Vector2 = Vector2.ZERO

func _ready() -> void:
	# Find GridManager in the scene
	_find_grid_manager()
	_calculate_bounds()
	
	# Start camera at center of map
	_center_on_grid()

func _find_grid_manager() -> void:
	# Try to find GridManager as sibling or in parent
	var parent = get_parent()
	if parent:
		for child in parent.get_children():
			if child is GridManager:
				grid_manager = child
				return
		# Check if parent has it as autoload
		if has_node("/root/GridManager"):
			grid_manager = get_node("/root/GridManager")

func _calculate_bounds() -> void:
	if grid_manager:
		# Calculate world bounds based on isometric grid
		# The grid extends from top-left to bottom-right in isometric space
		var top_left: Vector2 = grid_manager.grid_to_screen(Vector2i(0, 0))
		var top_right: Vector2 = grid_manager.grid_to_screen(Vector2i(GridManager.GRID_WIDTH, 0))
		var bottom_left: Vector2 = grid_manager.grid_to_screen(Vector2i(0, GridManager.GRID_HEIGHT))
		var bottom_right: Vector2 = grid_manager.grid_to_screen(Vector2i(GridManager.GRID_WIDTH, GridManager.GRID_HEIGHT))
		
		min_bound = Vector2(
			min(top_left.x, bottom_left.x) - bound_margin,
			min(top_left.y, top_right.y) - bound_margin
		)
		max_bound = Vector2(
			max(top_right.x, bottom_right.x) + bound_margin,
			max(bottom_left.y, bottom_right.y) + bound_margin
		)
	else:
		# Default bounds if no grid manager
		min_bound = Vector2(-2000, -1000)
		max_bound = Vector2(5000, 4000)

func _center_on_grid() -> void:
	if grid_manager:
		# Center on middle of grid
		var center_grid: Vector2i = Vector2i(GridManager.GRID_WIDTH / 2, GridManager.GRID_HEIGHT / 2)
		position = grid_manager.grid_to_screen(center_grid)
	else:
		position = Vector2.ZERO

func _process(delta: float) -> void:
	_handle_movement(delta)

func _handle_movement(delta: float) -> void:
	# WONKY CAMERA IMPLEMENTATION
	# We do NOT normalize the movement vector!
	# This means diagonal movement (e.g., Up+Right) will be ~1.41x faster
	# This is intentional to match the original game's quirky feel
	
	var movement: Vector2 = Vector2.ZERO
	
	# Get input directly - each axis contributes its full value
	# No normalization means pressing two directions adds up!
	if Input.is_action_pressed("camera_up"):
		movement.y -= 1.0
	if Input.is_action_pressed("camera_down"):
		movement.y += 1.0
	if Input.is_action_pressed("camera_left"):
		movement.x -= 1.0
	if Input.is_action_pressed("camera_right"):
		movement.x += 1.0
	
	# IMPORTANT: We do NOT call movement.normalized() here!
	# This preserves the "wonky" diagonal speed boost
	# Diagonal movement = sqrt(2) ≈ 1.414x faster than cardinal directions
	
	# Apply movement
	if movement != Vector2.ZERO:
		var new_position: Vector2 = position + movement * move_speed * delta
		
		# Clamp to bounds
		new_position.x = clamp(new_position.x, min_bound.x, max_bound.x)
		new_position.y = clamp(new_position.y, min_bound.y, max_bound.y)
		
		position = new_position

## Set the grid manager reference (called from main scene)
func set_grid_manager(gm: GridManager) -> void:
	grid_manager = gm
	_calculate_bounds()
	_center_on_grid()

## Instantly move camera to grid position
func move_to_grid_position(grid_pos: Vector2i) -> void:
	if grid_manager:
		position = grid_manager.grid_to_screen(grid_pos)

## Smoothly pan camera to grid position
func pan_to_grid_position(grid_pos: Vector2i, duration: float = 0.5) -> void:
	if grid_manager:
		var target: Vector2 = grid_manager.grid_to_screen(grid_pos)
		var tween: Tween = create_tween()
		tween.tween_property(self, "position", target, duration).set_ease(Tween.EASE_OUT)

## Get the current grid position the camera is centered on
func get_current_grid_position() -> Vector2i:
	if grid_manager:
		return grid_manager.screen_to_grid(position)
	return Vector2i.ZERO

