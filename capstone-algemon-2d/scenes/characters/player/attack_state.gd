# attack.gd
extends NodeState

@export var player: Player
@export var animated_sprite_2d: AnimatedSprite2D

func _on_enter() -> void:
	# play attack animation based on last known direction
	var dir = player.player_direction
	
	if abs(dir.x) > abs(dir.y):
		if dir.x > 0:
			animated_sprite_2d.play("attack_right")
		else:
			animated_sprite_2d.play("attack_left")
	else:
		if dir.y > 0:
			animated_sprite_2d.play("attack_down")
		else:
			animated_sprite_2d.play("attack_up")
	
	# wait for animation to finish then transition back
	animated_sprite_2d.animation_finished.connect(_on_animation_finished, CONNECT_ONE_SHOT)

func _on_animation_finished():
	transition.emit("Idle")

func _on_exit() -> void:
	animated_sprite_2d.stop()

func _on_next_transitions() -> void:
	pass

func _on_physics_process(_delta: float) -> void:
	pass

func _on_process(_delta: float) -> void:
	pass
