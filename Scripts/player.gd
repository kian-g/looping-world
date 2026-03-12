extends CharacterBody2D

const SPEED = 300.0


func _physics_process(_delta: float) -> void:
	# Get the input direction and handle the movement/deceleration.
	var direction := Input.get_axis("move_left", "move_right")
	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	move_and_slide()


func _on_chunk_manager_chunk_changed(new_chunk_id: int) -> void:
	print("Player in chunk: ", new_chunk_id)
