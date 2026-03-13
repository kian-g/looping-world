extends Camera2D

# --- Configuration ---
@export_group("Targeting")
@export var target: Node2D
@export var smooth_speed: float = 10.0

@export_group("Debug/Override")
## If enabled: limits are ignored, smoothing is disabled, and Y-panning is allowed.
@export var ignore_constraints: bool = false
@export var debug_zoom_step: float = 0.05

@export_group("Panning")
@export var tile_size: Vector2 = Vector2(16, 16)
@export var pan_limit_tiles: Vector2 = Vector2(10, 10)
@export var pan_speed: float = 400.0
@export var mouse_sensitivity: float = 1.0

@export_group("Zoom")
@export var zoom_sensitivity: float = 0.1
@export var zoom_friction: float = 0.1
@export var max_zoom_velocity: float = 0.3
@export var min_zoom: float = 0.5
@export var max_zoom: float = 4.0

# --- Internal State ---
var pan_offset: Vector2 = Vector2.ZERO
var zoom_velocity: float = 0.0
var current_zoom_level: float = 1.0
var is_dragging: bool = false


func _ready() -> void:
	current_zoom_level = zoom.x
	min_zoom = max(min_zoom, 0.01)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_MIDDLE:
			is_dragging = event.pressed
			Input.set_default_cursor_shape(Input.CURSOR_DRAG if is_dragging else Input.CURSOR_ARROW)

		if event.is_pressed():
			if ignore_constraints:
				if event.button_index == MOUSE_BUTTON_WHEEL_UP:
					current_zoom_level += debug_zoom_step
				elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
					current_zoom_level -= debug_zoom_step
			else:
				if event.button_index == MOUSE_BUTTON_WHEEL_UP:
					zoom_velocity += zoom_sensitivity
				elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
					zoom_velocity -= zoom_sensitivity

	if event is InputEventMouseMotion and is_dragging:
		var drag_move = -event.relative * mouse_sensitivity / max(zoom.x, 0.001)
		pan_offset += drag_move


func _process(delta: float) -> void:
	if not is_instance_valid(target):
		return

	handle_manual_panning(delta)
	apply_constraints_and_velocity()
	update_camera_logic(delta)


func handle_manual_panning(delta: float) -> void:
	var input_dir = Input.get_vector("pan_left", "pan_right", "pan_up", "pan_down")
	pan_offset += input_dir * pan_speed * delta

	if Input.is_action_just_pressed("recenter_camera"):
		recenter_camera()


func apply_constraints_and_velocity() -> void:
	if ignore_constraints:
		current_zoom_level = clamp(current_zoom_level, 0.01, 50.0)
		zoom_velocity = 0.0
	else:
		# --- SAFETY: LOCK Y-AXIS AND CLAMP X-AXIS ---
		var limit_px = pan_limit_tiles * tile_size
		pan_offset.x = clamp(pan_offset.x, -limit_px.x, limit_px.x)
		pan_offset.y = 0.0 # Force Y offset to zero in gameplay mode

		current_zoom_level = clamp(current_zoom_level, min_zoom, max_zoom)
		zoom_velocity = clamp(zoom_velocity, -max_zoom_velocity, max_zoom_velocity)


func recenter_camera() -> void:
	pan_offset = Vector2.ZERO
	current_zoom_level = 1.0
	zoom_velocity = 0.0


func update_camera_logic(delta: float) -> void:
	var desired_pos = target.global_position + pan_offset

	if ignore_constraints:
		global_position = desired_pos
		zoom = Vector2(current_zoom_level, current_zoom_level)
	else:
		var weight = 1.0 - exp(-smooth_speed * delta)
		global_position = global_position.lerp(desired_pos, weight)

		current_zoom_level += zoom_velocity
		zoom_velocity = lerp(zoom_velocity, 0.0, zoom_friction)

		var target_zoom_v = Vector2(current_zoom_level, current_zoom_level)
		zoom = zoom.lerp(target_zoom_v, weight)
