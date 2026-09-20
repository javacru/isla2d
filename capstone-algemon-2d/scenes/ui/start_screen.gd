extends Control

@onready var easy_target = $Panel/LabelEasy
@onready var medium_target = $Panel/LabelMedium
@onready var hard_target = $Panel/LabelHard
@onready var island_name = $Panel/Labelisland
@onready var start_button = $Panel/ReturnButton

@onready var badges := {
	"Addition": $Panel/Addition,
	"Subtraction": $Panel/Subtraction,
	"Multiplication": $Panel/Multiplication,
	"Division": $Panel/Division,
	"Fraction": $Panel/Fraction,
	"Geometry": $Panel/Geometry,
}

const UNLOCKED_COLOR := Color(1, 1, 1, 1)
const FADED_LOCKED_COLOR := Color(0.2, 0.2, 0.2, 0.6)

signal start_pressed
signal task_completed(island: String)

var preview_island: String = ""
var preview_targets: Dictionary = {}

func _ready() -> void:
	add_to_group("quest_box")
	visibility_changed.connect(_refresh)
	if not GlobalData.quest_updated.is_connected(_refresh):
		GlobalData.quest_updated.connect(_refresh)
	_refresh()

func _exit_tree() -> void:
	if GlobalData.quest_updated.is_connected(_refresh):
		GlobalData.quest_updated.disconnect(_refresh)

func configure(island: String, targets: Dictionary) -> void:
	preview_island = island
	preview_targets = targets.duplicate(true)
	_refresh()

func _refresh() -> void:
	var island = preview_island if preview_island != "" else GlobalData.current_island
	island_name.text = _format_island_name(island)

	var easy_done = GlobalData.get_quest_progress("easy")
	var medium_done = GlobalData.get_quest_progress("medium")
	var hard_done = GlobalData.get_quest_progress("hard")

	var easy_needed = _get_target("easy")
	var medium_needed = _get_target("medium")
	var hard_needed = _get_target("hard")

	easy_target.text = "%d/%d" % [easy_done, easy_needed]
	medium_target.text = "%d/%d" % [medium_done, medium_needed]
	hard_target.text = "%d/%d" % [hard_done, hard_needed]

	_update_badge_display(island, easy_done, medium_done, hard_done, easy_needed, medium_needed, hard_needed)

func _format_island_name(island: String) -> String:
	if island == "":
		return "UNKNOWN ISLAND"
	return island.to_upper() + " ISLAND"

func _update_badge_display(island: String, easy_done: int, medium_done: int, hard_done: int, easy_needed: int, medium_needed: int, hard_needed: int) -> void:
	# Hide every badge first
	for b in badges.values():
		b.visible = false

	if not badges.has(island):
		return

	var badge: TextureButton = badges[island]
	badge.visible = true

	var meets_targets = easy_done >= easy_needed and medium_done >= medium_needed and hard_done >= hard_needed and easy_needed > 0
	var already_completed = GlobalData.completed_quests.has(island)

	if meets_targets or already_completed:
		badge.modulate = UNLOCKED_COLOR
		GlobalData.unlock_badge(island)
		task_completed.emit(island)
	else:
		badge.modulate = FADED_LOCKED_COLOR

func _get_target(difficulty: String) -> int:
	if GlobalData.has_active_quest_for_island(preview_island):
		return GlobalData.get_quest_target(difficulty)
	return int(preview_targets.get(difficulty, GlobalData.get_quest_target(difficulty)))

func _on_return_button_pressed() -> void:
	$".".visible = false
	start_pressed.emit()
