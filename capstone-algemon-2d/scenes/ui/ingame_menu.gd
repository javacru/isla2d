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
	
func _on_reset_pressed() -> void:
	SaveManager.delete_save()
	GlobalData.last_scene = ""
	GlobalData.last_position = Vector2.ZERO
	GlobalData.slime_position = Vector2.ZERO
	GlobalData.slime_defeated = false
	GlobalData.defeated_slime_positions = []
	GlobalData.battle_file = ""
	GlobalData.algemon_states = {}
	GlobalData.defeated_algemon_ids = []
	GlobalData.algemons_defeated = 0
	GlobalData.slime_path = ""
	counter.text = str(GlobalData.algemons_defeated)
	get_tree().change_scene_to_file("res://scenes/safe_zone.tscn")
