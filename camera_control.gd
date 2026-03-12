extends Camera2D

@export_group("Zoom Settings")
@export var zoom_speed: float = 0.25
@export var zoom_smoothing: float = 10.0
@export var min_zoom: float = 0.01

@export_group("Keyboard Zoom Settings")
@export var keyboard_zoom_speed: float = 2.0 # Speed for Q/E keys

var target_zoom: float = 1.0
var touches = { }
var last_touch_distance: float = 0.0


func _ready() -> void:
	target_zoom = zoom.x


func _unhandled_input(event: InputEvent) -> void:
	# 1. Mouse Panning (Left or Middle Click)
	if event is InputEventMouseMotion:
		if event.button_mask & MOUSE_BUTTON_MASK_LEFT or event.button_mask & MOUSE_BUTTON_MASK_MIDDLE:
			position -= event.relative / zoom

	# 2. Mouse Zoom (Scroll Wheel)
	if event is InputEventMouseButton:
		if event.is_pressed():
			if event.button_index == MOUSE_BUTTON_WHEEL_UP:
				target_zoom += zoom_speed * target_zoom
			elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				target_zoom -= zoom_speed * target_zoom
			target_zoom = max(target_zoom, min_zoom)

	# 3. Touch Input (1-finger Pan & 2-finger Pinch)
	if event is InputEventScreenTouch:
		if event.pressed:
			touches[event.index] = event.position
		else:
			touches.erase(event.index)
			last_touch_distance = 0.0

	if event is InputEventScreenDrag:
		touches[event.index] = event.position

		# Single finger: Pan
		if touches.size() == 1:
			position -= event.relative / zoom

		# Two fingers: Pinch Zoom + Pan
		elif touches.size() == 2:
			var touch_points = touches.values()
			var current_dist = touch_points[0].distance_to(touch_points[1])

			if last_touch_distance > 0:
				var zoom_delta = current_dist / last_touch_distance
				target_zoom *= zoom_delta
				target_zoom = max(target_zoom, min_zoom)

			last_touch_distance = current_dist
			position -= event.relative / zoom / 2.0


func _process(delta: float) -> void:
	# 4. Keyboard Zoom (Q to zoom in, E to zoom out)
	if Input.is_physical_key_pressed(KEY_E):
		target_zoom += keyboard_zoom_speed * target_zoom * delta
	if Input.is_physical_key_pressed(KEY_Q):
		target_zoom -= keyboard_zoom_speed * target_zoom * delta

	target_zoom = max(target_zoom, min_zoom)

	# 5. Smooth Interpolation
	# We calculate the mouse pivot to ensure zoom stays centered on the cursor
	var new_zoom_val = lerp(zoom.x, target_zoom, zoom_smoothing * delta)

	var pivot_before = get_local_mouse_position()
	zoom = Vector2(new_zoom_val, new_zoom_val)
	var pivot_after = get_local_mouse_position()

	# This offset adjustment keeps the camera focused on the pivot point
	position += (pivot_before - pivot_after)
