class_name CharacterRenderer
extends Node2D

## Renders character sprites on the hex grid
## Uses individual Sprite2D nodes positioned at hex coordinates
## Designed for Part 2 turn-based movement system

## References to other systems
var hex_tilemap: HexTilemap
var tile_map_layer: TileMapLayer  # Reference to get correct tile positions

## Dictionary of character ID -> Sprite2D
var character_sprites: Dictionary = {}

## Dictionary of character ID -> Character data
var characters: Dictionary = {}

## Whether characters are visible
var characters_visible: bool = true

func _ready() -> void:
	pass

## Initialize the renderer with hex tilemap reference
func setup(p_hex_tilemap: HexTilemap, p_tile_map_layer: TileMapLayer) -> void:
	hex_tilemap = p_hex_tilemap
	tile_map_layer = p_tile_map_layer

	# Connect to tilemap signals for automatic updates
	if hex_tilemap:
		hex_tilemap.tile_changed.connect(_on_tile_changed)

	print("✓ CharacterRenderer setup complete")

## Add a character to the map
func add_character(character: Character) -> void:
	if characters.has(character.id):
		push_warning("Character with ID '%s' already exists" % character.id)
		return

	# Store character data
	characters[character.id] = character

	# Create sprite for the character
	var sprite = Sprite2D.new()
	sprite.name = "Character_" + character.id
	sprite.texture = load(character.sprite_path)
	sprite.z_index = 100  # Above terrain and environmental assets
	sprite.centered = true  # Center sprite on tile

	# Check if texture loaded
	if not sprite.texture:
		push_error("  ✗ Failed to load texture: %s" % character.sprite_path)
		return

	# Get texture dimensions
	var texture_size = sprite.texture.get_size()
	print("  ✓ Texture loaded: %s (size: %s)" % [character.sprite_path, texture_size])

	# Smart sprite sheet handling - assume horizontal sprite sheet
	# If width is significantly larger than height, it's likely a sprite sheet
	if texture_size.x > texture_size.y * 1.5:
		# Calculate frame width (assuming 6 frames for Archer_Idle)
		var frame_count = 6  # Archer_Idle has 6 frames
		var frame_width = texture_size.x / frame_count
		var frame_height = texture_size.y

		# Configure region to show only first frame
		sprite.region_enabled = true
		sprite.region_rect = Rect2(0, 0, frame_width, frame_height)
		print("  ✓ Sprite sheet detected - showing first frame: %dx%d" % [frame_width, frame_height])
	else:
		print("  ✓ Single sprite detected (no region needed)")

	# Scale down to fit hex tile better (adjust as needed)
	# Hex tiles are typically 32x32, so scale sprite to fit nicely
	var target_size = 50  # Target size for character sprite
	var current_display_size = sprite.region_rect.size.x if sprite.region_enabled else texture_size.x
	if current_display_size > target_size:
		var scale_factor = target_size / current_display_size
		sprite.scale = Vector2(scale_factor, scale_factor)
		print("  ✓ Scaled to fit tile: %0.2fx" % scale_factor)

	# Position sprite at character's coordinate using TileMapLayer conversion
	var world_pos = _hex_to_pixel(character.current_coordinate)
	sprite.position = world_pos

	# DEBUG: Print position info
	print("  ✓ Character positioned at: %s (world), tile: %s" % [world_pos, character.current_coordinate])

	# Add sprite to scene tree
	add_child(sprite)
	character_sprites[character.id] = sprite

	# Update tile owner field
	if hex_tilemap:
		hex_tilemap.set_tile_info(character.current_coordinate, -1, character)

	print("✓ Added character '%s' at %s" % [character.name, character.current_coordinate])

## Remove a character from the map
func remove_character(character_id: String) -> void:
	if not characters.has(character_id):
		push_warning("Character with ID '%s' not found" % character_id)
		return

	var character = characters[character_id]

	# Clear tile owner
	if hex_tilemap:
		hex_tilemap.set_tile_info(character.current_coordinate, -1, null)

	# Remove and free sprite
	if character_sprites.has(character_id):
		var sprite = character_sprites[character_id]
		sprite.queue_free()
		character_sprites.erase(character_id)

	# Remove character data
	characters.erase(character_id)

	print("✓ Removed character '%s'" % character.name)

## Move a character to a new coordinate
func move_character(character_id: String, new_coordinate: HexCoordinate) -> bool:
	if not characters.has(character_id):
		push_warning("Character with ID '%s' not found" % character_id)
		return false

	var character = characters[character_id]
	var old_coordinate = character.current_coordinate

	# Check if target tile is valid and walkable
	var target_tile = hex_tilemap.get_tile_info(new_coordinate)
	if not target_tile:
		push_warning("Invalid coordinate: %s" % new_coordinate)
		return false

	if target_tile.is_occupied():
		push_warning("Tile %s is already occupied" % new_coordinate)
		return false

	if not target_tile.is_walkable():
		push_warning("Tile %s is not walkable (terrain: %s)" % [new_coordinate, target_tile.get_terrain_name()])
		return false

	# Clear old tile owner
	hex_tilemap.set_tile_info(old_coordinate, -1, null)

	# Update character position
	character.move_to(new_coordinate)

	# Set new tile owner
	hex_tilemap.set_tile_info(new_coordinate, -1, character)

	# Update sprite position
	if character_sprites.has(character_id):
		var sprite = character_sprites[character_id]
		var world_pos = _hex_to_pixel(new_coordinate)
		sprite.position = world_pos

	print("✓ Moved character '%s' from %s to %s" % [character.name, old_coordinate, new_coordinate])
	return true

## Get character at a specific coordinate
func get_character_at(coordinate: HexCoordinate) -> Character:
	var tile = hex_tilemap.get_tile_info(coordinate)
	if tile and tile.owner is Character:
		return tile.owner
	return null

## Toggle character visibility
func toggle_visibility() -> void:
	characters_visible = !characters_visible
	visible = characters_visible
	print("✓ Characters visibility: %s" % ("ON" if characters_visible else "OFF"))

## Clear all characters
func clear_all_characters() -> void:
	for character_id in characters.keys():
		remove_character(character_id)
	print("✓ Cleared all characters")

## Convert hex coordinate to pixel position (world space)
func _hex_to_pixel(coordinate: HexCoordinate) -> Vector2:
	# Use TileMapLayer's map_to_local to get the correct world position
	# This automatically handles the hex layout and tile size
	if tile_map_layer:
		var tile_pos = Vector2i(coordinate.q, coordinate.r)
		return tile_map_layer.map_to_local(tile_pos)
	else:
		# Fallback if tile_map_layer is not set
		push_warning("TileMapLayer not set in CharacterRenderer")
		return Vector2(coordinate.q * 32, coordinate.r * 32)

## Signal handler: When a tile changes
func _on_tile_changed(coordinate: HexCoordinate, tile: HexTile) -> void:
	# Update character sprite if the owner changed
	# This ensures characters stay in sync with tile data
	pass

## Get all characters
func get_all_characters() -> Array:
	return characters.values()

## Get character count
func get_character_count() -> int:
	return characters.size()
