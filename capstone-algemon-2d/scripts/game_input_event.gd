class_name GameInputEvents

static func movement_input() -> Vector2:
	var direction := Vector2.ZERO
	direction.x = Input.get_action_strength("run_right") - Input.get_action_strength("run_left")
	direction.y = Input.get_action_strength("run_down") - Input.get_action_strength("run_up")
	return direction

static func is_sprint_input() -> bool:
	return Input.is_action_pressed("sprint")

static func is_movement_input() -> bool:
	return movement_input() != Vector2.ZERO
