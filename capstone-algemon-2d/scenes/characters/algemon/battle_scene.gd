extends Control

# UI Nodes
@onready var label_hints = $VBoxContainer/CanvasLayer/questionsPanel/labelHints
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
@onready var algemon_body   = $VBoxContainer/CanvasLayer/choicesPanel/AlgemonBody
@onready var algemon_anim: AnimatedSprite2D = null
@onready var hint           = $VBoxContainer/CanvasLayer/questionsPanel/hintButon
@onready var click_sound    = $ChoiceClickSFX

const BATTLE_SCENE_PATH := "res://scenes/characters/algemon/battle_scene.tscn"
const ALGEMON_SPRITE_NAMES := {
	"addition": "Addition",
	"subtraction": "Subtraction",
	"multiplication": "Multiplication",
	"division": "Division",
	"fractions": "Fractions",
	"fraction": "Fractions",
	"geometry": "Geometry"
}

# Battle state
## Tracks player health during the battle.
var player_hp = 100
## Tracks enemy health during the battle.
var slime_hp = 90
var current_answer = 0
var questions = []
var question_pool: Array = []

# Hint state
var hint_used = false
var current_hint = ""

# Timer variables
var timer_active = false
## Sets how long the player has to answer.
var time_limit = 30.0
var time_remaining = 0.0

# Shake state
var shake_active = false
var shake_intensity = 0.0
var original_position: Vector2

# Battle tracking
## Saves when the battle started for result timing.
var battle_start_time: float = 0.0
var correct_answers: int = 0
var incorrect_answers: int = 0
var hints_used: int = 0
var timeouts: int = 0

## Sets up UI, buttons, questions, and the first battle state.
func _ready():
	TransitionManager.fade_in()
	original_position = position
	battle_start_time = Time.get_ticks_msec() / 1000.0
	_select_algemon_sprite()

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

	label_hints.text = ""
	label_hints.visible = false
	hint.disabled = false

	exit_btn.pressed.connect(_on_exit_pressed)
	choice1.pressed.connect(_on_choice_pressed.bind(0))
	choice2.pressed.connect(_on_choice_pressed.bind(1))
	choice3.pressed.connect(_on_choice_pressed.bind(2))
	hint.pressed.connect(_on_hint_pressed)

	load_question_bank()
	load_next_question()
	_play_active_idle()

# --------------------------------------------------------------------
# Algemon Animation
# --------------------------------------------------------------------
func _play_algemon_anim(anim: String):
	if algemon_anim == null:
		return
	if not _has_algemon_animation(anim):
		_play_active_idle()
		return
	algemon_anim.play(anim)
	await algemon_anim.animation_finished
	_play_active_idle()

func _select_algemon_sprite() -> void:
	var topic = get_battle_topic()
	var sprite_name = ALGEMON_SPRITE_NAMES.get(topic, "Addition")
	var fallback_sprite: AnimatedSprite2D = null

	for child in algemon_body.get_children():
		if child is AnimatedSprite2D:
			if fallback_sprite == null:
				fallback_sprite = child
			child.visible = false
			child.stop()
			if child.name == sprite_name:
				algemon_anim = child

	if algemon_anim == null:
		algemon_anim = fallback_sprite

	if algemon_anim != null:
		algemon_anim.visible = true
		_play_active_idle()

func _play_active_idle() -> void:
	if algemon_anim == null:
		return
	if _has_algemon_animation("idle"):
		algemon_anim.play("idle")

func _has_algemon_animation(anim: String) -> bool:
	return algemon_anim.sprite_frames != null and algemon_anim.sprite_frames.has_animation(anim)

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
## Loads questions based on the enemy difficulty.
func load_question_bank():
	questions.clear()
	
	var topic = get_battle_topic()
	var difficulty = get_battle_difficulty() # "easy"
	
	questions = QuestionsSync.get_questions(topic, difficulty)
	
	if questions.is_empty():
		#print("ERROR: No questions loaded for ", GlobalData.battle_file)
		return
	
	#print("Total questions loaded: ", questions.size())
	question_pool = questions.duplicate()
	question_pool.shuffle()

## Shows the next question and restarts the answer timer.
func load_next_question():
	timer_active = false
	timer_bar.modulate = Color.WHITE
	hint_used = false
	hint.disabled = false
	label_hints.text = ""
	label_hints.visible = false

	if question_pool.is_empty():
		question_pool = questions.duplicate()
		question_pool.shuffle()
		#print("Question pool refilled and reshuffled")

	if question_pool.is_empty():
		#print("ERROR: question_pool is still empty. Check JSON path and format.")
		label_question.text = "No questions loaded."
		return

	var q = question_pool.pop_back()
	if q == null:
		#print("ERROR: popped a null question.")
		return
## Will not work if running current scene due to not loading choices and questions on cloud(Firebase)
	label_question.text = q["question"]
	label_choice1.text  = q["choices"][0]
	label_choice2.text  = q["choices"][1]
	label_choice3.text  = q["choices"][2]
	current_answer      = q["correct"]
	current_hint        = q.get("hint", "No hint available.")

	time_remaining = time_limit
	timer_bar.value = time_limit
	timer_active = true

# --------------------------------------------------------------------
# Hint
# --------------------------------------------------------------------
## Shows a hint once and lowers player health.
func _on_hint_pressed():
	if hint_used:
		return
	hint_used = true
	hints_used += 1
	hint.disabled = true
	label_hints.visible = true
	label_hints.text = "Hint: " + current_hint
	player_hp -= 10
	player_hp = max(player_hp, 0)
	update_player_hp()
	_flash_screen(Color(1, 1, 0, 0.3))
	if player_hp <= 0:
		lose_battle()

# --------------------------------------------------------------------
# Timer + Shake
# --------------------------------------------------------------------
## Counts down the timer and shakes the screen near the end.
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
	timeouts += 1
	player_hp -= 10
	player_hp = max(player_hp, 0)
	update_player_hp()
	_play_algemon_anim("attack")
	_flash_screen(Color(1, 0, 0, 0.4))
	if player_hp <= 0:
		lose_battle()
		return
	load_next_question()

# --------------------------------------------------------------------
# Answer handling
# --------------------------------------------------------------------
## Checks the answer and applies damage.
func _on_choice_pressed(index: int):
	if not timer_active:
		return
	timer_active = false
	shake_active = false
	position = original_position

	if index == current_answer:
		correct_answers += 1
		slime_hp -= 30
		slime_hp = max(slime_hp, 0)
		update_slime_hp()
		_flash_screen(Color(0, 1, 0, 0.3))
		if slime_hp <= 0:
			win_battle()
			return
		await _play_algemon_anim("hurt")
	else:
		incorrect_answers += 1
		player_hp -= 20
		player_hp = max(player_hp, 0)
		update_player_hp()
		_flash_screen(Color(1, 0, 0, 0.4))
		if player_hp <= 0:
			lose_battle()
			return
		await _play_algemon_anim("attack")
		_shake(8.0, 0.4)

	load_next_question()

# --------------------------------------------------------------------
# Battle tracking
# --------------------------------------------------------------------
func get_subject_key() -> String:
	return get_battle_topic() + "_" + get_battle_difficulty()

func get_battle_topic() -> String:
	var parts = GlobalData.battle_file.replace(".json", "").split("/")
	if parts.is_empty():
		return "addition"
	return parts[0].to_lower()

func get_battle_difficulty() -> String:
	var parts = GlobalData.battle_file.replace(".json", "").split("/")
	if parts.size() < 2:
		return "easy"
	return parts[1].split("_")[0].to_lower()

func get_battle_time() -> float:
	return (Time.get_ticks_msec() / 1000.0) - battle_start_time

func get_accuracy() -> float:
	var total = correct_answers + incorrect_answers + timeouts
	if total == 0:
		return 0.0
	return float(correct_answers) / float(total) * 100.0

## Adds this battle's score into the island results.
func save_battle_results(won: bool):
	var time_taken = get_battle_time()
	_record_subject_analytics(time_taken)
	if won:
		_record_island_progress(time_taken)

## Always records analytics, win or lose.
func _record_subject_analytics(time_taken: float) -> void:
	var key = get_subject_key()
	GlobalData.subject_records[key]["correct"] += correct_answers
	GlobalData.subject_records[key]["total"] += correct_answers + incorrect_answers + timeouts
	GlobalData.subject_records[key]["hints"] += hints_used
	GlobalData.subject_records[key]["timeouts"] += timeouts
	GlobalData.subject_records[key]["time"] += time_taken

## Only counted toward the island stars when the battle is actually won.
func _record_island_progress(time_taken: float) -> void:
	GlobalData.island_correct_answers += correct_answers
	GlobalData.island_total_questions += correct_answers + incorrect_answers + timeouts
	GlobalData.island_hints_used += hints_used
	GlobalData.island_timeouts += timeouts
	GlobalData.island_time_taken += time_taken

	#print("--- Battle Results ---")
	#print("Subject: ", key)
	#print("Result: ", "WIN" if _won else "LOSE")
	#print("Time taken: %.1f sec" % time_taken)
	#print("Correct: ", correct_answers)
	#print("Incorrect: ", incorrect_answers)
	#print("Timeouts: ", timeouts)
	#print("Hints used: ", hints_used)
	#print("Accuracy: %.1f%%" % _accuracy)
	#print("----------------------")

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
## Marks the enemy defeated and returns to the island.
func win_battle():
	timer_active = false
	shake_active = false
	disable_choices()
	save_battle_results(true)
	GlobalData.record_quest_defeat_from_battle_file()
	_flash_screen(Color(1, 1, 0, 0.5))
	if algemon_anim != null and _has_algemon_animation("defeat"):
		algemon_anim.play("defeat")
		await algemon_anim.animation_finished
	label_question.text = "You won!"
	await get_tree().create_timer(1.0).timeout
	GlobalData.algemon_defeated = true
	await SaveManager.save()
	TransitionManager.fade_to(GlobalData.battle_return_scene)

## Saves the loss and returns to the island.
func lose_battle():
	timer_active = false
	shake_active = false
	disable_choices()
	save_battle_results(false)
	_flash_screen(Color(1, 0, 0, 0.5))
	label_question.text = "You lost!"
	await get_tree().create_timer(1.0).timeout
	GlobalData.algemon_defeated = false
	await SaveManager.save()
	TransitionManager.fade_to(GlobalData.battle_return_scene)

func disable_choices():
	choice1.disabled = true
	choice2.disabled = true
	choice3.disabled = true

func _on_exit_pressed():
	timer_active = false
	shake_active = false
	GlobalData.algemon_defeated = false
	TransitionManager.fade_to(GlobalData.battle_return_scene)
