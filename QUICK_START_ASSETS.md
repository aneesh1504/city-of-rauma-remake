# Quick Start: Using Extracted Images

## Step 1: Run the Organization Script

```bash
cd "/Users/aneeshp/Downloads/City of Rauma/project_rauma"
bash organize_assets.sh
```

This will:
- Create the folder structure
- Copy all images from `extracted_images` to `assets/sprites/_staging`

## Step 2: Organize Images Manually

You'll need to manually sort the images from `assets/sprites/_staging` into the appropriate folders:

### Where to Move Images:

1. **Buildings** → `assets/sprites/buildings/`
   - Houses (red, yellow, white, concrete) → `buildings/residential/`
   - Paper Mill → `buildings/industrial/`
   - Old Town Hall, Hockey Arena, Swimming Hall → `buildings/service/`
   - Roads and Bridges → `buildings/roads/`

2. **Terrain** → `assets/sprites/terrain/`
   - Grass/land tiles → `terrain/land/`
   - Water tiles → `terrain/water/`
   - Trees/forest sprites → `terrain/trees/`

3. **UI Elements** → `assets/sprites/ui/`
   - Icons → `ui/icons/`
   - Buttons → `ui/buttons/`
   - Backgrounds → `ui/backgrounds/`

## Step 3: Open in Godot

1. Open the project in Godot Editor
2. Godot will automatically import all PNG/GIF files
3. Check the Import tab for each image to adjust settings:
   - **Filter**: ON (for smooth scaling)
   - **Mipmaps**: ON (for better quality)
   - **Compress**: Lossless (for pixel art)

## Step 4: Test the Integration

The code has been updated to automatically:
- Try loading textures from the asset folders
- Fall back to colored placeholders if textures aren't found

Just place images in the correct folders and they'll be used automatically!

## Naming Conventions

For best results, name your images clearly:
- Houses: `falu_red_small.png`, `yellow_ochre_large.png`, `concrete.png`
- Terrain: `grass_01.png`, `water_01.png`, `tree_01.png`
- Buildings: `paper_mill.png`, `town_hall.png`, `hockey_arena.png`

The code will try multiple naming patterns, so don't worry if names don't match exactly.

