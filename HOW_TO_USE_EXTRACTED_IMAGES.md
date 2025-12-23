# How to Use Extracted Images in Project Rauma

## Summary

I've updated the code to automatically load images from the `assets/sprites/` folders. You just need to copy and organize the images from `extracted_images` into the project structure.

## Where to Move Images

Copy images from `../extracted_images/` to these locations in `project_rauma`:

### 1. Building Sprites
```
project_rauma/assets/sprites/buildings/
├── residential/     # Houses (Falu Red, Yellow Ochre, White, Concrete)
├── industrial/     # Paper Mill
├── service/        # Old Town Hall, Hockey Arena, Swimming Hall
└── roads/          # Roads and Bridges
```

### 2. Terrain Sprites
```
project_rauma/assets/sprites/terrain/
├── land/           # Grass/land tiles
├── water/          # Water tiles
└── trees/          # Tree/forest sprites
```

### 3. UI Elements
```
project_rauma/assets/sprites/ui/
├── icons/          # Tool icons, building icons
├── buttons/        # UI buttons
└── backgrounds/    # UI backgrounds
```

## Quick Steps

1. **Create the folders** (if they don't exist):
   ```bash
   cd "/Users/aneeshp/Downloads/City of Rauma/project_rauma"
   mkdir -p assets/sprites/buildings/{residential,industrial,service,roads}
   mkdir -p assets/sprites/terrain/{land,water,trees}
   mkdir -p assets/sprites/ui/{icons,buttons,backgrounds}
   ```

2. **Copy images** from `extracted_images` to the appropriate folders:
   - Look through the images and identify which are buildings, terrain, or UI
   - Copy them to the matching folders
   - You can start by copying all images to a staging folder first, then organize them

3. **Open in Godot**:
   - Open the project in Godot Editor
   - Godot will automatically import all PNG/GIF files
   - The code will automatically try to load textures from these folders

## How It Works

The code has been updated to:

1. **Building.gd**: Tries to load textures via `_get_texture_path()` method
   - Falls back to colored placeholders if no texture found
   - Subclasses (like `Residential.gd`) override this to specify their texture paths

2. **main.gd**: Tries to load terrain textures for tiles
   - Falls back to colored polygons if no texture found
   - Looks for textures in `assets/sprites/terrain/`

3. **Automatic Path Resolution**: The code tries multiple naming patterns:
   - For houses: `falu_red_small.png`, `yellow_ochre_large.png`, etc.
   - For terrain: `grass_01.png`, `water_01.png`, `tree_01.png`
   - If exact names don't match, it tries common variations

## Example: Adding a House Texture

1. Copy a house image to: `assets/sprites/buildings/residential/house.png`
2. The code will automatically find and use it
3. If you want specific styles, name them:
   - `falu_red_small.png` (1x1 red house)
   - `yellow_ochre_large.png` (2x2 yellow house)
   - `concrete.png` (apartment block)

## Example: Adding Terrain Textures

1. Copy terrain images to:
   - `assets/sprites/terrain/land/grass.png`
   - `assets/sprites/terrain/water/water.png`
   - `assets/sprites/terrain/trees/tree.png`
2. The code will automatically use them for tiles

## No Code Changes Needed!

Once you place images in the correct folders, they'll be used automatically. The code already handles:
- Loading textures if they exist
- Falling back to placeholders if they don't
- Trying multiple naming patterns
- Proper scaling and positioning

## Tips

- **Start small**: Copy a few images first to test
- **Name clearly**: Use descriptive names like `house_red.png` or `grass_tile.png`
- **Check Godot Import**: After copying, open Godot and check the Import tab for each image
- **Test incrementally**: Add a few images, test in-game, then add more

## Files Updated

- `buildings/Building.gd` - Now loads textures automatically
- `buildings/Residential.gd` - Overrides texture path for houses
- `scenes/main.gd` - Loads terrain textures automatically

All files will fall back to colored placeholders if textures aren't found, so the game will work even without images!

