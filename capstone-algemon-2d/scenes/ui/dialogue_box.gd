extends Control

@onready var canvas_layer = $CanvasLayer
@onready var speaker_label = $CanvasLayer/Panel/SpeakerLabel
@onready var dialogue_label = $CanvasLayer/Panel/DialogueLabel
@onready var next_button = $CanvasLayer/Panel/Button

var dialogue_lines: Array = []
var current_line: int = 0
var on_finished: Callable

func _ready():
	add_to_group("dialogue_box")  # ← add this
	canvas_layer.visible = false
	dialogue_lines.clear()
	current_line = 0
	next_button.pressed.connect(_on_next_pressed)

func start(lines: Array, finished_callback: Callable = Callable()):
	dialogue_lines = lines
	current_line = 0
	on_finished = finished_callback
	canvas_layer.visible = true
	_show_line()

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
