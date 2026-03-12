extends Control

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("open_mini_map"):
		visible = !visible
