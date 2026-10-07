extends Control

@onready var touch_controls = $"../Control/TouchControls"
@onready var menu_button = $"../MenuButton"
@onready var badges_button = $"../BadgesButton"
@onready var stamina_bar = $"../StaminaBar"
@onready var quest = $"../Quest"
@onready var quest_marker = $"../QuestMarker"
@onready var badges := {
	"Addition": $Panel/Addition,
	"Subtraction": $Panel/Subtraction,
	"Multiplication": $Panel/Multiplication,
	"Division": $Panel/Division,
	"Fraction": $Panel/Fraction,
	"Geometry": $Panel/Geometry,
}

@onready var badge_labels := {
	"Addition": $Panel/AdditionLabel,
	"Subtraction": $Panel/SubtractionLabel,
	"Multiplication": $Panel/MultiplicationLabel,
	"Division": $Panel/DivisionLabel,
	"Fraction": $Panel/FractionLabel,
	"Geometry": $Panel/GeometryLabel,
}

const UNLOCKED_COLOR := Color(1, 1, 1, 1)
const FADED_LOCKED_COLOR := Color(0.2, 0.2, 0.2, 0.6)

var achievement_names := {
	"Addition": "Addition Master",
	"Subtraction": "Subtraction Master",
	"Multiplication": "Multiplication Master",
	"Division": "Division Master",
	"Fraction": "Fraction Master",
	"Geometry": "Geometry Master",
}

func _ready() -> void:
	visible = false
	visibility_changed.connect(refresh_all_badges)
	refresh_all_badges()

	for badge_name in badges.keys():
		var button: TextureButton = badges[badge_name]
		button.pivot_offset = button.size / 2  # ensures scale animates from center, not corner
		button.pressed.connect(_on_badge_pressed.bind(badge_name))

	for badge_name in badge_labels.keys():
		var label: Label = badge_labels[badge_name]
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		label.modulate.a = 0.0
		label.visible = false

func _set_background_blocked(blocked: bool) -> void:
	var mode = Node.PROCESS_MODE_DISABLED if blocked else Node.PROCESS_MODE_INHERIT
	touch_controls.process_mode = mode
	menu_button.process_mode = mode
	badges_button.process_mode = mode
	stamina_bar.process_mode = mode
	quest.process_mode = mode
	
func _on_badge_pressed(badge_name: String) -> void:
	_play_tap_animation(badge_name)
	_show_badge_label(badge_name)

func _play_tap_animation(badge_name: String) -> void:
	var button: TextureButton = badges[badge_name]
	var tween := create_tween()
	tween.tween_property(button, "scale", Vector2(1.15, 1.15), 0.1)
	tween.tween_property(button, "scale", Vector2(1.0, 1.0), 0.15).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _show_badge_label(badge_name: String) -> void:
	var label: Label = badge_labels[badge_name]

	if GlobalData.is_badge_unlocked(badge_name):
		label.text = achievement_names.get(badge_name, badge_name)
	else:
		label.text = "Locked"

	label.visible = true
	label.modulate.a = 0.0
	label.scale = Vector2(0.7, 0.7)

	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(label, "modulate:a", 1.0, 0.2)
	tween.tween_property(label, "scale", Vector2(1, 1), 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	tween.chain().tween_interval(1.2)
	tween.chain().tween_property(label, "modulate:a", 0.0, 0.3)
	tween.chain().tween_callback(func(): label.visible = false)

func refresh_all_badges() -> void:
	for badge_name in badges.keys():
		_apply_badge_state(badge_name)

func _apply_badge_state(badge_name: String) -> void:
	var button: TextureButton = badges[badge_name]
	if GlobalData.is_badge_unlocked(badge_name):
		button.modulate = UNLOCKED_COLOR
	else:
		button.modulate = FADED_LOCKED_COLOR

func unlock_badge(badge_name: String) -> void:
	if badges.has(badge_name):
		GlobalData.unlock_badge(badge_name)
		_apply_badge_state(badge_name)
		_play_unlock_animation(badge_name)

func _play_unlock_animation(badge_name: String) -> void:
	var button: TextureButton = badges[badge_name]
	var tween := create_tween()
	tween.tween_property(button, "modulate", UNLOCKED_COLOR, 0.4)
	tween.parallel().tween_property(button, "scale", Vector2(1.2, 1.2), 0.2)
	tween.tween_property(button, "scale", Vector2(1, 1), 0.2)

func _on_badges_button_pressed() -> void:
	visible = not visible
	_set_background_blocked(visible)

func _on_exit_button_pressed() -> void:
	visible = not visible
	_set_background_blocked(visible)
