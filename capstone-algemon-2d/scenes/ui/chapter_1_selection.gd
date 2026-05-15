extends Control

@onready var addition = $chapterPanel/"Addition island"
@onready var subtraction = $chapterPanel/"Subtraction island"
@onready var multiplication = $chapterPanel/"Multiplication island"
@onready var division = $chapterPanel/"Division island"
@onready var play_button = $chapterPanel/PlayButton
@onready var back_button = $chapterPanel/BackButton
@onready var guide_label = $chapterPanel/GuideLabel

var selected_island = ""
var island_buttons = []

func _ready():
	island_buttons = [addition, subtraction, multiplication, division]
	play_button.disabled = false
	guide_label.text = ""

	addition.pressed.connect(_on_island_pressed.bind(addition, "Addition"))
	subtraction.pressed.connect(_on_island_pressed.bind(subtraction, "Subtraction"))
	multiplication.pressed.connect(_on_island_pressed.bind(multiplication, "Multiplication"))
	division.pressed.connect(_on_island_pressed.bind(division, "Division"))

	play_button.pressed.connect(_on_play_pressed)
	back_button.pressed.connect(_on_back_pressed)

func _on_island_pressed(button: Button, island_name: String):
	if button.button_pressed:
		# Untoggle all others
		for b in island_buttons:
			if b != button:
				b.button_pressed = false
		selected_island = island_name
		guide_label.text = ""
		_reset_highlights()
	else:
		# Deselect
		selected_island = ""
		guide_label.text = ""
		_reset_highlights()

func _on_play_pressed():
	if selected_island == "":
		guide_label.text = "Please choose an island first!"
		_flash_buttons()
		return
	
	var island_scenes = {
		"Addition": "res://scenes/objects/Maps/islands/addition_island.tscn",
		"Subtraction": "res://scenes/objects/Maps/islands/subtraction_island.tscn",
		"Multiplication": "res://scenes/objects/Maps/islands/multiplication_island.tscn",
		"Division": "res://scenes/objects/Maps/islands/division_island.tscn"
	}
	
	var scene_path = island_scenes[selected_island]
	TransitionManager.fade_to(scene_path)

func _flash_buttons():
	for b in island_buttons:
		var tween = create_tween()
		tween.tween_property(b, "modulate", Color(1, 0.3, 0.3), 0.15)
		tween.tween_property(b, "modulate", Color(1, 1, 1), 0.15)
		tween.tween_property(b, "modulate", Color(1, 0.3, 0.3), 0.15)
		tween.tween_property(b, "modulate", Color(1, 1, 1), 0.15)

func _reset_highlights():
	for b in island_buttons:
		b.modulate = Color(1, 1, 1)

func _on_back_pressed():
	hide()
	selected_island = ""
	guide_label.text = ""
	_reset_highlights()
	for b in island_buttons:
		b.button_pressed = false
	var signage = get_tree().get_nodes_in_group("signage")
	if signage.size() > 0:
		signage[0].on_chapter_closed()
