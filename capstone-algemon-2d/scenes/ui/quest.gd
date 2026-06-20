extends Control

@onready var task_label = $TaskLabel
@onready var reveal_quest_button = $RevealQuestButton
@onready var hide_quest_button = $QuestPanel/HideQuestButton
@onready var quest_panel = $QuestPanel
@onready var easy_count_label = $QuestPanel/EasyCountLabel
@onready var medium_count_label = $QuestPanel/MediumCountLabel
@onready var hard_count_label = $QuestPanel/HardCountLabel
@onready var defeat_algemons_label = $QuestPanel/DefeatAlgemonsLabel

func _ready() -> void:
	task_label.visible = false
	reveal_quest_button.visible = false
	_refresh_quest()
	if not GlobalData.quest_updated.is_connected(_refresh_quest):
		GlobalData.quest_updated.connect(_refresh_quest)

func _exit_tree() -> void:
	if GlobalData.quest_updated.is_connected(_refresh_quest):
		GlobalData.quest_updated.disconnect(_refresh_quest)

func _refresh_quest() -> void:
	defeat_algemons_label.text = GlobalData.current_quest.get("name", GlobalData.get_quest_name())
	easy_count_label.text = "%d/%d" % [GlobalData.get_quest_progress("easy"), GlobalData.get_quest_target("easy")]
	medium_count_label.text = "%d/%d" % [GlobalData.get_quest_progress("medium"), GlobalData.get_quest_target("medium")]
	hard_count_label.text = "%d/%d" % [GlobalData.get_quest_progress("hard"), GlobalData.get_quest_target("hard")]

func _on_hide_quest_button_pressed() -> void:
	quest_panel.visible = false
	reveal_quest_button.visible = true
	task_label.visible = true

func _on_reveal_quest_button_pressed() -> void:
	quest_panel.visible = true
	reveal_quest_button.visible = false
	task_label.visible = false
