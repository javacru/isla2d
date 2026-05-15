# dynamic_light.gd
extends PointLight2D

@export var activation_distance: float = 100.0

var player: Node2D = null

func _ready():
	player = get_tree().get_first_node_in_group("player")
	enabled = false
	# check every 0.2 seconds instead of every frame
	var timer = Timer.new()
	add_child(timer)
	timer.wait_time = 0.2
	timer.timeout.connect(_check_distance)
	timer.start()

func _check_distance():
	if player == null:
		return
	var distance = global_position.distance_to(player.global_position)
	enabled = distance <= activation_distance
