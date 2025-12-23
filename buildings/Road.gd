extends Building
class_name RoadBuilding

## RoadBuilding - Road and Bridge tiles
## Note: Roads are typically managed through TileMap/GridManager directly,
## but this class provides a Building interface for consistency

# Road type
enum RoadType {
	ROAD,
	BRIDGE
}

@export var road_type: RoadType = RoadType.ROAD

# Road network connectivity
var connected_roads: Array[Vector2i] = []

func _ready() -> void:
	building_name = "Road" if road_type == RoadType.ROAD else "Bridge"
	building_size = Vector2i(1, 1)
	building_cost = 5 if road_type == RoadType.ROAD else 15
	super._ready()

func _setup_visuals() -> void:
	var road_visual: Polygon2D = Polygon2D.new()
	road_visual.name = "RoadSurface"
	
	var half_w: float = GridManager.TILE_WIDTH * 0.5
	var half_h: float = GridManager.TILE_HEIGHT * 0.5
	
	# Isometric tile shape
	road_visual.polygon = PackedVector2Array([
		Vector2(0, -half_h),
		Vector2(half_w, 0),
		Vector2(0, half_h),
		Vector2(-half_w, 0)
	])
	
	match road_type:
		RoadType.ROAD:
			road_visual.color = Color(0.4, 0.4, 0.4)  # Grey asphalt
		RoadType.BRIDGE:
			road_visual.color = Color(0.6, 0.4, 0.2)  # Brown wood
	
	add_child(road_visual)
	
	# Add road markings
	if road_type == RoadType.ROAD:
		_add_road_markings()
	else:
		_add_bridge_details()

func _add_road_markings() -> void:
	# Center line
	var line: Polygon2D = Polygon2D.new()
	line.polygon = PackedVector2Array([
		Vector2(-4, -2),
		Vector2(4, -2),
		Vector2(4, 2),
		Vector2(-4, 2)
	])
	line.color = Color(0.9, 0.9, 0.9, 0.5)
	add_child(line)

func _add_bridge_details() -> void:
	# Railings
	var railing: Polygon2D = Polygon2D.new()
	var half_w: float = GridManager.TILE_WIDTH * 0.4
	railing.polygon = PackedVector2Array([
		Vector2(-half_w, -4),
		Vector2(half_w, -4),
		Vector2(half_w, -2),
		Vector2(-half_w, -2)
	])
	railing.color = Color(0.4, 0.25, 0.1)
	add_child(railing)

## Update road connections (for rendering continuous roads)
func update_connections() -> void:
	if not grid_manager:
		return
	
	connected_roads.clear()
	var adjacent: Array[Vector2i] = grid_manager.get_adjacent_tiles(grid_position)
	
	for adj_pos in adjacent:
		var tile: GridManager.TileType = grid_manager.get_tile(adj_pos)
		if tile in [GridManager.TileType.ROAD, GridManager.TileType.BRIDGE]:
			connected_roads.append(adj_pos)

## Static factory for road
static func create_road() -> RoadBuilding:
	var road: RoadBuilding = RoadBuilding.new()
	road.road_type = RoadType.ROAD
	road.building_name = "Road"
	road.building_cost = 5
	return road

## Static factory for bridge
static func create_bridge() -> RoadBuilding:
	var bridge: RoadBuilding = RoadBuilding.new()
	bridge.road_type = RoadType.BRIDGE
	bridge.building_name = "Bridge"
	bridge.building_cost = 15
	return bridge

