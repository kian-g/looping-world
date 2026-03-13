extends Camera2D

# --- Configuration ---
@export_group("Targeting")
@export var target: Node2D # Drag your Player node here in the Inspector
@export var smooth_speed: float = 10.0 # How fast the camera follows (Position & Zoom)

@export_group("Panning")
@export var tile_size: Vector2 = Vector2(16, 16)
@export var pan_limit_tiles: Vector2 = Vector2(10, 10)
@export var pan_speed: float = 400.0 # Pixels per second

@export_group("Zoom")
@export var zoom_sensitivity: float = 0.1 # How much speed one click adds
@export var zoom_friction: float = 0.1 # How fast the "roll" stops (0.05 - 0.2 is best)
@export var max_zoom_velocity: float = 0.3 # Prevents infinite-speed zooming
@export var min_zoom: float = 0.5
@export var max_zoom: float = 4.0

# --- Internal State ---
var pan_offset: Vector2 = Vector2.ZERO
var zoom_velocity: float = 0.0
var current_zoom_level: float = 1.0


func _ready():
	# Sync start zoom with the editor's camera settings
	current_zoom_level = zoom.x


func _process(delta):
	if not target:
		return

	handle_input(delta)
	update_camera_logic(delta)


func handle_input(delta):
	# 1. Manual Panning (Left / Right ONLY)
	# We use get_axis instead of get_vector to ignore Y input entirely
	var horizontal_input = Input.get_axis("pan_left", "pan_right")
	pan_offset.x += horizontal_input * pan_speed * delta

	# Clamp ONLY the X (horizontal) pan to the limit
	var limit_px = pan_limit_tiles * tile_size
	pan_offset.x = clamp(pan_offset.x, -limit_px.x, limit_px.x)

	# Force Y offset to stay at 0 so it never moves up/down from the player
	pan_offset.y = 0

	# 2. Zooming with Velocity (Remains the same)
	if Input.is_action_just_released("zoom_in"):
		zoom_velocity += zoom_sensitivity
	if Input.is_action_just_released("zoom_out"):
		zoom_velocity -= zoom_sensitivity

	zoom_velocity = clamp(zoom_velocity, -max_zoom_velocity, max_zoom_velocity)

	# 3. Recentering
	if Input.is_action_just_pressed("recenter_camera"):
		recenter_camera()


func recenter_camera():
	pan_offset = Vector2.ZERO
	current_zoom_level = 1.0
	zoom_velocity = 0.0


func update_camera_logic(delta):
	# --- Position Update ---
	var desired_pos = target.global_position + pan_offset
	global_position = global_position.lerp(desired_pos, smooth_speed * delta)

	# --- Zoom Update ---
	# Apply the velocity to the zoom level
	current_zoom_level += zoom_velocity
	current_zoom_level = clamp(current_zoom_level, min_zoom, max_zoom)

	# Bleed off velocity (Friction)
	zoom_velocity = lerp(zoom_velocity, 0.0, zoom_friction)

	# Apply to the actual Camera2D node
	var target_v = Vector2(current_zoom_level, current_zoom_level)
	zoom = zoom.lerp(target_v, smooth_speed * delta)
