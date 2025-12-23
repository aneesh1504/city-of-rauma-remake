# Project Rauma - Development TODO

## Project Overview
Tribute remake of "City of Rauma" - an isometric city-building simulation based on Rauma, Finland. Built with Godot 4.x (GDScript) using a 100x100 tile grid system.

---

## Phase 1: Foundation ✅ COMPLETE
**Goal:** Initialize project structure and core systems

### Project Setup
- [x] Create Godot 4.x project in `/project_rauma`
- [x] Configure project settings (window size, input maps)
- [x] Create folder structure:
  - `managers/` - Manager scripts
  - `buildings/` - Building classes
  - `ui/` - UI scenes and scripts
  - `assets/` - Sprites and textures
  - `scenes/` - Main game scenes
  - `tools/` - Tool scripts

### Isometric Grid System
- [x] Create `GridManager.gd` in `managers/`
  - [x] Implement 100x100 2D array for tile data
  - [x] Create coordinate conversion functions (Screen → Grid, Grid → Screen)
  - [x] Define tile types enum (LAND, WATER, TREE, ROAD, BRIDGE, etc.)
- [x] Create main scene with terrain visualization
  - [x] Setup isometric tile rendering
  - [x] Connect to GridManager

### "Wonky" Camera System
- [x] Create `CameraController.gd`
  - [x] Implement non-normalized movement (Up+Right = faster diagonal)
  - [x] Map input directly to X/Y axis speed
  - [x] Add camera bounds to prevent moving outside grid
- [x] Setup input actions in project settings

---

## Phase 2: Data & Assets ✅ COMPLETE
**Goal:** Create data structures and import placeholder assets

### Manager Architecture
- [x] Create `GameManager.gd` in `managers/`
  - [x] Implement main game loop
  - [x] Add game speed control (pause, slow, normal, fast)
  - [x] Add pause state management
- [x] Create `ResourceManager.gd` in `managers/`
  - [x] Track Money (starting: 1500 based on screenshots)
  - [x] Track Population count
  - [x] Track Happiness/Approval percentage
  - [x] Add signals for resource changes
  - [x] Implement Paper Mill modifier tracking

### Building Class Structure
- [x] Create `Building.gd` base class in `buildings/`
  - [x] Define base properties (cost, grid position, size)
  - [x] Add virtual methods (place, destroy, update)
- [x] Create `Residential.gd` extending Building
  - [x] Implement population logic (both 1x1 and 2x2 = 5 residents)
  - [x] Store resident count
- [x] Create `Service.gd` extending Building
  - [x] Implement happiness aura system
  - [x] Add radius check for nearby buildings
- [x] Create `Industry.gd` extending Building
  - [x] Add Paper Mill flag
  - [x] Store modifier state

### Placeholder Assets
- [x] Create procedural tile visuals (colored polygons)
- [x] Create procedural building visuals
- [x] Create procedural tree sprites

---

## Phase 3: Interaction ✅ COMPLETE
**Goal:** Implement mouse interaction and terrain modification

### Mouse-to-Grid Detection
- [x] Extend `GridManager.gd`
  - [x] Add `get_grid_position_from_mouse()` function
  - [x] Handle isometric coordinate conversion
  - [x] Add visual feedback (highlight tile on hover)
- [x] Create `InputHandler.gd` in `managers/`
  - [x] Handle mouse click events
  - [x] Route clicks to appropriate systems

### Bulldozer Tool
- [x] Create `BulldozerTool.gd` in `tools/`
  - [x] Implement tree destruction logic
  - [x] Check for Paper Mill existence
  - [x] If Paper Mill exists: grant money for tree removal
  - [x] If no Paper Mill: charge money for tree removal
  - [x] Update GridManager tile data

### Tool System
- [x] Create `ToolManager.gd` in `managers/`
  - [x] Track active tool (Bulldozer, Road, Building, etc.)
  - [x] Switch between tools
  - [x] Handle tool-specific input

---

## Phase 4: Construction ✅ COMPLETE
**Goal:** Implement road and building placement systems

### Road System
- [x] Create `RoadTool.gd` in `tools/`
  - [x] Handle road placement logic
  - [x] Path building with drag
- [x] Create `Road.gd` in `buildings/`
- [x] Implement auto-bridge logic
  - [x] Detect when road is placed over WATER tile
  - [x] Automatically use Bridge instead of Road
  - [x] Update tile data to reflect bridge
- [x] Visual feedback for road placement (preview)

### Building Placement System
- [x] Create `BuildingPlacer.gd` in `managers/`
  - [x] Handle building placement validation
  - [x] Check if placement is valid
  - [x] Deduct cost from ResourceManager
  - [x] Instantiate building
  - [x] Building registry with all types
  - [x] Factory pattern for building creation

### Residential Building Placement
- [x] Implement building tooltips
- [x] Both house sizes hold 5 residents (inefficient housing quirk)

---

## Phase 5: Simulation ✅ COMPLETE
**Goal:** Implement economy and daily simulation systems

### Paper Mill Economy
- [x] Industry.gd Paper Mill implementation
  - [x] Set Paper Mill flag when placed
  - [x] Register with ResourceManager
- [x] ResourceManager.gd modifications
  - [x] Track if Paper Mill exists
  - [x] Apply 1.5x multiplier to Residential Tax if Paper Mill exists
  - [x] Calculate daily tax income
- [x] BulldozerTool updated
  - [x] Check Paper Mill state
  - [x] Grant money when destroying trees (if Paper Mill exists)

### Daily Tick System
- [x] GameManager.gd daily tick
  - [x] Implement daily tick timer (configurable speed)
  - [x] Trigger daily updates
- [x] Daily update functions:
  - [x] Calculate and add Residential Tax to money
  - [x] Apply Paper Mill modifier
  - [x] Update Happiness based on Service buildings

### Happiness System
- [x] Create `HappinessManager.gd`
  - [x] Implement service building tracking
  - [x] Calculate total happiness from all Service buildings
  - [x] Handle industry pollution penalties
  - [x] Update approval percentage

### UI Implementation
- [x] Create `UIManager.gd` with modern "Dock" style UI
  - [x] Building selection buttons
  - [x] Tool selection buttons
  - [x] Resource display (Money, Population, Happiness)
- [x] Implement tooltip system
  - [x] Show tooltip on hover with cost and effects
  - [x] Display building stats

---

## Testing & Polish
- [x] All "quirks" implemented:
  - [x] Wonky camera movement (non-normalized)
  - [x] Inefficient housing (1x1 = 2x2 = 5 residents)
  - [x] Paper Mill economy (1.5x tax, tree destruction grants money)
  - [x] Auto-bridge on water roads
- [ ] Balance testing (economy, costs, happiness)
- [ ] Performance testing (100x100 grid)
- [ ] UI/UX polish
- [ ] Visual asset replacement with proper sprites

---

## Critical "Quirks" Checklist ✅
These have been preserved from the original game:

1. **Wonky Camera** ✅ - Diagonal movement is ~1.41x faster (no normalization)
2. **Inefficient Housing** ✅ - 1x1 house = 2x2 house = 5 residents
3. **Paper Mill Economy** ✅:
   - 1.5x tax multiplier when Paper Mill exists
   - Tree destruction grants money (instead of costing) with Paper Mill
4. **Auto-Bridge** ✅ - Roads over water automatically become bridges
5. **No Commercial Zones** ✅ - Income only from Residential Tax

---

## File Structure

```
project_rauma/
├── project.godot
├── icon.svg
├── TODO.md
├── managers/
│   ├── GridManager.gd
│   ├── CameraController.gd
│   ├── GameManager.gd
│   ├── ResourceManager.gd
│   ├── ToolManager.gd
│   ├── InputHandler.gd
│   ├── BuildingPlacer.gd
│   ├── UIManager.gd
│   └── HappinessManager.gd
├── buildings/
│   ├── Building.gd
│   ├── Residential.gd
│   ├── Service.gd
│   ├── Industry.gd
│   └── Road.gd
├── tools/
│   ├── BulldozerTool.gd
│   └── RoadTool.gd
├── scenes/
│   ├── main.tscn
│   └── main.gd
├── ui/
└── assets/
    ├── sprites/
    └── tilesets/
```

---

## Controls

- **WASD / Arrow Keys**: Move camera (diagonal = faster!)
- **1**: Select tool
- **2**: Bulldozer tool
- **3**: Road tool
- **4**: Residential zone tool
- **5**: Building placement tool
- **Left Click**: Primary action (place, bulldoze, etc.)
- **Right Click**: Cancel / deselect
- **Space**: Pause game

---

## Notes
- All files are in `/project_rauma` folder
- Manager-based architecture separates logic from visuals
- All documented "quirks" from original game are preserved
- Reference extracted images from `../extracted_images/` for visual style
