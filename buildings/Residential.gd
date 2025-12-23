extends Building
class_name ResidentialBuilding

## ResidentialBuilding - Houses for residents
## CRITICAL QUIRK: Both 1x1 and 2x2 houses hold exactly 5 residents!
## This "inefficient housing" quirk must be preserved.

# Residential-specific properties
@export var max_residents: int = 5  # ALWAYS 5, regardless of size!
var current_residents: int = 0

# House style (for visual variety)
enum HouseStyle {
	FALU_RED,       # Classic Finnish red wooden house
	YELLOW_OCHRE,   # Yellow wooden house
	WHITE,          # White wooden house
	CONCRETE        # Modern apartment block
}
@export var house_style: HouseStyle = HouseStyle.FALU_RED

# Resident happiness contribution
var resident_happiness: float = 0.0

func _ready() -> void:
	building_name = "House"
	building_description = "Residential building for citizens"
	
	# IMPORTANT: max_residents is ALWAYS 5
	# This is the "inefficient housing" quirk from the original
	max_residents = 5
	
	super._ready()

func _get_texture_path() -> String:
	# Try to load a texture based on house style and size
	var style_name: String = ""
	match house_style:
		HouseStyle.FALU_RED:
			style_name = "falu_red"
		HouseStyle.YELLOW_OCHRE:
			style_name = "yellow_ochre"
		HouseStyle.WHITE:
			style_name = "white"
		HouseStyle.CONCRETE:
			style_name = "concrete"
	
	var size_name: String = "small" if building_size == Vector2i(1, 1) else "large"
	
	# Try multiple possible paths
	var possible_paths: Array[String] = [
		"res://assets/sprites/buildings/residential/%s_%s.png" % [style_name, size_name],
		"res://assets/sprites/buildings/residential/%s.png" % [style_name],
		"res://assets/sprites/buildings/residential/house_%s.png" % [size_name],
		"res://assets/sprites/buildings/residential/house.png"
	]
	
	# Return first path that exists, or empty string if none found
	for path in possible_paths:
		if ResourceLoader.exists(path):
			return path
	
	return ""  # Will fall back to placeholder

func _setup_visuals() -> void:
	# First try to load a texture (via parent class)
	super._setup_visuals()
	
	# If no texture was loaded (sprite is null or has no texture), create placeholder
	if not sprite or not sprite.texture:
		_create_placeholder_house_visual()

func _create_placeholder_house_visual() -> void:
	# Create house visual based on style and size (fallback)
	var house_shape: Polygon2D = Polygon2D.new()
	house_shape.name = "HouseBody"
	
	var width: float = building_size.x * GridManager.TILE_WIDTH * 0.4
	var height: float = building_size.y * GridManager.TILE_HEIGHT * 0.4
	var building_height: float = 20.0 + (building_size.x * 5)  # Taller for bigger buildings
	
	# House body (isometric box shape)
	house_shape.polygon = PackedVector2Array([
		Vector2(0, -building_height - height),  # Top
		Vector2(width, -building_height),       # Top right
		Vector2(width, 0),                      # Bottom right
		Vector2(0, height),                     # Bottom
		Vector2(-width, 0),                     # Bottom left
		Vector2(-width, -building_height)       # Top left
	])
	
	# Set color based on style
	match house_style:
		HouseStyle.FALU_RED:
			house_shape.color = Color(0.6, 0.15, 0.15)  # Falu red
		HouseStyle.YELLOW_OCHRE:
			house_shape.color = Color(0.8, 0.65, 0.2)   # Yellow ochre
		HouseStyle.WHITE:
			house_shape.color = Color(0.9, 0.9, 0.85)   # Off-white
		HouseStyle.CONCRETE:
			house_shape.color = Color(0.5, 0.5, 0.5)    # Grey concrete
	
	add_child(house_shape)
	
	# Add roof
	var roof: Polygon2D = Polygon2D.new()
	roof.name = "Roof"
	var roof_height: float = 12.0
	roof.polygon = PackedVector2Array([
		Vector2(0, -building_height - height - roof_height),  # Peak
		Vector2(width + 2, -building_height + 2),             # Right
		Vector2(-width - 2, -building_height + 2)             # Left
	])
	roof.color = house_shape.color.darkened(0.3)
	add_child(roof)
	
	# Add window
	var window: Polygon2D = Polygon2D.new()
	window.name = "Window"
	window.polygon = PackedVector2Array([
		Vector2(-3, -building_height + 5),
		Vector2(3, -building_height + 5),
		Vector2(3, -building_height + 12),
		Vector2(-3, -building_height + 12)
	])
	window.color = Color(0.95, 0.95, 0.8)  # Light window
	add_child(window)

func _on_placed() -> void:
	super._on_placed()
	
	# Fill house with residents
	_fill_residents()

## Fill house with residents up to max
func _fill_residents() -> void:
	current_residents = max_residents  # Houses always fill completely
	
	# Update population in resource manager
	if resource_manager:
		resource_manager.add_population(current_residents)
	
	print("House filled with %d residents (Size: %dx%d)" % [
		current_residents, building_size.x, building_size.y
	])

func _on_destroyed() -> void:
	# Remove residents from population
	if resource_manager and current_residents > 0:
		resource_manager.remove_population(current_residents)
	
	super._on_destroyed()

## Get tooltip with resident info
func get_tooltip() -> String:
	var base_tooltip: String = super.get_tooltip()
	return base_tooltip + "\nResidents: %d/%d" % [current_residents, max_residents]

## Called on daily tick
func on_daily_tick() -> void:
	# Residents contribute to tax (handled by ResourceManager)
	# Could add happiness decay or other effects here
	pass

## Static factory methods for creating different house types
static func create_small_house() -> ResidentialBuilding:
	var house: ResidentialBuilding = ResidentialBuilding.new()
	house.building_name = "Small House"
	house.building_size = Vector2i(1, 1)
	house.building_cost = 50
	house.max_residents = 5  # QUIRK: Same as large house!
	house.house_style = HouseStyle.values()[randi() % 3]  # Random wooden style
	return house

static func create_large_house() -> ResidentialBuilding:
	var house: ResidentialBuilding = ResidentialBuilding.new()
	house.building_name = "Large House"
	house.building_size = Vector2i(2, 2)
	house.building_cost = 150
	house.max_residents = 5  # QUIRK: Same as small house!
	house.house_style = HouseStyle.values()[randi() % 3]  # Random wooden style
	return house

static func create_apartment() -> ResidentialBuilding:
	var apartment: ResidentialBuilding = ResidentialBuilding.new()
	apartment.building_name = "Apartment Block"
	apartment.building_size = Vector2i(2, 2)
	apartment.building_cost = 200
	apartment.max_residents = 5  # QUIRK: Still only 5!
	apartment.house_style = HouseStyle.CONCRETE
	return apartment

