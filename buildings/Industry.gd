extends Building
class_name IndustryBuilding

## IndustryBuilding - Industrial buildings
## Most importantly: The PAPER MILL with its special economy effects

# Industry-specific properties
@export var is_paper_mill: bool = false
@export var pollution_radius: int = 3       # Negative happiness radius
@export var pollution_penalty: float = -5.0  # Happiness penalty

# Industry type
enum IndustryType {
	PAPER_MILL,
	FACTORY,
	WAREHOUSE,
	POWER_PLANT,
	HARBOR
}
@export var industry_type: IndustryType = IndustryType.FACTORY

func _ready() -> void:
	building_name = "Industrial Building"
	building_description = "Industrial facility"
	
	# Paper Mill is special
	if industry_type == IndustryType.PAPER_MILL:
		is_paper_mill = true
	
	super._ready()

func _setup_visuals() -> void:
	var industry_visual: Polygon2D = Polygon2D.new()
	industry_visual.name = "IndustryBody"
	
	var width: float = building_size.x * GridManager.TILE_WIDTH * 0.4
	var height: float = building_size.y * GridManager.TILE_HEIGHT * 0.4
	var building_height: float = 30.0  # Industrial buildings are tall
	
	# Building shape
	industry_visual.polygon = PackedVector2Array([
		Vector2(0, -building_height - height),
		Vector2(width, -building_height),
		Vector2(width, 0),
		Vector2(0, height),
		Vector2(-width, 0),
		Vector2(-width, -building_height)
	])
	
	# Industrial grey-brown color
	match industry_type:
		IndustryType.PAPER_MILL:
			industry_visual.color = Color(0.6, 0.5, 0.4)  # Brownish
		IndustryType.FACTORY:
			industry_visual.color = Color(0.5, 0.5, 0.5)  # Grey
		IndustryType.WAREHOUSE:
			industry_visual.color = Color(0.55, 0.45, 0.35)  # Brown
		IndustryType.POWER_PLANT:
			industry_visual.color = Color(0.6, 0.6, 0.6)  # Light grey
		IndustryType.HARBOR:
			industry_visual.color = Color(0.4, 0.35, 0.3)  # Dark brown
	
	add_child(industry_visual)
	
	# Add smokestack for Paper Mill and Factory
	if industry_type in [IndustryType.PAPER_MILL, IndustryType.FACTORY, IndustryType.POWER_PLANT]:
		_add_smokestack(building_height, width)

func _add_smokestack(base_height: float, width: float) -> void:
	var stack: Polygon2D = Polygon2D.new()
	stack.name = "Smokestack"
	
	var stack_height: float = 20.0
	var stack_width: float = 5.0
	
	stack.polygon = PackedVector2Array([
		Vector2(width * 0.3 - stack_width, -base_height - stack_height),
		Vector2(width * 0.3 + stack_width, -base_height - stack_height),
		Vector2(width * 0.3 + stack_width, -base_height),
		Vector2(width * 0.3 - stack_width, -base_height)
	])
	stack.color = Color(0.3, 0.3, 0.3)  # Dark grey smokestack
	add_child(stack)

func _on_placed() -> void:
	super._on_placed()
	
	# Register Paper Mill with ResourceManager
	if is_paper_mill and resource_manager:
		resource_manager.register_paper_mill()
		print("PAPER MILL BUILT! Tax multiplier 1.5x active. Tree destruction now profitable!")

func _on_destroyed() -> void:
	# Unregister Paper Mill
	if is_paper_mill and resource_manager:
		resource_manager.unregister_paper_mill()
		print("Paper Mill destroyed. Tax multiplier removed.")
	
	super._on_destroyed()

## Get tooltip with industry info
func get_tooltip() -> String:
	var base_tooltip: String = super.get_tooltip()
	var extra: String = ""
	
	if is_paper_mill:
		extra = "\n[PAPER MILL]\nTax: +50% multiplier\nTree removal: Grants money"
	
	return base_tooltip + extra

## Called on daily tick
func on_daily_tick() -> void:
	# Industrial buildings could produce goods, pollution effects, etc.
	pass

## Static factory methods
static func create_paper_mill() -> IndustryBuilding:
	var mill: IndustryBuilding = IndustryBuilding.new()
	mill.building_name = "Paper Mill"
	mill.building_size = Vector2i(3, 3)
	mill.building_cost = 500
	mill.industry_type = IndustryType.PAPER_MILL
	mill.is_paper_mill = true
	mill.pollution_radius = 5
	mill.pollution_penalty = -8.0
	mill.building_description = "Multiplies tax income by 1.5x and makes tree removal profitable"
	return mill

static func create_factory() -> IndustryBuilding:
	var factory: IndustryBuilding = IndustryBuilding.new()
	factory.building_name = "Factory"
	factory.building_size = Vector2i(2, 2)
	factory.building_cost = 300
	factory.industry_type = IndustryType.FACTORY
	factory.pollution_radius = 4
	factory.pollution_penalty = -5.0
	return factory

static func create_warehouse() -> IndustryBuilding:
	var warehouse: IndustryBuilding = IndustryBuilding.new()
	warehouse.building_name = "Warehouse"
	warehouse.building_size = Vector2i(2, 2)
	warehouse.building_cost = 150
	warehouse.industry_type = IndustryType.WAREHOUSE
	warehouse.pollution_radius = 1
	warehouse.pollution_penalty = -2.0
	return warehouse

static func create_harbor() -> IndustryBuilding:
	var harbor: IndustryBuilding = IndustryBuilding.new()
	harbor.building_name = "Harbor"
	harbor.building_size = Vector2i(3, 2)
	harbor.building_cost = 400
	harbor.industry_type = IndustryType.HARBOR
	harbor.pollution_radius = 3
	harbor.pollution_penalty = -3.0
	harbor.building_description = "Must be built adjacent to water"
	return harbor

