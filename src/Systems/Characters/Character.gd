class_name Character
extends RefCounted

## Represents a character (player or NPC) in the game
## Stores character data including position, sprite, and attributes
## Can be extended in Part 2 with stats, actions, and turn-based mechanics

## Unique identifier for this character
var id: String

## Display name
var name: String

## Path to the character sprite (PNG file)
var sprite_path: String

## Current position on the hex grid
var current_coordinate: HexCoordinate

## Character type (for future use: player, enemy, neutral)
enum CharacterType {
	PLAYER,
	ENEMY,
	NEUTRAL
}
var character_type: CharacterType = CharacterType.PLAYER

## Constructor
func _init(p_id: String, p_name: String, p_sprite_path: String, p_coordinate: HexCoordinate, p_type: CharacterType = CharacterType.PLAYER) -> void:
	id = p_id
	name = p_name
	sprite_path = p_sprite_path
	current_coordinate = p_coordinate
	character_type = p_type

## Move character to a new coordinate
func move_to(new_coordinate: HexCoordinate) -> void:
	current_coordinate = new_coordinate

## Get character type as string
func get_type_name() -> String:
	return CharacterType.keys()[character_type]

## Convert to string for debugging
func _to_string() -> String:
	return "Character[ID: %s, Name: %s, Type: %s, Position: %s]" % [id, name, get_type_name(), current_coordinate]
