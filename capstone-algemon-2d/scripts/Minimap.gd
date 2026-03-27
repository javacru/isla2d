extends SubViewportContainer

@export var radius: float = 80.0

func _ready():
	$SubViewport.world_2d = get_tree().root.world_2d
	custom_minimum_size = Vector2(radius * 2, radius * 2)
	size = Vector2(radius * 2, radius * 2)
	$SubViewport.size = Vector2i(int(radius * 2), int(radius * 2))
	stretch = true  # ← make sure viewport stretches to fill container

func _draw():
	draw_arc(Vector2(radius, radius), radius, 0, TAU, 64, Color(0.2, 0.2, 0.2), 3.0)

func _input(_event):  # ← prefix with underscore to fix warning
	set_process_input(false)
