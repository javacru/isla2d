extends Control
@onready var label_question = $CanvasLayer/questionsPanel/labelQuestion
@onready var label_choice1  = $CanvasLayer/choicesPanel/choice1/labelChoice1
@onready var label_choice2  = $CanvasLayer/choicesPanel/choice2/labelChoice2
@onready var label_choice3  = $CanvasLayer/choicesPanel/choice3/labelChoice3
@onready var choice1        = $CanvasLayer/choicesPanel/choice1
@onready var choice2        = $CanvasLayer/choicesPanel/choice2
@onready var choice3        = $CanvasLayer/choicesPanel/choice3
@onready var exit_btn       = $CanvasLayer/exit
var player_hp = 100
var current_index = 0
var current_answer = 0
var correct_streak = 0
var questions = []

func _ready():
	exit_btn.pressed.connect(_on_exit_pressed)
	choice1.pressed.connect(_on_choice_pressed.bind(0))
	choice2.pressed.connect(_on_choice_pressed.bind(1))
	choice3.pressed.connect(_on_choice_pressed.bind(2))
	load_questions()
	questions.shuffle()
	load_question()

func load_questions():
	questions.clear()
	var path = "res://data/" + GlobalData.battle_file
	print("Loading: ", path)
	var file = FileAccess.open(path, FileAccess.READ)
	if file == null:
		print("ERROR: Could not open ", path)
		return
	var json_text = file.get_as_text()
	file.close()
	var json = JSON.new()
	var error = json.parse(json_text)
	if error != OK:
		print("ERROR: Failed to parse ", path)
		return
	var data = json.get_data()
	if data:
		questions += data
	print("Total questions loaded: ", questions.size())

func load_question():
	if current_index >= questions.size():
		label_question.text = "Out of questions!\nYou lose!"
		disable_choices()
		return
	var q = questions[current_index]
	label_question.text = q["question"]
	label_choice1.text  = q["choices"][0]
	label_choice2.text  = q["choices"][1]
	label_choice3.text  = q["choices"][2]
	current_answer      = q["correct"]

func _on_choice_pressed(index: int):
	if index == current_answer:
		correct_streak += 1
		print("Correct! Streak: ", correct_streak)
		if correct_streak >= 3:
			win_battle()
			return
	else:
		correct_streak = 0
		player_hp -= 20
		player_hp = max(player_hp, 0)
		print("Wrong! Player HP: ", player_hp)
		if player_hp <= 0:
			lose_battle()
			return
	current_index += 1
	await get_tree().create_timer(0.4).timeout
	load_question()

func win_battle():
	disable_choices()
	label_question.text = "You won!\nReturning..."
	await get_tree().create_timer(1.0).timeout
	GlobalData.slime_defeated = true
	GlobalData.algemons_defeated += 1
	await SaveManager.save()  # ✅ wait for Firebase to finish
	get_tree().change_scene_to_file(GlobalData.last_scene)

func lose_battle():
	disable_choices()
	label_question.text = "You lost!"
	await get_tree().create_timer(1.0).timeout
	GlobalData.slime_defeated = false
	await SaveManager.save()  # ✅ wait for Firebase to finish
	get_tree().change_scene_to_file(GlobalData.last_scene)

func disable_choices():
	choice1.disabled = true
	choice2.disabled = true
	choice3.disabled = true

func _on_exit_pressed():
	GlobalData.slime_defeated = false
	get_tree().change_scene_to_file(GlobalData.last_scene)
