extends NodeState

@export var character: CharacterBody2D
@export var animated_sprite_2d: AnimatedSprite2D
@export var navigation_agent_2d: NavigationAgent2D
@export var chase_speed: float = 40.0

var player: Node2D = null

func _on_enter() -> void:
	player = get_tree().get_first_node_in_group("player")
	animated_sprite_2d.speed_scale = 2.0
	animated_sprite_2d.play("walk")

func _on_physics_process(_delta: float) -> void:
	if player == null:
		return

	navigation_agent_2d.target_position = player.global_position

	if navigation_agent_2d.is_navigation_finished():
		return

	var next_pos: Vector2 = navigation_agent_2d.get_next_path_position()
	var direction: Vector2 = character.global_position.direction_to(next_pos)
	var velocity: Vector2 = direction * chase_speed

	if navigation_agent_2d.avoidance_enabled:
		navigation_agent_2d.velocity = velocity
	else:
		character.velocity = velocity
		character.move_and_slide()

func _on_next_transitions() -> void:
	if not character.is_chasing:
		transition.emit("Walk")

func _on_exit() -> void:
	animated_sprite_2d.speed_scale = 1.0
	character.velocity = Vector2.ZERO

func _on_process(_delta: float) -> void:
	pass
