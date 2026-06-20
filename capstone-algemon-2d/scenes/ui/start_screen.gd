extends Control
@onready var easy_target = $Panel/LabelEasy
@onready var medium_target = $Panel/LabelMedium
@onready var hard_target = $Panel/LabelHard
@onready var island_name = $Panel/Labelisland
@onready var start_button = $Panel/ReturnButton

signal start_pressed

var preview_island: String = ""
var preview_targets: Dictionary = {}

func _ready() -> void:
	add_to_group("quest_box")
	visibility_changed.connect(_refresh)
	_refresh()

func configure(island: String, targets: Dictionary) -> void:
	preview_island = island
	preview_targets = targets.duplicate(true)
	_refresh()

func _refresh() -> void:
	var island = preview_island if preview_island != "" else GlobalData.current_island
	island_name.text = "Task: " + GlobalData.get_quest_name(island)
	easy_target.text = "%d/%d" % [GlobalData.get_quest_progress("easy"), _get_target("easy")]
	medium_target.text = "%d/%d" % [GlobalData.get_quest_progress("medium"), _get_target("medium")]
	hard_target.text = "%d/%d" % [GlobalData.get_quest_progress("hard"), _get_target("hard")]

func _get_target(difficulty: String) -> int:
	if GlobalData.has_active_quest_for_island(preview_island):
		return GlobalData.get_quest_target(difficulty)
	return int(preview_targets.get(difficulty, GlobalData.get_quest_target(difficulty)))

func _on_return_button_pressed() -> void:
	$".".visible = false
	start_pressed.emit()
