#!/bin/bash

# Asset Organization Script for Project Rauma
# This script helps organize extracted images into the Godot project structure

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
EXTRACTED_DIR="$SCRIPT_DIR/../extracted_images"
ASSETS_DIR="$SCRIPT_DIR/assets"

# Create directory structure
echo "Creating asset directory structure..."
mkdir -p "$ASSETS_DIR/sprites/buildings/residential"
mkdir -p "$ASSETS_DIR/sprites/buildings/industrial"
mkdir -p "$ASSETS_DIR/sprites/buildings/service"
mkdir -p "$ASSETS_DIR/sprites/buildings/roads"
mkdir -p "$ASSETS_DIR/sprites/terrain/land"
mkdir -p "$ASSETS_DIR/sprites/terrain/water"
mkdir -p "$ASSETS_DIR/sprites/terrain/trees"
mkdir -p "$ASSETS_DIR/sprites/ui/icons"
mkdir -p "$ASSETS_DIR/sprites/ui/buttons"
mkdir -p "$ASSETS_DIR/sprites/ui/backgrounds"
mkdir -p "$ASSETS_DIR/tilesets/isometric"

# Copy all images to a staging area first
echo "Copying all images to staging area..."
STAGING_DIR="$ASSETS_DIR/sprites/_staging"
mkdir -p "$STAGING_DIR"

if [ -d "$EXTRACTED_DIR" ]; then
    # Copy PNG and GIF files
    find "$EXTRACTED_DIR" -maxdepth 1 -type f \( -name "*.png" -o -name "*.gif" \) -exec cp {} "$STAGING_DIR/" \;
    echo "Copied $(ls -1 "$STAGING_DIR" | wc -l) images to staging area."
else
    echo "ERROR: extracted_images directory not found at $EXTRACTED_DIR"
    echo "Please ensure the extracted_images folder exists in the parent directory."
    exit 1
fi

echo ""
echo "=========================================="
echo "Asset organization structure created!"
echo "=========================================="
echo ""
echo "Next steps:"
echo "1. Manually review images in: $STAGING_DIR"
echo "2. Move images to appropriate folders:"
echo "   - Buildings → assets/sprites/buildings/[type]/"
echo "   - Terrain → assets/sprites/terrain/[type]/"
echo "   - UI → assets/sprites/ui/[type]/"
echo ""
echo "3. Open Godot Editor - it will automatically import the images"
echo "4. Update code in Building.gd and main.gd to use the textures"
echo ""
echo "See ASSET_INTEGRATION_GUIDE.md for detailed instructions."

