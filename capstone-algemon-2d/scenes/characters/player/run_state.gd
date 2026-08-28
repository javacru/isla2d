extends NodeState

@export var player: Player
@export var animated_sprite_2d: AnimatedSprite2D
## Sets normal walking speed.
@export var speed: int = 60
## Sets faster movement when sprinting.
@export var sprint_speed: int = 110

@onready var walking_sound: AudioStreamPlayer = $"../../walking sound"

## Moves the player, handles sprint stamina, and plays run animations.
func _on_physics_process(delta: float) -> void:
	# Sprint only if stamina available
	var is_sprinting = GameInputEvents.is_sprint_input() and player.can_sprint and player.stamina > 0
	var current_speed: int = sprint_speed if is_sprinting else speed

	# Drain or regen stamina
	if is_sprinting:
		player.stamina -= player.stamina_drain * delta
		player.stamina = max(player.stamina, 0.0)
		if player.stamina == 0.0:
			player.can_sprint = false
	else:
		player.stamina += player.stamina_regen * delta
		player.stamina = min(player.stamina, player.max_stamina)
		if player.stamina >= 30.0:
			player.can_sprint = true

	# Update stamina bar UI
	var hud = get_tree().get_first_node_in_group("hud")
	if hud:
		hud.update_stamina(player.stamina / player.max_stamina)

	var direction: Vector2 = GameInputEvents.movement_input().normalized()
	if direction != Vector2.ZERO:
		if !walking_sound.playing:
			walking_sound.play()
		if abs(direction.x) > abs(direction.y):
			if direction.x > 0:
				animated_sprite_2d.play("run_right")
			else:
				animated_sprite_2d.play("run_left")
		else:
			if direction.y > 0:
				animated_sprite_2d.play("run_down")
			else:
				animated_sprite_2d.play("run_up")
		player.player_direction = direction
	else:
		if walking_sound.playing:
			walking_sound.stop()

	player.velocity = direction * current_speed
	player.move_and_slide()

## Changes to idle or attack when movement input changes.
func _on_next_transitions() -> void:
	if !GameInputEvents.is_movement_input():
		transition.emit("Idle")
	if Input.is_action_just_pressed("attack"):
		transition.emit("Attack")
func _on_enter() -> void:
	pass

## Stops movement sounds when leaving this state.
func _on_exit() -> void:
	animated_sprite_2d.stop()
	if walking_sound.playing:
		walking_sound.stop()
