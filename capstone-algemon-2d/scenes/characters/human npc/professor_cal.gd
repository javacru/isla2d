extends NonPlayableCharacter

var player_nearby: bool = false

func _ready() -> void:
	walk_cycles = randi_range(min_walk_cycle, max_walk_cycle)
	$DetectionArea.body_entered.connect(_on_detection_entered)
	$DetectionArea.body_exited.connect(_on_detection_exited)
	
func _on_detection_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_nearby = true

func _on_detection_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_nearby = false
