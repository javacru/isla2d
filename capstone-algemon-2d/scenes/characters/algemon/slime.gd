extends NonPlayableCharacter

@export var question_file: String = "subtraction.json"  # ← change per enemy in Inspector
var player_nearby: bool = false
var is_defeated: bool = false

func _ready() -> void:
	add_to_group("slime")
	walk_cycles = randi_range(min_walk_cycle, max_walk_cycle)
	$Hurtbox.body_entered.connect(_on_body_entered)
	$Hurtbox.body_exited.connect(_on_body_exited)
	$InteractLabel.visible = false

func _process(_delta) -> void:
	if player_nearby and Input.is_action_just_pressed("attack"):
		GlobalData.last_position = get_tree().get_first_node_in_group("player").global_position
		GlobalData.last_scene = "res://scenes/safe_zone.tscn"
		GlobalData.slime_position = global_position
		GlobalData.slime_defeated = false
		GlobalData.question_file = question_file  # ← passes the right file to battle scene
		get_tree().change_scene_to_file("res://scenes/test/battle_scene.tscn")

func defeat():
	is_defeated = true
	hide()
	$Hurtbox/CollisionShape2D.disabled = true
	$InteractLabel.visible = false
	set_process(false)
	set_physics_process(false)

func _on_body_entered(body) -> void:
	if body.is_in_group("player") and not is_defeated:
		player_nearby = true
		$InteractLabel.visible = true

func _on_body_exited(body) -> void:
	if body.is_in_group("player"):
		player_nearby = false
		$InteractLabel.visible = false
