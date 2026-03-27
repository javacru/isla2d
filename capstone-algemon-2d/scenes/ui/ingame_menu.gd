extends Control

@onready var counter = $menuPanel/Counter

func _ready():
	visible = false
	counter.text = str(GlobalData.algemons_defeated)

func _on_menu_button_pressed() -> void:
	visible = !visible
	counter.text = str(GlobalData.algemons_defeated)

func _on_logout_button_pressed():
	if Firebase.Auth.auth != null:
		Firebase.Auth.logout()
	
	ProjectSettings.set_setting("user/stay_logged_out", true)
	var config = ConfigFile.new()
	config.set_value("auth", "stay_logged_out", true)
	config.save("user://auth.cfg")
	
	get_tree().change_scene_to_file("res://scenes/ui/authentication.tscn")
