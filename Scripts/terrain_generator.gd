extends Node

class_name TerrainGenerator

@export_group("Dependencies")
@export var destruction_manager: TerrainDestructionManager

@export_group("Generation Settings")
@export var terrain_amplitude: int = 8
@export var terrain_center_y: int = 0
@export var map_depth: int = 10
@export var map_width: int = 208

@export_group("Probabilities")
@export var cave_probability: Curve
@export var stone_probability: Curve

var terrain_noise := FastNoiseLite.new()
var cave_noise := FastNoiseLite.new()
var stone_noise := FastNoiseLite.new()


func _init() -> void:
	var default_seed = randi()

	terrain_noise.seed = default_seed
	terrain_noise.noise_type = FastNoiseLite.TYPE_PERLIN
	terrain_noise.frequency = 0.05

	cave_noise.seed = default_seed + 1
	cave_noise.noise_type = FastNoiseLite.TYPE_PERLIN
	cave_noise.frequency = 0.08

	stone_noise.seed = default_seed + 2
	stone_noise.noise_type = FastNoiseLite.TYPE_PERLIN
	stone_noise.frequency = 0.08


func generate_chunk(tile_map: TileMapLayer, absolute_chunk_x: int, chunk_size: int):
	var start_x = absolute_chunk_x * chunk_size

	for x_in_chunk in range(chunk_size):
		var world_x = start_x + x_in_chunk

		# calculate the "height map" for this column
		var surface_y = get_surface_y(world_x)

		_generate_hills(tile_map, world_x, surface_y)
		_generate_caves(tile_map, world_x, surface_y)
		_dirt_to_stone(tile_map, world_x, surface_y)
		_bottom_to_lava(tile_map, world_x, surface_y)


func _generate_hills(tile_map: TileMapLayer, world_x: int, surface_y: int):
	for y in range(surface_y, map_depth):
		var wrapped_x = posmod(world_x, map_width)
		var wrapped_pos = Vector2i(wrapped_x, y)

		if destruction_manager.tile_health.get(wrapped_pos, 1.0) <= 0:
			continue

		var atlas_coord = Vector2i(0, 1) # Dirt
		if y == surface_y:
			atlas_coord = Vector2i(0, 0) # Grass

		tile_map.set_cell(Vector2i(world_x, y), 0, atlas_coord)


func _generate_caves(tile_map: TileMapLayer, world_x: int, surface_y: int):
	# We use a small, fixed radius for the loop circle.
	# map_width / TAU ensures a 1:1 tile-to-noise ratio at the seam.
	var loop_scale = map_width / TAU

	for y in range(surface_y, map_depth):
		var angle = (float(world_x) / map_width) * TAU

		# Sample noise using the circular coordinates.
		var nx = cos(angle) * loop_scale
		var ny = sin(angle) * loop_scale
		var nz = float(y)

		var noise_val = (cave_noise.get_noise_3d(nx, ny, nz) + 1.0) / 2.0

		var prop_down_depth = remap(y, surface_y, map_depth, 0, 1)
		var cave_threshold = cave_probability.sample(prop_down_depth)

		if noise_val < cave_threshold:
			tile_map.erase_cell(Vector2i(world_x, y))


func _dirt_to_stone(tile_map: TileMapLayer, world_x: int, surface_y: int):
	var loop_scale = map_width / TAU

	for y in range(surface_y, map_depth):
		if not tile_map.get_cell_tile_data(Vector2i(world_x, y)):
			continue

		var angle = (float(world_x) / map_width) * TAU
		var nx = cos(angle) * loop_scale
		var ny = sin(angle) * loop_scale
		var nz = float(y)

		var noise_val = (stone_noise.get_noise_3d(nx, ny, nz) + 1.0) / 2.0

		var prop_down_depth = remap(y, surface_y, map_depth, 0, 1)
		var stone_threshold = stone_probability.sample(prop_down_depth)

		if noise_val < stone_threshold:
			tile_map.set_cell(Vector2i(world_x, y), 0, Vector2i(1, 0))


func _bottom_to_lava(tile_map: TileMapLayer, world_x: int, surface_y: int):
	for y in range(surface_y, map_depth):
		if y == map_depth - 1 or y == map_depth - 2:
			tile_map.set_cell(Vector2i(world_x, y), 0, Vector2i(1, 1))


func get_surface_y(x: int) -> int:
	var angle = (float(x) / map_width) * TAU
	var loop_scale = map_width / TAU

	var nx = cos(angle) * loop_scale
	var ny = sin(angle) * loop_scale

	var noise_val = terrain_noise.get_noise_2d(nx, ny)

	return terrain_center_y + int(noise_val * terrain_amplitude)
