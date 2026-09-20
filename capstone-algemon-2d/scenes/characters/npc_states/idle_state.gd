extends NodeState

@export var character: CharacterBody2D
@export var animated_sprite_2d: AnimatedSprite2D
@export var idle_state_time_interval: float = 5.0

@onready var idle_state_timer: Timer = Timer.new()
var idle_state_timeout: bool = false

func _ready() -> void:
	_resolve_refs()
	idle_state_timer.wait_time = idle_state_time_interval
	idle_state_timer.timeout.connect(on_idle_state_timeout)
	add_child(idle_state_timer)

func _on_process(_delta: float) -> void:
	pass

func _on_physics_process(_delta: float) -> void:
	pass

func _on_next_transitions() -> void:
	if idle_state_timeout:
		transition.emit("Walk")

func _on_enter() -> void:
	_resolve_refs()
	if animated_sprite_2d == null:
		return
	animated_sprite_2d.play("idle")
	idle_state_timeout = false
	idle_state_timer.start()

func _on_exit() -> void:
	if animated_sprite_2d:
		animated_sprite_2d.stop()
	idle_state_timer.stop()

func on_idle_state_timeout() -> void:
	idle_state_timeout = true

func _resolve_refs() -> void:
	if character == null:
		character = get_parent().get_parent() as CharacterBody2D
	if animated_sprite_2d == null and character:
		animated_sprite_2d = character.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
