extends Node2D

class_name ChunkManager

const CHUNK_SIZE: int = 16

@export_group("World Settings")
@export var tile_map: TileMapLayer
@export var render_distance: int = 2
@export var generator: TerrainGenerator

@onready var player: CharacterBody2D = %Player
@onready var tile_size = tile_map.tile_set.tile_size.x

var chunks := { }
var last_chunk_x = null

signal chunk_changed(new_chunk_id: int)


func _process(_delta: float) -> void:
	var player_pos: Vector2 = player.global_position
	var current_chunk_x: int = floor(player_pos.x / (CHUNK_SIZE * tile_size))

	if current_chunk_x != last_chunk_x:
		last_chunk_x = current_chunk_x
		update_chunks(current_chunk_x)
		chunk_changed.emit(get_unique_chunk_from_x(player_pos.x))


func update_chunks(current_chunk_x: int):
	for x in range(current_chunk_x - render_distance, current_chunk_x + render_distance + 1):
		if not chunks.has(x):
			chunks[x] = true
			generator.generate_chunk(tile_map, x, CHUNK_SIZE)

	for chunk_x in chunks.keys():
		if abs(chunk_x - current_chunk_x) > render_distance:
			unload_chunk(chunk_x)


func unload_chunk(absolute_x: int):
	var start_x = absolute_x * CHUNK_SIZE
	# Note: You might want to move these bounds into the generator or a global config
	for x in range(start_x, start_x + CHUNK_SIZE):
		for y in range(
			generator.terrain_center_y - generator.terrain_amplitude - 2,
			generator.map_depth + 1,
		):
			tile_map.erase_cell(Vector2i(x, y))
	chunks.erase(absolute_x)


func get_total_chunks() -> int:
	return int(float(generator.map_width) / float(CHUNK_SIZE))


func get_unique_chunk_from_x(global_x: float) -> int:
	var absolute_chunk = floor(global_x / (CHUNK_SIZE * tile_size))
	return posmod(int(absolute_chunk), int(generator.map_width / float(CHUNK_SIZE)))
