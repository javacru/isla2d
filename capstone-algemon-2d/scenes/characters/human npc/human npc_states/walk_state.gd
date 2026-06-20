extends NodeState
@export var character: CharacterBody2D
@export var animated_sprite_2d: AnimatedSprite2D
@export var navigation_agent_2d: NavigationAgent2D
@export var min_speed: float = 5.0
@export var max_speed: float = 10.0
var speed: float
var _cycle_complete: bool = false

func _ready() -> void:
	navigation_agent_2d.velocity_computed.connect(on_safe_velocity_computed)
	call_deferred("character_setup")

func character_setup() -> void:
	await get_tree().physics_frame
	await get_tree().physics_frame
	set_movement_target()

func set_movement_target() -> void:
	var target_position: Vector2 = NavigationServer2D.map_get_random_point(
		navigation_agent_2d.get_navigation_map(),
		navigation_agent_2d.navigation_layers,
		false
	)
	navigation_agent_2d.target_position = target_position
	speed = randf_range(min_speed, max_speed)
	_cycle_complete = false

func update_animation(velocity: Vector2) -> void:
	if velocity.length() < min_speed:
		return
	if abs(velocity.x) > abs(velocity.y):
		if velocity.x > 0:
			animated_sprite_2d.play("run_right")
		else:
			animated_sprite_2d.play("run_left")
	else:
		if velocity.y > 0:
			animated_sprite_2d.play("run_down")
		else:
			animated_sprite_2d.play("run_up")

func _on_process(_delta: float) -> void:
	pass

func _on_physics_process(_delta: float) -> void:
	if navigation_agent_2d.is_navigation_finished():
		if not _cycle_complete:
			_cycle_complete = true
			character.current_walk_cycle += 1
			if character.current_walk_cycle < character.walk_cycles:
				set_movement_target()
			else:
				animated_sprite_2d.play("idle_down")
		return
	var next_pos: Vector2 = navigation_agent_2d.get_next_path_position()
	var velocity: Vector2 = character.global_position.direction_to(next_pos) * speed
	update_animation(velocity)
	if navigation_agent_2d.avoidance_enabled:
		navigation_agent_2d.velocity = velocity
	else:
		character.velocity = velocity
		character.move_and_slide()

func on_safe_velocity_computed(safe_velocity: Vector2) -> void:
	update_animation(safe_velocity)
	character.velocity = safe_velocity
	character.move_and_slide()

func _on_next_transitions() -> void:
	if character.player_nearby:
		transition.emit("Interact")
		return
	if character.current_walk_cycle >= character.walk_cycles:
		character.velocity = Vector2.ZERO
		transition.emit("Idle")

func _on_enter() -> void:
	animated_sprite_2d.play("idle_down")
	character.current_walk_cycle = 0
	_cycle_complete = false

func _on_exit() -> void:
	animated_sprite_2d.stop()
