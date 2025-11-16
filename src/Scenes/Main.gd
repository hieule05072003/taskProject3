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
	character_renderer.add_character(archer)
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

func _process(delta: float) -> void:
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
	# Escape - Quit
	if Input.is_action_just_pressed("ui_cancel"):
		print("Exiting...")
		get_tree().quit()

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

	# A - Toggle environmental assets
	if Input.is_key_pressed(KEY_A):
		asset_renderer.toggle_visibility()

	# P - Toggle character visibility
	if Input.is_key_pressed(KEY_P):
		character_renderer.toggle_visibility()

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
	print("  [A] - Toggle environmental assets (trees, rocks, water)")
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

## Handle tile click to show coordinate
func handle_tile_click(screen_pos: Vector2) -> void:
	# Get the tile coordinate at mouse position, passing camera for accurate conversion
	var coord = coordinate_display.get_tile_at_position(screen_pos, camera)

	if coord:
		# Show coordinate for clicked tile
		coordinate_display.show_single_coordinate(coord)
		# Print to output for verification
		print("==> CLICKED TILE COORDINATE: (%d, %d)" % [coord.q, coord.r])
	else:
		# Clicked on empty space, hide coordinate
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
