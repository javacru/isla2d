extends Control

@onready var options_panel = $OptionsPanel
@onready var logout_button = $menuPanel/LogoutButton
@onready var return_button = $menuPanel/ReturnButton

func _ready():
	visible = false
	options_panel.visible = false
	$menuPanel/Options.pressed.connect(_on_options_pressed)
	_update_menu_buttons()

func _update_menu_buttons():
	var in_safe_zone = GlobalData.current_island == "numerina"
	logout_button.visible = in_safe_zone
	return_button.visible = not in_safe_zone

func _on_menu_button_pressed() -> void:
	visible = !visible
	if not visible:
		options_panel.visible = false
	else:
		_update_menu_buttons()

func _on_options_pressed() -> void:
	options_panel.visible = !options_panel.visible

func _on_logout_button_pressed():
	TransitionManager.fade_to("res://scenes/ui/main_menu.tscn")

func _on_return_button_pressed():
	TransitionManager.fade_to("res://scenes/objects/Maps/Numerina Village/safe_zone.tscn")

func _on_reset_pressed() -> void:
	SaveManager.delete_save()
	GlobalData.last_scene = ""
	GlobalData.last_position = Vector2.ZERO
	GlobalData.algemon_position = Vector2.ZERO
	GlobalData.algemon_defeated = false
	GlobalData.defeated_algemon_positions = []
	GlobalData.battle_file = ""
	GlobalData.algemon_states = {}
	GlobalData.algemon_id = []
	GlobalData.algemon_defeated_count = 0
	GlobalData.algemon_path = ""
	GlobalData.defeated_algemon_ids = []
	GlobalData.defeated_slime_positions = []
	GlobalData.current_island = "numerina"
	GlobalData.signage_survivors = {}
	GlobalData.sound_volume = 1.0
	GlobalData.music_volume = 1.0
	GlobalData.apply_audio_settings()
	GlobalData.current_quest = {}
	GlobalData.completed_quests = {}
	GlobalData.island_correct_answers = 0
	GlobalData.island_total_questions = 0
	GlobalData.island_hints_used = 0
	GlobalData.island_timeouts = 0
	GlobalData.island_time_taken = 0.0
	GlobalData.island_stars = 0
	GlobalData.island_time = 0.0
	GlobalData.safe_zone_intro_seen = false
	TransitionManager.fade_to("res://scenes/objects/Maps/Numerina Village/safe_zone.tscn")
