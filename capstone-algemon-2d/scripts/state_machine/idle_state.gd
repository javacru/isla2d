extends NodeState

@export var player: Player
@export var animated_sprite_2d: AnimatedSprite2D
var direction: Vector2

func _on_process(delta: float) -> void:
	# Stamina regen here instead, separate from physics
	player.stamina += player.stamina_regen * delta
	player.stamina = min(player.stamina, player.max_stamina)
	if player.stamina >= 30.0:
		player.can_sprint = true

	var hud = get_tree().get_first_node_in_group("hud")
	if hud:
		hud.update_stamina(player.stamina / player.max_stamina)

func _on_physics_process(_delta: float) -> void:
	direction = GameInputEvents.movement_input()
	if direction == Vector2.DOWN:
		animated_sprite_2d.play("idle_down")
	elif direction == Vector2.LEFT:
		animated_sprite_2d.play("idle_left")
	elif direction == Vector2.RIGHT:
		animated_sprite_2d.play("idle_right")
	elif direction == Vector2.UP:
		animated_sprite_2d.play("idle_up")
	else:
		animated_sprite_2d.play("idle_down")

func _on_next_transitions() -> void:
	if GameInputEvents.is_movement_input():
		transition.emit("run")

func _on_enter() -> void:
	pass

func _on_exit() -> void:
	animated_sprite_2d.stop()
