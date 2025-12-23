extends Node
class_name GameManager

## GameManager - Main game loop and state management
## Handles game speed, pause state, and daily tick system

# Game speed settings
enum GameSpeed {
	PAUSED,
	SLOW,
	NORMAL,
	FAST
}

# Game speed multipliers (ticks per second)
const SPEED_MULTIPLIERS: Dictionary = {
	GameSpeed.PAUSED: 0.0,
	GameSpeed.SLOW: 0.5,
	GameSpeed.NORMAL: 1.0,
	GameSpeed.FAST: 3.0
}

# Current game state
var current_speed: GameSpeed = GameSpeed.NORMAL
var is_paused: bool = false

# Day/time tracking
var current_day: int = 1
var day_progress: float = 0.0
const SECONDS_PER_DAY: float = 10.0  # How many real seconds = 1 game day at normal speed

# Signals
signal speed_changed(new_speed: GameSpeed)
signal game_paused(paused: bool)
signal day_changed(new_day: int)
signal day_tick()  # Emitted every game day

# Manager references
var resource_manager: ResourceManager
var grid_manager: GridManager

func _ready() -> void:
	print("GameManager: Initialized")

func _process(delta: float) -> void:
	if is_paused or current_speed == GameSpeed.PAUSED:
		return
	
	_update_day_cycle(delta)

func _update_day_cycle(delta: float) -> void:
	var speed_mult: float = SPEED_MULTIPLIERS[current_speed]
	day_progress += (delta / SECONDS_PER_DAY) * speed_mult
	
	if day_progress >= 1.0:
		day_progress -= 1.0
		_advance_day()

func _advance_day() -> void:
	current_day += 1
	day_changed.emit(current_day)
	day_tick.emit()
	print("GameManager: Day %d" % current_day)

## Set game speed
func set_speed(speed: GameSpeed) -> void:
	if speed != current_speed:
		current_speed = speed
		speed_changed.emit(speed)
		print("GameManager: Speed set to %s" % GameSpeed.keys()[speed])

## Toggle pause state
func toggle_pause() -> void:
	is_paused = not is_paused
	game_paused.emit(is_paused)
	print("GameManager: %s" % ("Paused" if is_paused else "Resumed"))

## Set pause state directly
func set_paused(paused: bool) -> void:
	if paused != is_paused:
		is_paused = paused
		game_paused.emit(is_paused)

## Get current speed multiplier
func get_speed_multiplier() -> float:
	if is_paused:
		return 0.0
	return SPEED_MULTIPLIERS[current_speed]

## Cycle through speeds (for UI button)
func cycle_speed() -> void:
	match current_speed:
		GameSpeed.PAUSED:
			set_speed(GameSpeed.SLOW)
		GameSpeed.SLOW:
			set_speed(GameSpeed.NORMAL)
		GameSpeed.NORMAL:
			set_speed(GameSpeed.FAST)
		GameSpeed.FAST:
			set_speed(GameSpeed.PAUSED)

## Get speed as string for UI
func get_speed_string() -> String:
	match current_speed:
		GameSpeed.PAUSED:
			return "Paused"
		GameSpeed.SLOW:
			return "Slow"
		GameSpeed.NORMAL:
			return "Normal"
		GameSpeed.FAST:
			return "Fast"
	return "Unknown"

## Set manager references
func set_resource_manager(rm: ResourceManager) -> void:
	resource_manager = rm

func set_grid_manager(gm: GridManager) -> void:
	grid_manager = gm

## Input handling for pause
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		toggle_pause()

