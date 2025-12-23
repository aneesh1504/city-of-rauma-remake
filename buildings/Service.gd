extends Building
class_name ServiceBuilding

## ServiceBuilding - Public services that provide happiness
## Examples: Parks, Schools, Hospitals, Recreation centers

# Service-specific properties
@export var happiness_bonus: float = 10.0  # Happiness added to nearby residents
@export var effect_radius: int = 5         # Tiles affected by this service

# Service type for visual variety
enum ServiceType {
	PARK,
	PLAYGROUND,
	SCHOOL,
	HOSPITAL,
	SWIMMING_POOL,
	SPORTS_FIELD,
	TOWN_HALL
}
@export var service_type: ServiceType = ServiceType.PARK

# Tracking affected buildings
var affected_buildings: Array[Building] = []

func _ready() -> void:
	building_name = "Service Building"
	building_description = "Provides happiness to nearby residents"
	super._ready()

func _setup_visuals() -> void:
	var service_visual: Polygon2D = Polygon2D.new()
	service_visual.name = "ServiceBody"
	
	var width: float = building_size.x * GridManager.TILE_WIDTH * 0.4
	var height: float = building_size.y * GridManager.TILE_HEIGHT * 0.4
	var building_height: float = 15.0
	
	# Building shape
	service_visual.polygon = PackedVector2Array([
		Vector2(0, -building_height - height),
		Vector2(width, -building_height),
		Vector2(width, 0),
		Vector2(0, height),
		Vector2(-width, 0),
		Vector2(-width, -building_height)
	])
	
	# Set color based on service type
	match service_type:
		ServiceType.PARK:
			service_visual.color = Color(0.3, 0.7, 0.3)  # Green
		ServiceType.PLAYGROUND:
			service_visual.color = Color(0.9, 0.7, 0.3)  # Orange
		ServiceType.SCHOOL:
			service_visual.color = Color(0.4, 0.4, 0.7)  # Blue-grey
		ServiceType.HOSPITAL:
			service_visual.color = Color(0.9, 0.9, 0.9)  # White
		ServiceType.SWIMMING_POOL:
			service_visual.color = Color(0.3, 0.6, 0.9)  # Light blue
		ServiceType.SPORTS_FIELD:
			service_visual.color = Color(0.4, 0.6, 0.3)  # Grass green
		ServiceType.TOWN_HALL:
			service_visual.color = Color(0.7, 0.5, 0.3)  # Brown/tan
	
	add_child(service_visual)

func _on_placed() -> void:
	super._on_placed()
	
	# Apply happiness bonus to area
	_apply_happiness_aura()

func _on_destroyed() -> void:
	# Remove happiness bonus from area
	_remove_happiness_aura()
	super._on_destroyed()

## Apply happiness bonus to buildings within radius
func _apply_happiness_aura() -> void:
	if not grid_manager or not resource_manager:
		return
	
	affected_buildings.clear()
	
	# Get all tiles within radius
	var tiles: Array[Vector2i] = grid_manager.get_tiles_in_radius(grid_position, effect_radius)
	
	for tile_pos in tiles:
		var building: Node = grid_manager.get_building_at(tile_pos)
		if building and building is ResidentialBuilding:
			if not affected_buildings.has(building):
				affected_buildings.append(building)
	
	# Calculate total happiness contribution
	_update_happiness_contribution()
	
	print("Service '%s' affecting %d residential buildings" % [building_name, affected_buildings.size()])

## Remove happiness bonus
func _remove_happiness_aura() -> void:
	affected_buildings.clear()
	_update_happiness_contribution()

## Update happiness contribution to ResourceManager
func _update_happiness_contribution() -> void:
	if not resource_manager:
		return
	
	# The actual happiness calculation is done in ResourceManager
	# based on all service buildings in the game
	# This is called to trigger recalculation
	pass

## Get happiness contribution for this service
func get_happiness_contribution() -> float:
	return happiness_bonus * affected_buildings.size()

## Get tooltip with service info
func get_tooltip() -> String:
	var base_tooltip: String = super.get_tooltip()
	return base_tooltip + "\nHappiness: +%d\nRadius: %d tiles" % [int(happiness_bonus), effect_radius]

## Called on daily tick - recalculate affected buildings
func on_daily_tick() -> void:
	_apply_happiness_aura()

## Static factory methods for creating service buildings
static func create_park() -> ServiceBuilding:
	var park: ServiceBuilding = ServiceBuilding.new()
	park.building_name = "Park"
	park.building_size = Vector2i(2, 2)
	park.building_cost = 100
	park.happiness_bonus = 10.0
	park.effect_radius = 5
	park.service_type = ServiceType.PARK
	return park

static func create_playground() -> ServiceBuilding:
	var playground: ServiceBuilding = ServiceBuilding.new()
	playground.building_name = "Playground"
	playground.building_size = Vector2i(1, 1)
	playground.building_cost = 50
	playground.happiness_bonus = 5.0
	playground.effect_radius = 3
	playground.service_type = ServiceType.PLAYGROUND
	return playground

static func create_school() -> ServiceBuilding:
	var school: ServiceBuilding = ServiceBuilding.new()
	school.building_name = "School"
	school.building_size = Vector2i(2, 2)
	school.building_cost = 300
	school.happiness_bonus = 15.0
	school.effect_radius = 8
	school.service_type = ServiceType.SCHOOL
	return school

static func create_hospital() -> ServiceBuilding:
	var hospital: ServiceBuilding = ServiceBuilding.new()
	hospital.building_name = "Hospital"
	hospital.building_size = Vector2i(3, 3)
	hospital.building_cost = 500
	hospital.happiness_bonus = 20.0
	hospital.effect_radius = 15
	hospital.service_type = ServiceType.HOSPITAL
	return hospital

static func create_swimming_pool() -> ServiceBuilding:
	var pool: ServiceBuilding = ServiceBuilding.new()
	pool.building_name = "Swimming Hall"
	pool.building_size = Vector2i(2, 2)
	pool.building_cost = 250
	pool.happiness_bonus = 12.0
	pool.effect_radius = 6
	pool.service_type = ServiceType.SWIMMING_POOL
	return pool

static func create_sports_field() -> ServiceBuilding:
	var field: ServiceBuilding = ServiceBuilding.new()
	field.building_name = "Sports Field"
	field.building_size = Vector2i(3, 2)
	field.building_cost = 200
	field.happiness_bonus = 10.0
	field.effect_radius = 7
	field.service_type = ServiceType.SPORTS_FIELD
	return field

static func create_town_hall() -> ServiceBuilding:
	var hall: ServiceBuilding = ServiceBuilding.new()
	hall.building_name = "Town Hall"
	hall.building_size = Vector2i(3, 3)
	hall.building_cost = 0  # Starting building, free
	hall.happiness_bonus = 5.0
	hall.effect_radius = 10
	hall.service_type = ServiceType.TOWN_HALL
	return hall

