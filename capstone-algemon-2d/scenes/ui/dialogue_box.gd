extends Control

@onready var canvas_layer = $CanvasLayer
@onready var speaker_label = $CanvasLayer/DialoguePanel/SpeakerLabel
@onready var dialogue_label = $CanvasLayer/DialoguePanel/DialogueLabel
@onready var next_button = $CanvasLayer/DialoguePanel/Button
@onready var yes_button = $CanvasLayer/YesButton
@onready var no_button = $CanvasLayer/NoButton

var dialogue_lines: Array = []
var current_line: int = 0
var on_finished: Callable
var _yes_action: Callable
var _no_action: Callable

func _ready():
	add_to_group("dialogue_box")
	canvas_layer.visible = false
	yes_button.visible = false
	no_button.visible = false
	dialogue_lines.clear()
	current_line = 0
	next_button.pressed.connect(_on_next_pressed)
	yes_button.pressed.connect(_on_yes_pressed)
	no_button.pressed.connect(_on_no_pressed)

func start(lines: Array, finished_callback: Callable = Callable()):
	dialogue_lines = lines
	current_line = 0
	on_finished = finished_callback
	yes_button.visible = false
	no_button.visible = false
	canvas_layer.visible = true
	_show_line()

func choose(message: String, yes_action: Callable, no_action: Callable):
	_yes_action = yes_action
	_no_action = no_action
	speaker_label.text = "Prof. Cal"
	dialogue_label.text = message
	next_button.visible = false
	yes_button.visible = true
	no_button.visible = true
	canvas_layer.visible = true

func _on_yes_pressed():
	yes_button.visible = true
	no_button.visible = true
	next_button.visible = true
	canvas_layer.visible = false
	if _yes_action.is_valid():
		_yes_action.call()

func _on_no_pressed():
	yes_button.visible = false
	no_button.visible = false
	next_button.visible = true
	canvas_layer.visible = false
	if _no_action.is_valid():
		_no_action.call()

func _show_line():
	if current_line >= dialogue_lines.size():
		_finish()
		return
	var line = dialogue_lines[current_line]
	speaker_label.text = line.get("speaker", "")
	dialogue_label.text = line.get("text", "")
	if current_line >= dialogue_lines.size() - 1:
		next_button.text = ""
	else:
		next_button.text = ""

func _on_next_pressed():
	current_line += 1
	_show_line()

func _finish():
	canvas_layer.visible = false
	dialogue_lines.clear()
	current_line = 0
	if on_finished.is_valid():
		on_finished.call()
