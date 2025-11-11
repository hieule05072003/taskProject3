class_name CoordinateDisplay
extends CanvasLayer

## Displays coordinate numbers (q, r) on each hex tile
## Useful for debugging and tile reference

var hex_tilemap: HexTilemap
var tile_map_layer: TileMapLayer
var labels: Dictionary = {}  # Key: "q,r", Value: Label

## Display settings
var font_size: int = 10
var label_color: Color = Color.WHITE
var label_outline_color: Color = Color.BLACK
var label_outline_size: int = 1
var is_visible: bool = false

func _init() -> void:
	layer = 10  # Above everything else

## Setup the coordinate display
func setup(p_hex_tilemap: HexTilemap, p_tile_map_layer: TileMapLayer) -> void:
	hex_tilemap = p_hex_tilemap
	tile_map_layer = p_tile_map_layer
	create_coordinate_labels()

## Create label for each tile coordinate
func create_coordinate_labels() -> void:
	if not hex_tilemap:
		return

	# Clear existing labels
	clear_labels()

	for tile in hex_tilemap.get_all_tiles():
		var coord = tile.coordinate
		var label = Label.new()

		# Set label text
		label.text = "%d,%d" % [coord.q, coord.r]

		# Configure label appearance
		label.add_theme_font_size_override("font_size", font_size)
		label.add_theme_color_override("font_color", label_color)
		label.add_theme_color_override("font_outline_color", label_outline_color)
		label.add_theme_constant_override("outline_size", label_outline_size)

		# Position label at tile center
		# For isometric diamond down with tile_size (32, 32)
		var tile_pixel_pos = Vector2(coord.q * 24.0, coord.r * 16.0)
		label.position = tile_pixel_pos - Vector2(12, 5)  # Center adjustment

		# Set visibility
		label.visible = is_visible

		# Add to scene
		add_child(label)

		# Store reference
		var key = "%d,%d" % [coord.q, coord.r]
		labels[key] = label

	print("✓ Created %d coordinate labels" % labels.size())

## Toggle coordinate visibility
func toggle_visibility() -> void:
	is_visible = !is_visible

	for label in labels.values():
		label.visible = is_visible

	if is_visible:
		print("✓ Coordinate display: ON")
	else:
		print("✓ Coordinate display: OFF")

## Show coordinates
func show_coordinates() -> void:
	is_visible = true
	for label in labels.values():
		label.visible = true
	print("✓ Coordinate display: ON")

## Hide coordinates
func hide_coordinates() -> void:
	is_visible = false
	for label in labels.values():
		label.visible = false
	print("✓ Coordinate display: OFF")

## Update coordinate positions (call after camera zoom changes)
func update_positions() -> void:
	if not hex_tilemap:
		return

	for tile in hex_tilemap.get_all_tiles():
		var coord = tile.coordinate
		var key = "%d,%d" % [coord.q, coord.r]

		if labels.has(key):
			var label = labels[key]
			var tile_pixel_pos = Vector2(coord.q * 24.0, coord.r * 16.0)
			label.position = tile_pixel_pos - Vector2(12, 5)

## Clear all labels
func clear_labels() -> void:
	for label in labels.values():
		label.queue_free()
	labels.clear()

## Refresh labels (recreate all)
func refresh() -> void:
	create_coordinate_labels()

## Change font size
func set_font_size(size: int) -> void:
	font_size = size
	for label in labels.values():
		label.add_theme_font_size_override("font_size", font_size)

## Change label color
func set_label_color(color: Color) -> void:
	label_color = color
	for label in labels.values():
		label.add_theme_color_override("font_color", label_color)
