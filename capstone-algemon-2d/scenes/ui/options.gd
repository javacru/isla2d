extends Control

@onready var music_slider = $menuPanel/MusicPanel/MusicHSlider
@onready var sound_slider = $menuPanel/SoundPanel/HSlider
@onready var back = $menuPanel/BackButton
@onready var progress = $menuPanel/SyncPanel/ProgressBar
@onready var update = $menuPanel/SyncPanel/QuestionsLabel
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

	back.pressed.connect(_on_back_pressed)

func _on_music_changed(value: float):
	GlobalData.music_volume = value
	GlobalData.apply_audio_settings()
	SaveManager.save()

func _on_sound_changed(value: float):
	GlobalData.sound_volume = value
	GlobalData.apply_audio_settings()
	SaveManager.save()


func _on_back_pressed():
	visible = false
	
func _on_sync_progress(current: int, total: int):
	progress.value = current
	var pct = int(float(current) / total * 100)
	update.text = str(pct) + "%"
	
func _on_sync_button_pressed() -> void:
	# Prepare the progress bar
	progress.max_value = QuestionsSync.FILES.size()
	progress.value = 0
	update.text = "Starting…"

	# Connect to the signal
	QuestionsSync.progress_updated.connect(_on_sync_progress)

	# Run the sync
	await QuestionsSync.sync_all()

	# Disconnect and show final state
	QuestionsSync.progress_updated.disconnect(_on_sync_progress)
	progress.value = progress.max_value
	update.text = "Complete"

func _on_logout_pressed() -> void:
	if Firebase.Auth.auth != null:
		Firebase.Auth.logout()
	ProjectSettings.set_setting("user/stay_logged_out", true)
	var config = ConfigFile.new()
	config.set_value("auth", "stay_logged_out", true)
	config.save("user://auth.cfg")
	TransitionManager.fade_to("res://scenes/ui/authentication.tscn")
