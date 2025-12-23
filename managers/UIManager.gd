extends CanvasLayer
class_name UIManager

## UIManager - Replicates the original City of Rauma UI layout
## Left sidebar: Navigation, Buildings, Options
## Bottom bar: Statistics, Advisor

# Manager references
var resource_manager: ResourceManager
var tool_manager: ToolManager
var game_manager: GameManager
var building_placer: BuildingPlacer

# UI containers
var left_panel: PanelContainer
var bottom_panel: HBoxContainer
var nav_section: PanelContainer
var building_section: PanelContainer
var options_section: PanelContainer
var stats_section: PanelContainer
var advisor_section: PanelContainer

# UI Elements
var minimap_rect: ColorRect
var zoom_label: Label
var price_label: Label
var building_grid: GridContainer
var tool_buttons: Dictionary = {}
var building_buttons: Dictionary = {}

# Stats labels
var population_label: Label
var happiness_label: Label
var money_label: Label
var advisor_text: Label

# Current state
var selected_building_type: String = ""

# Signals
signal building_selected(building_type: String)
signal tool_selected(tool: int)

# Colors matching original
const COLOR_ORANGE: Color = Color(0.95, 0.72, 0.15, 1.0)
const COLOR_ORANGE_DARK: Color = Color(0.85, 0.62, 0.1, 1.0)
const COLOR_WHITE: Color = Color(0.98, 0.98, 0.98, 1.0)
const COLOR_BLUE_BORDER: Color = Color(0.2, 0.35, 0.6, 1.0)
const COLOR_TEXT_DARK: Color = Color(0.15, 0.15, 0.2, 1.0)

const LEFT_PANEL_WIDTH: int = 220
const BOTTOM_PANEL_HEIGHT: int = 120

func _ready() -> void:
	layer = 10
	_create_ui()
	print("UIManager: Original-style UI Created")

func _create_ui() -> void:
	# Create left sidebar
	_create_left_panel()
	# Create bottom bar
	_create_bottom_panel()

# ============ LEFT PANEL ============
func _create_left_panel() -> void:
	left_panel = PanelContainer.new()
	left_panel.name = "LeftPanel"
	add_child(left_panel)
	
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = COLOR_ORANGE
	style.corner_radius_top_right = 12
	style.corner_radius_bottom_right = 12
	style.content_margin_left = 8
	style.content_margin_right = 8
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	left_panel.add_theme_stylebox_override("panel", style)
	
	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	left_panel.add_child(vbox)
	
	# Navigation section
	nav_section = _create_nav_section()
	vbox.add_child(nav_section)
	
	# Building section
	building_section = _create_building_section()
	vbox.add_child(building_section)
	
	# Options section
	options_section = _create_options_section()
	vbox.add_child(options_section)
	
	call_deferred("_position_left_panel")

func _create_section_panel() -> PanelContainer:
	var panel: PanelContainer = PanelContainer.new()
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = COLOR_WHITE
	style.border_color = COLOR_BLUE_BORDER
	style.border_width_left = 3
	style.border_width_right = 3
	style.border_width_top = 3
	style.border_width_bottom = 3
	style.corner_radius_top_left = 8
	style.corner_radius_top_right = 8
	style.corner_radius_bottom_left = 8
	style.corner_radius_bottom_right = 8
	style.content_margin_left = 6
	style.content_margin_right = 6
	style.content_margin_top = 6
	style.content_margin_bottom = 6
	panel.add_theme_stylebox_override("panel", style)
	return panel

func _create_section_header(text: String) -> Label:
	var label: Label = Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", 16)
	label.add_theme_color_override("font_color", COLOR_TEXT_DARK)
	return label

func _create_nav_section() -> PanelContainer:
	var panel: PanelContainer = _create_section_panel()
	
	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 6)
	panel.add_child(vbox)
	
	# Header
	var header: Label = _create_section_header("Navigation:")
	vbox.add_child(header)
	
	# Content row
	var hbox: HBoxContainer = HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 8)
	vbox.add_child(hbox)
	
	# Minimap placeholder
	minimap_rect = ColorRect.new()
	minimap_rect.custom_minimum_size = Vector2(90, 80)
	minimap_rect.color = Color(0.3, 0.5, 0.3)  # Green for land
	hbox.add_child(minimap_rect)
	
	# Right side - grid/zoom controls
	var controls_vbox: VBoxContainer = VBoxContainer.new()
	controls_vbox.add_theme_constant_override("separation", 4)
	hbox.add_child(controls_vbox)
	
	# Grid buttons row
	var grid_row: HBoxContainer = HBoxContainer.new()
	grid_row.add_theme_constant_override("separation", 4)
	controls_vbox.add_child(grid_row)
	
	var grid_btn1: Button = _create_icon_button("X", "Toggle Grid", Vector2(36, 36))
	grid_row.add_child(grid_btn1)
	
	var grid_btn2: Button = _create_icon_button("<>", "Toggle Zones", Vector2(36, 36))
	grid_row.add_child(grid_btn2)
	
	# Zoom row
	var zoom_row: HBoxContainer = HBoxContainer.new()
	zoom_row.add_theme_constant_override("separation", 4)
	controls_vbox.add_child(zoom_row)
	
	var zoom_btn: Button = _create_icon_button("Q", "Zoom", Vector2(36, 36))
	zoom_row.add_child(zoom_btn)
	
	zoom_label = Label.new()
	zoom_label.text = "x 1"
	zoom_label.add_theme_font_size_override("font_size", 18)
	zoom_label.add_theme_color_override("font_color", COLOR_TEXT_DARK)
	zoom_row.add_child(zoom_label)
	
	return panel

func _create_building_section() -> PanelContainer:
	var panel: PanelContainer = _create_section_panel()
	
	# Use orange background for building section like original
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = COLOR_ORANGE
	style.border_color = COLOR_BLUE_BORDER
	style.border_width_left = 3
	style.border_width_right = 3
	style.border_width_top = 3
	style.border_width_bottom = 3
	style.corner_radius_top_left = 8
	style.corner_radius_top_right = 8
	style.corner_radius_bottom_left = 8
	style.corner_radius_bottom_right = 8
	style.content_margin_left = 6
	style.content_margin_right = 6
	style.content_margin_top = 6
	style.content_margin_bottom = 6
	panel.add_theme_stylebox_override("panel", style)
	
	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 6)
	panel.add_child(vbox)
	
	# Header row with price
	var header_row: HBoxContainer = HBoxContainer.new()
	vbox.add_child(header_row)
	
	var header: Label = _create_section_header("Building:")
	header_row.add_child(header)
	
	var spacer: Control = Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header_row.add_child(spacer)
	
	price_label = Label.new()
	price_label.text = "Price: 0"
	price_label.add_theme_font_size_override("font_size", 14)
	price_label.add_theme_color_override("font_color", COLOR_TEXT_DARK)
	header_row.add_child(price_label)
	
	# Building grid (5 columns like original)
	building_grid = GridContainer.new()
	building_grid.columns = 5
	building_grid.add_theme_constant_override("h_separation", 4)
	building_grid.add_theme_constant_override("v_separation", 4)
	vbox.add_child(building_grid)
	
	# Row 1: Tools
	_add_building_btn("select", "SEL", "Select")
	_add_building_btn("bulldozer", "BLD", "Bulldozer")
	_add_building_btn("road", "RD", "Road")
	_add_building_btn("zone", "ZN", "Zone")
	_add_building_btn("info", "i", "Info")
	
	# Row 2: Residential
	_add_building_btn("small_house", "H1", "Small House - $50")
	_add_building_btn("large_house", "H2", "Large House - $150")
	_add_building_btn("apartment", "APT", "Apartment - $200")
	_add_building_btn("park", "PRK", "Park - $100")
	_add_building_btn("playground", "PLY", "Playground - $50")
	
	# Row 3: Services
	_add_building_btn("school", "SCH", "School - $300")
	_add_building_btn("hospital", "HOS", "Hospital - $500")
	_add_building_btn("pool", "POL", "Swimming Pool - $250")
	_add_building_btn("sports", "SPT", "Sports Field - $200")
	_add_building_btn("tree", "TRE", "Tree")
	
	# Row 4: Industry
	_add_building_btn("paper_mill", "MIL", "Paper Mill - $500")
	_add_building_btn("factory", "FAC", "Factory - $300")
	_add_building_btn("warehouse", "WH", "Warehouse - $150")
	_add_building_btn("harbor", "HAR", "Harbor - $400")
	_add_building_btn("bridge", "BRG", "Bridge")
	
	return panel

func _add_building_btn(id: String, text: String, tooltip: String) -> void:
	var btn: Button = _create_icon_button(text, tooltip, Vector2(38, 38))
	btn.pressed.connect(_on_building_pressed.bind(id))
	building_grid.add_child(btn)
	building_buttons[id] = btn

func _create_options_section() -> PanelContainer:
	var panel: PanelContainer = _create_section_panel()
	
	# Orange background
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = COLOR_ORANGE
	style.border_color = COLOR_BLUE_BORDER
	style.border_width_left = 3
	style.border_width_right = 3
	style.border_width_top = 3
	style.border_width_bottom = 3
	style.corner_radius_top_left = 8
	style.corner_radius_top_right = 8
	style.corner_radius_bottom_left = 8
	style.corner_radius_bottom_right = 8
	style.content_margin_left = 6
	style.content_margin_right = 6
	style.content_margin_top = 6
	style.content_margin_bottom = 6
	panel.add_theme_stylebox_override("panel", style)
	
	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 6)
	panel.add_child(vbox)
	
	var header: Label = _create_section_header("Options:")
	vbox.add_child(header)
	
	# Buttons grid
	var grid: GridContainer = GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 6)
	vbox.add_child(grid)
	
	var save_btn: Button = _create_text_button("Save", "Save Game")
	grid.add_child(save_btn)
	
	var load_btn: Button = _create_text_button("Load", "Load Game")
	grid.add_child(load_btn)
	
	var exit_btn: Button = _create_text_button("Exit", "Exit Game")
	grid.add_child(exit_btn)
	
	return panel

# ============ BOTTOM PANEL ============
func _create_bottom_panel() -> void:
	bottom_panel = HBoxContainer.new()
	bottom_panel.name = "BottomPanel"
	bottom_panel.add_theme_constant_override("separation", 12)
	add_child(bottom_panel)
	
	# Statistics section
	stats_section = _create_stats_section()
	bottom_panel.add_child(stats_section)
	
	# Advisor section
	advisor_section = _create_advisor_section()
	bottom_panel.add_child(advisor_section)
	
	call_deferred("_position_bottom_panel")

func _create_stats_section() -> PanelContainer:
	var panel: PanelContainer = _create_section_panel()
	panel.custom_minimum_size = Vector2(280, 100)
	
	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 8)
	panel.add_child(vbox)
	
	var header: Label = _create_section_header("Statistics:")
	vbox.add_child(header)
	
	# Stats grid
	var grid: GridContainer = GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 6)
	vbox.add_child(grid)
	
	# Population row
	var pop_icon: ColorRect = _create_stat_icon(Color(0.8, 0.2, 0.2))
	grid.add_child(pop_icon)
	population_label = Label.new()
	population_label.text = "0"
	population_label.add_theme_font_size_override("font_size", 18)
	population_label.add_theme_color_override("font_color", COLOR_TEXT_DARK)
	grid.add_child(population_label)
	
	# Happiness
	var happy_icon: ColorRect = _create_stat_icon(Color(0.2, 0.6, 0.8))
	grid.add_child(happy_icon)
	happiness_label = Label.new()
	happiness_label.text = "50%"
	happiness_label.add_theme_font_size_override("font_size", 18)
	happiness_label.add_theme_color_override("font_color", COLOR_TEXT_DARK)
	grid.add_child(happiness_label)
	
	# Money row
	var money_icon: ColorRect = _create_stat_icon(Color(0.2, 0.7, 0.3))
	grid.add_child(money_icon)
	money_label = Label.new()
	money_label.text = "$1500"
	money_label.add_theme_font_size_override("font_size", 18)
	money_label.add_theme_color_override("font_color", COLOR_TEXT_DARK)
	grid.add_child(money_label)
	
	return panel

func _create_stat_icon(color: Color) -> ColorRect:
	var rect: ColorRect = ColorRect.new()
	rect.custom_minimum_size = Vector2(28, 28)
	rect.color = color
	return rect

func _create_advisor_section() -> PanelContainer:
	var panel: PanelContainer = _create_section_panel()
	panel.custom_minimum_size = Vector2(320, 100)
	
	# Orange background
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = COLOR_ORANGE
	style.border_color = COLOR_BLUE_BORDER
	style.border_width_left = 3
	style.border_width_right = 3
	style.border_width_top = 3
	style.border_width_bottom = 3
	style.corner_radius_top_left = 8
	style.corner_radius_top_right = 8
	style.corner_radius_bottom_left = 8
	style.corner_radius_bottom_right = 8
	style.content_margin_left = 8
	style.content_margin_right = 8
	style.content_margin_top = 6
	style.content_margin_bottom = 6
	panel.add_theme_stylebox_override("panel", style)
	
	var hbox: HBoxContainer = HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 10)
	panel.add_child(hbox)
	
	# Advisor face placeholder
	var face: ColorRect = ColorRect.new()
	face.custom_minimum_size = Vector2(60, 70)
	face.color = Color(0.9, 0.8, 0.7)  # Skin tone placeholder
	hbox.add_child(face)
	
	# Text area
	var text_vbox: VBoxContainer = VBoxContainer.new()
	text_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hbox.add_child(text_vbox)
	
	var header: Label = _create_section_header("Advisor's comment:")
	text_vbox.add_child(header)
	
	# Comment bubble
	var bubble: PanelContainer = PanelContainer.new()
	var bubble_style: StyleBoxFlat = StyleBoxFlat.new()
	bubble_style.bg_color = Color(0.95, 0.95, 0.9)
	bubble_style.corner_radius_top_left = 6
	bubble_style.corner_radius_top_right = 6
	bubble_style.corner_radius_bottom_left = 6
	bubble_style.corner_radius_bottom_right = 6
	bubble_style.content_margin_left = 8
	bubble_style.content_margin_right = 8
	bubble_style.content_margin_top = 6
	bubble_style.content_margin_bottom = 6
	bubble.add_theme_stylebox_override("panel", bubble_style)
	text_vbox.add_child(bubble)
	
	advisor_text = Label.new()
	advisor_text.text = "Welcome to Rauma! Start by\nbuilding roads and houses."
	advisor_text.add_theme_font_size_override("font_size", 13)
	advisor_text.add_theme_color_override("font_color", COLOR_TEXT_DARK)
	advisor_text.autowrap_mode = TextServer.AUTOWRAP_WORD
	bubble.add_child(advisor_text)
	
	return panel

# ============ BUTTON HELPERS ============
func _create_icon_button(text: String, tooltip: String, size: Vector2) -> Button:
	var btn: Button = Button.new()
	btn.text = text
	btn.tooltip_text = tooltip
	btn.custom_minimum_size = size
	btn.add_theme_font_size_override("font_size", 12)
	
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = COLOR_WHITE
	style.border_color = COLOR_BLUE_BORDER
	style.border_width_left = 2
	style.border_width_right = 2
	style.border_width_top = 2
	style.border_width_bottom = 2
	style.corner_radius_top_left = 4
	style.corner_radius_top_right = 4
	style.corner_radius_bottom_left = 4
	style.corner_radius_bottom_right = 4
	btn.add_theme_stylebox_override("normal", style)
	
	var hover: StyleBoxFlat = style.duplicate()
	hover.bg_color = Color(0.9, 0.95, 1.0)
	btn.add_theme_stylebox_override("hover", hover)
	
	var pressed: StyleBoxFlat = style.duplicate()
	pressed.bg_color = Color(0.7, 0.85, 1.0)
	btn.add_theme_stylebox_override("pressed", pressed)
	
	return btn

func _create_text_button(text: String, tooltip: String) -> Button:
	var btn: Button = _create_icon_button(text, tooltip, Vector2(80, 32))
	btn.add_theme_font_size_override("font_size", 14)
	return btn

# ============ POSITIONING ============
func _position_left_panel() -> void:
	left_panel.position = Vector2(0, 0)
	left_panel.size = Vector2(LEFT_PANEL_WIDTH, get_viewport().get_visible_rect().size.y - BOTTOM_PANEL_HEIGHT - 10)

func _position_bottom_panel() -> void:
	var viewport_size: Vector2 = get_viewport().get_visible_rect().size
	bottom_panel.position = Vector2(LEFT_PANEL_WIDTH + 10, viewport_size.y - BOTTOM_PANEL_HEIGHT - 5)

# ============ EVENT HANDLERS ============
func _on_building_pressed(id: String) -> void:
	selected_building_type = id
	
	# Handle tool buttons
	if id in ["select", "bulldozer", "road", "zone", "info"]:
		if tool_manager:
			match id:
				"select":
					tool_manager.set_tool(ToolManager.ToolType.SELECT)
				"bulldozer":
					tool_manager.set_tool(ToolManager.ToolType.BULLDOZER)
				"road":
					tool_manager.set_tool(ToolManager.ToolType.ROAD)
				"zone":
					tool_manager.set_tool(ToolManager.ToolType.ZONE_RESIDENTIAL)
		_update_button_selection(id)
		_update_price(0)
	else:
		# Building button
		if tool_manager:
			tool_manager.set_tool(ToolManager.ToolType.BUILDING)
			tool_manager.selected_building_type = id
		building_selected.emit(id)
		_update_button_selection(id)
		
		# Update price
		if building_placer:
			var cost: int = building_placer.get_building_cost(id)
			_update_price(cost)

func _update_button_selection(active_id: String) -> void:
	for id in building_buttons.keys():
		var btn: Button = building_buttons[id]
		var is_active: bool = id == active_id
		
		var style: StyleBoxFlat = StyleBoxFlat.new()
		style.bg_color = Color(0.7, 0.85, 1.0) if is_active else COLOR_WHITE
		style.border_color = COLOR_BLUE_BORDER
		style.border_width_left = 2
		style.border_width_right = 2
		style.border_width_top = 2
		style.border_width_bottom = 2
		style.corner_radius_top_left = 4
		style.corner_radius_top_right = 4
		style.corner_radius_bottom_left = 4
		style.corner_radius_bottom_right = 4
		btn.add_theme_stylebox_override("normal", style)

func _update_price(cost: int) -> void:
	if price_label:
		price_label.text = "Price: %d" % cost

func set_advisor_message(msg: String) -> void:
	if advisor_text:
		advisor_text.text = msg

# ============ MANAGER SETUP ============
func set_managers(rm: ResourceManager, tm: ToolManager, gm: GameManager, bp: BuildingPlacer) -> void:
	resource_manager = rm
	tool_manager = tm
	game_manager = gm
	building_placer = bp
	
	if resource_manager:
		resource_manager.money_changed.connect(_on_money_changed)
		resource_manager.population_changed.connect(_on_population_changed)
		resource_manager.happiness_changed.connect(_on_happiness_changed)
	
	_update_all_stats()

func _update_all_stats() -> void:
	if resource_manager:
		_on_money_changed(resource_manager.money, 0)
		_on_population_changed(resource_manager.population, 0)
		_on_happiness_changed(resource_manager.happiness)

func _on_money_changed(new_amount: int, _change: int) -> void:
	if money_label:
		money_label.text = "$%d" % new_amount

func _on_population_changed(new_amount: int, _change: int) -> void:
	if population_label:
		population_label.text = "%d" % new_amount

func _on_happiness_changed(new_amount: float) -> void:
	if happiness_label:
		happiness_label.text = "%.0f%%" % new_amount
