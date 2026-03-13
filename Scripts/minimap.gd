extends Sprite2D

@export var player_indicator: Sprite2D
@export var minimap_radius: int

@onready var chunk_manager: ChunkManager = %ChunkManager

var current_chunk: int
var total_chunks: int


func _ready() -> void:
	player_indicator.position = Vector2(0, minimap_radius)
	total_chunks = chunk_manager.get_total_chunks()


func _on_chunk_manager_chunk_changed(new_chunk_id: int) -> void:
	if total_chunks <= 0:
		total_chunks = chunk_manager.get_total_chunks()
		if total_chunks <= 0:
			return

	current_chunk = new_chunk_id

	# base_theta is 0 rad
	var base_theta: float = TAU * float(current_chunk) / total_chunks

	# make chunk 0 the top of the circle
	var final_theta: float = float(base_theta - PI / 2)

	var x = minimap_radius * cos(final_theta)
	var y = minimap_radius * sin(final_theta)

	player_indicator.position = Vector2(x, y)
