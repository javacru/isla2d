extends NodeState
@export var character: CharacterBody2D
@export var animated_sprite_2d: AnimatedSprite2D

func _on_process(_delta: float) -> void:
	pass

func _on_physics_process(_delta: float) -> void:
	var player = get_tree().get_first_node_in_group("player")
	if player:
		var direction = (player.global_position - character.global_position).normalized()
		face_player(direction)
	character.velocity = Vector2.ZERO

func face_player(direction: Vector2) -> void:
	if abs(direction.x) > abs(direction.y):
		if direction.x > 0:
			animated_sprite_2d.play("idle_right")
		else:
			animated_sprite_2d.play("idle_left")
	else:
		if direction.y > 0:
			animated_sprite_2d.play("idle_down")
		else:
			animated_sprite_2d.play("idle_up")

func _on_next_transitions() -> void:
	if not character.player_nearby:
		transition.emit("Idle")

func _on_enter() -> void:
	character.velocity = Vector2.ZERO

func _on_exit() -> void:
	animated_sprite_2d.stop()
