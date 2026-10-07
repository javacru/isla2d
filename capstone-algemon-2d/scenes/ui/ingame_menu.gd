extends Control

@onready var options_panel = $OptionsPanel
@onready var tutorial_panel = $Tutorial
@onready var return_menu_button = $menuPanel/MenuButton
@onready var return_button = $menuPanel/ReturnButton
@onready var tutorial_button = $menuPanel/TutorialButton
@onready var options = $menuPanel/Options
@onready var back = $menuPanel/BackButton

@onready var touch_controls = $"../../Control/TouchControls"
@onready var menu_button = $"../../MenuButton"
@onready var badges_button = $"../../BadgesButton"
@onready var badges_panel = $"../../BadgesPanel"
@onready var stamina_bar = $"../../StaminaBar"
@onready var quest = $"../../Quest"

func _ready():
	visible = false
	options_panel.visible = false
	tutorial_panel.visible = false
	options.pressed.connect(_on_options_pressed)
	
	_update_menu_buttons()

func _update_menu_buttons():
	var in_safe_zone = GlobalData.current_island == "numerina"
	return_menu_button.visible = in_safe_zone
	return_button.visible = not in_safe_zone

func _on_menu_button_pressed() -> void:
	visible = !visible
	_set_background_blocked(visible)
	
	if not visible:
		options_panel.visible = false
		tutorial_panel.visible = false
	else:
		_update_menu_buttons()

func _set_background_blocked(blocked: bool) -> void:
	var mode = Node.PROCESS_MODE_DISABLED if blocked else Node.PROCESS_MODE_INHERIT
	touch_controls.process_mode = mode
	menu_button.process_mode = mode
	badges_button.process_mode = mode
	badges_panel.process_mode = mode
	stamina_bar.process_mode = mode
	quest.process_mode = mode

func _on_options_pressed() -> void:
	options_panel.visible = !options_panel.visible

func _on_return_menu_button_pressed():
	TransitionManager.fade_to("res://scenes/ui/main_menu.tscn")

func _on_return_button_pressed():
	TransitionManager.fade_to("res://scenes/objects/Maps/Numerina Village/safe_zone.tscn")

func _on_tutorial_button_pressed() -> void:
	tutorial_panel.visible = !tutorial_panel.visible
	
func _on_back_button_pressed() -> void:
	visible = false
	_set_background_blocked(false)
	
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
	GlobalData.pending_badge_unlocks = []
	GlobalData.island_correct_answers = 0
	GlobalData.island_total_questions = 0
	GlobalData.island_hints_used = 0
	GlobalData.island_timeouts = 0
	GlobalData.island_time_taken = 0.0
	GlobalData.island_stars = 0
	GlobalData.island_time = 0.0
	GlobalData.safe_zone_intro_seen = false
	GlobalData.set_quest_marker_target(
		GlobalData.SAFE_ZONE_SCENE_PATH,
		GlobalData.TRIAL_SIGN_TARGET_POSITION
	)
	TransitionManager.fade_to("res://scenes/objects/Maps/Numerina Village/safe_zone.tscn")
