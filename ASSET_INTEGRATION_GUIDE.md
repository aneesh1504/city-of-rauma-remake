# Asset Integration Guide for Project Rauma

This guide explains how to incorporate the extracted images from `extracted_images` into your Godot project.

## Asset Organization Structure

Move/copy images from `extracted_images` to the following locations in `project_rauma`:

```
project_rauma/
├── assets/
│   ├── sprites/
│   │   ├── buildings/
│   │   │   ├── residential/      # Houses (1x1 and 2x2)
│   │   │   ├── industrial/       # Paper Mill
│   │   │   ├── service/          # Old Town Hall, Hockey Arena, Swimming Hall
│   │   │   └── roads/            # Roads and Bridges
│   │   ├── terrain/
│   │   │   ├── land/             # Grass/land tiles
│   │   │   ├── water/            # Water tiles
│   │   │   └── trees/            # Forest/tree sprites
│   │   └── ui/
│   │       ├── icons/            # Tool icons, building icons
│   │       ├── buttons/          # UI buttons
│   │       └── backgrounds/      # UI backgrounds
│   └── tilesets/
│       └── isometric/            # Isometric tile sets (if any)
```

## Step-by-Step Integration

### 1. Copy Images to Project

Run the helper script (see below) or manually copy images:

```bash
# From the project root directory
cp -r "../extracted_images/"* "assets/sprites/"
```

### 2. Organize Images by Category

You'll need to manually sort images into categories. Look for:
- **Buildings**: Houses, factories, civic buildings
- **Terrain**: Land, water, trees
- **UI Elements**: Icons, buttons, panels

### 3. Using Images in Godot

#### For Terrain Tiles:
1. Open Godot Editor
2. Navigate to `assets/sprites/terrain/`
3. Select an image (PNG/GIF)
4. In the Import tab, set:
   - **Filter**: ON (for smooth scaling)
   - **Mipmaps**: ON (for better quality at distance)
   - **Compress**: Lossless (for pixel art) or Lossy (for photos)

#### For Building Sprites:
1. Place building images in `assets/sprites/buildings/`
2. In code, load them like this:

```gdscript
# In Building.gd or BuildingPlacer.gd
var building_texture = load("res://assets/sprites/buildings/residential/house_01.png")
sprite.texture = building_texture
```

#### For UI Elements:
1. Place UI images in `assets/sprites/ui/`
2. Use in UI scenes or load programmatically

### 4. Update Code to Use Real Sprites

The current code uses placeholder `Polygon2D` shapes. To use real images:

**Example for Building.gd:**
```gdscript
func _setup_visuals() -> void:
    if not sprite:
        sprite = Sprite2D.new()
        add_child(sprite)
    
    # Load texture based on building type
    var texture_path = _get_texture_path()
    if ResourceLoader.exists(texture_path):
        sprite.texture = load(texture_path)
        sprite.scale = Vector2(1.0, 1.0)  # Adjust as needed
    else:
        # Fallback to placeholder
        _create_placeholder()

func _get_texture_path() -> String:
    # Override in subclasses
    return "res://assets/sprites/buildings/placeholder.png"
```

**Example for Terrain:**
```gdscript
# In main.gd, _create_tile_visual()
func _create_tile_visual(grid_pos: Vector2i, tile_type: GridManager.TileType) -> void:
    var screen_pos: Vector2 = grid_manager.grid_to_screen(grid_pos)
    
    var tile_sprite: Sprite2D = Sprite2D.new()
    tile_sprite.name = "Tile_%d_%d" % [grid_pos.x, grid_pos.y]
    tile_sprite.position = screen_pos
    
    # Load texture based on tile type
    var texture_path = _get_tile_texture_path(tile_type)
    if ResourceLoader.exists(texture_path):
        tile_sprite.texture = load(texture_path)
    else:
        # Fallback to colored polygon
        _create_colored_tile(grid_pos, tile_type)
        return
    
    tile_sprite.z_index = grid_pos.x + grid_pos.y
    terrain_container.add_child(tile_sprite)

func _get_tile_texture_path(tile_type: GridManager.TileType) -> String:
    match tile_type:
        GridManager.TileType.LAND:
            return "res://assets/sprites/terrain/land/grass_01.png"
        GridManager.TileType.WATER:
            return "res://assets/sprites/terrain/water/water_01.png"
        GridManager.TileType.TREE:
            return "res://assets/sprites/terrain/trees/tree_01.png"
        _:
            return ""
```

## Image Format Recommendations

- **PNG**: Best for sprites with transparency (buildings, trees, UI)
- **GIF**: Can be used, but Godot will convert to PNG internally
- **Size**: Keep sprites reasonably sized (64x64 to 256x256 for tiles, larger for buildings)

## Quick Start Script

See `organize_assets.sh` for an automated script to help organize images.

## Next Steps

1. Copy images to `assets/sprites/` folders
2. Open Godot Editor and let it import the images
3. Update `Building.gd` and `main.gd` to load textures instead of using placeholders
4. Test and adjust sprite scales/positions as needed

