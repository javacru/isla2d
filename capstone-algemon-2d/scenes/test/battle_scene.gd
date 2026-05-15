extends Control

# UI Nodes
@onready var label_question = $VBoxContainer/CanvasLayer/questionsPanel/labelQuestion
@onready var label_choice1  = $VBoxContainer/CanvasLayer/choicesPanel/choice1/labelChoice1
@onready var label_choice2  = $VBoxContainer/CanvasLayer/choicesPanel/choice2/labelChoice2
@onready var label_choice3  = $VBoxContainer/CanvasLayer/choicesPanel/choice3/labelChoice3
@onready var choice1        = $VBoxContainer/CanvasLayer/choicesPanel/choice1
@onready var choice2        = $VBoxContainer/CanvasLayer/choicesPanel/choice2
@onready var choice3        = $VBoxContainer/CanvasLayer/choicesPanel/choice3
@onready var exit_btn       = $VBoxContainer/CanvasLayer/choicesPanel/exit
@onready var hp_bar         = $VBoxContainer/CanvasLayer/choicesPanel/hpPanel/hpBar
@onready var label_hp       = $VBoxContainer/CanvasLayer/choicesPanel/hpPanel/hpBar/labelHP
@onready var slime_hp_bar   = $VBoxContainer/CanvasLayer/questionsPanel/slimeHpPanel/slimeHpBar
@onready var label_slime_hp = $VBoxContainer/CanvasLayer/questionsPanel/slimeHpPanel/slimeHpBar/labelSlimeHP
@onready var timer_bar      = $VBoxContainer/CanvasLayer/choicesPanel/hpPanel/hpBar/TimerBar

# Battle state
var player_hp = 100
var slime_hp = 90
var current_answer = 0
var questions = []
var question_pool: Array = []

# Timer variables
var timer_active = false
var time_limit = 15.0
var time_remaining = 0.0

# Shake state
var shake_active = false
var shake_intensity = 0.0
var original_position: Vector2

func _ready():
	TransitionManager.fade_in()
	original_position = position

	hp_bar.min_value = 0
	hp_bar.max_value = 100
	hp_bar.value = player_hp
	hp_bar.show_percentage = false
	label_hp.text = "HP: 100 / 100"

	slime_hp_bar.min_value = 0
	slime_hp_bar.max_value = 90
	slime_hp_bar.value = slime_hp
	slime_hp_bar.show_percentage = false
	label_slime_hp.text = "HP: %d / 90" % slime_hp

	timer_bar.min_value = 0
	timer_bar.max_value = time_limit
	timer_bar.value = time_limit
	timer_bar.show_percentage = false

	exit_btn.pressed.connect(_on_exit_pressed)
	choice1.pressed.connect(_on_choice_pressed.bind(0))
	choice2.pressed.connect(_on_choice_pressed.bind(1))
	choice3.pressed.connect(_on_choice_pressed.bind(2))

	load_questions()
	load_question()

# --------------------------------------------------------------------
# HP updates
# --------------------------------------------------------------------
func update_player_hp():
	hp_bar.value = player_hp
	label_hp.text = "HP: %d / 100" % player_hp
	if player_hp > 60:
		hp_bar.modulate = Color.GREEN
	elif player_hp > 30:
		hp_bar.modulate = Color.YELLOW
	else:
		hp_bar.modulate = Color.RED

func update_slime_hp():
	slime_hp_bar.value = slime_hp
	label_slime_hp.text = "HP: %d / 90" % slime_hp
	if slime_hp > 60:
		slime_hp_bar.modulate = Color.GREEN
	elif slime_hp > 30:
		slime_hp_bar.modulate = Color.YELLOW
	else:
		slime_hp_bar.modulate = Color.RED

# --------------------------------------------------------------------
# Questions
# --------------------------------------------------------------------
func load_questions():
	questions.clear()
	var island = GlobalData.battle_file.replace(".json", "")
	var path = "user://questions/" + island + ".json"
	if not FileAccess.file_exists(path):
		path = "res://data/" + GlobalData.battle_file
		print("Using fallback path: ", path)
	else:
		print("Using local synced path: ", path)
	var file = FileAccess.open(path, FileAccess.READ)
	if file == null:
		print("ERROR: Could not open ", path)
		return
	var json_text = file.get_as_text()
	file.close()
	var json = JSON.new()
	var error = json.parse(json_text)
	if error != OK:
		print("ERROR: Failed to parse")
		return
	var data = json.get_data()
	if data:
		questions += data
	print("Total questions loaded: ", questions.size())

	# Fill and shuffle pool
	question_pool = questions.duplicate()
	question_pool.shuffle()

func load_question():
	timer_active = false
	timer_bar.modulate = Color.WHITE

	# Refill pool if empty
	if question_pool.is_empty():
		question_pool = questions.duplicate()
		question_pool.shuffle()
		print("Question pool refilled and reshuffled")

	var q = question_pool.pop_back()
	label_question.text = q["question"]
	label_choice1.text  = q["choices"][0]
	label_choice2.text  = q["choices"][1]
	label_choice3.text  = q["choices"][2]
	current_answer      = q["correct"]

	time_remaining = time_limit
	timer_bar.value = time_limit
	timer_active = true

# --------------------------------------------------------------------
# Timer + Shake
# --------------------------------------------------------------------
func _process(delta):
	if timer_active:
		time_remaining -= delta
		timer_bar.value = time_remaining

		var ratio = time_remaining / time_limit
		if ratio > 0.5:
			timer_bar.modulate = Color.GREEN
		elif ratio > 0.25:
			timer_bar.modulate = Color.YELLOW
			var pulse = 0.7 + 0.3 * sin(Time.get_ticks_msec() * 0.01)
			timer_bar.modulate.a = pulse
		else:
			var pulse = 0.6 + 0.4 * sin(Time.get_ticks_msec() * 0.02)
			timer_bar.modulate = Color(1.0, pulse * 0.2, pulse * 0.2)
			shake_active = true
			shake_intensity = 3.0

		if time_remaining <= 0.0:
			timer_active = false
			shake_active = false
			position = original_position
			_on_timer_timeout()

	if shake_active:
		position = original_position + Vector2(
			randf_range(-shake_intensity, shake_intensity),
			randf_range(-shake_intensity, shake_intensity)
		)
	else:
		position = original_position

func _on_timer_timeout():
	player_hp -= 10
	player_hp = max(player_hp, 0)
	update_player_hp()
	_flash_screen(Color(1, 0, 0, 0.4))
	if player_hp <= 0:
		lose_battle()
		return
	load_question()

# --------------------------------------------------------------------
# Answer handling
# --------------------------------------------------------------------
func _on_choice_pressed(index: int):
	if not timer_active:
		return
	timer_active = false
	shake_active = false
	position = original_position

	if index == current_answer:
		slime_hp -= 30
		slime_hp = max(slime_hp, 0)
		update_slime_hp()
		_flash_screen(Color(0, 1, 0, 0.3))
		if slime_hp <= 0:
			win_battle()
			return
	else:
		player_hp -= 20
		player_hp = max(player_hp, 0)
		update_player_hp()
		_shake(8.0, 0.4)
		_flash_screen(Color(1, 0, 0, 0.4))
		if player_hp <= 0:
			lose_battle()
			return

	load_question()

# --------------------------------------------------------------------
# Effects
# --------------------------------------------------------------------
func _flash_screen(color: Color):
	var overlay = ColorRect.new()
	overlay.color = color
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(overlay)
	var tween = create_tween()
	tween.tween_property(overlay, "modulate:a", 0.0, 0.3)
	await tween.finished
	overlay.queue_free()

func _shake(intensity: float, duration: float):
	shake_active = true
	shake_intensity = intensity
	await get_tree().create_timer(duration).timeout
	shake_active = false
	position = original_position

# --------------------------------------------------------------------
# Battle end
# --------------------------------------------------------------------
func win_battle():
	timer_active = false
	shake_active = false
	disable_choices()
	_flash_screen(Color(1, 1, 0, 0.5))
	label_question.text = "You won!\nReturning..."
	await get_tree().create_timer(1.0).timeout
	GlobalData.algemon_defeated = true
	await SaveManager.save()
	TransitionManager.fade_to(GlobalData.last_scene)

func lose_battle():
	timer_active = false
	shake_active = false
	disable_choices()
	_flash_screen(Color(1, 0, 0, 0.5))
	label_question.text = "You lost!"
	await get_tree().create_timer(1.0).timeout
	GlobalData.algemon_defeated = false
	await SaveManager.save()
	TransitionManager.fade_to(GlobalData.last_scene)

func disable_choices():
	choice1.disabled = true
	choice2.disabled = true
	choice3.disabled = true

func _on_exit_pressed():
	timer_active = false
	shake_active = false
	GlobalData.algemon_defeated = false
	TransitionManager.fade_to(GlobalData.last_scene)
