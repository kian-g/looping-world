extends Node2D

# --- Configuration: Constants & Exports ---
@export_group("World Settings")
@export var tile_map: TileMapLayer
@export var chunk_size: int = 16
@export var tile_size: int = 16
@export var render_distance: int = 2

@export_group("Terrain Generation")
@export var terrain_amplitude: int = 6
@export var terrain_center_y: int = 0
@export var map_depth: int = 10

# --- Dependencies ---
@onready var player: CharacterBody2D = %Player
var terrain_noise := FastNoiseLite.new()

# --- Runtime State ---
var chunks := { } # Format: { Vector2i: bool }
var last_chunk_x = null


func _ready() -> void:
	terrain_noise.seed = randi()
	terrain_noise.noise_type = FastNoiseLite.TYPE_PERLIN
	terrain_noise.frequency = 0.05


func _process(_delta: float) -> void:
	var player_pos: Vector2 = player.global_position
	var current_chunk_x = floor(player_pos.x / (chunk_size * 16))

	if current_chunk_x != last_chunk_x:
		update_chunks(current_chunk_x)
		last_chunk_x = current_chunk_x


func update_chunks(current_chunk_x: int):
	for x in range(current_chunk_x - render_distance, current_chunk_x + render_distance + 1):
		load_chunk(x)

	for loaded_chunk_x in chunks.keys():
		if abs(loaded_chunk_x - current_chunk_x) > render_distance + 1:
			unload_chunk(loaded_chunk_x)


func load_chunk(chunk_x: int):
	if chunks.has(chunk_x):
		return

	chunks[chunk_x] = true

	generate_terrain(chunk_x)


func unload_chunk(chunk_x: int):
	if chunks.has(chunk_x):
		chunks.erase(chunk_x)

	var start_x = chunk_x * chunk_size
	for x in range(start_x, start_x + chunk_size):
		var surface_y = get_surface_y(x)

		for y in range(surface_y, map_depth):
			tile_map.erase_cell(Vector2i(x, y))


func generate_terrain(chunk_x: int):
	for x in range(chunk_x * chunk_size, chunk_x * chunk_size + chunk_size):
		var surface_y = get_surface_y(x)

		for y in range(surface_y, map_depth):
			var atlas_coord: Vector2i = Vector2i(0, 1)

			if y == surface_y:
				atlas_coord = Vector2i(0, 0)

			tile_map.set_cell(Vector2i(x, y), 0, atlas_coord)


func get_surface_y(x: int) -> int:
	var noise_val = terrain_noise.get_noise_1d(x)
	return terrain_center_y + (noise_val * terrain_amplitude)
