extends Control

@onready var music_slider = $menuPanel/MusicPanel/MusicHSlider
@onready var sound_slider = $menuPanel/SoundPanel/HSlider
@onready var tts_button = $menuPanel/TTS
@onready var back = $menuPanel/BackButton

func _ready():
	music_slider.min_value = 0.0
	music_slider.max_value = 1.0
	music_slider.step = 0.01
	music_slider.value = GlobalData.music_volume

	sound_slider.min_value = 0.0
	sound_slider.max_value = 1.0
	sound_slider.step = 0.01
	sound_slider.value = GlobalData.sound_volume

	music_slider.value_changed.connect(_on_music_changed)
	sound_slider.value_changed.connect(_on_sound_changed)

	_update_tts_button()
	tts_button.pressed.connect(_on_tts_pressed)
	back.pressed.connect(_on_back_pressed)

func _on_music_changed(value: float):
	GlobalData.music_volume = value
	for player in get_tree().get_nodes_in_group("music"):
		player.volume_db = linear_to_db(value)
	SaveManager.save()

func _on_sound_changed(value: float):
	GlobalData.sound_volume = value
	for player in get_tree().get_nodes_in_group("sound"):
		player.volume_db = linear_to_db(value)
	SaveManager.save()

func _on_tts_pressed():
	GlobalData.tts_enabled = !GlobalData.tts_enabled
	_update_tts_button()
	SaveManager.save()

func _update_tts_button():
	if GlobalData.tts_enabled:
		tts_button.text = "Read Questions Aloud: ON"
	else:
		tts_button.text = "Read Questions Aloud: OFF"

func _on_back_pressed():
	visible = false
