extends Camera2D

@export var zoom_level: float = 5.0

func _ready():
	zoom = Vector2(2.0 / zoom_level, 2.0 / zoom_level)

func _process(_delta):
	var player = get_tree().get_first_node_in_group("player")
	if player:
		global_position = player.global_position
