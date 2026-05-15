extends NodeState

@export var player: Player
@export var animated_sprite_2d: AnimatedSprite2D

var direction: Vector2

func _on_process(delta: float) -> void:
	player.stamina += player.stamina_regen * delta
	player.stamina = min(player.stamina, player.max_stamina)
	if player.stamina >= 30.0:
		player.can_sprint = true
	var hud = get_tree().get_first_node_in_group("hud")
	if hud:
		hud.update_stamina(player.stamina / player.max_stamina)

func _on_physics_process(_delta: float) -> void:
	direction = GameInputEvents.movement_input()

	if direction != Vector2.ZERO:
		player.player_direction = direction

	# use last known direction for idle animation
	var last_dir = player.player_direction

	if abs(last_dir.x) > abs(last_dir.y):
		if last_dir.x > 0:
			animated_sprite_2d.play("idle_right")
		else:
			animated_sprite_2d.play("idle_left")
	else:
		if last_dir.y > 0:
			animated_sprite_2d.play("idle_down")
		else:
			animated_sprite_2d.play("idle_up")

func _on_next_transitions() -> void:
	if GameInputEvents.is_movement_input():
		transition.emit("run")
	if Input.is_action_just_pressed("attack"):
		transition.emit("Attack")

func _on_enter() -> void:
	pass

func _on_exit() -> void:
	animated_sprite_2d.stop()
