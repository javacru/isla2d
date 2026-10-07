extends Control

@onready var pages := [
	$Panel/Algemons,
	$Panel/Badges,
	$Panel/Controls,
	$Panel/Characters,
	$"Panel/Quiz combat",
	$Panel/Quiz
]

@onready var right_button: Button = $Panel/RightButton
@onready var left_button: Button = $Panel/LeftButton
@onready var back = $Panel/BackButton

var current_index := 0

func _ready() -> void:
	right_button.pressed.connect(_on_right_pressed)
	left_button.pressed.connect(_on_left_pressed)
	_update_pages()

func _on_right_pressed() -> void:
	current_index = (current_index + 1) % pages.size()
	_update_pages()

func _on_left_pressed() -> void:
	current_index = (current_index - 1 + pages.size()) % pages.size()
	_update_pages()
	
func _on_back_button_pressed() -> void:
	visible = false
	
func _update_pages() -> void:
	for i in pages.size():
		pages[i].visible = (i == current_index)
