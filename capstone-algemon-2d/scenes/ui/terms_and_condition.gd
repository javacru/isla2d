extends Control

@onready var rich_text_label = $Panel/MarginContainer/RichTextLabel
@onready var exit_button = $Panel/ExitButton

var reached_bottom := false

func _ready():
	if not exit_button.pressed.is_connected(_on_exit_button_pressed):
		exit_button.pressed.connect(_on_exit_button_pressed)

	if GlobalData.terms_and_conditions_seen:
		hide()
		return

	exit_button.visible = false
	rich_text_label.get_v_scroll_bar().value_changed.connect(_on_scroll_changed)

	await get_tree().process_frame
	_check_if_at_bottom()

func _on_scroll_changed(_value):
	_check_if_at_bottom()

func _check_if_at_bottom():
	if reached_bottom:
		return

	var scrollbar = rich_text_label.get_v_scroll_bar()

	if scrollbar.max_value <= scrollbar.page \
	or scrollbar.value + scrollbar.page >= scrollbar.max_value - 1:
		exit_button.visible = true
		reached_bottom = true

func _on_exit_button_pressed():
	GlobalData.mark_terms_seen()
	hide()
