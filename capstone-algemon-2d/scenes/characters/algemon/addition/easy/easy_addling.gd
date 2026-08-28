extends NonPlayableCharacter

## Tells the battle scene which question file to use.
@export var add_file: String = "addition/easy_addition"
## Saves this enemy's path so it can stay defeated after battle.
@export var algemon_id: String = ""

var player_nearby: bool = false
var is_defeated: bool = false
var is_chasing: bool = false

## Sets up this enemy and hides it if it was already defeated.
func _ready() -> void:
	algemon_id = str(get_path())
	algemon_id = str(get_path())
	add_to_group("algemon")
	walk_cycles = randi_range(min_walk_cycle, max_walk_cycle)
	$Hurtbox.body_entered.connect(_on_body_entered)
	$Hurtbox.body_exited.connect(_on_body_exited)
	$DetectionArea.body_entered.connect(_on_detection_entered)
	$DetectionArea.body_exited.connect(_on_detection_exited)
	$InteractLabel.visible = false
	if algemon_id in GlobalData.defeated_algemon_ids:
		is_defeated = true
		_hide_defeated()

## Starts battle when the player attacks nearby.
func _process(_delta) -> void:
	if is_defeated:
		return
	if player_nearby and Input.is_action_just_pressed("attack"):
		var player = get_tree().get_first_node_in_group("player")
		if player:
			GlobalData.last_position = player.global_position
		GlobalData.last_scene = get_tree().current_scene.scene_file_path
		GlobalData.battle_return_scene = get_tree().current_scene.scene_file_path
		GlobalData.algemon_position = global_position
		GlobalData.algemon_defeated = false
		GlobalData.battle_file = add_file
		GlobalData.algemon_path = str(get_path())
		TransitionManager.fade_to_battle("res://scenes/characters/algemon/addition/addition_battle_scene.tscn")

## Marks this enemy defeated and saves it.
func defeat() -> void:
	if is_defeated:
		return
	is_defeated = true
	_hide_defeated() 
	GlobalData.algemon_defeated_count += 1
	GlobalData.easy_addling_defeated_count +=1 #for defeating an addling so quest could progress
	if algemon_id not in GlobalData.defeated_algemon_ids:
		GlobalData.defeated_algemon_ids.append(algemon_id)
	SaveManager.save()
## Hides this enemy and turns off its touch areas.
func _hide_defeated() -> void:
	hide()
	$Spacing.set_deferred("disabled", true)
	$Hurtbox.set_deferred("monitoring", false)
	$Hurtbox.set_deferred("monitorable", false)
	$DetectionArea.set_deferred("monitoring", false)
	$InteractLabel.visible = false
	set_process(false)
	set_physics_process(false)
	set_deferred("process_mode", Node.PROCESS_MODE_DISABLED)

func _on_detection_entered(body: Node2D) -> void:
	if body.is_in_group("player") and not is_defeated:
		is_chasing = true

func _on_detection_exited(body: Node2D) -> void:
	if body.is_in_group("player") and not is_defeated:
		is_chasing = false

func _on_body_entered(body) -> void:
	if body.is_in_group("player") and not is_defeated:
		player_nearby = true
		$InteractLabel.visible = true

func _on_body_exited(body) -> void:
	if body.is_in_group("player") and not is_defeated:
		player_nearby = false
		$InteractLabel.visible = false
