extends Control

@onready var star1       = $Panel/HBoxContainer/Star1
@onready var star2       = $Panel/HBoxContainer/Star2
@onready var star3       = $Panel/HBoxContainer/Star3
@onready var label_time     = $Panel/LabelTime
@onready var label_accuracy = $Panel/LabelAccuracy

func _ready():
	TransitionManager.fade_in()

	var stars    = GlobalData.island_stars
	var accuracy = 0.0
	if GlobalData.island_total_questions > 0:
		accuracy = float(GlobalData.island_correct_answers) / float(GlobalData.island_total_questions) * 100.0

	var minutes = int(GlobalData.island_time) / 60
	var seconds = int(GlobalData.island_time) % 60

	star1.visible = stars >= 1
	star2.visible = stars >= 2
	star3.visible = stars >= 3

	label_time.text     = "Time: %02d:%02d" % [minutes, seconds]
	label_accuracy.text = "Accuracy: %.0f%%" % accuracy

func _on_return_button_pressed():
	TransitionManager.fade_to("res://scenes/objects/Maps/Numerina Village/safe_zone.tscn")

#var easy_addling_defeated_count: int = 0
#var medium_addling_defeated_count: int = 0
#var hard_addling_defeated_count: int = 0
