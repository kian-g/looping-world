extends CharacterBody2D

@export var speed = 300.0
@export var jump_velocity = -400.0

@export var buffer_timer: Timer
@export var coyote_timer: Timer

signal mine(global_mouse_pos: Vector2, damage: int)

var gravity: int = ProjectSettings.get_setting("physics/2d/default_gravity")
var was_on_floor: bool = false


func _physics_process(delta: float) -> void:
	# apply gravity & coyote logic
	if not is_on_floor():
		velocity.y += gravity * delta
		if was_on_floor and velocity.y >= 0:
			coyote_timer.start()

	was_on_floor = is_on_floor()

	# manage the jump buffer
	# if the jump button is held, we keep the buffer timer active/refreshed
	if Input.is_action_pressed("jump"):
		buffer_timer.start()

	# handle jump
	if not buffer_timer.is_stopped():
		if is_on_floor() or not coyote_timer.is_stopped():
			execute_jump()

	var direction := Input.get_axis("move_left", "move_right")
	if direction:
		velocity.x = direction * speed
	else:
		velocity.x = move_toward(velocity.x, 0, speed)

	move_and_slide()


func execute_jump() -> void:
	velocity.y = jump_velocity
	buffer_timer.stop()
	coyote_timer.stop() # ensure player can't jump again mid-air


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("mine_block"):
		mine_block(get_global_mouse_position())


func mine_block(pos: Vector2) -> void:
	mine.emit(pos, 10)
