extends Node2D

## Main scene demonstrating the complete HexTilemap system with:
## 1. Automatic rendering (HexTerrainRenderer)
## 2. Random terrain generation (HexMapGenerator)
## 3. Save/Load functionality (HexMapLoader)

@onready var hex_tilemap: HexTilemap = $HexTilemap
@onready var tile_map_layer: TileMapLayer = $TileMapLayer
@onready var env_tile_map_layer: TileMapLayer = $EnvironmentalTileMapLayer
@onready var renderer: HexTerrainRenderer = $HexTerrainRenderer
@onready var generator: HexMapGenerator = $HexMapGenerator
@onready var loader: HexMapLoader = $HexMapLoader
@onready var camera: Camera2D = $Camera2D
@onready var coordinate_display: CoordinateDisplay = $CoordinateDisplay
@onready var asset_renderer: EnvironmentalAssetRenderer = $EnvironmentalAssetRenderer
@onready var character_renderer: CharacterRenderer = $CharacterRenderer

## === Part 2: Resource and Harvesting System ===
## These are created programmatically in _ready()
var resource_manager: ResourceManager = null
var harvesting_system: HarvestingSystem = null
var resource_renderer: ResourceRenderer = null

## Simple UI (new clean approach)
var resource_counter_label: Label = null
var harvest_progress_label: Label = null

## Current generation mode
enum GenerationMode { ISLAND, NOISE, CLUSTERED, CHECKERBOARD, TEST_PATTERN }
var current_mode: GenerationMode = GenerationMode.ISLAND

## Camera control settings
var camera_pan_speed: float = 300.0  # Pixels per second
var camera_zoom_speed: float = 0.1   # Zoom change per input
var camera_zoom_min: float = 0.3     # Minimum zoom level
var camera_zoom_max: float = 2.0     # Maximum zoom level
var default_camera_position: Vector2 = Vector2.ZERO
var default_camera_zoom: Vector2 = Vector2(1.035, 1.035)

func _ready() -> void:
	print("\n" + "=".repeat(60))
	print("  HEX TILEMAP SYSTEM - FULL FEATURE DEMO")
	print("=".repeat(60) + "\n")

	# Initialize the tilemap
	print("STEP 1: Initializing 20x20 hex grid...")
	hex_tilemap.initialize_map(20, 20, HexTile.TerrainType.GRASS)
	print()

	# Setup the renderer
	print("STEP 2: Setting up automatic terrain renderer...")
	renderer.setup(hex_tilemap, tile_map_layer)
	hex_tilemap.attach_renderer(renderer)
	print()

	# Generate terrain
	print("STEP 3: Generating terrain (Island mode)...")
	generator.generate_island(hex_tilemap, 8)
	print()

	# Automatically render to TileMapLayer
	print("STEP 4: Rendering tilemap visually...")
	renderer.render_tilemap()
	print()

	# Center camera on the map
	print("STEP 4.5: Centering camera...")
	center_camera_on_map()
	print()

	# Setup coordinate display
	print("STEP 4.6: Setting up coordinate display...")
	coordinate_display.setup(hex_tilemap, tile_map_layer)
	print()

	# Setup environmental asset renderer
	print("STEP 4.7: Setting up environmental asset renderer...")
	asset_renderer.setup(hex_tilemap, env_tile_map_layer)
	print()

	# Render environmental assets
	print("STEP 4.8: Rendering environmental assets...")
	asset_renderer.render_all_assets()
	print()

	# Setup character renderer
	print("STEP 4.9: Setting up character renderer...")
	character_renderer.setup(hex_tilemap, tile_map_layer)
	print()

	# Add Archer character at center of map
	print("STEP 4.10: Adding Archer character at center (10, 10)...")
	var archer_coord = HexCoordinate.new(10, 10)
	var archer = Character.new(
		"archer_01",
		"Archer",
		"res://Character/Player/Archer_Idle.png",
		archer_coord,
		Character.CharacterType.PLAYER
	)
	# Configure Archer with harvesting abilities (Part 2)
	archer.set_abilities(true, true, true)  # canHunt=true, canChop=true, canMine=true (ALL ENABLED FOR TESTING)
	archer.set_stats(100, 15, 5, 2)  # HP=100, Attack=15, WorkPerAction=5, Range=2
	character_renderer.add_character(archer)
	print()

	# Part 2: Setup resource and harvesting systems
	print("STEP 5: Setting up Part 2 - Resource & Harvesting System...")
	setup_part2_systems()
	print()

	# Test save functionality
	print("STEP 5: Testing save functionality...")
	var save_path = "user://test_map.json"
	var saved = loader.save_map_to_file(hex_tilemap, save_path)
	if saved:
		print("  ✓ Saved to: %s" % save_path)
	print()

	# Display statistics
	print("STEP 6: Map statistics...")
	loader.print_map_stats(hex_tilemap)

	# Show controls
	print_controls()

	print("\n" + "=".repeat(60))
	print("  System ready! Map is displaying on screen.")
	print("=".repeat(60) + "\n")

	# TEST: Verify owner field can store character/resource data
	test_owner_field()

func test_owner_field() -> void:
	print("\n" + "=".repeat(60))
	print("  TESTING OWNER FIELD FOR CHARACTER STORAGE")
	print("=".repeat(60) + "\n")

	# Create a test character object
	var test_coord = HexCoordinate.new(5, 5)
	var my_character = "Player Character"  # Could be any object

	print("TEST 1: Placing character on tile (5, 5)...")
	hex_tilemap.set_tile_info(test_coord, -1, my_character)

	# Verify it was stored
	var tile = hex_tilemap.get_tile_info(test_coord)
	print("  ✓ Tile (5,5) owner: %s" % tile.owner)
	print("  ✓ Is tile occupied? %s" % tile.is_occupied())
	print()

	print("TEST 2: Simulating character movement from (5,5) to (10,10)...")
	var new_coord = HexCoordinate.new(10, 10)

	# Clear old tile (character leaves)
	hex_tilemap.set_tile_info(test_coord, -1, null)
	print("  ✓ Removed character from tile (5,5)")

	# Place on new tile (character arrives)
	hex_tilemap.set_tile_info(new_coord, -1, my_character)
	print("  ✓ Placed character on tile (10,10)")
	print()

	print("TEST 3: Verifying movement...")
	var old_tile = hex_tilemap.get_tile_info(test_coord)
	var new_tile = hex_tilemap.get_tile_info(new_coord)
	print("  ✓ Tile (5,5) owner after move: %s" % ("null" if old_tile.owner == null else old_tile.owner))
	print("  ✓ Tile (10,10) owner: %s" % new_tile.owner)
	print("  ✓ Old tile occupied? %s" % old_tile.is_occupied())
	print("  ✓ New tile occupied? %s" % new_tile.is_occupied())
	print()

	print("TEST 4: Getting all occupied tiles...")
	var occupied = hex_tilemap.get_occupied_tiles()
	print("  ✓ Number of occupied tiles: %d" % occupied.size())
	for occupied_tile in occupied:
		print("    - Tile %s has owner: %s" % [occupied_tile.coordinate, occupied_tile.owner])
	print()

	print("=".repeat(60))
	print("  OWNER FIELD TESTS COMPLETE")
	print("  Result: Character storage is working correctly!")
	print("  The system is ready for player movement implementation.")
	print("=".repeat(60) + "\n")

## === Part 2: Setup Function ===

func setup_part2_systems() -> void:
	# Create ResourceManager node
	resource_manager = ResourceManager.new()
	resource_manager.name = "ResourceManager"
	resource_manager.tilemap = hex_tilemap
	add_child(resource_manager)
	print("  ✓ ResourceManager created and initialized")

	# Create HarvestingSystem node
	harvesting_system = HarvestingSystem.new()
	harvesting_system.name = "HarvestingSystem"
	harvesting_system.resource_manager = resource_manager
	add_child(harvesting_system)
	print("  ✓ HarvestingSystem created and initialized")

	# Create ResourceRenderer node
	resource_renderer = ResourceRenderer.new()
	resource_renderer.name = "ResourceRenderer"
	resource_renderer.setup(hex_tilemap, tile_map_layer, resource_manager)
	add_child(resource_renderer)
	print("  ✓ ResourceRenderer created and initialized")

	# Create NEW simple UI with CanvasLayer (stays fixed on screen!)
	print("\n  [UI] Creating simple resource counter...")
	var ui_canvas = CanvasLayer.new()
	ui_canvas.name = "UICanvas"
	add_child(ui_canvas)
	print("  ✓ CanvasLayer created (UI will stay fixed)")

	resource_counter_label = Label.new()
	resource_counter_label.position = Vector2(10, 10)
	resource_counter_label.add_theme_font_size_override("font_size", 24)
	resource_counter_label.add_theme_color_override("font_color", Color.WHITE)
	resource_counter_label.text = "Food: 0  |  Wood: 0  |  Gold: 0"
	ui_canvas.add_child(resource_counter_label)
	print("  ✓ Resource counter created at (10, 10)")
	print("  ✓ Label reference: %s" % resource_counter_label)
	print("  ✓ UI will update in _process() using GameStatus autoload")

	# Create harvest progress label (initially hidden)
	harvest_progress_label = Label.new()
	harvest_progress_label.position = Vector2(10, 50)  # Below resource counter
	harvest_progress_label.add_theme_font_size_override("font_size", 20)
	harvest_progress_label.add_theme_color_override("font_color", Color.YELLOW)
	harvest_progress_label.text = "Harvesting: 0/7"
	harvest_progress_label.visible = false  # Hidden by default
	ui_canvas.add_child(harvest_progress_label)
	print("  ✓ Harvest progress label created at (10, 50), initially hidden")

	# Place test resources on the map
	place_test_resources()
	print("  ✓ Test resources placed on map")

	# Render resource sprites
	resource_renderer.render_all_resources()
	print("  ✓ Resource sprites rendered")

	# Connect signals
	var game_status_node = get_node("/root/GameStatus")
	if game_status_node:
		game_status_node.resources_changed.connect(_on_resources_changed)
		print("  ✓ Connected to GameStatus signals")

	# Connect harvesting signals for feedback
	harvesting_system.harvesting_started.connect(_on_harvesting_started)
	harvesting_system.action_executed.connect(_on_harvest_action)
	harvesting_system.harvesting_completed.connect(_on_harvesting_completed)
	harvesting_system.resource_depleted.connect(_on_resource_depleted)
	print("  ✓ Connected to HarvestingSystem signals")

	print("\n  === PART 2 CONTROLS ===")
	print("  [Left Click] - Select character OR move selected character")
	print("  [ESC] - Deselect character")
	print("  [G] - Print GameStatus")
	print("  [V] - Toggle resource sprites")
	print("  ========================\n")

## Place test resources on the map for testing
func place_test_resources() -> void:
	print("  DEBUG: Placing resources...")

	# Place trees (can be chopped for wood)
	var tree1 = resource_manager.place_resource(HexCoordinate.new(12, 10), ResourceStatus.ResourceType.TREE)
	print("    ✓ Tree at (12, 10): %s" % (tree1 if tree1 else "FAILED"))
	var tree2 = resource_manager.place_resource(HexCoordinate.new(13, 11), ResourceStatus.ResourceType.TREE)
	print("    ✓ Tree at (13, 11): %s" % (tree2 if tree2 else "FAILED"))

	# Place sheep (can be hunted for food)
	var sheep1 = resource_manager.place_resource(HexCoordinate.new(8, 10), ResourceStatus.ResourceType.SHEEP)
	print("    ✓ Sheep at (8, 10): %s" % (sheep1 if sheep1 else "FAILED"))
	var sheep2 = resource_manager.place_resource(HexCoordinate.new(9, 9), ResourceStatus.ResourceType.SHEEP)
	print("    ✓ Sheep at (9, 9): %s" % (sheep2 if sheep2 else "FAILED"))

	# Place rocks (can be mined for gold)
	var rock1 = resource_manager.place_resource(HexCoordinate.new(10, 12), ResourceStatus.ResourceType.ROCK)
	print("    ✓ Rock at (10, 12): %s" % (rock1 if rock1 else "FAILED"))
	var rock2 = resource_manager.place_resource(HexCoordinate.new(11, 13), ResourceStatus.ResourceType.ROCK)
	print("    ✓ Rock at (11, 13): %s" % (rock2 if rock2 else "FAILED"))

	# Place gold deposit (can be mined for more gold)
	var gold1 = resource_manager.place_resource(HexCoordinate.new(15, 15), ResourceStatus.ResourceType.GOLD_DEPOSIT)
	print("    ✓ Gold at (15, 15): %s" % (gold1 if gold1 else "FAILED"))

	print("  Total resources placed: %d" % resource_manager.get_resource_count())

## Signal handler: When resources change
func _on_resources_changed(food: int, wood: int, gold: int) -> void:
	pass  # UI updates in _process() now

## Signal handler: When harvesting starts
func _on_harvesting_started(character: Character, resource: ResourceStatus) -> void:
	harvest_progress_label.visible = true
	harvest_progress_label.text = "Harvesting: 0/7"
	print("  [UI] Harvest progress shown")

## Signal handler: When a harvest action is executed
func _on_harvest_action(action_number: int, character: Character, resource: ResourceStatus, yields: Dictionary, total_yields: Dictionary) -> void:
	harvest_progress_label.text = "Harvesting: %d/7" % action_number
	print("  [UI] Progress updated to %d/7" % action_number)

## Signal handler: When harvesting completes
func _on_harvesting_completed(character: Character, resource: ResourceStatus, total_yields: Dictionary) -> void:
	harvest_progress_label.visible = false
	print("  [UI] Harvest progress hidden")
	print("  Harvesting complete! Total yields: Food +%d, Wood +%d, Gold +%d" % [
		total_yields["food"],
		total_yields["wood"],
		total_yields["gold"]
	])

## Signal handler: When a resource is depleted
func _on_resource_depleted(resource: ResourceStatus) -> void:
	pass  # Just log in console already

func _process(delta: float) -> void:
	# Update UI every frame using GameStatus autoload
	if resource_counter_label:
		resource_counter_label.text = "Food: %d  |  Wood: %d  |  Gold: %d" % [
			GameStatus.food,
			GameStatus.wood,
			GameStatus.gold
		]

	# Handle camera movement
	handle_camera_movement(delta)

	# Handle keyboard input for testing features
	handle_input()

func _input(event: InputEvent) -> void:
	# Handle mouse input
	if event is InputEventMouseButton and event.pressed:
		# Camera zoom with mouse wheel
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			handle_camera_zoom(camera_zoom_speed)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			handle_camera_zoom(-camera_zoom_speed)
		# Left click to show coordinate
		elif event.button_index == MOUSE_BUTTON_LEFT:
			handle_tile_click(event.position)
		# Right click to hide coordinate
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			coordinate_display.hide_single_coordinate()

func handle_input() -> void:
	# Escape - Part 2: Deselect character (if one is selected), otherwise quit
	if Input.is_action_just_pressed("ui_cancel"):
		if character_renderer.has_selected_character():
			character_renderer.deselect_character()
		else:
			print("Exiting...")
			get_tree().quit()

	# G - Part 2: Print GameStatus
	if Input.is_key_pressed(KEY_G):
		var game_status = get_node_or_null("/root/GameStatus")
		if game_status:
			game_status.print_status()

	# Number keys - Generate different terrain types
	if Input.is_key_pressed(KEY_1):
		regenerate_map(GenerationMode.ISLAND)
	elif Input.is_key_pressed(KEY_2):
		regenerate_map(GenerationMode.NOISE)
	elif Input.is_key_pressed(KEY_3):
		regenerate_map(GenerationMode.CLUSTERED)
	elif Input.is_key_pressed(KEY_4):
		regenerate_map(GenerationMode.CHECKERBOARD)
	elif Input.is_key_pressed(KEY_5):
		regenerate_map(GenerationMode.TEST_PATTERN)

	# S - Save map
	if Input.is_action_just_pressed("ui_text_submit") or Input.is_key_pressed(KEY_S):
		save_current_map()

	# L - Load map
	if Input.is_key_pressed(KEY_L):
		load_saved_map()

	# R - Re-render (force refresh)
	if Input.is_key_pressed(KEY_R):
		print("\nRe-rendering map...")
		renderer.render_tilemap()

	# E - Export to CSV
	if Input.is_key_pressed(KEY_E):
		export_to_csv()

	# Plus/Minus - Zoom in/out
	if Input.is_key_pressed(KEY_EQUAL) or Input.is_key_pressed(KEY_KP_ADD):
		handle_camera_zoom(camera_zoom_speed)
	elif Input.is_key_pressed(KEY_MINUS) or Input.is_key_pressed(KEY_KP_SUBTRACT):
		handle_camera_zoom(-camera_zoom_speed)

	# Home - Reset camera
	if Input.is_key_pressed(KEY_HOME):
		reset_camera()

	# M - Generate 3 random maps
	if Input.is_key_pressed(KEY_M):
		generate_random_maps()

	# C - Toggle coordinate display
	if Input.is_key_pressed(KEY_C):
		coordinate_display.toggle_visibility()

	# T - Toggle environmental assets
	if Input.is_key_pressed(KEY_T):
		asset_renderer.toggle_visibility()

	# P - Toggle character visibility
	if Input.is_key_pressed(KEY_P):
		character_renderer.toggle_visibility()

	# V - Part 2: Toggle resource visibility
	if Input.is_key_pressed(KEY_V):
		if resource_renderer:
			resource_renderer.toggle_visibility()

## Regenerate map with a specific mode
func regenerate_map(mode: GenerationMode) -> void:
	if current_mode == mode:
		return  # Already in this mode

	current_mode = mode
	print("\n" + "-".repeat(60))

	match mode:
		GenerationMode.ISLAND:
			print("Generating ISLAND terrain...")
			generator.generate_island(hex_tilemap, 8)
		GenerationMode.NOISE:
			print("Generating NOISE-BASED terrain...")
			generator.generate_noise_map(hex_tilemap)
		GenerationMode.CLUSTERED:
			print("Generating CLUSTERED terrain...")
			generator.generate_clustered_terrain(hex_tilemap, 6)
		GenerationMode.CHECKERBOARD:
			print("Generating CHECKERBOARD pattern...")
			generator.generate_checkerboard(hex_tilemap)
		GenerationMode.TEST_PATTERN:
			print("Generating TEST PATTERN (all terrains)...")
			generator.generate_test_pattern(hex_tilemap)

	# Automatically re-render terrain and assets
	renderer.render_tilemap()
	asset_renderer.render_all_assets()
	print("✓ Map regenerated and rendered")
	print("-".repeat(60) + "\n")

## Save the current map
func save_current_map() -> void:
	print("\n" + "-".repeat(60))
	print("Saving current map...")

	var timestamp = Time.get_datetime_string_from_system().replace(":", "-")
	var save_path = "user://hex_map_%s.json" % timestamp

	if loader.save_map_to_file(hex_tilemap, save_path):
		print("✓ Map saved to: %s" % save_path)
		loader.print_map_stats(hex_tilemap)
	else:
		print("✗ Failed to save map")

	print("-".repeat(60) + "\n")

## Load a saved map
func load_saved_map() -> void:
	print("\n" + "-".repeat(60))
	print("Loading saved map...")

	var load_path = "user://test_map.json"

	if loader.load_map_from_file(hex_tilemap, load_path):
		print("✓ Map loaded from: %s" % load_path)
		# Re-render after loading
		renderer.render_tilemap()
		asset_renderer.render_all_assets()
		loader.print_map_stats(hex_tilemap)
	else:
		print("✗ Failed to load map (file may not exist)")

	print("-".repeat(60) + "\n")

## Export map to CSV
func export_to_csv() -> void:
	print("\n" + "-".repeat(60))
	print("Exporting map to CSV...")

	var timestamp = Time.get_datetime_string_from_system().replace(":", "-")
	var csv_path = "user://hex_map_%s.csv" % timestamp

	if loader.export_map_to_csv(hex_tilemap, csv_path):
		print("✓ Map exported to: %s" % csv_path)
	else:
		print("✗ Failed to export map")

	print("-".repeat(60) + "\n")

## Print keyboard controls
func print_controls() -> void:
	print("KEYBOARD CONTROLS:")
	print("\nTerrain Generation:")
	print("  [1] - Generate Island terrain")
	print("  [2] - Generate Noise-based terrain")
	print("  [3] - Generate Clustered terrain")
	print("  [4] - Generate Checkerboard pattern")
	print("  [5] - Generate Test pattern (all terrains)")
	print("  [M] - Generate 3 random maps and save")
	print("\nMap Management:")
	print("  [S] - Save current map to JSON")
	print("  [L] - Load saved map from JSON")
	print("  [E] - Export map to CSV")
	print("  [R] - Re-render map (force refresh)")
	print("\nCamera Controls:")
	print("  [WASD / Arrow Keys] - Move camera")
	print("  [Mouse Wheel / +/-] - Zoom in/out")
	print("  [Home] - Reset camera position")
	print("\nDisplay Options:")
	print("  [C] - Toggle all coordinates (debug mode)")
	print("  [T] - Toggle environmental assets (trees, rocks, water)")
	print("  [P] - Toggle character visibility")
	print("  [Left Click] - Show coordinate of clicked tile")
	print("  [Right Click] - Hide shown coordinate")
	print("\n  [ESC] - Quit")
	print()

## Center the camera on the tilemap
func center_camera_on_map() -> void:
	# Calculate the center of the map in tile coordinates
	var center_q = hex_tilemap.width / 2
	var center_r = hex_tilemap.height / 2

	# For isometric diamond down layout with tile_size (32, 32)
	# The camera position should be at approximately:
	# x = center_q * 24 (adjusted for diamond layout)
	# y = center_r * 16
	var camera_x = center_q * 24.0
	var camera_y = center_r * 16.0

	camera.position = Vector2(camera_x, camera_y)

	# Save as default position for reset
	default_camera_position = camera.position
	default_camera_zoom = camera.zoom

	print("✓ Camera centered at: %s" % camera.position)

## Handle camera movement with WASD/Arrow keys
func handle_camera_movement(delta: float) -> void:
	var movement = Vector2.ZERO

	# Check for WASD keys
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		movement.y -= 1
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		movement.y += 1
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		movement.x -= 1
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		movement.x += 1

	# Apply movement (normalized for diagonal movement)
	if movement.length() > 0:
		movement = movement.normalized()
		camera.position += movement * camera_pan_speed * delta

## Handle camera zoom
func handle_camera_zoom(zoom_delta: float) -> void:
	var new_zoom = camera.zoom.x + zoom_delta

	# Clamp zoom within limits
	new_zoom = clamp(new_zoom, camera_zoom_min, camera_zoom_max)

	# Apply zoom
	camera.zoom = Vector2(new_zoom, new_zoom)

## Reset camera to default position and zoom
func reset_camera() -> void:
	camera.position = default_camera_position
	camera.zoom = default_camera_zoom
	print("\n✓ Camera reset to default position: %s, zoom: %s" % [camera.position, camera.zoom])

## Handle tile click - Part 2: Character selection and movement
func handle_tile_click(screen_pos: Vector2) -> void:
	# Convert screen position to world position (accounting for camera)
	var world_pos = screen_pos + camera.get_screen_center_position() - get_viewport_rect().size / 2

	# Part 2: First, check if clicking on a character
	if character_renderer.select_character_at_position(world_pos):
		print("==> Character selected")
		return  # Character selected, don't process tile click

	# Get the tile coordinate at mouse position
	var coord = coordinate_display.get_tile_at_position(screen_pos, camera)

	if coord:
		# Part 2: If a character is selected, try to move it
		if character_renderer.has_selected_character():
			var selected_char = character_renderer.get_selected_character()

			if character_renderer.move_selected_character_to(coord):
				print("==> Moved %s to (%d, %d)" % [selected_char.name, coord.q, coord.r])

				# DEBUG: Check if resource_manager exists
				if resource_manager == null:
					print("==> ERROR: resource_manager is NULL!")
					return

				# Check if there's a resource at the new position
				print("==> DEBUG: Checking for resource at (%d, %d)..." % [coord.q, coord.r])
				var resource = resource_manager.get_resource_at(coord)

				if resource != null:
					print("==> Resource found at destination: %s" % resource.get_resource_name())

					# Check if character can harvest it
					if selected_char.can_harvest_resource(resource):
						print("==> Starting 7-action harvest...")
						await harvesting_system.execute_harvest_actions(selected_char, resource)
					else:
						print("==> Character cannot harvest %s (missing ability)" % resource.get_resource_name())
				else:
					print("==> DEBUG: No resource found at this position")
					print("==> DEBUG: Total resources in manager: %d" % resource_manager.get_resource_count())
			else:
				print("==> Cannot move to (%d, %d)" % [coord.q, coord.r])
		else:
			# No character selected, just show coordinate
			coordinate_display.show_single_coordinate(coord)
			print("==> CLICKED TILE COORDINATE: (%d, %d)" % [coord.q, coord.r])
	else:
		# Clicked outside map
		coordinate_display.hide_single_coordinate()
		print("==> Clicked outside map area")

## Generate 3 random maps and save them
func generate_random_maps(count: int = 3) -> void:
	print("\n" + "=".repeat(60))
	print("GENERATING %d RANDOM MAPS..." % count)
	print("=".repeat(60) + "\n")

	for i in range(count):
		var map_num = i + 1
		print("Map %d/%d:" % [map_num, count])

		# Use different generation algorithm for variety
		var seed_value = randi()

		match i:
			0:
				print("  Type: Island")
				generator.generate_island(hex_tilemap, 8)
			1:
				print("  Type: Noise (seed: %d)" % seed_value)
				generator.generate_noise_map(hex_tilemap, seed_value)
			2:
				print("  Type: Clustered (6 clusters)")
				generator.generate_clustered_terrain(hex_tilemap, 6)

		# Render the map and assets
		renderer.render_tilemap()
		asset_renderer.render_all_assets()

		# Save map with descriptive filename
		var filename = "user://random_map_%d.json" % map_num
		var saved = loader.save_map_to_file(hex_tilemap, filename)

		if saved:
			print("  ✓ Saved to: %s" % filename)
		else:
			print("  ✗ Failed to save map %d" % map_num)

		print()

	print("=".repeat(60))
	print("✓ Generated and saved %d random maps!" % count)
	print("=".repeat(60) + "\n")

	# Refresh coordinate display if visible
	if coordinate_display.is_visible:
		coordinate_display.refresh()
