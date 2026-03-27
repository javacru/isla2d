extends SubViewportContainer

@export var radius: float = 80.0  # size of the minimap circle

func _ready():
	# Size the container
	custom_minimum_size = Vector2(radius * 2, radius * 2)
	size = Vector2(radius * 2, radius * 2)

	# Match SubViewport size
	$SubViewport.size = Vector2i(int(radius * 2), int(radius * 2))

func _draw():
	# Draw circle border
	draw_arc(Vector2(radius, radius), radius, 0, TAU, 64, Color(0.2, 0.2, 0.2), 3.0)

func _input(event):
	# Prevent minimap from stealing input
	set_process_input(false)
