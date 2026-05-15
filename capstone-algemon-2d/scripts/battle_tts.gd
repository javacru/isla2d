class_name BattleTTS
extends Node

@export var voice: String = "cmu_us_slt"
@export var char_speed: float = 0.06
@export var question_pause: float = 0.5
@export var choice_pause: float = 0.4

var tts_node: Node = null
var enabled: bool = true  # controlled by options toggle

func setup(tts: Node):
	tts_node = tts
	# load saved preference
	enabled = GlobalData.tts_enabled

func read_question(q: Dictionary):
	if tts_node == null or not enabled:
		# if disabled just wait a short moment so buttons still enable
		await get_tree().create_timer(0.3).timeout
		return

	tts_node.say(q["question"], voice)
	var duration = q["question"].length() * char_speed
	await get_tree().create_timer(duration + question_pause).timeout

	var choice_labels = ["Choice 1", "Choice 2", "Choice 3"]
	for i in q["choices"].size():
		var choice_text = "%s: %s" % [choice_labels[i], q["choices"][i]]
		tts_node.say(choice_text, voice)
		var choice_duration = choice_text.length() * char_speed
		await get_tree().create_timer(choice_duration + choice_pause).timeout

func say(text: String):
	if tts_node == null or not enabled:
		return
	tts_node.say(text, voice)

func stop():
	if tts_node == null:
		return
	tts_node.say("", voice)

func toggle(value: bool):
	enabled = value
	GlobalData.tts_enabled = value
	if not enabled:
		stop()
