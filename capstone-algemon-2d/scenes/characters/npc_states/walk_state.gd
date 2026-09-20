extends NodeState

@export var character: CharacterBody2D
@export var animated_sprite_2d: AnimatedSprite2D
@export var navigation_agent_2d: NavigationAgent2D
@export var min_speed: float = 5.0
@export var max_speed: float = 10.0

var speed: float
var _cycle_complete: bool = false

func _ready() -> void:
	_resolve_refs()
	if navigation_agent_2d:
		navigation_agent_2d.velocity_computed.connect(on_safe_velocity_computed)
	call_deferred("character_setup")

func character_setup() -> void:
	await get_tree().physics_frame
	await get_tree().physics_frame
	_resolve_refs()
	if navigation_agent_2d == null:
		return
	set_movement_target()

func set_movement_target() -> void:
	if navigation_agent_2d == null:
		return
	var target_position: Vector2 = NavigationServer2D.map_get_random_point(
		navigation_agent_2d.get_navigation_map(),
		navigation_agent_2d.navigation_layers,
		false
	)
	navigation_agent_2d.target_position = target_position
	speed = randf_range(min_speed, max_speed)
	_cycle_complete = false

func _on_process(_delta: float) -> void:
	pass

func _on_physics_process(_delta: float) -> void:
	_resolve_refs()
	if character == null or animated_sprite_2d == null or navigation_agent_2d == null:
		return
	if navigation_agent_2d.is_navigation_finished():
		if not _cycle_complete:
			_cycle_complete = true
			character.current_walk_cycle += 1
			if character.current_walk_cycle < character.walk_cycles:
				set_movement_target()
		return
	var target_position: Vector2 = navigation_agent_2d.get_next_path_position()
	var target_direction: Vector2 = character.global_position.direction_to(target_position)
	var velocity: Vector2 = target_direction * speed
	if navigation_agent_2d.avoidance_enabled:
		animated_sprite_2d.flip_h = velocity.x < 0
		navigation_agent_2d.velocity = velocity
	else:
		character.velocity = velocity
		character.move_and_slide()

func on_safe_velocity_computed(safe_velocity: Vector2) -> void:
	if character == null or animated_sprite_2d == null:
		return
	animated_sprite_2d.flip_h = safe_velocity.x < 0
	character.velocity = safe_velocity
	character.move_and_slide()

func _on_next_transitions() -> void:
	if character == null:
		return
	if character.is_chasing:          # ← check chase FIRST
		transition.emit("Chase")
		return                         # ← stop checking further
	if character.current_walk_cycle >= character.walk_cycles:
		character.velocity = Vector2.ZERO
		transition.emit("Idle")

func _on_enter() -> void:
	_resolve_refs()
	if character == null or animated_sprite_2d == null:
		return
	animated_sprite_2d.play("walk")
	character.current_walk_cycle = 0
	_cycle_complete = false

func _on_exit() -> void:
	if animated_sprite_2d:
		animated_sprite_2d.stop()

func _resolve_refs() -> void:
	if character == null:
		character = get_parent().get_parent() as CharacterBody2D
	if character == null:
		return
	if animated_sprite_2d == null:
		animated_sprite_2d = character.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	if navigation_agent_2d == null:
		navigation_agent_2d = character.get_node_or_null("NavigationAgent2D") as NavigationAgent2D
