extends Node
class_name InputHandler

## InputHandler - Processes all game input and routes to appropriate systems
## Handles mouse clicks, drags, and keyboard shortcuts

# Manager references
var grid_manager: GridManager
var tool_manager: ToolManager
var camera: CameraController

# Input state
var is_dragging: bool = false
var drag_start_pos: Vector2i = Vector2i(-1, -1)
var last_drag_pos: Vector2i = Vector2i(-1, -1)

# Mouse tracking
var current_mouse_grid_pos: Vector2i = Vector2i(-1, -1)

# Signals
signal grid_position_changed(new_pos: Vector2i)
signal click_performed(grid_pos: Vector2i, button: int)
signal drag_started(start_pos: Vector2i)
signal drag_updated(current_pos: Vector2i)
signal drag_ended(end_pos: Vector2i)

func _ready() -> void:
	print("InputHandler: Ready")

## Set references
func set_managers(gm: GridManager, tm: ToolManager) -> void:
	grid_manager = gm
	tool_manager = tm

func set_camera(cam: CameraController) -> void:
	camera = cam

func _process(_delta: float) -> void:
	_update_mouse_position()

func _update_mouse_position() -> void:
	if not grid_manager or not camera:
		return
	
	var new_pos: Vector2i = grid_manager.get_grid_position_from_mouse(camera)
	
	if new_pos != current_mouse_grid_pos:
		current_mouse_grid_pos = new_pos
		grid_position_changed.emit(new_pos)
		
		# Update tool preview
		if tool_manager:
			tool_manager.update_preview(new_pos)
		
		# Update drag if active
		if is_dragging and new_pos != last_drag_pos:
			last_drag_pos = new_pos
			_on_drag_update(new_pos)

func _unhandled_input(event: InputEvent) -> void:
	# Handle mouse button events
	if event is InputEventMouseButton:
		_handle_mouse_button(event)
	
	# Handle keyboard shortcuts
	elif event is InputEventKey:
		_handle_keyboard(event)

func _handle_mouse_button(event: InputEventMouseButton) -> void:
	if not grid_manager:
		return
	
	var grid_pos: Vector2i = current_mouse_grid_pos
	
	if event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_on_left_click_pressed(grid_pos)
		else:
			_on_left_click_released(grid_pos)
	
	elif event.button_index == MOUSE_BUTTON_RIGHT:
		if event.pressed:
			_on_right_click(grid_pos)

func _on_left_click_pressed(grid_pos: Vector2i) -> void:
	if not grid_manager.is_valid_position(grid_pos):
		return
	
	# Start potential drag
	is_dragging = true
	drag_start_pos = grid_pos
	last_drag_pos = grid_pos
	
	# Immediate click action
	if tool_manager:
		tool_manager.handle_click(grid_pos, MOUSE_BUTTON_LEFT)
	
	click_performed.emit(grid_pos, MOUSE_BUTTON_LEFT)
	drag_started.emit(grid_pos)

func _on_left_click_released(grid_pos: Vector2i) -> void:
	if is_dragging:
		is_dragging = false
		
		if tool_manager:
			tool_manager.handle_drag_end(grid_pos)
		
		drag_ended.emit(grid_pos)
		drag_start_pos = Vector2i(-1, -1)
		last_drag_pos = Vector2i(-1, -1)

func _on_drag_update(grid_pos: Vector2i) -> void:
	if tool_manager:
		tool_manager.handle_drag(grid_pos)
	
	drag_updated.emit(grid_pos)

func _on_right_click(grid_pos: Vector2i) -> void:
	# Cancel current action or show context menu
	if tool_manager:
		tool_manager.handle_click(grid_pos, MOUSE_BUTTON_RIGHT)
	
	click_performed.emit(grid_pos, MOUSE_BUTTON_RIGHT)

func _handle_keyboard(event: InputEventKey) -> void:
	if not event.pressed:
		return
	
	# Tool shortcuts
	match event.keycode:
		KEY_1:
			if tool_manager:
				tool_manager.set_tool(ToolManager.ToolType.SELECT)
		KEY_2:
			if tool_manager:
				tool_manager.set_tool(ToolManager.ToolType.BULLDOZER)
		KEY_3:
			if tool_manager:
				tool_manager.set_tool(ToolManager.ToolType.ROAD)
		KEY_4:
			if tool_manager:
				tool_manager.set_tool(ToolManager.ToolType.ZONE_RESIDENTIAL)
		KEY_5:
			if tool_manager:
				tool_manager.set_tool(ToolManager.ToolType.BUILDING)
		KEY_ESCAPE:
			# Cancel current tool / return to select
			if tool_manager:
				tool_manager.set_tool(ToolManager.ToolType.SELECT)

## Get current mouse grid position
func get_mouse_grid_position() -> Vector2i:
	return current_mouse_grid_pos

## Check if currently dragging
func is_currently_dragging() -> bool:
	return is_dragging

## Get drag distance (in grid tiles)
func get_drag_distance() -> int:
	if not is_dragging:
		return 0
	return abs(last_drag_pos.x - drag_start_pos.x) + abs(last_drag_pos.y - drag_start_pos.y)

