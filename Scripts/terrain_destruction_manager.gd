extends Node

class_name TerrainDestructionManager

@export var tilemap: TileMapLayer
@export var terrain_generator: TerrainGenerator

var tile_health: Dictionary = { } # { wrapped_pos: Vector2i, health: float }
var map_width: int

var tile_default_health = {
	Vector2i(0, 0): 3.0, # Grass
	Vector2i(0, 1): 3.0, # Dirt
	Vector2i(1, 0): 4.0, # Stone
}


func _ready() -> void:
	map_width = terrain_generator.map_width


func _on_player_mine(global_mouse_pos: Vector2, damage: int) -> void:
	var tile_pos = tilemap.local_to_map(tilemap.to_local(global_mouse_pos))

	var wrapped_x = posmod(tile_pos.x, map_width)
	var wrapped_pos = Vector2i(wrapped_x, tile_pos.y)

	var tile_data = tilemap.get_cell_tile_data(tile_pos)
	if tile_data == null:
		return

	var atlas_coords = tilemap.get_cell_atlas_coords(tile_pos)

	# Initialize health if it doesn't exist yet
	if not tile_health.has(wrapped_pos):
		tile_health[wrapped_pos] = tile_default_health.get(atlas_coords, 5.0)

	# subtract the damage passed from the player
	tile_health[wrapped_pos] -= damage

	if tile_health[wrapped_pos] <= 0:
		destroy_tile_at_pos(wrapped_pos, tile_pos)


func destroy_tile_at_pos(wrapped_pos: Vector2i, world_tile_pos: Vector2i) -> void:
	tile_health[wrapped_pos] = 0
	tilemap.erase_cell(world_tile_pos)
