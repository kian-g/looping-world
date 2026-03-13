extends Node

class_name TerrainGenerator

@export_group("Generation Settings")
@export var terrain_amplitude: int = 8
@export var terrain_center_y: int = 0
@export var map_depth: int = 10
@export var map_width: int = 208

@export_group("Probabilities")
@export var cave_probability: Curve

var terrain_noise := FastNoiseLite.new()
var cave_noise := FastNoiseLite.new()


func _init() -> void:
	var seed = randi()

	terrain_noise.seed = seed
	terrain_noise.noise_type = FastNoiseLite.TYPE_PERLIN
	terrain_noise.frequency = 0.11

	cave_noise.seed = seed + 1
	cave_noise.noise_type = FastNoiseLite.TYPE_PERLIN
	cave_noise.frequency = 0.07


func generate_chunk(tile_map: TileMapLayer, absolute_chunk_x: int, chunk_size: int):
	var start_x = absolute_chunk_x * chunk_size

	for x_in_chunk in range(chunk_size):
		var world_x = start_x + x_in_chunk

		# calculate the "height map" for this column
		var surface_y = get_surface_y(world_x)

		_generate_hills(tile_map, world_x, surface_y)
		_generate_caves(tile_map, world_x, surface_y)


func _generate_hills(tile_map: TileMapLayer, world_x: int, surface_y: int):
	for y in range(surface_y, map_depth):
		var atlas_coord = Vector2i(0, 1) # Dirt
		if y == surface_y:
			atlas_coord = Vector2i(0, 0) # Grass

		tile_map.set_cell(Vector2i(world_x, y), 0, atlas_coord)


func _generate_caves(tile_map: TileMapLayer, world_x: int, surface_y: int):
	for y in range(surface_y, map_depth): # Start 2 tiles below surface
		# normalize to 0-1
		var noise_val = (cave_noise.get_noise_2d(world_x, y) + 1.0) / 2.0

		var prop_down_depth = remap(y, surface_y, map_depth, 0, 1)
		var cave_threshold = cave_probability.sample(prop_down_depth)

		if noise_val < cave_threshold:
			tile_map.erase_cell(Vector2i(world_x, y))


func get_surface_y(x: int) -> int:
	var noise_val = terrain_noise.get_noise_1d(x)
	return terrain_center_y + int(noise_val * terrain_amplitude)
