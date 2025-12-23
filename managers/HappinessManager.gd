extends Node
class_name HappinessManager

## HappinessManager - Calculates and manages city happiness
## Happiness is affected by service buildings and their aura radius

# Manager references
var grid_manager: GridManager
var resource_manager: ResourceManager

# Base happiness (neutral state)
const BASE_HAPPINESS: float = 50.0

# Service buildings tracked
var service_buildings: Array[ServiceBuilding] = []
var industry_buildings: Array[IndustryBuilding] = []

# Happiness modifiers
var service_happiness_bonus: float = 0.0
var industry_happiness_penalty: float = 0.0

func _ready() -> void:
	print("HappinessManager: Ready")

## Set manager references
func set_managers(gm: GridManager, rm: ResourceManager) -> void:
	grid_manager = gm
	resource_manager = rm

## Register a service building
func register_service(building: ServiceBuilding) -> void:
	if not service_buildings.has(building):
		service_buildings.append(building)
		_recalculate_happiness()

## Unregister a service building
func unregister_service(building: ServiceBuilding) -> void:
	service_buildings.erase(building)
	_recalculate_happiness()

## Register an industry building
func register_industry(building: IndustryBuilding) -> void:
	if not industry_buildings.has(building):
		industry_buildings.append(building)
		_recalculate_happiness()

## Unregister an industry building
func unregister_industry(building: IndustryBuilding) -> void:
	industry_buildings.erase(building)
	_recalculate_happiness()

## Recalculate total happiness
func _recalculate_happiness() -> void:
	service_happiness_bonus = 0.0
	industry_happiness_penalty = 0.0
	
	# Sum service bonuses
	for service in service_buildings:
		service_happiness_bonus += service.happiness_bonus
	
	# Sum industry penalties
	for industry in industry_buildings:
		industry_happiness_penalty += abs(industry.pollution_penalty)
	
	# Calculate final happiness
	var total_happiness: float = BASE_HAPPINESS + service_happiness_bonus - industry_happiness_penalty
	total_happiness = clamp(total_happiness, 0.0, 100.0)
	
	# Update resource manager
	if resource_manager:
		resource_manager.set_happiness(total_happiness)

## Process daily tick (for gradual happiness changes)
func process_daily_tick() -> void:
	_recalculate_happiness()

## Get breakdown of happiness factors
func get_happiness_breakdown() -> Dictionary:
	return {
		"base": BASE_HAPPINESS,
		"service_bonus": service_happiness_bonus,
		"industry_penalty": industry_happiness_penalty,
		"total": BASE_HAPPINESS + service_happiness_bonus - industry_happiness_penalty
	}

## Get happiness contribution from a specific service building
func get_service_contribution(building: ServiceBuilding) -> float:
	if not grid_manager:
		return building.happiness_bonus
	
	# Calculate based on how many residential buildings are in radius
	var affected_count: int = 0
	var tiles: Array[Vector2i] = grid_manager.get_tiles_in_radius(
		building.grid_position, 
		building.effect_radius
	)
	
	for tile_pos in tiles:
		var tile_building: Node = grid_manager.get_building_at(tile_pos)
		if tile_building is ResidentialBuilding:
			affected_count += 1
	
	# Happiness scales with affected residential buildings
	return building.happiness_bonus * (1.0 + affected_count * 0.1)

