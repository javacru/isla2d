extends Control

@onready var task_label = $TaskLabel
@onready var reveal_quest_button = $RevealQuestButton
@onready var hide_quest_button = $QuestPanel/HideQuestButton
@onready var quest_panel = $QuestPanel
@onready var easy_count_label = $QuestPanel/EasyCountLabel
@onready var medium_count_label = $QuestPanel/MediumCountLabel
@onready var hard_count_label = $QuestPanel/HardCountLabel
@onready var defeat_algemons_label = $QuestPanel/DefeatAlgemonsLabel

const SAFE_ZONE_SCENE_PATH := "res://scenes/objects/Maps/Numerina Village/safe_zone.tscn"

func _ready() -> void:
	task_label.visible = false
	reveal_quest_button.visible = false

	if _is_in_safe_zone():
		quest_panel.visible = false
		task_label.visible = false
		reveal_quest_button.visible = false
		return

	_refresh_quest()
	if not GlobalData.quest_updated.is_connected(_refresh_quest):
		GlobalData.quest_updated.connect(_refresh_quest)

func _is_in_safe_zone() -> bool:
	var current_scene = get_tree().current_scene
	if current_scene == null:
		return false
	return current_scene.scene_file_path == SAFE_ZONE_SCENE_PATH

func _exit_tree() -> void:
	if GlobalData.quest_updated.is_connected(_refresh_quest):
		GlobalData.quest_updated.disconnect(_refresh_quest)

func _refresh_quest() -> void:
	defeat_algemons_label.text = GlobalData.current_quest.get("name", GlobalData.get_quest_name())
	_fit_label_font(defeat_algemons_label)

	easy_count_label.text = "%d/%d" % [GlobalData.get_quest_progress("easy"), GlobalData.get_quest_target("easy")]
	medium_count_label.text = "%d/%d" % [GlobalData.get_quest_progress("medium"), GlobalData.get_quest_target("medium")]
	hard_count_label.text = "%d/%d" % [GlobalData.get_quest_progress("hard"), GlobalData.get_quest_target("hard")]

func _fit_label_font(label: Label, max_font_size: int = 32, min_font_size: int = 10) -> void:
	var box_width = label.size.x
	var font_size = max_font_size

	label.add_theme_font_size_override("font_size", font_size)

	var font := label.get_theme_font("font")
	while font.get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x > box_width and font_size > min_font_size:
		font_size -= 1
		label.add_theme_font_size_override("font_size", font_size)

func _on_hide_quest_button_pressed() -> void:
	quest_panel.visible = false
	reveal_quest_button.visible = true
	task_label.visible = true

func _on_reveal_quest_button_pressed() -> void:
	quest_panel.visible = true
	reveal_quest_button.visible = false
	task_label.visible = false
