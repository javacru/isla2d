extends Control

@onready var fill = $Fill
@onready var bg = $BG

var bar_width: float = 200.0
var bar_height: float = 16.0

func _ready():
	add_to_group("hud")
	bg.size = Vector2(bar_width, bar_height)
	bg.color = Color(0.2, 0.2, 0.2)
	fill.size = Vector2(bar_width, bar_height)
	fill.color = Color(0.2, 0.8, 0.2)

func update_stamina(ratio: float):
	fill.size.x = bar_width * ratio

	# Change color based on stamina level
	if ratio > 0.5:
		fill.color = Color(0.2, 0.8, 0.2)   # green
	elif ratio > 0.25:
		fill.color = Color(0.9, 0.7, 0.1)   # yellow
	else:
		fill.color = Color(0.9, 0.2, 0.1)   # red
