extends Node2D

# --- Constants ---
const CHUNK_SIZE: int = 16

# --- Configuration: Constants & Exports ---
@export_group("World Settings")
@export var tile_map: TileMapLayer
@export var render_distance: int = 2

@export_group("Terrain Generation")
@export var terrain_amplitude: int = 8
@export var terrain_center_y: int = 0
@export var map_depth: int = 10
@export_range(CHUNK_SIZE, 100 * CHUNK_SIZE, CHUNK_SIZE) var map_width: int = 16
# --- Dependencies ---
@onready var player: CharacterBody2D = %Player
@onready var tile_size = tile_map.tile_set.tile_size.x
var terrain_noise := FastNoiseLite.new()

# --- Runtime State ---
var chunks := { } # Format: { Vector2i: bool }
var last_chunk_x = null


func _ready() -> void:
	terrain_noise.seed = randi()
	terrain_noise.noise_type = FastNoiseLite.TYPE_PERLIN
	terrain_noise.frequency = 0.11


func _process(_delta: float) -> void:
	var player_pos: Vector2 = player.global_position
	var current_chunk_x: int = floor(player_pos.x / (CHUNK_SIZE * tile_size))

	if current_chunk_x != last_chunk_x:
		update_chunks(current_chunk_x)
		last_chunk_x = current_chunk_x


func update_chunks(current_chunk_x: int):
	for x in range(current_chunk_x - render_distance, current_chunk_x + render_distance + 1):
		load_chunk(x)

	var chunk_keys = chunks.keys()
	for chunk_x in chunk_keys:
		if abs(chunk_x - current_chunk_x) > render_distance:
			unload_chunk(chunk_x)


func load_chunk(absolute_chunk_x: int):
	if chunks.has(absolute_chunk_x):
		return

	chunks[absolute_chunk_x] = true

	generate_terrain(absolute_chunk_x)


func unload_chunk(absolute_x: int):
	var start_x = absolute_x * CHUNK_SIZE
	for x in range(start_x, start_x + CHUNK_SIZE):
		for y in range(terrain_center_y - terrain_amplitude - 2, map_depth + 1):
			tile_map.erase_cell(Vector2i(x, y))

	chunks.erase(absolute_x)


func generate_terrain(absolute_chunk_x: int):
	for x_in_chunk in range(CHUNK_SIZE):
		# Physical position on the TileMap
		var world_x = (absolute_chunk_x * CHUNK_SIZE) + x_in_chunk
		var noise_x = posmod(world_x, map_width)
		var surface_y = get_surface_y(noise_x)

		for y in range(surface_y, map_depth):
			var atlas_coord = Vector2i(0, 1)
			if y == surface_y:
				atlas_coord = Vector2i(0, 0)

			tile_map.set_cell(Vector2i(world_x, y), 0, atlas_coord)


func get_surface_y(x: int) -> int:
	var noise_val = terrain_noise.get_noise_1d(x)
	return terrain_center_y + int(noise_val * terrain_amplitude)


func get_unique_chunk_from_x(global_x: float) -> int:
	var absolute_chunk = floor(global_x / (CHUNK_SIZE * tile_size))
	var chunks_per_loop = map_width / CHUNK_SIZE

	# wrap the index so it stays within [0, chunks_per_loop - 1]
	return posmod(int(absolute_chunk), chunks_per_loop)
